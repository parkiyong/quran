import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/data/quran_display_data.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
import 'package:quran/ui/app_scope.dart';
import 'package:quran/ui/m3e/m3e_primitives.dart';
import 'package:quran/ui/reader/pager_screen.dart';
import 'package:quran/ui/theme/quran_theme.dart';
import 'package:sqlite3/sqlite3.dart';

final List<int> _png1x1 = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _FakeAudioPlayer implements AudioPlayerAdapter {
  bool _playing = false;
  int positionMs = 0;
  int? durationMs = 4000;
  double lastSpeed = 1.0;
  String? lastSource;

  @override
  bool get isPlaying => _playing;

  @override
  Future<void> play({
    required String fileOrUrl,
    int startPositionMs = 0,
    double speed = 1.0,
    void Function()? onCompletion,
    void Function(String error)? onError,
  }) async {
    lastSource = fileOrUrl;
    lastSpeed = speed;
    positionMs = startPositionMs;
    _playing = true;
  }

  @override
  Future<void> pause() async => _playing = false;

  @override
  Future<void> resume() async => _playing = true;

  @override
  Future<void> stop() async {
    _playing = false;
    positionMs = 0;
  }

  @override
  Future<void> seekTo(int positionMs) async => this.positionMs = positionMs;

  @override
  Future<void> setPlaybackSpeed(double speed) async => lastSpeed = speed;

  @override
  Future<int> getCurrentPositionMs() async => positionMs;

  @override
  Future<int?> getDurationMs() async => durationMs;

  @override
  Future<void> dispose() async => _playing = false;
}

void _seedReaderData(AppDependencies deps) {
  final provider = PageProviderRegistry.getProvider(MushafType.madani);
  for (final page in [1, 77, 78]) {
    final path = deps.fileManager.resolvePageImagePath(provider, page);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(_png1x1);
  }
  deps.fileManager.markMushafImagesComplete(provider);

  final ayahInfoPath = deps.fileManager.getAyahInfoDatabasePath(provider);
  File(ayahInfoPath).parent.createSync(recursive: true);
  final ayahDb = sqlite3.open(ayahInfoPath);
  ayahDb.execute('''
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
  for (var i = 1; i <= 6; i++) {
    ayahDb.execute(
      'INSERT INTO glyphs VALUES (?, 77, ?, 4, ?, 1, 100, 900, ?, ?)',
      [i, i, i, 100 + (i - 1) * 180, 240 + (i - 1) * 180],
    );
  }
  ayahDb.dispose();

  final arPath = deps.fileManager.getTranslationDatabasePath(
    provider.arabicDatabaseName,
  );
  File(arPath).parent.createSync(recursive: true);
  final arDb = sqlite3.open(arPath);
  arDb.execute('CREATE TABLE arabic_text (sura INTEGER, ayah INTEGER, text TEXT)');
  const arRows = [
    (1, 1, 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
    (
      4,
      1,
      'يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ ۚ إِنَّ اللَّهَ كَانَ عَلَيْكُمْ رَقِيبًا',
    ),
    (
      4,
      2,
      'وَآتُوا الْيَتَامَىٰ أَمْوَالَهُمْ ۖ وَلَا تَتَبَدَّلُوا الْخَبِيثَ بِالطَّيِّبِ',
    ),
    (
      4,
      3,
      'وَإِنْ خِفْتُمْ أَلَّا تُقْسِطُوا فِي الْيَتَامَىٰ فَانكِحُوا مَا طَابَ لَكُم مِّنَ النِّسَاءِ',
    ),
    (4, 4, 'وَآتُوا النِّسَاءَ صَدُقَاتِهِنَّ نِحْلَةً'),
    (4, 5, 'وَلَا تُؤْتُوا السُّفَهَاءَ أَمْوَالَكُمُ'),
    (
      4,
      6,
      'وَابْتَلُوا الْيَتَامَىٰ حَتَّىٰ إِذَا بَلَغُوا النِّكَاحَ فَإِنْ آنَسْتُم مِّنْهُمْ رُشْدًا',
    ),
  ];
  for (final row in arRows) {
    arDb.execute('INSERT INTO arabic_text VALUES (?, ?, ?)', [
      row.$1,
      row.$2,
      row.$3,
    ]);
  }
  arDb.dispose();

  final enPath = deps.fileManager.getTranslationDatabasePath(
    'quran.en.sahih.db',
  );
  File(enPath).parent.createSync(recursive: true);
  final enDb = sqlite3.open(enPath);
  enDb.execute('CREATE TABLE verses (sura INTEGER, ayah INTEGER, text TEXT)');
  const enRows = [
    (1, 1, 'In the name of Allah, the Entirely Merciful, the Especially Merciful.'),
    (4, 1, 'O mankind, fear your Lord, who created you from one soul.'),
    (4, 2, 'And give to the orphans their properties.'),
    (4, 3, 'And if you fear that you will not deal justly with the orphan girls.'),
    (4, 4, 'And give the women their bridal gifts graciously.'),
    (4, 5, 'And do not give the weak-minded your property.'),
    (4, 6, 'And test the orphans until they reach marriageable age.'),
  ];
  for (final row in enRows) {
    enDb.execute('INSERT INTO verses VALUES (?, ?, ?)', [
      row.$1,
      row.$2,
      row.$3,
    ]);
  }
  enDb.dispose();

  deps.settingsStore.setActiveTranslations(['quran.en.sahih.db']);
}

void main() {
  late Directory tempDir;
  late AppDependencies deps;
  late _FakeAudioPlayer fakePlayer;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_pager_test_');
    fakePlayer = _FakeAudioPlayer();
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient((_) async => http.Response('{"data":[]}', 200)),
      audioPlayer: fakePlayer,
    );
    _seedReaderData(deps);
  });

  tearDown(() {
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildPagerApp({
    int initialPage = 77,
    Locale locale = const Locale('en'),
    UiThemeMode uiThemeMode = UiThemeMode.light,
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
            theme: QuranTheme.light,
            darkTheme: QuranTheme.dark,
            themeMode: mode,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: PagerScreen(
              key: ValueKey('pager_$initialPage'),
              initialPage: initialPage,
              onOpenTranslationsManager: () {},
              onOpenDataPrompt: () {},
            ),
          );
        },
      ),
    );
  }

  testWidgets('Top bar renders metadata, back pops, view mode cycles, bookmark toggles',
      (tester) async {
    await tester.pumpWidget(
      AppScope(
        deps: deps,
        child: MaterialApp(
          theme: QuranTheme.light,
          darkTheme: QuranTheme.dark,
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PagerScreen(
                        initialPage: 77,
                        onOpenTranslationsManager: () {},
                        onOpenDataPrompt: () {},
                      ),
                    ),
                  ),
                  child: const Text('Open Reader'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Reader'));
    await tester.pumpAndSettle();

    expect(find.text('Surah An-Nisāʾ'), findsWidgets);
    expect(find.text("Page 77 • Juz' 4 • ½ Hizb 8"), findsOneWidget);

    // Cycle view mode: Mushaf -> Translation -> Split -> Mushaf
    await tester.tap(find.byKey(const ValueKey('reader_view_mode_button')));
    await tester.pumpAndSettle();
    expect(
      deps.settingsStore.settings.readerViewMode,
      ReaderViewMode.translation,
    );

    await tester.tap(find.byKey(const ValueKey('reader_view_mode_button')));
    await tester.pumpAndSettle();
    expect(
      deps.settingsStore.settings.readerViewMode,
      ReaderViewMode.splitMushafAndTranslation,
    );

    await tester.tap(find.byKey(const ValueKey('reader_view_mode_button')));
    await tester.pumpAndSettle();
    expect(
      deps.settingsStore.settings.readerViewMode,
      ReaderViewMode.mushafPage,
    );

    // Bookmark toggle
    expect(deps.bookmarksStore.isPageBookmarked(77), isFalse);
    await tester.tap(find.byKey(const ValueKey('reader_bookmark_button')));
    await tester.pumpAndSettle();
    expect(deps.bookmarksStore.isPageBookmarked(77), isTrue);

    // Wait for toast timer cleanup then pop via back button
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const ValueKey('reader_back_button')));
    await tester.pumpAndSettle();
    expect(find.text('Open Reader'), findsOneWidget);
  });

  testWidgets('Appearance popover switches all 5 themes, UI Dark/Light, font size, and dismisses',
      (tester) async {
    await tester.pumpWidget(buildPagerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('reader_theme_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reader_appearance_popover')), findsOneWidget);

    for (final appearance in PageAppearance.values) {
      await tester.tap(
        find.byKey(ValueKey('reader_theme_swatch_${appearance.id}')),
      );
      await tester.pumpAndSettle();
      expect(deps.settingsStore.settings.pageAppearance, appearance);
    }

    // Toggle UI Light -> Dark (should also set night paper theme)
    await tester.tap(find.byKey(const ValueKey('reader_ui_theme_toggle')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.dark);
    expect(deps.settingsStore.settings.pageAppearance, PageAppearance.night);

    // Toggle UI Dark -> Light (should switch night paper theme to cream)
    await tester.tap(find.byKey(const ValueKey('reader_ui_theme_toggle')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.light);
    expect(
      deps.settingsStore.settings.pageAppearance,
      PageAppearance.lightCream,
    );

    // Script size stepper
    final initialFont = deps.settingsStore.settings.arabicFontSize;
    await tester.tap(find.byKey(const ValueKey('reader_font_increase')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.arabicFontSize, initialFont + 2);
    expect(
      find.text('${(initialFont + 2).round()}'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reader_font_decrease')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.arabicFontSize, initialFont);

    // Dismiss on outside tap
    await tester.tapAt(const Offset(20, 400));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reader_appearance_popover')), findsNothing);
  });

  testWidgets('Translation View renders SurahOpeningBanner, Bismillah rules, Amiri RTL, and syncs Ayah selection',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    deps.settingsStore.setReaderViewMode(ReaderViewMode.translation);
    await tester.pumpWidget(buildPagerApp(initialPage: 77));
    await tester.pumpAndSettle();

    expect(find.text('SURAH 4'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    expect(find.text('4:1'), findsOneWidget);

    final arabicTitleWidget = tester.widget<Text>(
      find.text(QuranDisplayData.getSuraArabicTitle(4)),
    );
    expect(arabicTitleWidget.textDirection, TextDirection.rtl);
    expect(arabicTitleWidget.style?.fontFamily, QuranTheme.arabicFontFamily);

    // Tap Ayah 4:2 card -> selects it and opens GlassAyahActionBar
    await tester.ensureVisible(
      find.byKey(const ValueKey('translation_ayah_card_4_2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('translation_ayah_card_4_2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ayah_bookmark_button')), findsOneWidget);
    expect(find.textContaining('An-Nisāʾ 4:2'), findsOneWidget);

    // Verify Surah 1 omits separate Bismillah banner
    await tester.pumpWidget(buildPagerApp(initialPage: 1));
    await tester.pumpAndSettle();
    expect(find.text('SURAH 1'), findsOneWidget);
    // In Surah 1, Bismillah is only verse 1:1 itself (inside Text.rich), not a standalone Text widget
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsNothing);
  });

  testWidgets('AudioBar transport and quick pills update AudioController state',
      (tester) async {
    final gappedQari = DefaultQariCatalog.qaris.firstWhere((q) => !q.isGapless);
    await deps.audioController.selectQari(gappedQari);

    await tester.pumpWidget(buildPagerApp(initialPage: 77));
    await tester.pumpAndSettle();

    // Default pills
    expect(find.text('Speed: 1×'), findsOneWidget);
    expect(find.text('Verse Repeat: Off'), findsOneWidget);
    expect(find.text('Range Repeat: Off'), findsOneWidget);

    // Cycle speed, verse repeat, range repeat
    await tester.tap(find.byKey(const ValueKey('audio_speed_pill')));
    await tester.pumpAndSettle();
    expect(find.text('Speed: 1.25×'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('audio_verse_repeat_pill')));
    await tester.pumpAndSettle();
    expect(find.text('Verse Repeat: 1×'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('audio_range_repeat_pill')));
    await tester.pumpAndSettle();
    expect(find.text('Range Repeat: 1×'), findsOneWidget);

    // Play -> Next -> Prev -> Pause -> Stop (use pump while playing due to pulsing dot)
    await tester.tap(find.byKey(const ValueKey('audio_play_pause_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(deps.audioController.state.isPlaying, isTrue);
    expect(deps.audioController.state.currentVerse, const SuraAyah(4, 1));

    await tester.tap(find.byKey(const ValueKey('audio_next_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(deps.audioController.state.currentVerse, const SuraAyah(4, 2));

    await tester.tap(find.byKey(const ValueKey('audio_prev_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(deps.audioController.state.currentVerse, const SuraAyah(4, 1));

    await tester.tap(find.byKey(const ValueKey('audio_play_pause_button')));
    await tester.pumpAndSettle();
    expect(deps.audioController.state.isPaused, isTrue);

    await tester.tap(find.byKey(const ValueKey('audio_stop_button')));
    await tester.pumpAndSettle();
    expect(deps.audioController.state.isActive, isFalse);
  });

  testWidgets('Dual-Page Spread Mode renders pages 77 and 78 side by side in RTL on wide screens',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    deps.settingsStore.setDualPageEnabled(true);
    deps.settingsStore.setReaderViewMode(ReaderViewMode.mushafPage);

    await tester.pumpWidget(buildPagerApp(initialPage: 77));
    await tester.pumpAndSettle();

    final card77 = tester.getRect(find.byKey(const ValueKey('mushaf_paper_card_77')));
    final card78 = tester.getRect(find.byKey(const ValueKey('mushaf_paper_card_78')));
    expect(card77.left, greaterThan(card78.left));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(390, 844), Size(768, 1024)]) {
    for (final uiMode in const [UiThemeMode.light, UiThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        for (final viewMode in const [
          ReaderViewMode.mushafPage,
          ReaderViewMode.translation,
        ]) {
          testWidgets(
            'Layout, touch targets & non-overlap ${size.width.toInt()}x${size.height.toInt()} ${uiMode.id} ${locale.languageCode} ${viewMode.id}',
            (tester) async {
              tester.view.physicalSize = size;
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.reset);

              deps.settingsStore.setReaderViewMode(viewMode);
              deps.settingsStore.setDualPageEnabled(false);

              await tester.pumpWidget(
                buildPagerApp(
                  initialPage: 77,
                  locale: locale,
                  uiThemeMode: uiMode,
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);

              // Touch target >= 40x40 assertions
              const keys = [
                'reader_back_button',
                'reader_view_mode_button',
                'reader_bookmark_button',
                'reader_theme_button',
                'audio_prev_button',
                'audio_play_pause_button',
                'audio_next_button',
                'audio_stop_button',
              ];
              for (final k in keys) {
                final sz = tester.getSize(find.byKey(ValueKey(k)));
                expect(
                  sz.width,
                  greaterThanOrEqualTo(40),
                  reason: '$k width should be >= 40px',
                );
                expect(
                  sz.height,
                  greaterThanOrEqualTo(40),
                  reason: '$k height should be >= 40px',
                );
              }

              final dockFinder = find.byKey(
                const ValueKey('floating_audio_dock'),
              );
              final dockRect = tester.getRect(dockFinder);
              final dockBox = tester.widget<DecoratedBox>(dockFinder);
              expect(
                (dockBox.decoration as BoxDecoration).borderRadius,
                BorderRadius.circular(M3EShapes.floatingDockRadius),
              );
              expect(
                find.byKey(const ValueKey('audio_wavy_progress')),
                findsOneWidget,
              );
              expect(find.byType(ConnectedButtonGroup), findsWidgets);

              if (viewMode == ReaderViewMode.mushafPage) {
                final paperFinder = find.byKey(
                  const ValueKey('mushaf_paper_card_77'),
                );
                final paperBox = tester.widget<DecoratedBox>(paperFinder);
                expect(
                  (paperBox.decoration as BoxDecoration).borderRadius,
                  BorderRadius.circular(M3EShapes.mushafCardRadius),
                );
                final paperRect = tester.getRect(paperFinder);
                expect(
                  paperRect.bottom,
                  lessThanOrEqualTo(dockRect.top + 0.5),
                  reason: 'Mushaf paper card must not overlap floating audio dock',
                );
              } else {
                expect(find.byType(SegmentedListItem), findsWidgets);
                // Scroll to the very bottom and confirm last card clears dock
                final listFinder = find.descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                );
                await tester.scrollUntilVisible(
                  find.byKey(const ValueKey('translation_ayah_card_4_6')),
                  300,
                  scrollable: listFinder,
                );
                final scrollableState = tester.state<ScrollableState>(listFinder);
                scrollableState.position.jumpTo(
                  scrollableState.position.maxScrollExtent,
                );
                await tester.pumpAndSettle();

                final lastCardRect = tester.getRect(
                  find.byKey(const ValueKey('translation_ayah_card_4_6')),
                );
                expect(
                  lastCardRect.bottom,
                  lessThanOrEqualTo(dockRect.top + 0.5),
                  reason: 'Last translation ayah card must clear floating audio dock',
                );
              }
            },
          );
        }
      }
    }
  }
}
