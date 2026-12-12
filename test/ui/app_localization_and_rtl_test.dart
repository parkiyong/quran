import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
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

  testWidgets('QuranHomeScreen renders Surahs, Juz, and Bookmarks tabs in Arabic RTL',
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
    await tester.pumpAndSettle();

    expect(find.text('القرآن الكريم'), findsOneWidget);
    expect(find.text('السور'), findsOneWidget);
    expect(find.text('الأجزاء'), findsOneWidget);
    expect(find.text('العلامات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(QuranHomeScreen))),
      TextDirection.rtl,
    );
  });
}
