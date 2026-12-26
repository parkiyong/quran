import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/data/page_provider.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../data/audio/audio_player_adapter.dart';
import '../data/db/sura_timing_database.dart';
import '../data/download/quran_download_manager.dart';
import '../data/storage/quran_file_manager.dart';
import 'settings_store.dart';

enum PlaybackPhase { idle, loading, playing, paused, error }

class AudioPlaybackState {
  const AudioPlaybackState({
    this.phase = PlaybackPhase.idle,
    this.statusMessage,
    required this.selectedQari,
    this.currentVerse,
    this.startVerse,
    this.endVerse,
    this.playbackSpeed = 1.0,
    this.verseRepeatCount = 0,
    this.rangeRepeatCount = 0,
    this.currentPositionMs = 0,
    this.ayahProgress = 0.0,
  });

  final PlaybackPhase phase;
  final String? statusMessage;
  final Qari selectedQari;
  final SuraAyah? currentVerse;
  final SuraAyah? startVerse;
  final SuraAyah? endVerse;
  final double playbackSpeed;
  final int verseRepeatCount;
  final int rangeRepeatCount;
  final int currentPositionMs;
  final double ayahProgress;

  bool get isPlaying => phase == PlaybackPhase.playing;
  bool get isPaused => phase == PlaybackPhase.paused;
  bool get isLoading => phase == PlaybackPhase.loading;
  bool get isActive => phase != PlaybackPhase.idle;

  static const Object _unset = Object();

  AudioPlaybackState copyWith({
    PlaybackPhase? phase,
    Object? statusMessage = _unset,
    Qari? selectedQari,
    Object? currentVerse = _unset,
    Object? startVerse = _unset,
    Object? endVerse = _unset,
    double? playbackSpeed,
    int? verseRepeatCount,
    int? rangeRepeatCount,
    int? currentPositionMs,
    double? ayahProgress,
  }) {
    return AudioPlaybackState(
      phase: phase ?? this.phase,
      statusMessage: identical(statusMessage, _unset)
          ? this.statusMessage
          : statusMessage as String?,
      selectedQari: selectedQari ?? this.selectedQari,
      currentVerse: identical(currentVerse, _unset)
          ? this.currentVerse
          : currentVerse as SuraAyah?,
      startVerse: identical(startVerse, _unset)
          ? this.startVerse
          : startVerse as SuraAyah?,
      endVerse: identical(endVerse, _unset)
          ? this.endVerse
          : endVerse as SuraAyah?,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      verseRepeatCount: verseRepeatCount ?? this.verseRepeatCount,
      rangeRepeatCount: rangeRepeatCount ?? this.rangeRepeatCount,
      currentPositionMs: currentPositionMs ?? this.currentPositionMs,
      ayahProgress: ayahProgress ?? this.ayahProgress,
    );
  }
}

class AudioController extends ChangeNotifier {
  AudioController({
    required this._fileManager,
    required this._downloadManager,
    required this._settingsStore,
    QuranInfo? quranInfo,
    required this._player,
  }) : _quranInfoOverride = quranInfo {
    final s = _settingsStore.settings;
    _state = AudioPlaybackState(
      selectedQari: DefaultQariCatalog.byId(s.selectedQariId),
      playbackSpeed: s.audioPlaybackSpeed,
      verseRepeatCount: s.audioRepeatVerseCount,
      rangeRepeatCount: s.audioRepeatRangeCount,
    );
    _selectedQariNotifier = ValueNotifier<Qari>(_state.selectedQari);
  }

  final QuranFileManager _fileManager;
  final QuranDownloadManager _downloadManager;
  final SettingsStore _settingsStore;
  final QuranInfo? _quranInfoOverride;
  final AudioPlayerAdapter _player;

  QuranInfo get _activeQuranInfo =>
      _quranInfoOverride ??
      QuranInfo(
        PageProviderRegistry.getProvider(_settingsStore.settings.mushafType)
            .dataSource,
      );

  final Map<String, SuraTimingDatabase> _timingCache = {};
  late AudioPlaybackState _state;
  Timer? _trackerTimer;
  int _activeSurahInPlayer = -1;
  int _remainingVerseRepeats = 0;
  int _remainingRangeRepeats = 0;
  bool _disposed = false;
  int _playbackGen = 0;
  bool _isTicking = false;

  final ValueNotifier<SuraAyah?> _currentVerseNotifier =
      ValueNotifier<SuraAyah?>(null);
  final ValueNotifier<bool> _isActiveNotifier = ValueNotifier<bool>(false);
  late final ValueNotifier<Qari> _selectedQariNotifier;

  void Function(SuraAyah verse, int page)? onActiveVerseChanged;

  AudioPlaybackState get state => _state;
  ValueListenable<SuraAyah?> get currentVerseListenable =>
      _currentVerseNotifier;
  ValueListenable<bool> get isActiveListenable => _isActiveNotifier;
  ValueListenable<Qari> get selectedQariListenable => _selectedQariNotifier;
  List<Qari> get availableQaris => DefaultQariCatalog.qaris;

  void _emit(AudioPlaybackState next) {
    if (_disposed) return;
    _state = next;
    _currentVerseNotifier.value = next.currentVerse;
    _isActiveNotifier.value = next.isActive;
    _selectedQariNotifier.value = next.selectedQari;
    notifyListeners();
  }

  Future<void> selectQari(Qari qari) async {
    final gen = ++_playbackGen;
    final wasPlaying = _state.isPlaying;
    final currentVerse = _state.currentVerse;
    final currentEnd = _state.endVerse;
    await _stopInternal();
    if (_disposed || gen != _playbackGen) return;
    _settingsStore.setSelectedQariId(qari.id);
    _emit(_state.copyWith(selectedQari: qari));
    if (wasPlaying && currentVerse != null) {
      await playFrom(
        currentVerse,
        end:
            currentEnd ??
            SuraAyah(
              currentVerse.sura,
              _activeQuranInfo.getNumberOfAyahs(currentVerse.sura),
            ),
      );
    }
  }

  Future<void> setPlaybackSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0);
    _settingsStore.setAudioPlaybackSpeed(clamped);
    await _player.setPlaybackSpeed(clamped);
    if (_disposed) return;
    _emit(_state.copyWith(playbackSpeed: clamped));
  }

  Future<void> cyclePlaybackSpeed() {
    const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
    final idx = speeds.indexWhere(
      (s) => (s - _state.playbackSpeed).abs() < 0.05,
    );
    final next = speeds[(idx + 1) % speeds.length];
    return setPlaybackSpeed(next);
  }

  void cycleVerseRepeat() {
    const options = [0, 1, 2, 3, -1];
    final idx = options.indexOf(_state.verseRepeatCount);
    final next = options[(idx + 1) % options.length];
    _remainingVerseRepeats = next;
    _settingsStore.setAudioRepeat(
      verseRepeat: next,
      rangeRepeat: _state.rangeRepeatCount,
    );
    _emit(_state.copyWith(verseRepeatCount: next));
  }

  void cycleRangeRepeat() {
    const options = [0, 1, 2, 3, -1];
    final idx = options.indexOf(_state.rangeRepeatCount);
    final next = options[(idx + 1) % options.length];
    _remainingRangeRepeats = next;
    _settingsStore.setAudioRepeat(
      verseRepeat: _state.verseRepeatCount,
      rangeRepeat: next,
    );
    _emit(_state.copyWith(rangeRepeatCount: next));
  }

  Future<void> playPage(int page) {
    final bounds = _activeQuranInfo.getPageBounds(page);
    return playFrom(
      SuraAyah(bounds.startSura, bounds.startAyah),
      end: SuraAyah(bounds.endSura, bounds.endAyah),
    );
  }

  Future<void> playFrom(SuraAyah start, {SuraAyah? end}) async {
    final gen = ++_playbackGen;
    final targetEnd =
        end ??
        SuraAyah(start.sura, _activeQuranInfo.getNumberOfAyahs(start.sura));
    _remainingVerseRepeats = _state.verseRepeatCount;
    _remainingRangeRepeats = _state.rangeRepeatCount;
    _emit(
      _state.copyWith(
        phase: PlaybackPhase.loading,
        startVerse: start,
        endVerse: targetEnd,
        currentVerse: start,
        ayahProgress: 0.0,
        statusMessage: 'Preparing recitation...',
      ),
    );
    await _startPlaybackForVerse(start, gen);
  }

  Future<void> togglePlayPause() async {
    if (_state.isPlaying) {
      await _player.pause();
      if (_disposed) return;
      _emit(_state.copyWith(phase: PlaybackPhase.paused));
    } else if (_state.isPaused && _state.currentVerse != null) {
      await _player.resume();
      if (_disposed) return;
      _emit(_state.copyWith(phase: PlaybackPhase.playing));
    } else if (_state.currentVerse != null) {
      await playFrom(_state.currentVerse!, end: _state.endVerse);
    }
  }

  Future<void> nextAyah() async {
    final current = _state.currentVerse;
    if (current == null) return;
    final next = _activeQuranInfo.getNextAyah(current);
    if (next == null) return;
    final gen = ++_playbackGen;
    _remainingVerseRepeats = _state.verseRepeatCount;
    await _startPlaybackForVerse(next, gen);
  }

  Future<void> previousAyah() async {
    final current = _state.currentVerse;
    if (current == null) return;
    final prev = _activeQuranInfo.getPreviousAyah(current);
    if (prev == null) return;
    final gen = ++_playbackGen;
    _remainingVerseRepeats = _state.verseRepeatCount;
    await _startPlaybackForVerse(prev, gen);
  }

  Future<void> stop() async {
    _playbackGen++;
    await _stopInternal();
  }

  Future<void> _stopInternal() async {
    _trackerTimer?.cancel();
    _trackerTimer = null;
    _activeSurahInPlayer = -1;
    await _player.stop();
    if (_disposed) return;
    _emit(
      _state.copyWith(
        phase: PlaybackPhase.idle,
        statusMessage: null,
        currentVerse: null,
        currentPositionMs: 0,
        ayahProgress: 0.0,
      ),
    );
  }

  Future<void> _startPlaybackForVerse(SuraAyah verse, int gen) async {
    if (_disposed || gen != _playbackGen) return;
    _trackerTimer?.cancel();
    _trackerTimer = null;
    final wasPaused = _state.isPaused;
    final qari = _state.selectedQari;
    _emit(
      _state.copyWith(
        phase: PlaybackPhase.loading,
        currentVerse: verse,
        ayahProgress: 0.0,
        statusMessage: 'Loading ${qari.name}...',
      ),
    );
    _notifyVerseChanged(verse);

    if (qari.isGapless) {
      await _startGaplessPlayback(qari, verse, gen, wasPaused: wasPaused);
    } else {
      await _startGappedPlayback(qari, verse, gen);
    }
  }

  Future<void> _startGaplessPlayback(
    Qari qari,
    SuraAyah verse,
    int gen, {
    required bool wasPaused,
  }) async {
    final dbName = qari.db ?? qari.path;
    final dbPath = _fileManager.getGaplessTimingDbPath(dbName);
    if (!_fileManager.fileExists(dbPath)) {
      _emit(
        _state.copyWith(
          statusMessage: 'Downloading timing DB for ${qari.name}...',
        ),
      );
      final ok = await _ensureGaplessTimingDb(qari);
      if (_disposed || gen != _playbackGen) return;
      if (!ok) {
        _emit(
          _state.copyWith(
            phase: PlaybackPhase.error,
            statusMessage: 'Unable to load timing database for ${qari.name}',
          ),
        );
        return;
      }
    }

    final timingDb = _getTimingDb(dbPath);
    if (timingDb == null) {
      _emit(
        _state.copyWith(
          phase: PlaybackPhase.error,
          statusMessage: 'Unable to load timing database for ${qari.name}',
        ),
      );
      return;
    }
    final timings = timingDb.getAyahTimingsForSura(verse.sura);
    final seekMs = timingDb.findStartTimeMsForAyah(timings, verse.ayah);

    if (_activeSurahInPlayer == verse.sura &&
        (_player.isPlaying || wasPaused)) {
      await _player.seekTo(seekMs);
      if (_disposed || gen != _playbackGen) return;
      if (!_player.isPlaying) {
        await _player.resume();
        if (_disposed || gen != _playbackGen) return;
      }
      _emit(_state.copyWith(phase: PlaybackPhase.playing, statusMessage: null));
      _startGaplessPositionTracker(qari, verse.sura, timings, gen);
      return;
    }

    final localMp3 = _fileManager.getGaplessSuraAudioPath(
      qari.path,
      verse.sura,
    );
    final source = _fileManager.fileExists(localMp3)
        ? localMp3
        : qari.gaplessSuraUrl(verse.sura);

    _activeSurahInPlayer = verse.sura;
    await _player.play(
      fileOrUrl: source,
      startPositionMs: seekMs,
      speed: _state.playbackSpeed,
      onCompletion: () => unawaited(_handleTrackCompletion(gen)),
      onError: (err) {
        if (_disposed || gen != _playbackGen) return;
        _emit(_state.copyWith(phase: PlaybackPhase.error, statusMessage: err));
      },
    );
    if (_disposed || gen != _playbackGen) return;
    if (_state.phase != PlaybackPhase.error) {
      _emit(_state.copyWith(phase: PlaybackPhase.playing, statusMessage: null));
      _startGaplessPositionTracker(qari, verse.sura, timings, gen);
    }
  }

  void _startGaplessPositionTracker(
    Qari qari,
    int sura,
    List<AyahTimingEntry> timings,
    int gen,
  ) {
    _trackerTimer?.cancel();
    final timingDb = _getTimingDb(
      _fileManager.getGaplessTimingDbPath(qari.db ?? qari.path),
    );
    _trackerTimer = Timer.periodic(const Duration(milliseconds: 120), (
      _,
    ) async {
      if (_isTicking ||
          _disposed ||
          gen != _playbackGen ||
          !_player.isPlaying) {
        return;
      }
      _isTicking = true;
      try {
        final pos = await _player.getCurrentPositionMs();
        if (_disposed || gen != _playbackGen || !_player.isPlaying) return;

        if (timings.isEmpty || timingDb == null) {
          _emit(_state.copyWith(currentPositionMs: pos));
          return;
        }
        final detectedAyah = timingDb.findAyahAtTimeMs(timings, pos);
        final current = _state.currentVerse;
        if (detectedAyah != null &&
            current != null &&
            current.sura == sura &&
            detectedAyah > current.ayah &&
            detectedAyah > 0) {
          if (_remainingVerseRepeats != 0) {
            if (_remainingVerseRepeats > 0) _remainingVerseRepeats--;
            final repeatSeek = timingDb.findStartTimeMsForAyah(
              timings,
              current.ayah,
            );
            await _player.seekTo(repeatSeek);
            return;
          }

          final newVerse = SuraAyah(sura, detectedAyah);
          final endVerse = _state.endVerse;
          if (endVerse != null && newVerse > endVerse) {
            _trackerTimer?.cancel();
            _trackerTimer = null;
            if (_remainingRangeRepeats != 0) {
              if (_remainingRangeRepeats > 0) _remainingRangeRepeats--;
              final start = _state.startVerse ?? newVerse;
              _remainingVerseRepeats = _state.verseRepeatCount;
              await _startPlaybackForVerse(start, gen);
            } else {
              await stop();
            }
            return;
          }

          _remainingVerseRepeats = _state.verseRepeatCount;
          _emit(
            _state.copyWith(
              currentVerse: newVerse,
              currentPositionMs: pos,
              ayahProgress: 0.0,
            ),
          );
          _notifyVerseChanged(newVerse);
          return;
        }

        var progress = _state.ayahProgress;
        if (current != null && current.sura == sura) {
          final startMs = timingDb.findStartTimeMsForAyah(
            timings,
            current.ayah,
          );
          final endMs =
              timingDb.findEndTimeMsForAyah(timings, current.ayah) ??
              await _player.getDurationMs();
          if (_disposed || gen != _playbackGen || !_player.isPlaying) return;
          if (endMs != null && endMs > startMs) {
            progress = ((pos - startMs) / (endMs - startMs)).clamp(0.0, 1.0);
          }
        }
        _emit(_state.copyWith(currentPositionMs: pos, ayahProgress: progress));
      } finally {
        _isTicking = false;
      }
    });
  }

  Future<void> _startGappedPlayback(Qari qari, SuraAyah verse, int gen) async {
    _trackerTimer?.cancel();
    _trackerTimer = null;
    _activeSurahInPlayer = -1;

    final localFile = _fileManager.getGappedAyahAudioPath(
      qari.path,
      verse.sura,
      verse.ayah,
    );
    final source = _fileManager.fileExists(localFile)
        ? localFile
        : qari.gappedAyahUrl(verse.sura, verse.ayah);

    await _player.play(
      fileOrUrl: source,
      speed: _state.playbackSpeed,
      onCompletion: () => unawaited(_handleTrackCompletion(gen)),
      onError: (err) {
        if (_disposed || gen != _playbackGen) return;
        _emit(_state.copyWith(phase: PlaybackPhase.error, statusMessage: err));
      },
    );
    if (_disposed || gen != _playbackGen) return;
    if (_state.phase != PlaybackPhase.error) {
      int? cachedDurationMs;
      _emit(_state.copyWith(phase: PlaybackPhase.playing, statusMessage: null));
      _trackerTimer = Timer.periodic(const Duration(milliseconds: 150), (
        _,
      ) async {
        if (_isTicking ||
            _disposed ||
            gen != _playbackGen ||
            !_player.isPlaying) {
          return;
        }
        _isTicking = true;
        try {
          final pos = await _player.getCurrentPositionMs();
          if (_disposed || gen != _playbackGen || !_player.isPlaying) return;
          if (cachedDurationMs == null || cachedDurationMs! <= 0) {
            cachedDurationMs = await _player.getDurationMs();
            if (_disposed || gen != _playbackGen || !_player.isPlaying) return;
          }
          final dur = cachedDurationMs;
          final progress = (dur != null && dur > 0)
              ? (pos / dur).clamp(0.0, 1.0)
              : 0.0;
          _emit(
            _state.copyWith(currentPositionMs: pos, ayahProgress: progress),
          );
        } finally {
          _isTicking = false;
        }
      });
    }
  }

  Future<void> _handleTrackCompletion(int gen) async {
    if (_disposed || gen != _playbackGen) return;
    try {
      final currentVerse = _state.currentVerse;
      if (currentVerse == null) {
        await stop();
        return;
      }

      if (_state.selectedQari.isGapless) {
        if (_remainingVerseRepeats != 0) {
          if (_remainingVerseRepeats > 0) _remainingVerseRepeats--;
          await _startPlaybackForVerse(currentVerse, gen);
          return;
        }
        _remainingVerseRepeats = _state.verseRepeatCount;

        final endVerse = _state.endVerse;
        final nextSura = currentVerse.sura + 1;
        if (endVerse != null &&
            nextSura <= endVerse.sura &&
            nextSura <= QuranConstants.lastSura) {
          await _startPlaybackForVerse(SuraAyah(nextSura, 1), gen);
        } else if (_remainingRangeRepeats != 0) {
          if (_remainingRangeRepeats > 0) _remainingRangeRepeats--;
          final start = _state.startVerse ?? SuraAyah(currentVerse.sura, 1);
          await _startPlaybackForVerse(start, gen);
        } else {
          await stop();
        }
      } else {
        if (_remainingVerseRepeats != 0) {
          if (_remainingVerseRepeats > 0) _remainingVerseRepeats--;
          await _startPlaybackForVerse(currentVerse, gen);
          return;
        }

        _remainingVerseRepeats = _state.verseRepeatCount;
        final nextVerse = _activeQuranInfo.getNextAyah(currentVerse);
        final endVerse = _state.endVerse;
        if (nextVerse != null && (endVerse == null || nextVerse <= endVerse)) {
          await _startPlaybackForVerse(nextVerse, gen);
        } else if (_remainingRangeRepeats != 0) {
          if (_remainingRangeRepeats > 0) _remainingRangeRepeats--;
          final start = _state.startVerse ?? currentVerse;
          await _startPlaybackForVerse(start, gen);
        } else {
          await stop();
        }
      }
    } catch (e) {
      if (!_disposed && gen == _playbackGen) {
        _emit(
          _state.copyWith(
            phase: PlaybackPhase.error,
            statusMessage: e.toString(),
          ),
        );
      }
    }
  }

  void _notifyVerseChanged(SuraAyah verse) {
    final page = _activeQuranInfo.getPageFromSuraAyah(verse.sura, verse.ayah);
    if (page > 0) {
      onActiveVerseChanged?.call(verse, page);
    }
  }

  SuraTimingDatabase? _getTimingDb(String dbPath) {
    if (!_fileManager.fileExists(dbPath)) return null;
    return _timingCache.putIfAbsent(dbPath, () => SuraTimingDatabase(dbPath));
  }

  bool isSuraDownloaded(Qari qari, int sura) {
    if (qari.isGapless) {
      return _fileManager.fileExists(
        _fileManager.getGaplessSuraAudioPath(qari.path, sura),
      );
    }
    final totalAyahs = _activeQuranInfo.getNumberOfAyahs(sura);
    return totalAyahs > 0 &&
        _fileManager.fileExists(
          _fileManager.getGappedAyahAudioPath(qari.path, sura, 1),
        ) &&
        _fileManager.fileExists(
          _fileManager.getGappedAyahAudioPath(qari.path, sura, totalAyahs),
        );
  }

  Future<bool> _ensureGaplessTimingDb(Qari qari) async {
    final dbName = qari.db ?? qari.path;
    final dbPath = _fileManager.getGaplessTimingDbPath(dbName);
    if (_fileManager.fileExists(dbPath)) return true;
    final ok = await _downloadManager.downloadQariTimingDatabase(qari);
    return ok || _fileManager.fileExists(dbPath);
  }

  Future<bool> downloadSuraAudio(
    Qari qari,
    int sura, {
    void Function(double progress)? onProgress,
  }) async {
    if (qari.isGapless) {
      if (!await _ensureGaplessTimingDb(qari)) {
        return false;
      }
      onProgress?.call(0.15);
      final ok = await _downloadManager.downloadGaplessSuraAudio(
        qari,
        sura,
        onProgress: (read, total) {
          if (total > 0) {
            onProgress?.call(0.15 + 0.85 * (read / total).clamp(0.0, 1.0));
          }
        },
      );
      if (ok) {
        onProgress?.call(1.0);
        if (!_disposed) notifyListeners();
      }
      return ok;
    }

    final totalAyahs = _activeQuranInfo.getNumberOfAyahs(sura);
    var allOk = true;
    for (var ayah = 1; ayah <= totalAyahs; ayah++) {
      final ok = await _downloadManager.downloadGappedAyahAudio(
        qari,
        sura,
        ayah,
      );
      if (!ok) allOk = false;
      onProgress?.call(ayah / totalAyahs);
    }
    if (allOk && !_disposed) notifyListeners();
    return allOk;
  }

  void deleteSuraAudio(Qari qari, int sura) {
    if (qari.isGapless) {
      _fileManager.deletePath(
        _fileManager.getGaplessSuraAudioPath(qari.path, sura),
      );
    } else {
      final totalAyahs = _activeQuranInfo.getNumberOfAyahs(sura);
      for (var ayah = 1; ayah <= totalAyahs; ayah++) {
        _fileManager.deletePath(
          _fileManager.getGappedAyahAudioPath(qari.path, sura, ayah),
        );
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _playbackGen++;
    _trackerTimer?.cancel();
    _trackerTimer = null;
    _currentVerseNotifier.dispose();
    _isActiveNotifier.dispose();
    _selectedQariNotifier.dispose();
    unawaited(_player.dispose().catchError((_) {}));
    super.dispose();
  }
}
