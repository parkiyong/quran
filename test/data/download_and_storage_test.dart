import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/download/quran_download_manager.dart';
import 'package:quran/data/storage/quran_file_manager.dart';
import 'package:quran/state/download_store.dart';

void main() {
  late Directory tempDir;
  late QuranFileManager fileManager;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_dl_test_');
    fileManager = QuranFileManager(rootDirectoryPath: tempDir.path);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('getTranslationDatabasePath neutralizes path traversal', () {
    final resolved = fileManager.getTranslationDatabasePath('../escape.db');
    expect(p.isWithin(fileManager.databasesDir, resolved), isTrue);
    expect(p.basename(resolved), 'escape.db');
    expect(
      () => fileManager.getTranslationDatabasePath(''),
      throwsArgumentError,
    );
  });

  test('extractZipFlat extracts valid files safely', () async {
    final archive = Archive()
      ..addFile(ArchiveFile('../../nested/page001.png', 4, [1, 2, 3, 4]))
      ..addFile(ArchiveFile('.hidden', 2, [5, 6]));
    final zipBytes = ZipEncoder().encode(archive);
    final zipFile = File(p.join(tempDir.path, 'sample.zip'))
      ..writeAsBytesSync(zipBytes);
    final destDir = p.join(tempDir.path, 'extracted');

    await fileManager.extractZipFlat(zipFile.path, destDir);

    expect(File(p.join(destDir, 'page001.png')).readAsBytesSync(), [1, 2, 3, 4]);
    expect(File(p.join(destDir, '.hidden')).existsSync(), isFalse);
  });

  test('downloadFile rejects truncated stream and leaves no partial file', () async {
    final client = MockClient.streaming((request, _) async {
      return http.StreamedResponse(
        Stream.value(Uint8List.fromList([1, 2, 3])),
        200,
        contentLength: 10,
      );
    });
    final dm = QuranDownloadManager(httpClient: client, fileManager: fileManager);
    final target = p.join(tempDir.path, 'out', 'file.bin');

    await expectLater(
      dm.downloadFile('https://example.com/file.bin', target),
      throwsA(isA<HttpException>()),
    );
    expect(File(target).existsSync(), isFalse);
  });

  test('downloadFile deduplicates concurrent downloads to the same targetPath',
      () async {
    var requestCount = 0;
    final gate = Completer<void>();
    final client = MockClient.streaming((request, _) async {
      requestCount++;
      await gate.future;
      return http.StreamedResponse(
        Stream.value(Uint8List.fromList([7, 8, 9])),
        200,
        contentLength: 3,
      );
    });
    final dm = QuranDownloadManager(httpClient: client, fileManager: fileManager);
    final target = p.join(tempDir.path, 'out', 'same.bin');

    final f1 = dm.downloadFile('https://example.com/same.bin', target);
    final f2 = dm.downloadFile('https://example.com/same.bin', target);
    gate.complete();
    await Future.wait([f1, f2]);

    expect(requestCount, 1);
    expect(File(target).readAsBytesSync(), [7, 8, 9]);
  });

  test('hasAllPageImages requires completion marker or full page set', () {
    final provider = PageProviderRegistry.getProvider(MushafType.madani);
    for (final page in [1, 302, 604]) {
      final path = fileManager.resolvePageImagePath(provider, page);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);
    }
    expect(fileManager.hasAllPageImages(provider), isFalse);

    fileManager.markMushafImagesComplete(provider);
    expect(fileManager.hasAllPageImages(provider), isTrue);
  });

  group('DownloadProgressState & DownloadStore controls', () {
    test('progressFraction strictly reflects bytesDownloaded / totalBytes', () {
      const zero = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 0,
        totalBytes: 63438848,
      );
      expect(zero.progressFraction, 0.0);

      // 0.1 MB / 60.5 MB must never round or clamp to full width.
      const tiny = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 104858,
        totalBytes: 63438848,
      );
      expect(tiny.progressFraction, closeTo(104858 / 63438848, 1e-9));
      expect(tiny.progressFraction, lessThan(0.002));

      const half = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 500,
        totalBytes: 1000,
      );
      expect(half.progressFraction, 0.5);

      const full = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 1000,
        totalBytes: 1000,
      );
      expect(full.progressFraction, 1.0);

      const unknown = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 500,
        totalBytes: -1,
      );
      expect(unknown.progressFraction, 0.0);

      const zeroTotal = DownloadProgressState(
        phase: DownloadPhase.downloading,
        bytesDownloaded: 500,
        totalBytes: 0,
      );
      expect(zeroTotal.progressFraction, 0.0);
    });

    List<int> makeZip(String entryName, List<int> bytes) {
      final archive = Archive()
        ..addFile(ArchiveFile(entryName, bytes.length, bytes));
      return ZipEncoder().encode(archive);
    }

    test('DownloadStore pauses, resumes, tracks steps, and completes', () async {
      final madani = PageProviderRegistry.getProvider(MushafType.madani);
      final imagesZip = makeZip('page001.png', [1, 2, 3, 4]);
      final ayahZip = makeZip(madani.ayahInfoFileName, List<int>.filled(1500, 1));
      final arabicZip = makeZip(madani.arabicDatabaseName, List<int>.filled(1500, 2));

      final imagesController = StreamController<List<int>>();
      final ayahController = StreamController<List<int>>();
      final arabicController = StreamController<List<int>>();

      final client = MockClient.streaming((request, _) async {
        final url = request.url.toString();
        if (url == madani.zipFileUrl) {
          return http.StreamedResponse(
            imagesController.stream,
            200,
            contentLength: imagesZip.length,
          );
        }
        if (url == madani.ayahInfoZipUrl) {
          return http.StreamedResponse(
            ayahController.stream,
            200,
            contentLength: ayahZip.length,
          );
        }
        return http.StreamedResponse(
          arabicController.stream,
          200,
          contentLength: arabicZip.length,
        );
      });

      final dm = QuranDownloadManager(httpClient: client, fileManager: fileManager);
      final store = DownloadStore(fileManager: fileManager, downloadManager: dm);
      addTearDown(store.dispose);

      final future = store.downloadMushafBundle(MushafType.madani);
      await Future<void>.delayed(Duration.zero);

      expect(store.state.phase, DownloadPhase.downloading);
      expect(store.state.activeStep, MushafBundleStep.images);
      expect(store.state.completedSteps, isEmpty);

      final split = imagesZip.length ~/ 2;
      imagesController.add(imagesZip.sublist(0, split));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(store.state.bytesDownloaded, split);
      expect(store.state.totalBytes, imagesZip.length);

      // Pause and verify chunks delivered while paused do not complete early.
      store.pauseDownload();
      expect(store.state.phase, DownloadPhase.paused);
      expect(store.state.isBusy, isTrue);
      imagesController.add(imagesZip.sublist(split));
      unawaited(imagesController.close());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(store.state.phase, DownloadPhase.paused);
      expect(store.state.activeStep, MushafBundleStep.images);

      // Resume -> finishes images step and advances to ayahInfo.
      store.resumeDownload();
      expect(store.state.phase, DownloadPhase.downloading);
      for (var i = 0; i < 40 && store.state.activeStep != MushafBundleStep.ayahInfo; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(store.state.activeStep, MushafBundleStep.ayahInfo);
      expect(store.state.completedSteps, contains(MushafBundleStep.images));

      ayahController.add(ayahZip);
      await ayahController.close();
      for (var i = 0; i < 40 && store.state.activeStep != MushafBundleStep.arabicDb; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(store.state.activeStep, MushafBundleStep.arabicDb);
      expect(
        store.state.completedSteps,
        containsAll([MushafBundleStep.images, MushafBundleStep.ayahInfo]),
      );

      arabicController.add(arabicZip);
      await arabicController.close();

      final ok = await future;
      expect(ok, isTrue);
      expect(store.state.phase, DownloadPhase.completed);
      expect(
        store.state.completedSteps,
        containsAll([
          MushafBundleStep.images,
          MushafBundleStep.ayahInfo,
          MushafBundleStep.arabicDb,
        ]),
      );
      expect(store.isMushafBundleReady(MushafType.madani), isTrue);
    });

    test('DownloadStore cancels while downloading and while paused without temp leaks',
        () async {
      final madani = PageProviderRegistry.getProvider(MushafType.madani);
      final imagesZip = makeZip('page001.png', [1, 2, 3, 4]);
      final ayahZip = makeZip(madani.ayahInfoFileName, List<int>.filled(1500, 1));
      final arabicZip = makeZip(madani.arabicDatabaseName, List<int>.filled(1500, 2));

      var attempt = 0;
      StreamController<List<int>>? c1;
      StreamController<List<int>>? c2;

      final client = MockClient.streaming((request, _) async {
        final url = request.url.toString();
        if (url == madani.zipFileUrl) {
          attempt++;
          if (attempt == 1) {
            c1 = StreamController<List<int>>();
            return http.StreamedResponse(c1!.stream, 200, contentLength: 1000);
          }
          if (attempt == 2) {
            c2 = StreamController<List<int>>();
            return http.StreamedResponse(c2!.stream, 200, contentLength: 1000);
          }
          return http.StreamedResponse(
            Stream.value(Uint8List.fromList(imagesZip)),
            200,
            contentLength: imagesZip.length,
          );
        }
        if (url == madani.ayahInfoZipUrl) {
          return http.StreamedResponse(
            Stream.value(Uint8List.fromList(ayahZip)),
            200,
            contentLength: ayahZip.length,
          );
        }
        return http.StreamedResponse(
          Stream.value(Uint8List.fromList(arabicZip)),
          200,
          contentLength: arabicZip.length,
        );
      });

      final dm = QuranDownloadManager(httpClient: client, fileManager: fileManager);
      final store = DownloadStore(fileManager: fileManager, downloadManager: dm);
      addTearDown(() async {
        store.dispose();
        await c1?.close();
        await c2?.close();
      });

      // 1) Cancel while actively downloading.
      final f1 = store.downloadMushafBundle(MushafType.madani);
      await Future<void>.delayed(Duration.zero);
      c1!.add([1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      store.cancelDownload();
      expect(await f1, isFalse);
      expect(store.state.phase, DownloadPhase.idle);

      // 2) Cancel while paused.
      final f2 = store.downloadMushafBundle(MushafType.madani);
      await Future<void>.delayed(Duration.zero);
      c2!.add([4, 5, 6]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      store.pauseDownload();
      expect(store.state.phase, DownloadPhase.paused);
      store.cancelDownload();
      expect(await f2, isFalse);
      expect(store.state.phase, DownloadPhase.idle);

      // Confirm no leaked .part or .zip temp files remain.
      final tempFiles = Directory(fileManager.tempDir).existsSync()
          ? Directory(fileManager.tempDir)
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.part') || f.path.endsWith('.zip'))
              .toList()
          : <File>[];
      expect(tempFiles, isEmpty);

      // 3) Re-download completes cleanly.
      final ok = await store.downloadMushafBundle(MushafType.madani);
      expect(ok, isTrue);
      expect(store.state.phase, DownloadPhase.completed);
    });
  });
}
