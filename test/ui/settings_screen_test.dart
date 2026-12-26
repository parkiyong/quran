import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
import 'package:quran/state/settings_store.dart';
import 'package:quran/ui/app_scope.dart';
import 'package:quran/ui/m3e/m3e_primitives.dart';
import 'package:quran/ui/settings/settings_screen.dart';
import 'package:quran/ui/settings/settings_widgets.dart';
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

void _seedCompleteMadaniBundle(AppDependencies deps) {
  final provider = PageProviderRegistry.getProvider(MushafType.madani);
  deps.fileManager.markMushafImagesComplete(provider);

  final ayahInfoPath = deps.fileManager.getAyahInfoDatabasePath(provider);
  File(ayahInfoPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(List<int>.filled(2048, 1));

  final arabicDbPath = deps.fileManager.getArabicDatabasePath(provider);
  File(arabicDbPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(List<int>.filled(2048, 2));
}

void main() {
  late Directory tempDir;
  late AppDependencies deps;
  Completer<http.Response>? heldHttpResponse;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_settings_test_');
    heldHttpResponse = null;
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient((_) async {
        final held = heldHttpResponse;
        if (held != null) return held.future;
        return http.Response('{"data":[]}', 200);
      }),
      audioPlayer: _NoopAudioPlayer(),
    );
  });

  tearDown(() {
    if (heldHttpResponse != null && !heldHttpResponse!.isCompleted) {
      heldHttpResponse!.complete(http.Response('cancelled', 500));
    }
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildSettingsApp({
    VoidCallback? onOpenMushafSelector,
    VoidCallback? onOpenTranslationsManager,
    VoidCallback? onOpenAudioManager,
    VoidCallback? onOpenDataPrompt,
    bool wrapWithPushRoute = false,
  }) {
    return AppScope(
      deps: deps,
      child: ListenableBuilder(
        listenable: deps.settingsStore,
        builder: (context, _) {
          final s = deps.settingsStore.settings;
          final mode = switch (s.uiThemeMode) {
            UiThemeMode.system => ThemeMode.system,
            UiThemeMode.light => ThemeMode.light,
            UiThemeMode.dark => ThemeMode.dark,
          };
          final settingsScreen = SettingsScreen(
            onOpenMushafSelector: onOpenMushafSelector ?? () {},
            onOpenTranslationsManager: onOpenTranslationsManager ?? () {},
            onOpenAudioManager: onOpenAudioManager ?? () {},
            onOpenDataPrompt: onOpenDataPrompt ?? () {},
          );

          return MaterialApp(
            theme: QuranTheme.light,
            darkTheme: QuranTheme.dark,
            themeMode: mode,
            locale: s.appLocaleCode != null ? Locale(s.appLocaleCode!) : null,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: wrapWithPushRoute
                ? Builder(
                    builder: (context) => Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => settingsScreen,
                            ),
                          ),
                          child: const Text('Open Settings'),
                        ),
                      ),
                    ),
                  )
                : settingsScreen,
          );
        },
      ),
    );
  }

  testWidgets('Top bar uses Outfit, back button pops, Light/Dark toggle persists',
      (tester) async {
    deps.settingsStore.setUiThemeMode(UiThemeMode.light);
    await tester.pumpWidget(buildSettingsApp(wrapWithPushRoute: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();

    final titleText = tester.widget<Text>(find.text('Settings'));
    expect(titleText.style?.fontFamily, QuranTheme.displayFontFamily);

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(lightScaffold.backgroundColor, const Color(0xFFF5F7F8));
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings_ui_theme_toggle')));
    await tester.pumpAndSettle();

    expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.dark);
    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(darkScaffold.backgroundColor, const Color(0xFF090D10));
    expect(find.text('Light'), findsOneWidget);

    final reloaded = SettingsStore(deps.fileManager);
    expect(reloaded.settings.uiThemeMode, UiThemeMode.dark);
    reloaded.dispose();

    await tester.tap(find.byKey(const ValueKey('settings_back_button')));
    await tester.pumpAndSettle();
    expect(find.text('Open Settings'), findsOneWidget);
  });

  testWidgets('Language selector switches System/English/Arabic RTL, persists, and uses IBM Plex Sans Arabic',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    await tester.pumpWidget(buildSettingsApp());
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.ltr,
    );

    final arabicOptionText = tester.widget<Text>(find.text('العربية'));
    expect(arabicOptionText.style?.fontFamily, QuranTheme.arabicUiFontFamily);

    await tester.tap(find.byKey(const ValueKey('settings_lang_ar')));
    await tester.pumpAndSettle();

    expect(deps.settingsStore.settings.appLocaleCode, 'ar');
    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.rtl,
    );
    expect(find.text('الإعدادات'), findsOneWidget);

    var reloaded = SettingsStore(deps.fileManager);
    expect(reloaded.settings.appLocaleCode, 'ar');
    reloaded.dispose();

    await tester.tap(find.byKey(const ValueKey('settings_lang_system')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.appLocaleCode, isNull);

    reloaded = SettingsStore(deps.fileManager);
    expect(reloaded.settings.appLocaleCode, isNull);
    reloaded.dispose();

    await tester.tap(find.byKey(const ValueKey('settings_lang_en')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.appLocaleCode, 'en');
    expect(
      Directionality.of(tester.element(find.byType(SettingsScreen))),
      TextDirection.ltr,
    );
  });

  testWidgets('Reader Appearance renders 5 swatches in one row, toggles Night sliders, and persists switches',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    await tester.pumpWidget(buildSettingsApp());
    await tester.pumpAndSettle();

    // Verify all 5 swatches share the exact same top coordinate (single row)
    double? expectedTop;
    for (final appearance in PageAppearance.values) {
      final rect = tester.getRect(
        find.byKey(ValueKey('settings_theme_swatch_${appearance.id}')),
      );
      expectedTop ??= rect.top;
      expect(rect.top, expectedTop);
    }
    expect(find.text('بِسْمِ'), findsNWidgets(5));
    expect(find.text('Aa'), findsNWidgets(5));
    expect(find.text('Classic Cream'), findsOneWidget);

    // Night brightness sliders hidden when not in Night Mode
    expect(
      find.byKey(const ValueKey('settings_night_text_brightness_slider')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('settings_night_bg_brightness_slider')),
      findsNothing,
    );

    // Select Sepia -> active emerald label updates
    await tester.tap(find.byKey(const ValueKey('settings_theme_swatch_sepia')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.pageAppearance, PageAppearance.sepia);
    expect(find.text('Warm Sepia'), findsOneWidget);

    // Select Night -> brightness sliders appear
    await tester.tap(find.byKey(const ValueKey('settings_theme_swatch_night')));
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.pageAppearance, PageAppearance.night);
    expect(find.text('Night Mode'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings_night_text_brightness_slider')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings_night_bg_brightness_slider')),
      findsOneWidget,
    );

    // Toggle Dual-Page Spread & Page Header/Footer switches
    final dualToggle = find.byKey(const ValueKey('settings_dual_page_toggle'));
    await tester.ensureVisible(dualToggle);
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(scrollable.position.pixels - 120);
    await tester.pumpAndSettle();
    await tester.tap(dualToggle);
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.isDualPageEnabled, isTrue);

    final headerToggle = find.byKey(
      const ValueKey('settings_header_footer_toggle'),
    );
    await tester.ensureVisible(headerToggle);
    await tester.pumpAndSettle();
    if (tester.getRect(headerToggle).top < 80) {
      scrollable.position.jumpTo(
        (scrollable.position.pixels - 120).clamp(
          0.0,
          scrollable.position.maxScrollExtent,
        ),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(headerToggle);
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.showPageInfoOverlay, isFalse);

    final reloaded = SettingsStore(deps.fileManager);
    expect(reloaded.settings.pageAppearance, PageAppearance.night);
    expect(reloaded.settings.isDualPageEnabled, isTrue);
    expect(reloaded.settings.showPageInfoOverlay, isFalse);
    reloaded.dispose();
  });

  testWidgets('Translation Display live preview updates theme, resizes smoothly (14-36 / 12-24), clamps out-of-range persisted values, and toggles Arabic',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    // Seed out-of-range persisted values to prove sliders clamp safely
    deps.settingsStore.setFontSizes(arabicSize: 44, translationSize: 30);

    await tester.pumpWidget(buildSettingsApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final arabicSliderFinder = find.byKey(
      const ValueKey('settings_arabic_font_slider'),
    );
    final translationSliderFinder = find.byKey(
      const ValueKey('settings_translation_font_slider'),
    );
    expect(tester.widget<Slider>(arabicSliderFinder).value, 36.0);
    expect(tester.widget<Slider>(translationSliderFinder).value, 24.0);

    // Arabic preview uses RTL and IBM Plex Sans Arabic
    final previewArabic = tester.widget<Text>(
      find.byKey(const ValueKey('settings_preview_arabic')),
    );
    expect(previewArabic.textDirection, TextDirection.rtl);
    expect(previewArabic.style?.fontFamily, QuranTheme.arabicUiFontFamily);

    // Switch page theme to Mint and check live preview background updates
    await tester.tap(find.byKey(const ValueKey('settings_theme_swatch_green')));
    await tester.pumpAndSettle();
    final previewBox = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('settings_verse_preview_box')),
    );
    final decoration = previewBox.decoration as BoxDecoration?;
    expect(decoration?.color, const Color(0xFFECFDF5));

    // Scroll sliders clearly below sticky top bar
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    Future<void> scrollClearOfHeader(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      final top = tester.getRect(finder).top;
      if (top < 100) {
        scrollable.position.jumpTo(
          (scrollable.position.pixels - (120 - top)).clamp(
            0.0,
            scrollable.position.maxScrollExtent,
          ),
        );
        await tester.pumpAndSettle();
      }
    }

    // Drag Arabic slider all the way down to 14
    await scrollClearOfHeader(arabicSliderFinder);
    final arabicRect = tester.getRect(arabicSliderFinder);
    await tester.dragFrom(
      arabicRect.centerRight.translate(-24, 0),
      Offset(-arabicRect.width, 0),
    );
    await tester.pumpAndSettle();

    expect(deps.settingsStore.settings.arabicFontSize, 14.0);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_arabic_font_badge')))
          .data,
      '14',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('settings_preview_arabic')))
          .style
          ?.fontSize,
      14.0,
    );

    // Drag Translation slider down to 12
    await scrollClearOfHeader(translationSliderFinder);
    final translationRect = tester.getRect(translationSliderFinder);
    await tester.dragFrom(
      translationRect.centerRight.translate(-24, 0),
      Offset(-translationRect.width, 0),
    );
    await tester.pumpAndSettle();

    expect(deps.settingsStore.settings.translationFontSize, 12.0);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('settings_translation_font_badge')),
          )
          .data,
      '12',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('settings_preview_translation')),
          )
          .style
          ?.fontSize,
      12.0,
    );

    // Verify persistence across new SettingsStore instance
    final reloaded = SettingsStore(deps.fileManager);
    expect(reloaded.settings.arabicFontSize, 14.0);
    expect(reloaded.settings.translationFontSize, 12.0);
    reloaded.dispose();

    // Toggle Arabic preview visibility off -> hides Arabic text
    final showArabicToggle = find.byKey(
      const ValueKey('settings_show_arabic_toggle'),
    );
    await scrollClearOfHeader(showArabicToggle);
    await tester.tap(showArabicToggle);
    await tester.pumpAndSettle();
    expect(deps.settingsStore.settings.showArabicInTranslation, isFalse);
    expect(
      find.byKey(const ValueKey('settings_preview_arabic')),
      findsNothing,
    );
  });

  testWidgets('Content & Downloads rows show real subtitles, fire callbacks, and handle incomplete/complete verification and active downloads',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    deps.settingsStore.setActiveTranslations([
      'quran.en.sahih.db',
      'quran.ms.basmeih.db',
    ]);
    deps.settingsStore.setSelectedQariId(2); // Mishary Rashid Al-Afasy

    var mushafCalls = 0;
    var translationsCalls = 0;
    var audioCalls = 0;
    var dataPromptCalls = 0;

    await tester.pumpWidget(
      buildSettingsApp(
        onOpenMushafSelector: () => mushafCalls++,
        onOpenTranslationsManager: () => translationsCalls++,
        onOpenAudioManager: () => audioCalls++,
        onOpenDataPrompt: () => dataPromptCalls++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Madani (1405H)'), findsOneWidget);
    expect(find.text('2 Active'), findsOneWidget);
    expect(
      find.text(DefaultQariCatalog.byId(2).name),
      findsOneWidget,
    );

    for (final entry in const [
      'settings_row_mushaf',
      'settings_row_translations',
      'settings_row_audio',
    ]) {
      final finder = find.byKey(ValueKey(entry));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }
    expect(mushafCalls, 1);
    expect(translationsCalls, 1);
    expect(audioCalls, 1);

    // Incomplete bundle -> verify invokes onOpenDataPrompt
    final verifyRow = find.byKey(const ValueKey('settings_row_verify_data'));
    await tester.ensureVisible(verifyRow);
    await tester.tap(verifyRow);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('settings_verify_progress_bar')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(dataPromptCalls, 1);

    // Complete bundle -> verify steps through inline progress bar & % and shows verified toast
    _seedCompleteMadaniBundle(deps);
    await tester.tap(verifyRow);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('settings_verify_progress_bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settings_verify_progress_pct')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('All 604 Mushaf pages verified'), findsOneWidget);

    // Let toast dismissal timer complete cleanly
    await tester.pump(const Duration(seconds: 3));

    // Active download state -> progress bar visible and tap navigates to data prompt
    File(
      deps.fileManager.getMushafCompletionMarkerPath(
        PageProviderRegistry.getProvider(MushafType.madani),
      ),
    ).deleteSync();
    heldHttpResponse = Completer<http.Response>();
    final dlFuture = deps.downloadStore.downloadMushafBundle(MushafType.madani);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('settings_verify_progress_bar')),
      findsOneWidget,
    );
    await tester.tap(verifyRow);
    await tester.pump();
    expect(dataPromptCalls, 2);

    heldHttpResponse!.complete(http.Response('stop', 500));
    await dlFuture;
    await tester.pumpAndSettle();
  });

  for (final size in const [Size(390, 844), Size(768, 1024)]) {
    for (final uiMode in const [UiThemeMode.light, UiThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets(
          'Responsive layout, single-row swatches & touch targets ${size.width.toInt()}x${size.height.toInt()} ${uiMode.id} ${locale.languageCode}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            deps.settingsStore.setUiThemeMode(uiMode);
            deps.settingsStore.setAppLocaleCode(locale.languageCode);

            await tester.pumpWidget(buildSettingsApp());
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            // Single-row 5-column swatches check
            double? rowTop;
            for (final appearance in PageAppearance.values) {
              final r = tester.getRect(
                find.byKey(ValueKey('settings_theme_swatch_${appearance.id}')),
              );
              rowTop ??= r.top;
              expect(
                r.top,
                rowTop,
                reason: 'Swatch ${appearance.id} must stay on the same row',
              );
              expect(r.width, greaterThanOrEqualTo(40));
              expect(r.height, greaterThanOrEqualTo(40));
            }

            // Touch targets >= 40px on all interactive controls
            const controlKeys = [
              'settings_back_button',
              'settings_ui_theme_toggle',
              'settings_lang_system',
              'settings_lang_en',
              'settings_lang_ar',
              'settings_dual_page_toggle',
              'settings_header_footer_toggle',
              'settings_arabic_font_slider',
              'settings_translation_font_slider',
              'settings_show_arabic_toggle',
              'settings_row_mushaf',
              'settings_row_translations',
              'settings_row_audio',
              'settings_row_verify_data',
            ];
            for (final k in controlKeys) {
              final finder = find.byKey(ValueKey(k));
              await tester.ensureVisible(finder);
              final sz = tester.getSize(finder);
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

            // Check switches exist inside SettingsPillSwitch with >= 44px height
            for (final sw in tester.elementList(
              find.byType(SettingsPillSwitch),
            )) {
              final sz = sw.size!;
              expect(sz.height, greaterThanOrEqualTo(44));
              expect(sz.width, greaterThanOrEqualTo(44));
            }

            // Verify M3E primitives and zero hairline dividers
            expect(find.byType(ConnectedButtonGroup), findsOneWidget);
            expect(find.byType(SegmentedListGroup), findsNWidgets(3));
            expect(find.byType(Divider), findsNothing);
            final rowMushafRect = tester.getRect(
              find.ancestor(
                of: find.byKey(const ValueKey('settings_row_mushaf')),
                matching: find.byType(SegmentedListItem),
              ),
            );
            final rowTransRect = tester.getRect(
              find.ancestor(
                of: find.byKey(const ValueKey('settings_row_translations')),
                matching: find.byType(SegmentedListItem),
              ),
            );
            expect(
              rowTransRect.top - rowMushafRect.bottom,
              closeTo(M3EShapes.groupGap, 0.5),
            );

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
