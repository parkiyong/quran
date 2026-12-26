import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

abstract class AudioPlayerAdapter {
  Future<void> play({
    required String fileOrUrl,
    int startPositionMs = 0,
    double speed = 1.0,
    void Function()? onCompletion,
    void Function(String error)? onError,
  });

  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seekTo(int positionMs);
  Future<void> setPlaybackSpeed(double speed);
  Future<int> getCurrentPositionMs();
  Future<int?> getDurationMs();
  bool get isPlaying;
  Future<void> dispose();
}

class AudioplayersAdapter implements AudioPlayerAdapter {
  AudioplayersAdapter() {
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      final cb = _onCompletion;
      _isPlaying = false;
      cb?.call();
    });
  }

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  void Function()? _onCompletion;
  bool _isPlaying = false;
  int _playToken = 0;

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> play({
    required String fileOrUrl,
    int startPositionMs = 0,
    double speed = 1.0,
    void Function()? onCompletion,
    void Function(String error)? onError,
  }) async {
    final token = ++_playToken;
    _onCompletion = null;
    try {
      await _player.stop();
      if (token != _playToken) return;
      final source = fileOrUrl.startsWith('http://') ||
              fileOrUrl.startsWith('https://')
          ? UrlSource(fileOrUrl)
          : DeviceFileSource(fileOrUrl);
      _onCompletion = onCompletion;
      await _player.play(
        source,
        position: startPositionMs > 0
            ? Duration(milliseconds: startPositionMs)
            : null,
      );
      if (token != _playToken) return;
      if (speed != 1.0) {
        await _player.setPlaybackRate(speed);
      }
      if (token != _playToken) return;
      _isPlaying = true;
    } catch (e) {
      if (token != _playToken) return;
      _onCompletion = null;
      _isPlaying = false;
      onError?.call(e.toString());
    }
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _isPlaying = false;
  }

  @override
  Future<void> resume() async {
    await _player.resume();
    _isPlaying = true;
  }

  @override
  Future<void> stop() async {
    _playToken++;
    _onCompletion = null;
    await _player.stop();
    _isPlaying = false;
  }

  @override
  Future<void> seekTo(int positionMs) =>
      _player.seek(Duration(milliseconds: positionMs));

  @override
  Future<void> setPlaybackSpeed(double speed) => _player.setPlaybackRate(speed);

  @override
  Future<int> getCurrentPositionMs() async {
    final pos = await _player.getCurrentPosition();
    return pos?.inMilliseconds ?? 0;
  }

  @override
  Future<int?> getDurationMs() async {
    final dur = await _player.getDuration();
    return dur?.inMilliseconds;
  }

  @override
  Future<void> dispose() async {
    _playToken++;
    _onCompletion = null;
    await _stateSub?.cancel();
    await _completeSub?.cancel();
    await _player.dispose();
  }
}
