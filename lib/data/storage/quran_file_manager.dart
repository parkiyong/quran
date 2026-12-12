import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';

class QuranFileManager {
  QuranFileManager({required String rootDirectoryPath})
      : _rootPath = rootDirectoryPath {
    Directory(_rootPath).createSync(recursive: true);
  }

  final String _rootPath;

  String get rootDir => _rootPath;

  String get databasesDir => ensureDir(p.join(_rootPath, 'databases'));

  String get audioDatabasesDir => ensureDir(p.join(databasesDir, 'audio'));

  String get audioRootDir => ensureDir(p.join(_rootPath, 'audio'));

  String get tempDir => ensureDir(p.join(_rootPath, 'tmp'));

  String ensureDir(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dirPath;
  }

  String getMushafBaseDir(PageProvider provider) =>
      ensureDir(p.join(_rootPath, provider.directoryPrefix));

  String getMushafImagesDir(PageProvider provider) =>
      ensureDir(p.join(getMushafBaseDir(provider), 'width${provider.widthParam}'));

  String getMushafDatabaseDir(PageProvider provider) =>
      ensureDir(p.join(getMushafBaseDir(provider), 'databases'));

  String getAyahInfoDatabasePath(PageProvider provider) =>
      p.join(getMushafDatabaseDir(provider), provider.ayahInfoFileName);

  String getArabicDatabasePath(PageProvider provider) =>
      p.join(databasesDir, provider.arabicDatabaseName);

  String _safeFileInDir(String baseDir, String rawFileName) {
    final clean = p.basename(rawFileName);
    if (clean.isEmpty || clean == '.' || clean == '..') {
      throw ArgumentError.value(rawFileName, 'fileName', 'Invalid file name');
    }
    final resolved = p.join(baseDir, clean);
    if (!p.isWithin(p.canonicalize(baseDir), p.canonicalize(resolved))) {
      throw ArgumentError.value(
        rawFileName,
        'fileName',
        'Path escapes target directory',
      );
    }
    return resolved;
  }

  String getTranslationDatabasePath(String fileName) =>
      _safeFileInDir(databasesDir, fileName);

  String getBookmarksDatabasePath() => p.join(databasesDir, 'quran_bookmarks.db');

  String getSettingsFilePath() => p.join(_rootPath, 'quran_settings.json');

  String getTranslationsCachePath() =>
      p.join(_rootPath, 'cached_translations_v5.json');

  String getQariAudioDir(Qari qari) => ensureDir(p.join(audioRootDir, qari.path));

  String getGaplessSuraAudioPath(String qariPath, int sura) {
    final fileName = '${sura.toString().padLeft(3, '0')}.mp3';
    return p.join(ensureDir(p.join(audioRootDir, qariPath)), fileName);
  }

  String getGappedAyahAudioPath(String qariPath, int sura, int ayah) {
    final fileName =
        '${sura.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
    return p.join(ensureDir(p.join(audioRootDir, qariPath)), fileName);
  }

  String getGaplessTimingDbPath(String dbName) {
    final clean = dbName.endsWith('.db') ? dbName : '$dbName.db';
    return p.join(audioDatabasesDir, clean);
  }

  String getPageFileName(int page) =>
      'page${page.toString().padLeft(3, '0')}.png';

  String resolvePageImagePath(PageProvider provider, int page) {
    final fileName = getPageFileName(page);
    final primary = p.join(getMushafImagesDir(provider), fileName);
    if (File(primary).existsSync()) return primary;

    final nested = p.join(
      getMushafImagesDir(provider),
      'width${provider.widthParam}',
      fileName,
    );
    if (File(nested).existsSync()) return nested;

    final baseAlt = p.join(getMushafBaseDir(provider), fileName);
    if (File(baseAlt).existsSync()) return baseAlt;

    return primary;
  }

  bool fileExists(String filePath) {
    final file = File(filePath);
    return file.existsSync() && file.lengthSync() > 0;
  }

  bool hasPageImage(PageProvider provider, int page) =>
      fileExists(resolvePageImagePath(provider, page));

  String getMushafCompletionMarkerPath(PageProvider provider) =>
      p.join(getMushafImagesDir(provider), '.complete_v${provider.imageVersion}');

  void markMushafImagesComplete(PageProvider provider) {
    final marker = File(getMushafCompletionMarkerPath(provider));
    marker.parent.createSync(recursive: true);
    marker.writeAsStringSync('1');
  }

  bool hasAllPageImages(PageProvider provider) {
    if (File(getMushafCompletionMarkerPath(provider)).existsSync()) {
      return true;
    }
    final expectedCount =
        provider.dataSource.numberOfPages - provider.dataSource.pagesToSkip;
    final dir = Directory(getMushafImagesDir(provider));
    if (!dir.existsSync()) return false;
    var found = 0;
    for (final entity in dir.listSync(followLinks: false)) {
      if (entity is File) {
        final name = p.basename(entity.path);
        if (name.startsWith('page') &&
            name.endsWith('.png') &&
            entity.lengthSync() > 0) {
          found++;
        }
      }
    }
    return found >= expectedCount;
  }

  bool hasAyahInfoDatabase(PageProvider provider) {
    final file = File(getAyahInfoDatabasePath(provider));
    return file.existsSync() && file.lengthSync() > 1024;
  }

  bool hasArabicDatabase(PageProvider provider) {
    final file = File(getArabicDatabasePath(provider));
    return file.existsSync() && file.lengthSync() > 1024;
  }

  bool isMushafBundleComplete(PageProvider provider) =>
      hasAllPageImages(provider) && hasAyahInfoDatabase(provider);

  void deletePath(String targetPath) {
    final entityType = FileSystemEntity.typeSync(targetPath);
    if (entityType == FileSystemEntityType.notFound) return;
    if (entityType == FileSystemEntityType.directory) {
      Directory(targetPath).deleteSync(recursive: true);
    } else {
      File(targetPath).deleteSync();
    }
  }

  Future<void> extractZipFlat(String zipFilePath, String destinationDir) async {
    ensureDir(destinationDir);
    await Isolate.run(() => _extractZipSync(zipFilePath, destinationDir));
  }

  static void _extractZipSync(String zipFilePath, String destinationDir) {
    final canonicalDest = p.canonicalize(destinationDir);
    final inputStream = InputFileStream(zipFilePath);
    try {
      final archive = ZipDecoder().decodeStream(inputStream);
      for (final file in archive.files) {
        if (!file.isFile) continue;
        final baseName = p.basename(file.name);
        if (baseName.isEmpty ||
            baseName == '.' ||
            baseName == '..' ||
            baseName.startsWith('.')) {
          continue;
        }
        final outPath = p.join(destinationDir, baseName);
        if (!p.isWithin(canonicalDest, p.canonicalize(outPath))) {
          throw ArgumentError.value(
            file.name,
            'file.name',
            'Zip entry escapes destination directory',
          );
        }
        final tmpPath = '$outPath.part';
        final outStream = OutputFileStream(tmpPath);
        try {
          file.writeContent(outStream);
        } finally {
          outStream.closeSync();
        }
        final tmpFile = File(tmpPath);
        try {
          final targetFile = File(outPath);
          if (targetFile.existsSync()) {
            targetFile.deleteSync();
          }
          tmpFile.renameSync(outPath);
        } catch (_) {
          if (tmpFile.existsSync()) {
            try {
              tmpFile.deleteSync();
            } catch (_) {}
          }
          rethrow;
        }
      }
    } finally {
      inputStream.closeSync();
    }
  }
}
