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
import 'package:quran/ui/m3e/m3e_primitives.dart';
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

/// Deterministic pump helper because ContinueReadingHeroCard has a continuously
/// pulsing badge indicator (and Quick Audio has a repeating equalizer).
Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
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
    UiThemeMode uiThemeMode = UiThemeMode.light,
    void Function(int page, SuraAyah? verse)? onOpenPage,
    VoidCallback? onOpenSearch,
    VoidCallback? onOpenMushafSelector,
    VoidCallback? onOpenTranslationsManager,
    VoidCallback? onOpenAudioManager,
    VoidCallback? onOpenSettings,
  }) {
    deps.settingsStore.setAppLocaleCode(locale.languageCode);
    deps.settingsStore.setUiThemeMode(uiThemeMode);
    return AppScope(
      deps: deps,
      child: ListenableBuilder(
        listenable: deps.settingsStore,
        builder: (context, _) {
          final mode = switch (deps.settingsStore.settings.uiThemeMode) {
            UiThemeMode.system => ThemeMode.system,
            UiThemeMode.light => ThemeMode.light,
            UiThemeMode.dark => ThemeMode.dark,
          };
          return MaterialApp(
            locale: locale,
            theme: QuranTheme.light,
            darkTheme: QuranTheme.dark,
            themeMode: mode,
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
          );
        },
      ),
    );
  }

  group('SurahSearchHelper', () {
    test(
      'matches diacritic-stripped Latin, numbers, pages, Arabic, and revelation filter',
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

        final makkiOnly = SurahSearchHelper.filterSurahs(
          madaniInfo,
          '',
          revelationFilter: SurahRevelationFilter.makki,
        );
        final madaniOnly = SurahSearchHelper.filterSurahs(
          madaniInfo,
          '',
          revelationFilter: SurahRevelationFilter.madani,
        );
        expect(makkiOnly, contains(1));
        expect(makkiOnly, isNot(contains(2)));
        expect(madaniOnly, contains(2));
        expect(madaniOnly, isNot(contains(1)));
        expect(makkiOnly.length + madaniOnly.length, 114);
      },
    );
  });

  testWidgets(
    'Pinned frosted SliverAppBar and ThemeMode toggle switch Crisp Daylight and Midnight Aurora',
    (tester) async {
      await tester.pumpWidget(buildHome(uiThemeMode: UiThemeMode.light));
      await _pumpHome(tester);

      expect(find.byType(SliverAppBar), findsOneWidget);
      expect(find.byType(BackdropFilter), findsWidgets);

      final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(lightScaffold.backgroundColor, const Color(0xFFF5F7F8));

      final brandTitle = tester.widget<Text>(find.text('Quran'));
      expect(brandTitle.style?.fontFamily, QuranTheme.displayFontFamily);
      expect(find.byType(BookOpenIcon), findsNothing);
      expect(
        find.byKey(const ValueKey('home_bookmarks_button')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('home_search_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('home_jump_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home_theme_toggle_button')));
      await _pumpHome(tester);

      expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.dark);
      final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(darkScaffold.backgroundColor, const Color(0xFF090D10));

      await tester.tap(find.byKey(const ValueKey('home_theme_toggle_button')));
      await _pumpHome(tester);
      expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.light);
    },
  );

  testWidgets(
    'Inline search, revelation filter pills, empty state, and Reset Filters work',
    (tester) async {
      await tester.pumpWidget(buildHome());
      await _pumpHome(tester);

      expect(
        find.byKey(const ValueKey('home_inline_search_input')),
        findsNothing,
      );

      // Revelation filter pills filter Makki/Madani Surahs.
      await tester.tap(find.byKey(const ValueKey('home_filter_madani')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('surah_card_1')), findsNothing);
      expect(find.byKey(const ValueKey('surah_card_2')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home_filter_makki')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('surah_card_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('surah_card_2')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('home_filter_all')));
      await _pumpHome(tester);

      // Expand inline search and filter live.
      await tester.tap(find.byKey(const ValueKey('home_search_button')));
      await _pumpHome(tester);

      final searchField = find.byKey(const ValueKey('home_inline_search_input'));
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'ali imran');
      await _pumpHome(tester);
      expect(find.text('Āli-ʿImrān'), findsOneWidget);

      await tester.enterText(searchField, 'no-such-surah');
      await _pumpHome(tester);

      expect(find.text('No Surahs found'), findsOneWidget);
      await tester.ensureVisible(find.text('Reset Filters'));
      await tester.pump();
      await tester.tap(find.text('Reset Filters'));
      await _pumpHome(tester);

      expect(find.byKey(const ValueKey('surah_card_1')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home_search_button')));
      await _pumpHome(tester);
      expect(
        find.byKey(const ValueKey('home_inline_search_input')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Inline jump validates page bounds, shows SnackBar toast, and navigates on valid page',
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
      await _pumpHome(tester);

      await tester.tap(find.byKey(const ValueKey('home_jump_button')));
      await _pumpHome(tester);

      final jumpField = find.byKey(const ValueKey('home_inline_jump_input'));
      final goButton = find.byKey(const ValueKey('home_inline_jump_go'));
      expect(jumpField, findsOneWidget);

      await tester.enterText(jumpField, '999');
      await tester.tap(goButton);
      await _pumpHome(tester);

      expect(find.text('Enter a page from 1 to 604'), findsOneWidget);
      expect(openedPage, isNull);

      await tester.enterText(jumpField, '50');
      await tester.tap(goButton);
      await _pumpHome(tester);

      expect(openedPage, 50);
      expect(openedVerse, isNull);
      expect(find.text('Jumped to Page 50'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home_inline_jump_input')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Hero SplitButton Resume + Recent dropdown, single-column segmented list, and ExpandableFabMenu work',
    (tester) async {
      int? openedPage;
      var audioManagerOpened = 0;
      var settingsOpened = 0;

      // Mobile portrait (~390px)
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      deps.settingsStore.setLastPage(MushafType.madani, 2);
      deps.bookmarksStore.recordRecentPage(51);
      deps.bookmarksStore.recordRecentPage(50);
      deps.bookmarksStore.recordRecentPage(49);
      deps.bookmarksStore.recordRecentPage(77);
      deps.bookmarksStore.recordRecentPage(2);

      await tester.pumpWidget(
        buildHome(
          onOpenPage: (p, _) => openedPage = p,
          onOpenAudioManager: () => audioManagerOpened++,
          onOpenSettings: () => settingsOpened++,
        ),
      );
      await _pumpHome(tester);

      expect(find.text('CONTINUE READING'), findsOneWidget);
      expect(find.text('Surah Al-Baqarah'), findsOneWidget);
      expect(find.text("Page 2 • Ayah 1–5 • Juz' 1"), findsOneWidget);
      expect(find.byType(SplitButton), findsOneWidget);
      expect(find.byType(ConnectedButtonGroup), findsWidgets);
      expect(find.byType(ExpandableFabMenu), findsOneWidget);

      // Single-column segmented list with 2dp gap on mobile
      final c1Mobile = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('surah_card_1')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      final c2Mobile = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('surah_card_2')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      expect(c1Mobile.left, closeTo(c2Mobile.left, 0.5));
      expect(c2Mobile.top - c1Mobile.bottom, closeTo(M3EShapes.groupGap, 0.5));

      // Open SplitButton dropdown and select Page 77.
      await tester.tap(find.byKey(const ValueKey('home_recent_pages_dropdown')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('home_recent_pages_menu')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hero_recent_page_77')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('home_recent_pages_menu')), findsNothing);
      expect(find.text('Surah An-Nisāʾ'), findsOneWidget);

      // ExpandableFabMenu reveals quick-action pills and fires actions.
      await tester.tap(find.byKey(const ValueKey('home_fab_button')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('home_fab_open_last_page')), findsOneWidget);
      expect(find.byKey(const ValueKey('home_fab_audio_manager')), findsOneWidget);
      expect(find.byKey(const ValueKey('home_fab_settings')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('home_fab_audio_manager')));
      await _pumpHome(tester);
      expect(audioManagerOpened, 1);

      await tester.tap(find.byKey(const ValueKey('home_fab_button')));
      await _pumpHome(tester);
      await tester.tap(find.byKey(const ValueKey('home_fab_settings')));
      await _pumpHome(tester);
      expect(settingsOpened, 1);

      await tester.tap(find.byKey(const ValueKey('home_fab_button')));
      await _pumpHome(tester);
      await tester.tap(find.byKey(const ValueKey('home_fab_open_last_page')));
      await _pumpHome(tester);
      expect(openedPage, 77);

      // Tablet/wide (~768px) remains unified single-column segmented list.
      tester.view.physicalSize = const Size(768, 1024);
      await _pumpHome(tester);

      final c1Wide = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('surah_card_1')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      final c2Wide = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('surah_card_2')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      expect(c1Wide.left, closeTo(c2Wide.left, 0.5));
      expect(c2Wide.top - c1Wide.bottom, closeTo(M3EShapes.groupGap, 0.5));
      expect(c1Wide.width, lessThanOrEqualTo(768.0));
    },
  );

  testWidgets(
    'Hero SplitButton recent pages dropdown renders readable page labels in dark mode',
    (tester) async {
      deps.settingsStore.setLastPage(MushafType.madani, 105);
      deps.bookmarksStore.recordRecentPage(50);
      deps.bookmarksStore.recordRecentPage(77);
      deps.bookmarksStore.recordRecentPage(105);

      await tester.pumpWidget(buildHome(uiThemeMode: UiThemeMode.dark));
      await _pumpHome(tester);

      await tester.tap(find.byKey(const ValueKey('home_recent_pages_dropdown')));
      await _pumpHome(tester);

      expect(find.byKey(const ValueKey('home_recent_pages_menu')), findsOneWidget);

      final unselectedRow = tester.widget<SegmentedListItem>(
        find.ancestor(
          of: find.byKey(const ValueKey('hero_recent_page_77')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      expect(
        unselectedRow.backgroundColor,
        QuranReaderPalette.dark.subtleSurface,
      );

      final pageLabel = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('home_recent_pages_menu')),
          matching: find.text('Page 77'),
        ),
      );
      expect(pageLabel.style?.color, QuranReaderPalette.dark.textSecondary);
    },
  );

  testWidgets(
    'Surah cards use M3ShapeBadge + Outfit + RTL IBM Plex Sans Arabic, tap opens reader, and long-press opens preview sheet',
    (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      int? openedPage;
      await tester.pumpWidget(
        buildHome(onOpenPage: (p, _) => openedPage = p),
      );
      await _pumpHome(tester);

      // Zero-padded scalloped badge & IBM Plex Sans Arabic RTL title.
      expect(find.byType(M3ShapeBadge), findsWidgets);
      expect(find.text('01'), findsOneWidget);
      expect(find.text('02'), findsOneWidget);

      final fatihahArabicText = tester.widget<Text>(
        find.text(QuranDisplayData.getSuraArabicName(1)),
      );
      expect(fatihahArabicText.textDirection, TextDirection.rtl);
      expect(
        fatihahArabicText.style?.fontFamily,
        QuranTheme.arabicUiFontFamily,
      );

      final fatihahLatin = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('surah_card_1')),
          matching: find.text('Al-Fātihah'),
        ),
      );
      expect(fatihahLatin.style?.fontFamily, QuranTheme.displayFontFamily);

      // Surah list rows no longer show bookmark icons.
      expect(find.text('Bookmarks'), findsOneWidget);
      expect(find.byKey(const ValueKey('surah_bookmark_1')), findsNothing);
      expect(find.byKey(const ValueKey('surah_bookmark_2')), findsNothing);

      // Tapping Surah 1 opens Reader directly.
      await tester.tap(find.byKey(const ValueKey('surah_card_1')));
      await _pumpHome(tester);
      expect(openedPage, 1);

      // Long-pressing Surah 1 opens Reader Preview bottom sheet.
      await tester.longPress(find.byKey(const ValueKey('surah_card_1')));
      await _pumpHome(tester);

      expect(find.byKey(const ValueKey('surah_preview_sheet')), findsOneWidget);
      expect(find.textContaining('All praise is due to Allah'), findsOneWidget);
      expect(find.text('Listen to Recitation'), findsOneWidget);

      // Bookmark live toggle inside preview sheet.
      await tester.tap(find.byKey(const ValueKey('preview_sheet_bookmark')));
      await _pumpHome(tester);
      expect(find.text('Bookmarked'), findsOneWidget);
      expect(deps.bookmarksStore.bookmarks, hasLength(1));

      // Listen button starts recitation and closes sheet.
      await tester.tap(find.byKey(const ValueKey('preview_sheet_listen')));
      await _pumpHome(tester);
      expect(find.byKey(const ValueKey('surah_preview_sheet')), findsNothing);
      expect(find.text('Reciting Surah Al-Fātihah'), findsOneWidget);

      // Resume CTA triggers navigation callback directly.
      openedPage = null;
      await tester.tap(find.byKey(const ValueKey('home_continue_reading_card')));
      await _pumpHome(tester);
      expect(openedPage, 1);
    },
  );

  testWidgets(
    'Tabs switch between Surahs, Juz with inline quarters, and Bookmarks with tags',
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
      await _pumpHome(tester);

      // Switch to Juz' tab.
      await tester.tap(find.byKey(const ValueKey('home_tab_juz')));
      await _pumpHome(tester);

      expect(find.text("Juz' 1 — Alif-Lām-Mīm"), findsOneWidget);
      final juzArabicText = tester.widget<Text>(
        find.text(JuzMetadata.getArabicName(1)),
      );
      expect(juzArabicText.textDirection, TextDirection.rtl);
      expect(juzArabicText.style?.fontFamily, QuranTheme.arabicUiFontFamily);

      // Expand Juz' 1 quarters inline.
      await tester.tap(find.byKey(const ValueKey('juz_expand_1')));
      await _pumpHome(tester);
      expect(find.textContaining('Hizb 1, Quarter 1'), findsOneWidget);

      // Tapping Juz' 1 card opens page 1 verse 1:1.
      await tester.tap(find.byKey(const ValueKey('juz_card_1')));
      await _pumpHome(tester);
      expect(openedPage, 1);
      expect(openedVerse, const SuraAyah(1, 1));

      // Switch to Bookmarks tab.
      await tester.tap(find.byKey(const ValueKey('home_tab_saved')));
      await _pumpHome(tester);

      expect(find.text('Bookmarks'), findsOneWidget);
      expect(find.textContaining('Ayah 255'), findsOneWidget);
      expect(find.textContaining('Page 75'), findsOneWidget);

      // Filter by tag.
      await tester.tap(find.text('Favorites'));
      await _pumpHome(tester);
      expect(find.textContaining('Ayah 255'), findsOneWidget);
      expect(find.textContaining('Page 75'), findsNothing);

      // Delete bookmark.
      await tester.tap(find.byKey(ValueKey('bookmark_delete_$bmId')));
      await _pumpHome(tester);
      expect(find.text('No saved Surahs yet'), findsOneWidget);
      expect(deps.bookmarksStore.bookmarks, hasLength(1));
    },
  );

  testWidgets(
    'Overflow menu preserves all 7 actions, live count badge, and appearance sheet',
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
      await _pumpHome(tester);

      Future<void> pickMenu(String label) async {
        await tester.tap(find.byKey(const ValueKey('home_menu_button')));
        await _pumpHome(tester);
        await tester.tap(find.text(label));
        await _pumpHome(tester);
      }

      await tester.tap(find.byKey(const ValueKey('home_menu_button')));
      await _pumpHome(tester);
      expect(find.text('Saved Bookmarks'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      await tester.tap(find.text('Saved Bookmarks'));
      await _pumpHome(tester);
      expect(find.textContaining('Ayah 255'), findsOneWidget);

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
    },
  );

  for (final size in const [
    Size(360, 800),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 768),
  ]) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final mode in const [UiThemeMode.light, UiThemeMode.dark]) {
        testWidgets(
          'Zero overflow at ${size.width.toInt()}x${size.height.toInt()} (${locale.languageCode}, ${mode.id})',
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

            await tester.pumpWidget(
              buildHome(locale: locale, uiThemeMode: mode),
            );
            await _pumpHome(tester);
            expect(tester.takeException(), isNull);

            await tester.tap(find.byKey(const ValueKey('home_search_button')));
            await _pumpHome(tester);
            expect(tester.takeException(), isNull);

            await tester.tap(find.byKey(const ValueKey('home_jump_button')));
            await _pumpHome(tester);
            expect(tester.takeException(), isNull);

            await tester.tap(find.byKey(const ValueKey('home_tab_juz')));
            await _pumpHome(tester);
            expect(tester.takeException(), isNull);

            await tester.tap(find.byKey(const ValueKey('home_tab_saved')));
            await _pumpHome(tester);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
