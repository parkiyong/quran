import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../storage/quran_file_manager.dart';

enum DownloadPhase { idle, verifying, downloading, extracting, completed, error }

class DownloadProgressState {
  const DownloadProgressState({
    this.phase = DownloadPhase.idle,
    this.stageTitle = '',
    this.stepIndex = 0,
    this.totalSteps = 0,
    this.bytesDownloaded = 0,
    this.totalBytes = -1,
    this.errorMessage,
  });

  final DownloadPhase phase;
  final String stageTitle;
  final int stepIndex;
  final int totalSteps;
  final int bytesDownloaded;
  final int totalBytes;
  final String? errorMessage;

  double get progressFraction {
    if (totalBytes <= 0) return 0;
    return (bytesDownloaded / totalBytes).clamp(0.0, 1.0);
  }

  bool get isBusy =>
      phase == DownloadPhase.verifying ||
      phase == DownloadPhase.downloading ||
      phase == DownloadPhase.extracting;

  double? get overallProgress {
    if (!isBusy) return null;
    if (phase == DownloadPhase.verifying) {
      return progressFraction;
    }
    final steps = totalSteps > 0 ? totalSteps : 1;
    final completed = (stepIndex > 0 ? stepIndex - 1 : 0).clamp(0, steps - 1);
    if (phase == DownloadPhase.downloading && totalBytes <= 0 && completed == 0) {
      return null;
    }
    final stepFrac = phase == DownloadPhase.extracting
        ? 0.9
        : (totalBytes > 0 ? progressFraction : 0.0);
    return ((completed + stepFrac) / steps).clamp(0.0, 1.0);
  }

  DownloadProgressState copyWith({
    DownloadPhase? phase,
    String? stageTitle,
    int? stepIndex,
    int? totalSteps,
    int? bytesDownloaded,
    int? totalBytes,
    String? errorMessage,
  }) {
    return DownloadProgressState(
      phase: phase ?? this.phase,
      stageTitle: stageTitle ?? this.stageTitle,
      stepIndex: stepIndex ?? this.stepIndex,
      totalSteps: totalSteps ?? this.totalSteps,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      totalBytes: totalBytes ?? this.totalBytes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class QuranDownloadManager {
  QuranDownloadManager({required this._httpClient, required this._fileManager});

  final http.Client _httpClient;
  final QuranFileManager _fileManager;
  final Map<String, Future<void>> _inFlightDownloads = {};
  int _tempNonce = 0;

  Future<void> downloadFile(
    String url,
    String targetPath, {
    void Function(int bytesRead, int totalBytes)? onProgress,
  }) async {
    final key = p.normalize(targetPath);
    final existing = _inFlightDownloads[key];
    if (existing != null) {
      return existing;
    }

    final future = _performDownloadFile(
      url,
      targetPath,
      onProgress: onProgress,
    );
    _inFlightDownloads[key] = future;
    try {
      await future;
    } finally {
      _inFlightDownloads.remove(key);
    }
  }

  Future<void> _performDownloadFile(
    String url,
    String targetPath, {
    void Function(int bytesRead, int totalBytes)? onProgress,
  }) async {
    _fileManager.ensureDir(p.dirname(targetPath));
    final tmpPath =
        '$targetPath.${DateTime.now().microsecondsSinceEpoch}.${++_tempNonce}.part';
    final tmpFile = File(tmpPath);

    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await _httpClient.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.stream.drain<void>();
        throw HttpException(
          'HTTP ${response.statusCode} when downloading $url',
        );
      }

      final total = response.contentLength ?? -1;
      var downloaded = 0;
      final sink = tmpFile.openWrite();
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          downloaded += chunk.length;
          onProgress?.call(downloaded, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (total > 0 && downloaded != total) {
        throw HttpException(
          'Incomplete download ($downloaded/$total bytes) for $url',
        );
      }

      _replaceFileSafely(tmpFile, File(targetPath));
    } catch (_) {
      if (tmpFile.existsSync()) {
        try {
          tmpFile.deleteSync();
        } catch (_) {}
      }
      rethrow;
    }
  }

  void _replaceFileSafely(File tmpFile, File targetFile) {
    try {
      tmpFile.renameSync(targetFile.path);
    } on FileSystemException {
      if (!targetFile.existsSync()) rethrow;
      final backupFile = File('${targetFile.path}.${++_tempNonce}.bak');
      targetFile.renameSync(backupFile.path);
      try {
        tmpFile.renameSync(targetFile.path);
      } catch (_) {
        if (backupFile.existsSync() && !targetFile.existsSync()) {
          backupFile.renameSync(targetFile.path);
        }
        rethrow;
      }
      if (backupFile.existsSync()) {
        try {
          backupFile.deleteSync();
        } catch (_) {}
      }
    }
  }

  Future<void> downloadAndExtractZip(
    String url,
    String destinationDir, {
    void Function(int bytesRead, int totalBytes)? onProgress,
    void Function()? onExtracting,
  }) async {
    final zipTemp = p.join(
      _fileManager.tempDir,
      'archive_${url.hashCode}_${++_tempNonce}.zip',
    );
    try {
      await downloadFile(url, zipTemp, onProgress: onProgress);
      onExtracting?.call();
      await _fileManager.extractZipFlat(zipTemp, destinationDir);
    } finally {
      final f = File(zipTemp);
      if (f.existsSync()) f.deleteSync();
    }
  }

  Future<String> downloadSinglePageIfMissing(
    PageProvider provider,
    int page,
  ) async {
    final path = _fileManager.resolvePageImagePath(provider, page);
    if (!_fileManager.hasPageImage(provider, page)) {
      await downloadFile(provider.pageImageUrl(page), path);
    }
    return path;
  }

  Future<bool> downloadFullMushafBundle(
    PageProvider provider, {
    required void Function(DownloadProgressState state) onStateChanged,
  }) async {
    try {
      final needImages = !_fileManager.hasAllPageImages(provider);
      final needAyahInfo = !_fileManager.hasAyahInfoDatabase(provider);
      final needArabicDb = !_fileManager.hasArabicDatabase(provider);

      final count = [
        needImages,
        needAyahInfo,
        needArabicDb,
      ].where((e) => e).length;
      final totalSteps = count < 1 ? 1 : count;
      var currentStep = 0;

      if (needImages) {
        currentStep++;
        var state = DownloadProgressState(
          phase: DownloadPhase.downloading,
          stageTitle:
              'Downloading ${provider.mushafType.defaultTitle} Page Images...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
        );
        onStateChanged(state);
        await downloadAndExtractZip(
          provider.zipFileUrl,
          _fileManager.getMushafImagesDir(provider),
          onProgress: (read, total) {
            state = state.copyWith(bytesDownloaded: read, totalBytes: total);
            onStateChanged(state);
          },
          onExtracting: () {
            state = state.copyWith(
              phase: DownloadPhase.extracting,
              stageTitle:
                  'Extracting ${provider.mushafType.defaultTitle} Pages...',
            );
            onStateChanged(state);
          },
        );
        _fileManager.markMushafImagesComplete(provider);
      }

      if (needAyahInfo) {
        currentStep++;
        var state = DownloadProgressState(
          phase: DownloadPhase.downloading,
          stageTitle: 'Downloading Ayah Coordinate Database...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
        );
        onStateChanged(state);
        await downloadAndExtractZip(
          provider.ayahInfoZipUrl,
          _fileManager.getMushafDatabaseDir(provider),
          onProgress: (read, total) {
            state = state.copyWith(bytesDownloaded: read, totalBytes: total);
            onStateChanged(state);
          },
          onExtracting: () {
            state = state.copyWith(
              phase: DownloadPhase.extracting,
              stageTitle: 'Extracting Ayah Coordinate Database...',
            );
            onStateChanged(state);
          },
        );
      }

      if (needArabicDb) {
        currentStep++;
        var state = DownloadProgressState(
          phase: DownloadPhase.downloading,
          stageTitle: 'Downloading Arabic Uthmani Text Database...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
        );
        onStateChanged(state);
        try {
          await downloadAndExtractZip(
            provider.arabicDatabaseZipUrl,
            _fileManager.databasesDir,
            onProgress: (read, total) {
              state = state.copyWith(bytesDownloaded: read, totalBytes: total);
              onStateChanged(state);
            },
            onExtracting: () {
              state = state.copyWith(
                phase: DownloadPhase.extracting,
                stageTitle: 'Extracting Arabic Text Database...',
              );
              onStateChanged(state);
            },
          );
        } catch (_) {
          const fallbackUrl =
              'https://android.quran.com/data/databases/quran.ar.uthmani.v2.db.zip';
          await downloadAndExtractZip(fallbackUrl, _fileManager.databasesDir);
          final extracted = File(
            p.join(_fileManager.databasesDir, 'quran.ar.uthmani.v2.db'),
          );
          final expected = File(_fileManager.getArabicDatabasePath(provider));
          if (extracted.existsSync() && !expected.existsSync()) {
            extracted.copySync(expected.path);
          }
        }
      }

      onStateChanged(
        const DownloadProgressState(
          phase: DownloadPhase.completed,
          stageTitle: 'Ready',
        ),
      );
      return true;
    } catch (e) {
      onStateChanged(
        DownloadProgressState(
          phase: DownloadPhase.error,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  Future<bool> downloadFileSafe(
    String url,
    String targetPath, {
    void Function(int bytesRead, int totalBytes)? onProgress,
  }) async {
    try {
      await downloadFile(url, targetPath, onProgress: onProgress);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> downloadTranslation(
    String fileUrl,
    String fileName, {
    void Function(int bytesRead, int totalBytes)? onProgress,
  }) async {
    try {
      if (fileUrl.toLowerCase().endsWith('.zip')) {
        await downloadAndExtractZip(
          fileUrl,
          _fileManager.databasesDir,
          onProgress: onProgress,
        );
      } else {
        await downloadFile(
          fileUrl,
          _fileManager.getTranslationDatabasePath(fileName),
          onProgress: onProgress,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> downloadQariTimingDatabase(Qari qari) async {
    final dbBase = qari.db;
    if (dbBase == null || dbBase.isEmpty) return false;
    final zipUrl = 'https://android.quran.com/data/databases/audio/$dbBase.zip';
    try {
      await downloadAndExtractZip(zipUrl, _fileManager.audioDatabasesDir);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> downloadGaplessSuraAudio(
    Qari qari,
    int sura, {
    void Function(int bytesRead, int totalBytes)? onProgress,
  }) async {
    final dest = _fileManager.getGaplessSuraAudioPath(qari.path, sura);
    return downloadFileSafe(
      qari.gaplessSuraUrl(sura),
      dest,
      onProgress: onProgress,
    );
  }

  Future<bool> downloadGappedAyahAudio(Qari qari, int sura, int ayah) async {
    final dest = _fileManager.getGappedAyahAudioPath(qari.path, sura, ayah);
    if (_fileManager.fileExists(dest)) return true;
    return downloadFileSafe(qari.gappedAyahUrl(sura, ayah), dest);
  }
}
