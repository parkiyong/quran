import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/data/quran_data_sources.dart';
import 'package:quran/core/data/quran_info.dart';
import 'package:quran/core/models/quran_models.dart';
import 'package:quran/data/audio/audio_player_adapter.dart';
import 'package:quran/data/download/quran_download_manager.dart';
import 'package:quran/data/storage/quran_file_manager.dart';
import 'package:quran/state/audio_controller.dart';
import 'package:quran/state/settings_store.dart';

class _FakeAudioPlayer implements AudioPlayerAdapter {
  String? lastSource;
  int lastStartMs = 0;
  double lastSpeed = 1.0;
  bool playing = false;
  int positionMs = 0;
  void Function()? _onCompletion;

  @override
  bool get isPlaying => playing;

  @override
  Future<void> play({
    required String fileOrUrl,
    int startPositionMs = 0,
    double speed = 1.0,
    void Function()? onCompletion,
    void Function(String error)? onError,
  }) async {
    lastSource = fileOrUrl;
    lastStartMs = startPositionMs;
    lastSpeed = speed;
    playing = true;
    _onCompletion = onCompletion;
  }

  void triggerComplete() {
    playing = false;
    _onCompletion?.call();
  }

  @override
  Future<void> pause() async => playing = false;

  @override
  Future<void> resume() async => playing = true;

  @override
  Future<void> stop() async {
    playing = false;
    _onCompletion = null;
  }

  @override
  Future<void> seekTo(int positionMs) async => this.positionMs = positionMs;

  @override
  Future<void> setPlaybackSpeed(double speed) async => lastSpeed = speed;

  @override
  Future<int> getCurrentPositionMs() async => positionMs;

  @override
  Future<void> dispose() async => playing = false;
}

void main() {
  late Directory tempDir;
  late _FakeAudioPlayer fakePlayer;
  late AudioController controller;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('quran_audio_test_');
    final fm = QuranFileManager(rootDirectoryPath: tempDir.path);
    final httpClient = MockClient((_) async => http.Response('', 404));
    final dm = QuranDownloadManager(httpClient: httpClient, fileManager: fm);
    final settings = SettingsStore(fm);
    fakePlayer = _FakeAudioPlayer();
    controller = AudioController(
      fileManager: fm,
      downloadManager: dm,
      settingsStore: settings,
      quranInfo: QuranInfo(MadaniDataSource()),
      player: fakePlayer,
    );
  });

  tearDown(() {
    controller.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('gapped playback advances through verse range and repeats verse when configured', () async {
    final gappedQari = DefaultQariCatalog.qaris.firstWhere((q) => !q.isGapless);
    await controller.selectQari(gappedQari);
    controller.cycleVerseRepeat(); // 1x repeat

    await controller.playFrom(const SuraAyah(1, 1), end: const SuraAyah(1, 2));
    expect(controller.state.phase, PlaybackPhase.playing);
    expect(controller.state.currentVerse, const SuraAyah(1, 1));
    expect(fakePlayer.lastSource, endsWith('001001.mp3'));

    fakePlayer.triggerComplete();
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.currentVerse, const SuraAyah(1, 1));

    fakePlayer.triggerComplete();
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.currentVerse, const SuraAyah(1, 2));
    expect(fakePlayer.lastSource, endsWith('001002.mp3'));
  });

  test('togglePlayPause, nextAyah, previousAyah, and cyclePlaybackSpeed update state', () async {
    final gappedQari = DefaultQariCatalog.qaris.firstWhere((q) => !q.isGapless);
    await controller.selectQari(gappedQari);

    await controller.playFrom(const SuraAyah(1, 2), end: const SuraAyah(1, 7));
    expect(controller.state.phase, PlaybackPhase.playing);

    await controller.togglePlayPause();
    expect(controller.state.phase, PlaybackPhase.paused);

    await controller.togglePlayPause();
    expect(controller.state.phase, PlaybackPhase.playing);

    await controller.nextAyah();
    expect(controller.state.currentVerse, const SuraAyah(1, 3));

    await controller.previousAyah();
    expect(controller.state.currentVerse, const SuraAyah(1, 2));

    await controller.cyclePlaybackSpeed();
    expect(controller.state.playbackSpeed, 1.25);
    expect(fakePlayer.lastSpeed, 1.25);

    await controller.stop();
    expect(controller.state.phase, PlaybackPhase.idle);
    expect(controller.state.currentVerse, isNull);
  });
}
