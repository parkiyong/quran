import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/data/download/quran_download_manager.dart';
import 'package:quran/l10n/generated/app_localizations.dart';
import 'package:quran/ui/app_scope.dart';
import 'package:quran/ui/dataprompt/quran_data_screen.dart';
import 'package:quran/ui/home/home_widgets.dart';
import 'package:quran/ui/m3e/m3e_primitives.dart';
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

List<int> _makeZip(String entryName, List<int> bytes) {
  final archive = Archive()
    ..addFile(ArchiveFile(entryName, bytes.length, bytes));
  return ZipEncoder().encode(archive);
}

void main() {
  late Directory tempDir;
  late AppDependencies deps;
  late Future<http.StreamedResponse> Function(http.BaseRequest request)
      httpHandler;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_data_screen_test_');
    httpHandler = (_) async => http.StreamedResponse(
          Stream.value(Uint8List(0)),
          500,
          contentLength: 0,
        );
    deps = AppDependencies(
      rootDirectoryPath: tempDir.path,
      httpClient: MockClient.streaming((request, _) => httpHandler(request)),
      audioPlayer: _NoopAudioPlayer(),
    );
  });

  tearDown(() {
    deps.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildApp({
    MushafType mushafType = MushafType.madani,
    VoidCallback? onBundleReady,
    UiThemeMode uiMode = UiThemeMode.dark,
    Locale locale = const Locale('en'),
  }) {
    deps.settingsStore.setUiThemeMode(uiMode);
    deps.settingsStore.setAppLocaleCode(locale.languageCode);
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
          final loc = deps.settingsStore.settings.appLocaleCode;
          return MaterialApp(
            theme: QuranTheme.light,
            darkTheme: QuranTheme.dark,
            themeMode: mode,
            locale: loc != null ? Locale(loc) : null,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: QuranDataScreen(
              mushafType: mushafType,
              onBundleReady: onBundleReady ?? () {},
            ),
          );
        },
      ),
    );
  }

  testWidgets('Ready state renders M3E card, Cookie-8 emblem, 3-row checklist, and CTAs',
      (tester) async {
    await tester.pumpWidget(buildApp(uiMode: UiThemeMode.dark));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFF090D10));

    final card = tester.widget<Container>(
      find.byKey(const ValueKey('download_mushaf_card')),
    );
    final decoration = card.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFF12181E));
    expect(decoration.borderRadius, BorderRadius.circular(32));

    expect(find.byKey(const ValueKey('download_emblem')), findsOneWidget);
    expect(find.byType(BookOpenIcon), findsOneWidget);
    expect(find.byKey(const ValueKey('download_edition_pill')), findsOneWidget);
    expect(find.text('Madani (1405H)'), findsOneWidget);
    expect(find.text('High-Res Page Images'), findsOneWidget);
    expect(find.text('604 pages • 52.0 MB'), findsOneWidget);
    expect(find.text('Ayah Coordinates'), findsOneWidget);
    expect(find.text('Touch & audio sync • 4.9 MB'), findsOneWidget);
    expect(find.text('Arabic Text Database'), findsOneWidget);
    expect(find.text('Offline search & copy • 3.6 MB'), findsOneWidget);

    // 2dp gaps between segmented rows.
    final r0 = tester.getRect(find.byKey(const ValueKey('download_step_images')));
    final r1 = tester.getRect(find.byKey(const ValueKey('download_step_ayahInfo')));
    final r2 = tester.getRect(find.byKey(const ValueKey('download_step_arabicDb')));
    expect(r1.top - r0.bottom, closeTo(2.0, 0.5));
    expect(r2.top - r1.bottom, closeTo(2.0, 0.5));

    // Primary pill CTA & Change Mushaf.
    final ctaRect = tester.getRect(find.byKey(const ValueKey('download_primary_cta')));
    expect(ctaRect.height, inInclusiveRange(48.0, 52.0));
    expect(find.text('Download Now • 60.5 MB'), findsOneWidget);
    expect(find.byKey(const ValueKey('download_change_mushaf_button')), findsOneWidget);

    // Light mode surface colors.
    deps.settingsStore.setUiThemeMode(UiThemeMode.light);
    await tester.pumpAndSettle();
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, const Color(0xFFF5F7F8));
    final lightCard = tester.widget<Container>(
      find.byKey(const ValueKey('download_mushaf_card')),
    );
    expect((lightCard.decoration as BoxDecoration).color, const Color(0xFFFFFFFF));
  });

  testWidgets('Edition sheet switches Mushaf and navigates when selecting ready Mushaf',
      (tester) async {
    var readyCalls = 0;
    await tester.pumpWidget(buildApp(onBundleReady: () => readyCalls++));
    await tester.pumpAndSettle();

    // Open via edition pill and select IndoPak / Naskh (15-line).
    await tester.tap(find.byKey(const ValueKey('download_edition_pill')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mushaf_edition_sheet')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mushaf_edition_option_naskh')));
    await tester.pumpAndSettle();
    expect(find.text('IndoPak / Naskh (15-line)'), findsOneWidget);
    expect(find.text('610 pages • 63.6 MB'), findsOneWidget);
    expect(find.text('Download Now • 72.0 MB'), findsOneWidget);
    expect(readyCalls, 0);

    // Seed Warsh bundle as ready on disk, open via Change Mushaf button, select Warsh.
    final warsh = PageProviderRegistry.getProvider(MushafType.warsh);
    deps.fileManager.markMushafImagesComplete(warsh);
    File(deps.fileManager.getAyahInfoDatabasePath(warsh))
      ..createSync(recursive: true)
      ..writeAsBytesSync(List<int>.filled(2048, 1));

    await tester.tap(find.byKey(const ValueKey('download_change_mushaf_button')));
    await tester.pumpAndSettle();
    expect(find.text('Downloaded'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mushaf_edition_option_warsh')));
    await tester.pumpAndSettle();
    expect(readyCalls, 1);
  });

  testWidgets(
      'Downloading state tracks exact fraction at 0.1 MB / 60.5 MB, pauses, resumes, and cancels',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = StreamController<List<int>>();
    const totalBytes = 63438848; // 60.5 MB
    const firstChunk = 104858; // ~0.1 MB

    httpHandler = (request) async => http.StreamedResponse(
          controller.stream,
          200,
          contentLength: totalBytes,
        );

    await tester.pumpWidget(buildApp(uiMode: UiThemeMode.dark));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('download_primary_cta')));
    await tester.pump();
    controller.add(List<int>.filled(firstChunk, 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final wavy = tester.widget<WavyProgressIndicator>(
      find.byKey(const ValueKey('download_wavy_progress')),
    );
    expect(wavy.progress, closeTo(firstChunk / totalBytes, 1e-6));
    expect(wavy.progress, lessThan(0.002));
    expect(wavy.isPlaying, isTrue);
    expect(wavy.isLoading, isFalse);
    expect(wavy.trackColor, const Color(0x1AFFFFFF));

    expect(find.text('Downloading Madani (1405H) Page Images...'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0.1 MB / 60.5 MB'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Queued'), findsNWidgets(2));

    // Connected action pair gap is 2dp.
    final pauseRect = tester.getRect(
      find.byKey(const ValueKey('download_pause_resume_button')),
    );
    final cancelRect = tester.getRect(
      find.byKey(const ValueKey('download_cancel_button')),
    );
    expect(cancelRect.left - pauseRect.right, closeTo(2.0, 0.5));

    // Pause -> flattens wave and settles cleanly.
    await tester.tap(find.byKey(const ValueKey('download_pause_resume_button')));
    await tester.pumpAndSettle();
    final pausedWavy = tester.widget<WavyProgressIndicator>(
      find.byKey(const ValueKey('download_wavy_progress')),
    );
    expect(pausedWavy.isPlaying, isFalse);
    expect(find.text('Download paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);

    // Resume -> wave ripples again, and verify Light mode track color at tablet width (768x1024).
    tester.view.physicalSize = const Size(768, 1024);
    deps.settingsStore.setUiThemeMode(UiThemeMode.light);
    await tester.tap(find.byKey(const ValueKey('download_pause_resume_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    final resumedWavy = tester.widget<WavyProgressIndicator>(
      find.byKey(const ValueKey('download_wavy_progress')),
    );
    expect(resumedWavy.isPlaying, isTrue);
    expect(resumedWavy.trackColor, const Color(0xFFE2E8F0));
    expect(find.text('Pause'), findsOneWidget);

    // Cancel -> returns to Ready state cleanly.
    await tester.tap(find.byKey(const ValueKey('download_cancel_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('download_primary_cta')), findsOneWidget);
    expect(deps.downloadStore.state.phase, DownloadPhase.idle);

    await tester.runAsync(controller.close);
  });

  testWidgets('Completion state shows Mushaf Ready, checks all 3 steps, and navigates',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final madani = PageProviderRegistry.getProvider(MushafType.madani);
    final imagesZip = _makeZip('page001.png', [1, 2, 3, 4]);
    final ayahZip = _makeZip(madani.ayahInfoFileName, List<int>.filled(1500, 1));
    final arabicZip = _makeZip(madani.arabicDatabaseName, List<int>.filled(1500, 2));

    httpHandler = (request) async {
      final url = request.url.toString();
      final bytes = url == madani.zipFileUrl
          ? imagesZip
          : (url == madani.ayahInfoZipUrl ? ayahZip : arabicZip);
      return http.StreamedResponse(
        Stream.value(Uint8List.fromList(bytes)),
        200,
        contentLength: bytes.length,
      );
    };

    var startReadingCalls = 0;
    await tester.pumpWidget(buildApp(onBundleReady: () => startReadingCalls++));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('download_primary_cta')));
    await tester.pump();
    for (var i = 0; i < 200; i++) {
      final phase = deps.downloadStore.state.phase;
      if (phase == DownloadPhase.completed || phase == DownloadPhase.error) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(
      deps.downloadStore.state.phase,
      DownloadPhase.completed,
      reason: 'error=${deps.downloadStore.state.errorMessage}',
    );
    await tester.pumpAndSettle();

    expect(find.text('Mushaf Ready'), findsOneWidget);
    expect(find.byKey(const ValueKey('emblem_check_icon')), findsOneWidget);
    // 3 step checkmarks + 1 emblem checkmark = 4 check icons.
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(4));

    await tester.tap(find.byKey(const ValueKey('download_start_reading_cta')));
    await tester.pumpAndSettle();
    expect(startReadingCalls, 1);
  });

  for (final size in const [Size(390, 844), Size(768, 1024)]) {
    for (final uiMode in const [UiThemeMode.light, UiThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets(
          'Responsive layout ${size.width.toInt()}x${size.height.toInt()} ${uiMode.id} ${locale.languageCode}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(buildApp(uiMode: uiMode, locale: locale));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            expect(
              Directionality.of(tester.element(find.byType(QuranDataScreen))),
              locale.languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
            );
          },
        );
      }
    }
  }
}
