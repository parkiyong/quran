import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/db/ayah_info_database.dart';
import 'package:quran/data/db/bookmarks_database.dart';
import 'package:quran/data/db/quran_text_database.dart';
import 'package:quran/data/db/sura_timing_database.dart';
import 'package:quran/data/download/quran_download_manager.dart';
import 'package:quran/data/storage/quran_file_manager.dart';
import 'package:quran/state/bookmarks_store.dart';
import 'package:quran/state/download_store.dart';
import 'package:quran/state/settings_store.dart';
import 'package:quran/state/translations_store.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('BookmarksStore persists page/ayah bookmarks, tags, and recent pages', () {
    final dbPath = p.join(tempDir.path, 'bookmarks.db');
    final store = BookmarksStore(BookmarksDatabase(dbPath));

    expect(store.togglePageBookmark(42), isTrue);
    expect(store.isPageBookmarked(42), isTrue);

    final ayahId = store.toggleAyahBookmark(2, 255, 42);
    expect(ayahId, isNotNull);
    expect(store.isAyahBookmarked(2, 255), isTrue);

    final tagId = store.addTag('Memorize');
    expect(tagId, greaterThan(0));
    store.setBookmarkTags(ayahId!, {tagId});
    final saved = store.bookmarks.firstWhere((b) => b.id == ayahId);
    expect(saved.tags, contains(tagId));

    store.renameTag(tagId, 'Hifz');
    expect(store.tags.first.name, 'Hifz');

    for (var page = 1; page <= 7; page++) {
      store.recordRecentPage(page);
    }
    expect(store.recentPages.length, QuranConstants.maxRecentPages);

    expect(store.togglePageBookmark(42), isFalse);
    expect(store.isPageBookmarked(42), isFalse);

    store.deleteTag(tagId);
    expect(store.tags, isEmpty);
  });

  test('AyahInfoDatabase loads glyphs and normalizes bounds', () {
    final dbPath = p.join(tempDir.path, 'ayahinfo.db');
    final db = sqlite3.open(dbPath);
    db.execute('''
      CREATE TABLE glyphs (
        glyph_id INTEGER PRIMARY KEY,
        page_number INTEGER,
        line_number INTEGER,
        sura_number INTEGER,
        ayah_number INTEGER,
        position INTEGER,
        min_x INTEGER,
        max_x INTEGER,
        min_y INTEGER,
        max_y INTEGER
      )
    ''');
    db.execute(
      'INSERT INTO glyphs VALUES (1, 1, 1, 1, 1, 1, 100, 200, 50, 90)',
    );
    db.execute(
      'INSERT INTO glyphs VALUES (2, 1, 1, 1, 1, 2, 50, 100, 52, 88)',
    );
    db.dispose();

    final handler = AyahInfoDatabase(dbPath);
    final coords = handler.getAyahCoordinates(1);
    final bounds = coords.ayahCoordinates['1:1']!;
    expect(bounds.length, 1);
    expect(bounds.first.bounds.left, 50);
    expect(bounds.first.bounds.right, 200);

    final pageCoords = handler.getPageCoordinates(1);
    expect(pageCoords.pageBounds.left, 50);
    expect(pageCoords.pageBounds.right, 200);
  });

  test('QuranTextDatabase searches Arabic without tashkeel and English with LIKE', () {
    final dbPath = p.join(tempDir.path, 'text.db');
    final db = sqlite3.open(dbPath);
    db.execute(
      'CREATE TABLE arabic_text (sura INTEGER, ayah INTEGER, text TEXT)',
    );
    db.execute(
      "INSERT INTO arabic_text VALUES (1, 1, 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ')",
    );
    db.execute(
      'CREATE TABLE verses (sura INTEGER, ayah INTEGER, text TEXT)',
    );
    db.execute(
      "INSERT INTO verses VALUES (1, 1, 'In the name of Allah, the Entirely Merciful')",
    );
    db.dispose();

    final handler = QuranTextDatabase(dbPath);
    final arHits = handler.search('بسم الله', isArabic: true);
    expect(arHits.length, 1);
    expect(arHits.first.sura, 1);

    final enHits = handler.search('Merciful', isArabic: false);
    expect(enHits.length, 1);
    expect(enHits.first.ayah, 1);
  });

  test('SuraTimingDatabase resolves ayah at playback timestamp', () {
    final dbPath = p.join(tempDir.path, 'timing.db');
    final db = sqlite3.open(dbPath);
    db.execute('CREATE TABLE timings (sura INTEGER, ayah INTEGER, time INTEGER)');
    db.execute('INSERT INTO timings VALUES (1, 1, 0)');
    db.execute('INSERT INTO timings VALUES (1, 2, 3500)');
    db.execute('INSERT INTO timings VALUES (1, 999, 9000)');
    db.dispose();

    final handler = SuraTimingDatabase(dbPath);
    final timings = handler.getAyahTimingsForSura(1);
    expect(handler.findStartTimeMsForAyah(timings, 2), 3500);
    expect(handler.findAyahAtTimeMs(timings, 1000), 1);
    expect(handler.findAyahAtTimeMs(timings, 4000), 2);
    expect(handler.findAyahAtTimeMs(timings, 10000), 2);
  });

  test('SettingsStore persists settings and locale across instances', () {
    final fm = QuranFileManager(rootDirectoryPath: tempDir.path);
    final store1 = SettingsStore(fm);
    store1.setMushafType(MushafType.warsh);
    store1.setAppLocaleCode('ar');
    store1.setLastPage(MushafType.warsh, 77);

    final store2 = SettingsStore(fm);
    expect(store2.settings.mushafType, MushafType.warsh);
    expect(store2.settings.appLocaleCode, 'ar');
    expect(store2.getLastPage(MushafType.warsh), 77);
  });

  test('BookmarksStore.renameTag returns false on duplicate name without throwing', () {
    final db = BookmarksDatabase(p.join(tempDir.path, 'bm_dup.db'));
    final store = BookmarksStore(db);
    final t1 = store.addTag('Alpha');
    store.addTag('Beta');
    expect(store.renameTag(t1, 'beta'), isFalse);
    expect(store.renameTag(t1, 'Gamma'), isTrue);
    expect(store.tags.any((t) => t.name == 'Gamma'), isTrue);
  });

  test('QuranTextDatabase escapes LIKE wildcards and parses TEXT properties', () {
    final dbPath = p.join(tempDir.path, 'text_props.db');
    final db = sqlite3.open(dbPath);
    db.execute('CREATE TABLE properties (property TEXT, value TEXT)');
    db.execute("INSERT INTO properties VALUES ('schema_version', '4')");
    db.execute('CREATE TABLE verses (sura INTEGER, ayah INTEGER, text TEXT)');
    db.execute("INSERT INTO verses VALUES (1, 1, 'Normal verse')");
    db.execute("INSERT INTO verses VALUES (1, 2, '100% literal_match')");
    db.dispose();

    final handler = QuranTextDatabase(dbPath);
    expect(handler.getSchemaVersion(), 4);
    expect(handler.search('%', isArabic: false).length, 1);
    expect(handler.search('_', isArabic: false).length, 1);
  });

  test('DownloadStore and TranslationsStore deduplicate concurrent calls and guard dispose',
      () async {
    final fm = QuranFileManager(rootDirectoryPath: tempDir.path);
    var catalogHits = 0;
    final gate = Completer<void>();
    final client = MockClient((_) async {
      catalogHits++;
      await gate.future;
      return http.Response('{"data":[]}', 200);
    });
    final dm = QuranDownloadManager(httpClient: client, fileManager: fm);
    final settings = SettingsStore(fm);
    final tStore = TranslationsStore(
      httpClient: client,
      fileManager: fm,
      downloadManager: dm,
      settingsStore: settings,
    );
    final dStore = DownloadStore(fileManager: fm, downloadManager: dm);

    final f1 = tStore.refreshCatalog();
    final f2 = tStore.refreshCatalog();
    gate.complete();
    await Future.wait([f1, f2]);
    expect(catalogHits, 1);

    tStore.dispose();
    dStore.dispose();
    tStore.syncInstalledStatus();
    dStore.reset();
  });
}
