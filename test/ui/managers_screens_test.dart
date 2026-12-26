import 'dart:async';
import 'dart:convert';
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
import 'package:quran/ui/audio/audio_bar.dart';
import 'package:quran/ui/managers/manager_widgets.dart';
import 'package:quran/ui/theme/quran_theme.dart';
import 'package:quran/ui/translations/translation_manager_screen.dart';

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

String _sampleCatalogJson() => jsonEncode({
  'data': [
    {
      'id': 1,
      'minimum_version': 1,
      'current_version': 1,
      'displayName': 'Amharic Translation',
      'downloadType': 'translation',
      'fileName': 'quran.am.sadiq.db',
      'fileUrl': 'https://example.com/quran.am.sadiq.db',
      'languageCode': 'am',
      'translator': 'Muhammed Sadiq',
      'fileSize': 3355443,
    },
    {
      'id': 2,
      'minimum_version': 1,
      'current_version': 1,
      'displayName': 'Arabic Ibn Kathir Tafseer',
      'downloadType': 'tafsir',
      'fileName': 'quran.ar.ibnkathir.db',
      'fileUrl': 'https://example.com/quran.ar.ibnkathir.db',
      'languageCode': 'ar',
      'translator': 'Ibn Kathir',
      'fileSize': 25794969,
    },
    {
      'id': 3,
      'minimum_version': 1,
      'current_version': 1,
      'displayName': 'Sahih International',
      'downloadType': 'translation',
      'fileName': 'quran.en.sahih.db',
      'fileUrl': 'https://example.com/quran.en.sahih.db',
      'languageCode': 'en',
      'translator': 'Saheeh International',
      'fileSize': 1245184,
    },
  ],
});

void main() {
  late Directory tempDir;
  late AppDependencies deps;
  late Future<http.StreamedResponse> Function(
    http.BaseRequest request,
    http.ByteStream bodyStream,
  )
  streamHandler;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_managers_test_');
    streamHandler = (request, _) async {
      final bytes = utf8.encode(_sampleCatalogJson());
      return http.StreamedResponse(
        Stream<List<int>>.value(bytes),
        200,
        contentLength: bytes.length,
        request: request,
      );
    };
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient.streaming(
        (request, bodyStream) => streamHandler(request, bodyStream),
      ),
      audioPlayer: _NoopAudioPlayer(),
    );
  });

  tearDown(() {
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildTestApp(Widget screen, {bool wrapWithPushRoute = false}) {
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
                            MaterialPageRoute<void>(builder: (_) => screen),
                          ),
                          child: const Text('Open Manager'),
                        ),
                      ),
                    ),
                  )
                : screen,
          );
        },
      ),
    );
  }

  void seedTimingDb(Qari qari) {
    final dbPath = deps.fileManager.getGaplessTimingDbPath(
      qari.db ?? qari.path,
    );
    File(dbPath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(List<int>.filled(64, 1));
  }

  testWidgets(
    'Shared components, fonts, theme toggle persistence, and back navigation work on both screens',
    (tester) async {
      deps.settingsStore.setUiThemeMode(UiThemeMode.light);
      deps.settingsStore.setAppLocaleCode('en');

      // Audio Manager
      await tester.pumpWidget(
        buildTestApp(const AudioManagerScreen(), wrapWithPushRoute: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Manager'));
      await tester.pumpAndSettle();

      expect(find.byType(ManagerTopBar), findsOneWidget);
      expect(find.byType(ManagerAuroraSummaryCard), findsOneWidget);
      expect(find.byType(ManagerSearchFilterStrip), findsOneWidget);
      expect(find.byType(ManagerListCard), findsWidgets);

      final audioTitle = tester.widget<Text>(find.text('Audio Manager'));
      expect(audioTitle.style?.fontFamily, QuranTheme.displayFontFamily);

      final badgeText = tester.widget<Text>(find.text('01'));
      expect(badgeText.style?.fontFamily, QuranTheme.displayFontFamily);

      final arabicSub = tester.widget<Text>(find.text('سورة الفَاتِحَةِ'));
      expect(arabicSub.style?.fontFamily, QuranTheme.arabicUiFontFamily);
      expect(arabicSub.textDirection, TextDirection.rtl);

      final lightAudioScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).last,
      );
      expect(lightAudioScaffold.backgroundColor, const Color(0xFFF5F7F8));

      await tester.tap(find.byKey(const ValueKey('audio_manager_theme_toggle')));
      await tester.pumpAndSettle();
      expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.dark);

      final darkAudioScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).last,
      );
      expect(darkAudioScaffold.backgroundColor, const Color(0xFF090D10));

      var reloaded = SettingsStore(deps.fileManager);
      expect(reloaded.settings.uiThemeMode, UiThemeMode.dark);
      reloaded.dispose();

      await tester.tap(find.byKey(const ValueKey('audio_manager_back')));
      await tester.pumpAndSettle();
      expect(find.text('Open Manager'), findsOneWidget);

      // Translation Manager
      await tester.pumpWidget(
        buildTestApp(const TranslationManagerScreen(), wrapWithPushRoute: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Manager'));
      await tester.pumpAndSettle();

      expect(find.byType(ManagerTopBar), findsOneWidget);
      expect(find.byType(ManagerAuroraSummaryCard), findsOneWidget);
      expect(find.byType(ManagerSearchFilterStrip), findsOneWidget);
      expect(find.byType(ManagerListCard), findsNWidgets(3));

      final transTitle = tester.widget<Text>(find.text('Translation Manager'));
      expect(transTitle.style?.fontFamily, QuranTheme.displayFontFamily);

      final darkTransScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).last,
      );
      expect(darkTransScaffold.backgroundColor, const Color(0xFF090D10));

      await tester.tap(
        find.byKey(const ValueKey('translation_manager_theme_toggle')),
      );
      await tester.pumpAndSettle();
      expect(deps.settingsStore.settings.uiThemeMode, UiThemeMode.light);

      final lightTransScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).last,
      );
      expect(lightTransScaffold.backgroundColor, const Color(0xFFF5F7F8));

      reloaded = SettingsStore(deps.fileManager);
      expect(reloaded.settings.uiThemeMode, UiThemeMode.light);
      reloaded.dispose();

      await tester.tap(find.byKey(const ValueKey('translation_manager_back')));
      await tester.pumpAndSettle();
      expect(find.text('Open Manager'), findsOneWidget);
    },
  );

  testWidgets(
    'AudioManagerScreen supports reciter selection, search, filters, streaming download, and delete',
    (tester) async {
      deps.settingsStore.setUiThemeMode(UiThemeMode.light);
      deps.settingsStore.setAppLocaleCode('en');

      final defaultQari = DefaultQariCatalog.byId(0);
      seedTimingDb(defaultQari);

      StreamController<List<int>>? audioStream;
      streamHandler = (request, _) async {
        audioStream = StreamController<List<int>>();
        return http.StreamedResponse(
          audioStream!.stream,
          200,
          contentLength: 100,
          request: request,
        );
      };

      await tester.pumpWidget(buildTestApp(const AudioManagerScreen()));
      await tester.pumpAndSettle();

      // Summary card displays active reciter and 0 saved
      expect(find.text('Minshawi Murattal'), findsOneWidget);
      expect(find.text('GAPLESS'), findsOneWidget);
      expect(find.textContaining('0 of 114 Surahs saved'), findsOneWidget);

      // Search: transliteration without diacritics
      await tester.enterText(
        find.byKey(const ValueKey('audio_search_field')),
        'fatiha',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('audio_surah_card_2')), findsNothing);

      // Search: number formats ("2", "02", "٢")
      for (final q in ['2', '02', '٢']) {
        await tester.enterText(
          find.byKey(const ValueKey('audio_search_field')),
          q,
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('audio_surah_card_2')), findsOneWidget);
        expect(find.byKey(const ValueKey('audio_surah_card_1')), findsNothing);
      }

      // Search: Arabic without tashkeel
      await tester.enterText(
        find.byKey(const ValueKey('audio_search_field')),
        'البقرة',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_2')), findsOneWidget);

      // Clear search button
      await tester.tap(find.byKey(const ValueKey('audio_search_clear')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_1')), findsOneWidget);

      // Downloaded filter shows empty state -> Reset Filters restores list
      await tester.tap(find.byKey(const ValueKey('audio_filter_downloaded')));
      await tester.pumpAndSettle();
      expect(find.text('No matching Surahs'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('audio_reset_filters')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_1')), findsOneWidget);

      // Real streaming download flow for Surah 1
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('audio_download_1')));
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump();
      expect(find.byKey(const ValueKey('audio_progress_1')), findsOneWidget);

      // Emit 50 of 100 bytes -> percentage pill updates (~58%)
      await tester.runAsync(() async {
        audioStream!.add(List<int>.filled(50, 7));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      });
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('audio_progress_1')),
          matching: find.textContaining('%'),
        ),
        findsOneWidget,
      );

      // Finish stream -> Saved pill + solid #10B981 badge + 1 of 114 saved
      final savedPath = deps.fileManager.getGaplessSuraAudioPath(
        defaultQari.path,
        1,
      );
      await tester.runAsync(() async {
        audioStream!.add(List<int>.filled(50, 8));
        await audioStream!.close();
        final deadline = DateTime.now().add(const Duration(seconds: 2));
        while (!File(savedPath).existsSync() &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();

      expect(File(savedPath).existsSync(), isTrue);
      expect(find.byKey(const ValueKey('audio_saved_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('audio_delete_1')), findsOneWidget);
      expect(find.textContaining('1 of 114 Surahs saved'), findsOneWidget);

      final badgeBox = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('audio_badge_1')),
      );
      expect(
        (badgeBox.decoration as BoxDecoration).color,
        const Color(0xFF10B981),
      );

      // Pending filter excludes downloaded Surah 1
      await tester.tap(find.byKey(const ValueKey('audio_filter_pending')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_1')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('audio_filter_downloaded')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('audio_surah_card_1')), findsOneWidget);

      // Delete removes audio file and resets count
      await tester.tap(find.byKey(const ValueKey('audio_delete_1')));
      await tester.pumpAndSettle();
      expect(File(savedPath).existsSync(), isFalse);
      expect(find.textContaining('0 of 114 Surahs saved'), findsOneWidget);

      // Switch reciter to a gapped Qari via modal
      await tester.tap(find.byKey(const ValueKey('audio_filter_all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('audio_select_reciter_cta')));
      await tester.pumpAndSettle();

      final gappedQari = DefaultQariCatalog.qaris.firstWhere(
        (q) => !q.isGapless,
      );
      final qariOption = find.byKey(ValueKey('qari_option_${gappedQari.id}'));
      await tester.scrollUntilVisible(
        qariOption,
        160,
        scrollable: find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(qariOption);
      await tester.pumpAndSettle();
      await tester.tap(qariOption);
      await tester.pumpAndSettle();

      expect(deps.settingsStore.settings.selectedQariId, gappedQari.id);
      expect(find.text(gappedQari.name), findsOneWidget);
      expect(find.text('AYAH-BY-AYAH'), findsOneWidget);

      // Drain toast timer cleanly
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'TranslationManagerScreen handles auto-fetch, refresh, search, filters, streaming download, toggle, reorder, delete, and retry',
    (tester) async {
      deps.settingsStore.setUiThemeMode(UiThemeMode.light);
      deps.settingsStore.setAppLocaleCode('en');

      var catalogHits = 0;
      StreamController<List<int>>? dbStream;
      streamHandler = (request, _) async {
        if (request.url.path.contains('translations.php')) {
          catalogHits++;
          final bytes = utf8.encode(_sampleCatalogJson());
          return http.StreamedResponse(
            Stream<List<int>>.value(bytes),
            200,
            contentLength: bytes.length,
            request: request,
          );
        }
        dbStream = StreamController<List<int>>();
        return http.StreamedResponse(
          dbStream!.stream,
          200,
          contentLength: 100,
          request: request,
        );
      };

      await tester.pumpWidget(buildTestApp(const TranslationManagerScreen()));
      await tester.pumpAndSettle();

      expect(catalogHits, 1);
      expect(find.text('0 Active Translations'), findsOneWidget);
      expect(find.text('0 downloaded for offline reading'), findsOneWidget);

      // Refresh re-fetches catalog
      await tester.tap(find.byKey(const ValueKey('translation_manager_refresh')));
      await tester.pumpAndSettle();
      expect(catalogHits, 2);

      // Dynamic filter pills
      expect(find.byKey(const ValueKey('translation_filter_all')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('translation_filter_downloaded')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('translation_filter_AM')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_filter_AR')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_filter_EN')), findsOneWidget);

      // Search filtering
      await tester.enterText(
        find.byKey(const ValueKey('translation_search_field')),
        'Ibn Kathir',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('translation_card_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_1')), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('translation_search_field')),
        'am',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('translation_card_1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('translation_search_clear')));
      await tester.pumpAndSettle();

      // View Saved / Showing Saved toggle -> empty state -> Reset Filters
      await tester.tap(find.byKey(const ValueKey('translation_view_saved_cta')));
      await tester.pumpAndSettle();
      expect(find.text('Showing Saved'), findsOneWidget);
      expect(find.text('No matching translations'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('translation_reset_filters')));
      await tester.pumpAndSettle();
      expect(find.text('View Saved'), findsOneWidget);

      // Streaming download for translation #1
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('translation_download_1')));
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump();
      expect(
        find.byKey(const ValueKey('translation_progress_1')),
        findsOneWidget,
      );

      await tester.runAsync(() async {
        dbStream!.add(List<int>.filled(45, 3));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      });
      await tester.pump();
      expect(find.text('45%'), findsOneWidget);

      await tester.runAsync(() async {
        dbStream!.add(List<int>.filled(55, 4));
        await dbStream!.close();
        final deadline = DateTime.now().add(const Duration(seconds: 2));
        while (deps.translationsStore.isDownloading(1) &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pumpAndSettle();

      expect(find.text('1 Active Translation'), findsOneWidget);
      expect(find.text('1 downloaded for offline reading'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('translation_toggle_1')),
          matching: find.text('Active'),
        ),
        findsOneWidget,
      );
      final badgeBox = tester.widget<AnimatedContainer>(
        find.byKey(const ValueKey('translation_badge_1')),
      );
      expect(
        (badgeBox.decoration as BoxDecoration).color,
        const Color(0xFF10B981),
      );
      expect(
        deps.settingsStore.settings.activeTranslationFileNames,
        ['quran.am.sadiq.db'],
      );

      // Toggle Active -> Enable -> Active persists
      await tester.tap(find.byKey(const ValueKey('translation_toggle_1')));
      await tester.pumpAndSettle();
      expect(find.text('0 Active Translations'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('translation_toggle_1')),
          matching: find.text('Enable'),
        ),
        findsOneWidget,
      );
      expect(deps.settingsStore.settings.activeTranslationFileNames, isEmpty);

      await tester.tap(find.byKey(const ValueKey('translation_toggle_1')));
      await tester.pumpAndSettle();
      expect(find.text('1 Active Translation'), findsOneWidget);
      expect(
        deps.settingsStore.settings.activeTranslationFileNames,
        ['quran.am.sadiq.db'],
      );

      // Seed a second translation DB to test reorder controls
      final secondPath = deps.fileManager.getTranslationDatabasePath(
        'quran.ar.ibnkathir.db',
      );
      File(secondPath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(List<int>.filled(100, 9));
      deps.settingsStore.setActiveTranslations([
        'quran.am.sadiq.db',
        'quran.ar.ibnkathir.db',
      ]);
      deps.translationsStore.syncInstalledStatus();
      await tester.pumpAndSettle();

      expect(find.text('2 Active Translations'), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_move_down_1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('translation_move_down_1')));
      await tester.pumpAndSettle();
      expect(
        deps.settingsStore.settings.activeTranslationFileNames,
        ['quran.ar.ibnkathir.db', 'quran.am.sadiq.db'],
      );

      // Delete removes DB file from disk and deactivates
      final firstPath = deps.fileManager.getTranslationDatabasePath(
        'quran.am.sadiq.db',
      );
      expect(File(firstPath).existsSync(), isTrue);
      await tester.tap(find.byKey(const ValueKey('translation_delete_1')));
      await tester.pumpAndSettle();
      expect(File(firstPath).existsSync(), isFalse);
      expect(find.text('1 Active Translation'), findsOneWidget);
      expect(
        deps.settingsStore.settings.activeTranslationFileNames,
        ['quran.ar.ibnkathir.db'],
      );

      // Drain toast timer cleanly
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'TranslationManagerScreen displays error card and recovers on Retry',
    (tester) async {
      var fail = true;
      streamHandler = (request, _) async {
        if (fail) {
          return http.StreamedResponse(
            const Stream<List<int>>.empty(),
            500,
            request: request,
          );
        }
        final bytes = utf8.encode(_sampleCatalogJson());
        return http.StreamedResponse(
          Stream<List<int>>.value(bytes),
          200,
          contentLength: bytes.length,
          request: request,
        );
      };

      await tester.pumpWidget(buildTestApp(const TranslationManagerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(ManagerListCard), findsNothing);

      fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byType(ManagerListCard), findsNWidgets(3));
    },
  );

  testWidgets(
    'TranslationManagerScreen resets selected language filter to All when language disappears on refresh and does not re-apply it when it returns',
    (tester) async {
      var includeAmharic = true;
      streamHandler = (request, _) async {
        final decoded =
            jsonDecode(_sampleCatalogJson()) as Map<String, dynamic>;
        final data = (decoded['data'] as List).where((item) {
          if (includeAmharic) return true;
          return (item as Map<String, dynamic>)['languageCode'] != 'am';
        }).toList();
        final bytes = utf8.encode(jsonEncode({'data': data}));
        return http.StreamedResponse(
          Stream<List<int>>.value(bytes),
          200,
          contentLength: bytes.length,
          request: request,
        );
      };

      await tester.pumpWidget(buildTestApp(const TranslationManagerScreen()));
      await tester.pumpAndSettle();

      // Select AM filter
      await tester.tap(find.byKey(const ValueKey('translation_filter_AM')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('translation_card_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_2')), findsNothing);

      // Refresh catalog without AM -> falls back and resets to All
      includeAmharic = false;
      await tester.tap(find.byKey(const ValueKey('translation_manager_refresh')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('translation_filter_AM')), findsNothing);
      expect(find.byKey(const ValueKey('translation_card_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_3')), findsOneWidget);

      // Refresh again with AM restored -> stays on All instead of silently re-applying AM
      includeAmharic = true;
      await tester.tap(find.byKey(const ValueKey('translation_manager_refresh')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('translation_filter_AM')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('translation_card_3')), findsOneWidget);

      // Drain toast timer cleanly
      await tester.pump(const Duration(seconds: 3));
    },
  );

  for (final size in const [Size(390, 844), Size(768, 1024)]) {
    for (final uiMode in const [UiThemeMode.light, UiThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets(
          'Responsive layout matrix AudioManagerScreen ${size.width.toInt()}x${size.height.toInt()} ${uiMode.id} ${locale.languageCode}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            deps.settingsStore.setUiThemeMode(uiMode);
            deps.settingsStore.setAppLocaleCode(locale.languageCode);

            await tester.pumpWidget(buildTestApp(const AudioManagerScreen()));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            final card1 = tester.getRect(
              find.byKey(const ValueKey('audio_surah_card_1')),
            );
            final card2 = tester.getRect(
              find.byKey(const ValueKey('audio_surah_card_2')),
            );

            if (size.width < 768) {
              expect(card1.left, closeTo(card2.left, 0.5));
              expect(card2.top, greaterThan(card1.bottom - 1));
            } else {
              expect(card1.top, closeTo(card2.top, 0.5));
              if (locale.languageCode == 'en') {
                expect(card2.left, greaterThan(card1.right));
              } else {
                expect(card1.left, greaterThan(card2.right));
              }
            }

            for (final k in const [
              'audio_manager_back',
              'audio_manager_theme_toggle',
              'audio_select_reciter_cta',
              'audio_download_1',
              'audio_filter_all',
              'audio_filter_downloaded',
              'audio_filter_pending',
            ]) {
              final sz = tester.getSize(find.byKey(ValueKey(k)));
              expect(sz.width, greaterThanOrEqualTo(40), reason: '$k width');
              expect(sz.height, greaterThanOrEqualTo(40), reason: '$k height');
            }

            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'Responsive layout matrix TranslationManagerScreen ${size.width.toInt()}x${size.height.toInt()} ${uiMode.id} ${locale.languageCode}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            deps.settingsStore.setUiThemeMode(uiMode);
            deps.settingsStore.setAppLocaleCode(locale.languageCode);

            await tester.pumpWidget(
              buildTestApp(const TranslationManagerScreen()),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            final card1 = tester.getRect(
              find.byKey(const ValueKey('translation_card_1')),
            );
            final card2 = tester.getRect(
              find.byKey(const ValueKey('translation_card_2')),
            );

            if (size.width < 768) {
              expect(card1.left, closeTo(card2.left, 0.5));
              expect(card2.top, greaterThan(card1.bottom - 1));
            } else {
              expect(card1.top, closeTo(card2.top, 0.5));
              if (locale.languageCode == 'en') {
                expect(card2.left, greaterThan(card1.right));
              } else {
                expect(card1.left, greaterThan(card2.right));
              }
            }

            for (final k in const [
              'translation_manager_back',
              'translation_manager_refresh',
              'translation_manager_theme_toggle',
              'translation_view_saved_cta',
              'translation_download_1',
              'translation_filter_all',
              'translation_filter_downloaded',
            ]) {
              final sz = tester.getSize(find.byKey(ValueKey(k)));
              expect(sz.width, greaterThanOrEqualTo(40), reason: '$k width');
              expect(sz.height, greaterThanOrEqualTo(40), reason: '$k height');
            }

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
