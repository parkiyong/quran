import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/data/quran_display_data.dart';
import 'package:quran/core/data/quran_info.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
import 'package:quran/ui/app_scope.dart';
import 'package:quran/ui/home/home_widgets.dart';
import 'package:quran/ui/home/quran_home_screen.dart';
import 'package:quran/ui/settings/reader_appearance_settings.dart';
import 'package:quran/ui/theme/quran_theme.dart';

class _NoopAudioPlayer implements AudioPlayerAdapter {
  @override
  bool get isPlaying => false;
  @override
  Future<void> dispose() async {}
  @override
  Future<int> getCurrentPositionMs() async => 0;
  @override
  Future<int?> getDurationMs() async => null;
  @override
  Future<void> pause() async {}
  @override
  Future<void> play({
    required String fileOrUrl,
    int startPositionMs = 0,
    double speed = 1.0,
    void Function()? onCompletion,
    void Function(String error)? onError,
  }) async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> seekTo(int positionMs) async {}
  @override
  Future<void> setPlaybackSpeed(double speed) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  late Directory tempDir;
  late AppDependencies deps;
  late QuranInfo madaniInfo;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_home_test_');
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient((_) async => http.Response('{"data":[]}', 200)),
      audioPlayer: _NoopAudioPlayer(),
    );
    madaniInfo = QuranInfo(
      PageProviderRegistry.getProvider(MushafType.madani).dataSource,
    );
  });

  tearDown(() {
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildHome({
    Locale locale = const Locale('en'),
    ThemeData? theme,
    void Function(int page, SuraAyah? verse)? onOpenPage,
    VoidCallback? onOpenSearch,
    VoidCallback? onOpenMushafSelector,
    VoidCallback? onOpenTranslationsManager,
    VoidCallback? onOpenAudioManager,
    VoidCallback? onOpenSettings,
  }) {
    deps.settingsStore.setAppLocaleCode(locale.languageCode);
    return AppScope(
      deps: deps,
      child: MaterialApp(
        locale: locale,
        theme: theme ?? QuranTheme.light,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: QuranHomeScreen(
          onOpenPage: onOpenPage ?? (_, _) {},
          onOpenSearch: onOpenSearch ?? () {},
          onOpenMushafSelector: onOpenMushafSelector ?? () {},
          onOpenTranslationsManager: onOpenTranslationsManager ?? () {},
          onOpenAudioManager: onOpenAudioManager ?? () {},
          onOpenSettings: onOpenSettings ?? () {},
        ),
      ),
    );
  }

  group('SurahSearchHelper', () {
    test('matches diacritic-stripped Latin names, numbers, pages, and Arabic',
        () {
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'fatihah'), [1]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'baqarah'), [2]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'ali imran'), [3]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'nisa'), [4]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'yasin'), [36]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, '114'), [114]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, '50'), [3, 50]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, '٥٠'), [3, 50]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'البقرة'), [2]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'الفاتحه'), [1]);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, 'zzzzzz'), isEmpty);
      expect(SurahSearchHelper.filterSurahs(madaniInfo, ''), hasLength(114));
    });
  });

  testWidgets('Inline search expands, filters Surahs live, resets empty state, and clears',
      (tester) async {
    await tester.pumpWidget(buildHome());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home_inline_search_input')), findsNothing);
    expect(find.text('Showing 1–114'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home_search_button')));
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('home_inline_search_input'));
    expect(searchField, findsOneWidget);

    await tester.enterText(searchField, 'ali imran');
    await tester.pumpAndSettle();

    expect(find.text('RESULTS (1)'), findsOneWidget);
    expect(find.text('Showing 1–1'), findsOneWidget);
    expect(find.text('Āli-ʿImrān'), findsOneWidget);

    await tester.enterText(searchField, 'no-such-surah');
    await tester.pumpAndSettle();

    expect(find.text('No Surahs matched “no-such-surah”'), findsOneWidget);
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();

    expect(find.text('ALL SURAH'.replaceAll('SURAH', 'SURAHS')), findsOneWidget);
    expect(find.text('Showing 1–114'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home_search_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home_inline_search_input')), findsNothing);
  });

  testWidgets('Inline jump validates page bounds and navigates on valid page',
      (tester) async {
    int? openedPage;
    SuraAyah? openedVerse;

    await tester.pumpWidget(
      buildHome(
        onOpenPage: (p, v) {
          openedPage = p;
          openedVerse = v;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home_jump_button')));
    await tester.pumpAndSettle();

    final jumpField = find.byKey(const ValueKey('home_inline_jump_input'));
    final goButton = find.byKey(const ValueKey('home_inline_jump_go'));
    expect(jumpField, findsOneWidget);

    await tester.enterText(jumpField, '999');
    await tester.tap(goButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a page from 1 to 604'), findsOneWidget);
    expect(openedPage, isNull);

    await tester.enterText(jumpField, '50');
    await tester.tap(goButton);
    await tester.pumpAndSettle();

    expect(openedPage, 50);
    expect(openedVerse, isNull);
    expect(find.byKey(const ValueKey('home_inline_jump_input')), findsNothing);
  });

  testWidgets('Continue Reading hero card displays active Surah, Ayah range, and recent chips',
      (tester) async {
    final opened = <int>[];
    deps.settingsStore.setLastPage(MushafType.madani, 2);
    deps.bookmarksStore.recordRecentPage(51);
    deps.bookmarksStore.recordRecentPage(50);
    deps.bookmarksStore.recordRecentPage(49);
    deps.bookmarksStore.recordRecentPage(77);
    deps.bookmarksStore.recordRecentPage(2);

    await tester.pumpWidget(
      buildHome(onOpenPage: (p, _) => opened.add(p)),
    );
    await tester.pumpAndSettle();

    expect(find.text('CONTINUE READING'), findsOneWidget);
    expect(find.text('Surah Al-Baqarah'), findsOneWidget);
    expect(find.text('Page 2 • Ayah 1–5'), findsOneWidget);
    expect(find.text('Recent:'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home_continue_reading_card')));
    await tester.pumpAndSettle();
    expect(opened, [2]);

    await tester.tap(find.text('Page 77').first);
    await tester.pumpAndSettle();
    expect(opened, [2, 77]);
  });

  testWidgets('Segmented pill tabs switch between Surahs, Juz with inline quarters, and Bookmarks',
      (tester) async {
    int? openedPage;
    SuraAyah? openedVerse;
    final tagId = deps.bookmarksStore.addTag('Favorites');
    final bmId = deps.bookmarksStore.addOrGetAyahBookmark(2, 255, 42);
    deps.bookmarksStore.setBookmarkTags(bmId, {tagId});
    deps.bookmarksStore.togglePageBookmark(75);

    await tester.pumpWidget(
      buildHome(
        onOpenPage: (p, v) {
          openedPage = p;
          openedVerse = v;
        },
      ),
    );
    await tester.pumpAndSettle();

    // Verify Surah Arabic calligraphy uses Amiri font and RTL.
    final fatihahArabicText = tester.widget<Text>(
      find.text(QuranDisplayData.getSuraArabicName(1)),
    );
    expect(fatihahArabicText.textDirection, TextDirection.rtl);
    expect(fatihahArabicText.style?.fontFamily, QuranTheme.arabicFontFamily);

    // Switch to Juz' tab.
    await tester.tap(find.text("Juz'"));
    await tester.pumpAndSettle();

    expect(find.text("JUZ' INDEX"), findsOneWidget);
    expect(find.text("30 Juz'"), findsOneWidget);
    expect(find.text("Juz' 1 — Alif-Lām-Mīm"), findsOneWidget);

    final juzArabicText = tester.widget<Text>(find.text(JuzMetadata.getArabicName(1)));
    expect(juzArabicText.textDirection, TextDirection.rtl);
    expect(juzArabicText.style?.fontFamily, QuranTheme.arabicFontFamily);

    // Expand Juz' 1 quarters inline.
    await tester.tap(find.byKey(const ValueKey('juz_expand_1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hizb 1, Quarter 1'), findsOneWidget);

    // Tapping Juz' 1 row opens page 1 verse 1:1.
    await tester.tap(find.text("Juz' 1 — Alif-Lām-Mīm"));
    await tester.pumpAndSettle();
    expect(openedPage, 1);
    expect(openedVerse, const SuraAyah(1, 1));

    // Switch to Bookmarks tab.
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();

    expect(find.text('SAVED BOOKMARKS'), findsOneWidget);
    expect(find.text('2 saved'), findsOneWidget);
    expect(find.text('Ayah 255'), findsOneWidget);
    expect(find.text('Page 75'), findsOneWidget);

    // Filter by tag.
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);
    expect(find.text('Ayah 255'), findsOneWidget);
    expect(find.text('Page 75'), findsNothing);

    // Delete bookmark via X button.
    await tester.tap(find.byKey(ValueKey('bookmark_delete_$bmId')));
    await tester.pumpAndSettle();
    expect(find.text('No bookmarks yet'), findsOneWidget);
    expect(deps.bookmarksStore.bookmarks, hasLength(1));
  });

  testWidgets('Overflow menu displays live bookmark count badge, appearance sheet, and callbacks',
      (tester) async {
    deps.bookmarksStore.addOrGetAyahBookmark(2, 255, 42);
    var mushafCalled = 0;
    var searchCalled = 0;
    var translationsCalled = 0;
    var audioCalled = 0;
    var settingsCalled = 0;

    await tester.pumpWidget(
      buildHome(
        onOpenMushafSelector: () => mushafCalled++,
        onOpenSearch: () => searchCalled++,
        onOpenTranslationsManager: () => translationsCalled++,
        onOpenAudioManager: () => audioCalled++,
        onOpenSettings: () => settingsCalled++,
      ),
    );
    await tester.pumpAndSettle();

    Future<void> pickMenu(String label) async {
      await tester.tap(find.byKey(const ValueKey('home_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const ValueKey('home_menu_button')));
    await tester.pumpAndSettle();
    expect(find.text('Saved Bookmarks'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    await tester.tap(find.text('Saved Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('SAVED BOOKMARKS'), findsOneWidget);

    await pickMenu('Madani (1405H)');
    await pickMenu('Search Quran');
    await pickMenu('Translations');
    await pickMenu('Audio Manager');
    await pickMenu('Settings');

    expect(mushafCalled, 1);
    expect(searchCalled, 1);
    expect(translationsCalled, 1);
    expect(audioCalled, 1);
    expect(settingsCalled, 1);

    await pickMenu('Appearance: Classic Cream');
    expect(find.byType(ReaderAppearanceSettings), findsOneWidget);
  });

  for (final size in const [Size(360, 800), Size(390, 844), Size(768, 1024)]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
          'Zero overflow at ${size.width.toInt()}x${size.height.toInt()} (${locale.languageCode})',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        deps.settingsStore.setLastPage(MushafType.madani, 2);
        deps.bookmarksStore.recordRecentPage(51);
        deps.bookmarksStore.recordRecentPage(50);
        deps.bookmarksStore.recordRecentPage(49);
        deps.bookmarksStore.recordRecentPage(77);
        deps.bookmarksStore.recordRecentPage(2);
        deps.bookmarksStore.addOrGetAyahBookmark(2, 255, 42);

        await tester.pumpWidget(buildHome(locale: locale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('home_search_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('home_jump_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(locale.languageCode == 'ar' ? 'الأجزاء' : "Juz'"));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.text(locale.languageCode == 'ar' ? 'العلامات' : 'Bookmarks'),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
