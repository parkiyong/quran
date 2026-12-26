import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/ui/app_scope.dart';
import 'package:quran/ui/dataprompt/quran_data_screen.dart';
import 'package:quran/ui/home/quran_home_screen.dart';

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

Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  late Directory tempDir;
  late AppDependencies deps;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_widget_test_');
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient((_) async => http.Response('{"data":[]}', 200)),
      audioPlayer: _NoopAudioPlayer(),
    );
  });

  tearDown(() {
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('QuranApp switches between English LTR and Arabic RTL live',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    await tester.pumpWidget(QuranApp(deps: deps));
    await tester.pumpAndSettle();

    expect(find.byType(QuranDataScreen), findsOneWidget);
    expect(find.text('Download Mushaf Data'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(QuranDataScreen))),
      TextDirection.ltr,
    );

    deps.settingsStore.setAppLocaleCode('ar');
    await tester.pumpAndSettle();

    expect(find.text('تنزيل بيانات المصحف'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(QuranDataScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets('QuranHomeScreen renders Surahs, Juz, and Saved tabs in Arabic RTL',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('ar');
    await tester.pumpWidget(
      AppScope(
        deps: deps,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuranHomeScreen(
            onOpenPage: (_, _) {},
            onOpenSearch: () {},
            onOpenMushafSelector: () {},
            onOpenTranslationsManager: () {},
            onOpenAudioManager: () {},
            onOpenSettings: () {},
          ),
        ),
      ),
    );
    await _pumpHome(tester);

    expect(find.text('القرآن الكريم'), findsOneWidget);
    expect(find.text('السور'), findsOneWidget);
    expect(find.text('الأجزاء'), findsOneWidget);
    expect(find.text('العلامات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(QuranHomeScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets('QuranHomeScreen Saved tab renders tags without InputChip assertion error',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    deps.bookmarksStore.addTag('Favorites');
    await tester.pumpWidget(
      AppScope(
        deps: deps,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuranHomeScreen(
            onOpenPage: (_, _) {},
            onOpenSearch: () {},
            onOpenMushafSelector: () {},
            onOpenTranslationsManager: () {},
            onOpenAudioManager: () {},
            onOpenSettings: () {},
          ),
        ),
      ),
    );
    await _pumpHome(tester);

    await tester.tap(find.byKey(const ValueKey('home_tab_saved')));
    await _pumpHome(tester);

    expect(find.text('Favorites'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'QuranDataScreen -> M3E Mushaf edition sheet selecting ready mushaf navigates to QuranHomeScreen',
      (tester) async {
    deps.settingsStore.setAppLocaleCode('en');
    // Prepare Warsh bundle on disk so it is already ready.
    final warshProvider = PageProviderRegistry.getProvider(MushafType.warsh);
    for (final page in [
      warshProvider.dataSource.pagesToSkip + 1,
      (warshProvider.dataSource.pagesToSkip + 1 + warshProvider.dataSource.numberOfPages) ~/ 2,
      warshProvider.dataSource.numberOfPages,
    ]) {
      final path = deps.fileManager.resolvePageImagePath(warshProvider, page);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3, 4]);
    }
    final ayahDb = File(deps.fileManager.getAyahInfoDatabasePath(warshProvider));
    ayahDb
      ..createSync(recursive: true)
      ..writeAsBytesSync(List<int>.filled(2048, 1));
    deps.fileManager.markMushafImagesComplete(warshProvider);

    await tester.pumpWidget(QuranApp(deps: deps));
    await tester.pumpAndSettle();

    expect(find.byType(QuranDataScreen), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mushaf_edition_sheet')), findsOneWidget);

    await tester.tap(find.text(MushafType.warsh.defaultTitle));
    await _pumpHome(tester);
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(QuranHomeScreen), findsOneWidget);
    expect(find.byType(QuranDataScreen), findsNothing);
  });

  testWidgets('QuranApp sets dark status bar icons in Light mode and light icons in Dark mode',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    deps.settingsStore.setUiThemeMode(UiThemeMode.light);
    await tester.pumpWidget(QuranApp(deps: deps));
    await tester.pumpAndSettle();

    final lightRegion = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(lightRegion.value.statusBarIconBrightness, Brightness.dark);
    expect(lightRegion.value.statusBarBrightness, Brightness.light);

    deps.settingsStore.setUiThemeMode(UiThemeMode.dark);
    await tester.pumpAndSettle();

    final darkRegion = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(darkRegion.value.statusBarIconBrightness, Brightness.light);
    expect(darkRegion.value.statusBarBrightness, Brightness.dark);
  });
}
