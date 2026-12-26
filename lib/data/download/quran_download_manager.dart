import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../storage/quran_file_manager.dart';

enum DownloadPhase {
  idle,
  verifying,
  downloading,
  paused,
  extracting,
  completed,
  error,
}

enum MushafBundleStep { images, ayahInfo, arabicDb }

class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => 'Download cancelled';
}

class DownloadControl {
  bool _isPaused = false;
  bool _isCancelled = false;
  final Completer<void> _cancelledCompleter = Completer<void>();

  void Function(bool paused)? onPauseChanged;
  void Function(bool paused)? onStatePauseChanged;
  void Function()? onCancel;

  bool get isPaused => _isPaused;
  bool get isCancelled => _isCancelled;
  Future<void> get cancelledFuture => _cancelledCompleter.future;

  void pause() {
    if (_isCancelled || _isPaused) return;
    _isPaused = true;
    onPauseChanged?.call(true);
    onStatePauseChanged?.call(true);
  }

  void resume() {
    if (_isCancelled || !_isPaused) return;
    _isPaused = false;
    onPauseChanged?.call(false);
    onStatePauseChanged?.call(false);
  }

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    _isPaused = false;
    if (!_cancelledCompleter.isCompleted) {
      _cancelledCompleter.complete();
    }
    onCancel?.call();
  }
}

class DownloadProgressState {
  const DownloadProgressState({
    this.phase = DownloadPhase.idle,
    this.stageTitle = '',
    this.stepIndex = 0,
    this.totalSteps = 0,
    this.bytesDownloaded = 0,
    this.totalBytes = -1,
    this.errorMessage,
    this.mushafType,
    this.activeStep,
    this.completedSteps = const {},
  });

  final DownloadPhase phase;
  final String stageTitle;
  final int stepIndex;
  final int totalSteps;
  final int bytesDownloaded;
  final int totalBytes;
  final String? errorMessage;
  final MushafType? mushafType;
  final MushafBundleStep? activeStep;
  final Set<MushafBundleStep> completedSteps;

  double get progressFraction {
    if (totalBytes <= 0) return 0;
    return (bytesDownloaded / totalBytes).clamp(0.0, 1.0);
  }

  bool get isBusy =>
      phase == DownloadPhase.verifying ||
      phase == DownloadPhase.downloading ||
      phase == DownloadPhase.paused ||
      phase == DownloadPhase.extracting;

  double? get overallProgress {
    if (!isBusy) return null;
    if (phase == DownloadPhase.verifying) {
      return progressFraction;
    }
    final steps = totalSteps > 0 ? totalSteps : 1;
    final completed = (stepIndex > 0 ? stepIndex - 1 : 0).clamp(0, steps - 1);
    if ((phase == DownloadPhase.downloading || phase == DownloadPhase.paused) &&
        totalBytes <= 0 &&
        completed == 0) {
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
    MushafType? mushafType,
    MushafBundleStep? activeStep,
    bool clearActiveStep = false,
    Set<MushafBundleStep>? completedSteps,
  }) {
    return DownloadProgressState(
      phase: phase ?? this.phase,
      stageTitle: stageTitle ?? this.stageTitle,
      stepIndex: stepIndex ?? this.stepIndex,
      totalSteps: totalSteps ?? this.totalSteps,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      totalBytes: totalBytes ?? this.totalBytes,
      errorMessage: errorMessage ?? this.errorMessage,
      mushafType: mushafType ?? this.mushafType,
      activeStep: clearActiveStep ? null : (activeStep ?? this.activeStep),
      completedSteps: completedSteps ?? this.completedSteps,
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
    DownloadControl? control,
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
      control: control,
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
    DownloadControl? control,
  }) async {
    if (control?.isCancelled == true) {
      throw const DownloadCancelledException();
    }

    _fileManager.ensureDir(p.dirname(targetPath));
    final tmpPath =
        '$targetPath.${DateTime.now().microsecondsSinceEpoch}.${++_tempNonce}.part';
    final tmpFile = File(tmpPath);

    try {
      final request = http.Request('GET', Uri.parse(url));
      final sendFuture = _httpClient.send(request);
      final http.StreamedResponse response;
      if (control != null) {
        unawaited(
          sendFuture.then(
            (res) {
              if (control.isCancelled) {
                unawaited(res.stream.listen((_) {}).cancel());
              }
            },
            onError: (_) {},
          ),
        );
        final winner = await Future.any<Object?>([
          sendFuture,
          control.cancelledFuture.then<Object?>((_) => null),
        ]);
        if (control.isCancelled || winner == null) {
          throw const DownloadCancelledException();
        }
        response = winner as http.StreamedResponse;
      } else {
        response = await sendFuture;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.stream.drain<void>();
        throw HttpException(
          'HTTP ${response.statusCode} when downloading $url',
        );
      }

      final total = response.contentLength ?? -1;
      var downloaded = 0;
      final sink = tmpFile.openWrite();
      StreamSubscription<List<int>>? sub;
      try {
        final completer = Completer<void>();

        void failCancel() {
          if (!completer.isCompleted) {
            completer.completeError(const DownloadCancelledException());
          }
          if (sub != null) {
            unawaited(sub.cancel());
          }
        }

        if (control != null) {
          if (control.isCancelled) {
            throw const DownloadCancelledException();
          }
          control.onPauseChanged = (paused) {
            if (paused) {
              sub?.pause();
            } else {
              sub?.resume();
            }
          };
          control.onCancel = failCancel;
        }

        sub = response.stream.listen(
          (chunk) {
            if (control?.isCancelled == true || completer.isCompleted) return;
            sink.add(chunk);
            downloaded += chunk.length;
            onProgress?.call(downloaded, total);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
          },
          onDone: () {
            if (!completer.isCompleted) {
              completer.complete();
            }
          },
          cancelOnError: true,
        );

        if (control?.isPaused == true) {
          sub.pause();
        }

        await completer.future;
        if (control?.isCancelled == true) {
          throw const DownloadCancelledException();
        }
        await sink.flush();
      } finally {
        if (control != null) {
          control.onPauseChanged = null;
          control.onCancel = null;
        }
        if (sub != null && control?.isCancelled != true) {
          await sub.cancel();
        }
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
    DownloadControl? control,
  }) async {
    final zipTemp = p.join(
      _fileManager.tempDir,
      'archive_${url.hashCode}_${++_tempNonce}.zip',
    );
    try {
      await downloadFile(
        url,
        zipTemp,
        onProgress: onProgress,
        control: control,
      );
      if (control?.isCancelled == true) {
        throw const DownloadCancelledException();
      }
      onExtracting?.call();
      await _fileManager.extractZipFlat(zipTemp, destinationDir);
      if (control?.isCancelled == true) {
        throw const DownloadCancelledException();
      }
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
    DownloadControl? control,
  }) async {
    final completed = <MushafBundleStep>{};
    DownloadProgressState? currentState;

    if (control != null) {
      control.onStatePauseChanged = (paused) {
        final s = currentState;
        if (s == null) return;
        if (s.phase != DownloadPhase.downloading &&
            s.phase != DownloadPhase.paused) {
          return;
        }
        final next = s.copyWith(
          phase: paused ? DownloadPhase.paused : DownloadPhase.downloading,
        );
        currentState = next;
        onStateChanged(next);
      };
    }

    try {
      final needImages = !_fileManager.hasAllPageImages(provider);
      final needAyahInfo = !_fileManager.hasAyahInfoDatabase(provider);
      final needArabicDb = !_fileManager.hasArabicDatabase(provider);

      if (!needImages) completed.add(MushafBundleStep.images);
      if (!needAyahInfo) completed.add(MushafBundleStep.ayahInfo);
      if (!needArabicDb) completed.add(MushafBundleStep.arabicDb);

      final count = [
        needImages,
        needAyahInfo,
        needArabicDb,
      ].where((e) => e).length;
      final totalSteps = count < 1 ? 1 : count;
      var currentStep = 0;

      if (control?.isCancelled == true) {
        throw const DownloadCancelledException();
      }

      if (needImages) {
        currentStep++;
        var state = DownloadProgressState(
          phase: control?.isPaused == true
              ? DownloadPhase.paused
              : DownloadPhase.downloading,
          stageTitle:
              'Downloading ${provider.mushafType.defaultTitle} Page Images...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
          mushafType: provider.mushafType,
          activeStep: MushafBundleStep.images,
          completedSteps: Set<MushafBundleStep>.unmodifiable(completed),
        );
        currentState = state;
        onStateChanged(state);
        await downloadAndExtractZip(
          provider.zipFileUrl,
          _fileManager.getMushafImagesDir(provider),
          control: control,
          onProgress: (read, total) {
            state = state.copyWith(
              phase: control?.isPaused == true
                  ? DownloadPhase.paused
                  : DownloadPhase.downloading,
              bytesDownloaded: read,
              totalBytes: total,
            );
            currentState = state;
            onStateChanged(state);
          },
          onExtracting: () {
            state = state.copyWith(
              phase: DownloadPhase.extracting,
              stageTitle:
                  'Extracting ${provider.mushafType.defaultTitle} Pages...',
            );
            currentState = state;
            onStateChanged(state);
          },
        );
        if (control?.isCancelled == true) {
          throw const DownloadCancelledException();
        }
        _fileManager.markMushafImagesComplete(provider);
        completed.add(MushafBundleStep.images);
      }

      if (needAyahInfo) {
        currentStep++;
        var state = DownloadProgressState(
          phase: control?.isPaused == true
              ? DownloadPhase.paused
              : DownloadPhase.downloading,
          stageTitle: 'Downloading Ayah Coordinate Database...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
          mushafType: provider.mushafType,
          activeStep: MushafBundleStep.ayahInfo,
          completedSteps: Set<MushafBundleStep>.unmodifiable(completed),
        );
        currentState = state;
        onStateChanged(state);
        await downloadAndExtractZip(
          provider.ayahInfoZipUrl,
          _fileManager.getMushafDatabaseDir(provider),
          control: control,
          onProgress: (read, total) {
            state = state.copyWith(
              phase: control?.isPaused == true
                  ? DownloadPhase.paused
                  : DownloadPhase.downloading,
              bytesDownloaded: read,
              totalBytes: total,
            );
            currentState = state;
            onStateChanged(state);
          },
          onExtracting: () {
            state = state.copyWith(
              phase: DownloadPhase.extracting,
              stageTitle: 'Extracting Ayah Coordinate Database...',
            );
            currentState = state;
            onStateChanged(state);
          },
        );
        if (control?.isCancelled == true) {
          throw const DownloadCancelledException();
        }
        completed.add(MushafBundleStep.ayahInfo);
      }

      if (needArabicDb) {
        currentStep++;
        var state = DownloadProgressState(
          phase: control?.isPaused == true
              ? DownloadPhase.paused
              : DownloadPhase.downloading,
          stageTitle: 'Downloading Arabic Uthmani Text Database...',
          stepIndex: currentStep,
          totalSteps: totalSteps,
          mushafType: provider.mushafType,
          activeStep: MushafBundleStep.arabicDb,
          completedSteps: Set<MushafBundleStep>.unmodifiable(completed),
        );
        currentState = state;
        onStateChanged(state);
        void handleArabicProgress(int read, int total) {
          state = state.copyWith(
            phase: control?.isPaused == true
                ? DownloadPhase.paused
                : DownloadPhase.downloading,
            bytesDownloaded: read,
            totalBytes: total,
          );
          currentState = state;
          onStateChanged(state);
        }

        void handleArabicExtracting() {
          state = state.copyWith(
            phase: DownloadPhase.extracting,
            stageTitle: 'Extracting Arabic Text Database...',
          );
          currentState = state;
          onStateChanged(state);
        }

        try {
          await downloadAndExtractZip(
            provider.arabicDatabaseZipUrl,
            _fileManager.databasesDir,
            control: control,
            onProgress: handleArabicProgress,
            onExtracting: handleArabicExtracting,
          );
        } on DownloadCancelledException {
          rethrow;
        } catch (_) {
          const fallbackUrl =
              'https://android.quran.com/data/databases/quran.ar.uthmani.v2.db.zip';
          await downloadAndExtractZip(
            fallbackUrl,
            _fileManager.databasesDir,
            control: control,
            onProgress: handleArabicProgress,
            onExtracting: handleArabicExtracting,
          );
          final extracted = File(
            p.join(_fileManager.databasesDir, 'quran.ar.uthmani.v2.db'),
          );
          final expected = File(_fileManager.getArabicDatabasePath(provider));
          if (extracted.existsSync() && !expected.existsSync()) {
            extracted.copySync(expected.path);
          }
        }
        if (control?.isCancelled == true) {
          throw const DownloadCancelledException();
        }
        completed.add(MushafBundleStep.arabicDb);
      }

      onStateChanged(
        DownloadProgressState(
          phase: DownloadPhase.completed,
          stageTitle: 'Ready',
          stepIndex: totalSteps,
          totalSteps: totalSteps,
          mushafType: provider.mushafType,
          completedSteps: const {
            MushafBundleStep.images,
            MushafBundleStep.ayahInfo,
            MushafBundleStep.arabicDb,
          },
        ),
      );
      return true;
    } on DownloadCancelledException {
      onStateChanged(const DownloadProgressState(phase: DownloadPhase.idle));
      return false;
    } catch (e) {
      onStateChanged(
        DownloadProgressState(
          phase: DownloadPhase.error,
          mushafType: provider.mushafType,
          completedSteps: Set<MushafBundleStep>.unmodifiable(completed),
          errorMessage: e.toString(),
        ),
      );
      return false;
    } finally {
      control?.onStatePauseChanged = null;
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
