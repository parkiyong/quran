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
}
