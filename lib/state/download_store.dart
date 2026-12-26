import 'package:flutter/foundation.dart';

import '../core/data/page_provider.dart';
import '../core/models/quran_models.dart';
import '../data/download/quran_download_manager.dart';
import '../data/storage/quran_file_manager.dart';

class DownloadStore extends ChangeNotifier {
  DownloadStore({
    required this._fileManager,
    required this._downloadManager,
  });

  final QuranFileManager _fileManager;
  final QuranDownloadManager _downloadManager;

  DownloadProgressState _state = const DownloadProgressState();
  DownloadProgressState get state => _state;
  bool _disposed = false;
  Future<bool>? _inFlight;
  DownloadControl? _activeControl;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  bool isMushafBundleReady(MushafType type) {
    final provider = PageProviderRegistry.getProvider(type);
    return _fileManager.isMushafBundleComplete(provider);
  }

  Future<bool> downloadMushafBundle(MushafType type) {
    final existing = _inFlight;
    if (existing != null) return existing;

    final control = DownloadControl();
    _activeControl = control;
    final provider = PageProviderRegistry.getProvider(type);
    late final Future<bool> future;
    future = _downloadManager
        .downloadFullMushafBundle(
          provider,
          control: control,
          onStateChanged: (next) {
            if (_disposed || !identical(_activeControl, control)) return;
            _state = next;
            _safeNotify();
          },
        )
        .whenComplete(() {
          if (identical(_inFlight, future)) {
            _inFlight = null;
          }
          if (identical(_activeControl, control)) {
            _activeControl = null;
          }
        });
    _inFlight = future;
    return future;
  }

  void pauseDownload() {
    final control = _activeControl;
    if (control == null || _state.phase != DownloadPhase.downloading) return;
    _state = _state.copyWith(phase: DownloadPhase.paused);
    _safeNotify();
    control.pause();
  }

  void resumeDownload() {
    final control = _activeControl;
    if (control == null || _state.phase != DownloadPhase.paused) return;
    _state = _state.copyWith(phase: DownloadPhase.downloading);
    _safeNotify();
    control.resume();
  }

  void togglePauseDownload() {
    if (_state.phase == DownloadPhase.downloading) {
      pauseDownload();
    } else if (_state.phase == DownloadPhase.paused) {
      resumeDownload();
    }
  }

  void cancelDownload() {
    final control = _activeControl;
    _activeControl = null;
    _inFlight = null;
    control?.cancel();
    _state = const DownloadProgressState(phase: DownloadPhase.idle);
    _safeNotify();
  }

  Future<bool> verifyMushafBundle(
    MushafType type, {
    Duration stepDelay = const Duration(milliseconds: 120),
  }) {
    final existing = _inFlight;
    if (existing != null) return existing;

    late final Future<bool> future;
    future = _performVerifyMushafBundle(type, stepDelay: stepDelay)
        .whenComplete(() {
          if (identical(_inFlight, future)) {
            _inFlight = null;
          }
        });
    _inFlight = future;
    return future;
  }

  Future<bool> _performVerifyMushafBundle(
    MushafType type, {
    required Duration stepDelay,
  }) async {
    final provider = PageProviderRegistry.getProvider(type);
    final completed = <MushafBundleStep>{};

    bool emitAndCheck(
      int step,
      MushafBundleStep bundleStep,
      String title,
      bool Function() check,
    ) {
      if (_disposed) return false;
      _state = DownloadProgressState(
        phase: DownloadPhase.verifying,
        stageTitle: title,
        stepIndex: step,
        totalSteps: 3,
        bytesDownloaded: step,
        totalBytes: 3,
        mushafType: type,
        activeStep: bundleStep,
        completedSteps: Set<MushafBundleStep>.unmodifiable(completed),
      );
      _safeNotify();
      return check();
    }

    final hasImages = emitAndCheck(
      1,
      MushafBundleStep.images,
      'Verifying page images...',
      () => _fileManager.hasAllPageImages(provider),
    );
    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }
    if (_disposed) return false;
    if (!hasImages) {
      _state = const DownloadProgressState(phase: DownloadPhase.idle);
      _safeNotify();
      return false;
    }
    completed.add(MushafBundleStep.images);

    final hasAyahInfo = emitAndCheck(
      2,
      MushafBundleStep.ayahInfo,
      'Verifying ayah coordinates...',
      () => _fileManager.hasAyahInfoDatabase(provider),
    );
    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }
    if (_disposed) return false;
    if (!hasAyahInfo) {
      _state = const DownloadProgressState(phase: DownloadPhase.idle);
      _safeNotify();
      return false;
    }
    completed.add(MushafBundleStep.ayahInfo);

    final hasArabicDb = emitAndCheck(
      3,
      MushafBundleStep.arabicDb,
      'Verifying Arabic text database...',
      () => _fileManager.hasArabicDatabase(provider),
    );
    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }
    if (_disposed) return false;
    if (!hasArabicDb) {
      _state = const DownloadProgressState(phase: DownloadPhase.idle);
      _safeNotify();
      return false;
    }

    _state = DownloadProgressState(
      phase: DownloadPhase.completed,
      stageTitle: 'Ready',
      stepIndex: 3,
      totalSteps: 3,
      bytesDownloaded: 3,
      totalBytes: 3,
      mushafType: type,
      completedSteps: const {
        MushafBundleStep.images,
        MushafBundleStep.ayahInfo,
        MushafBundleStep.arabicDb,
      },
    );
    _safeNotify();
    return true;
  }

  void reset() {
    _state = const DownloadProgressState();
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _activeControl?.cancel();
    _activeControl = null;
    super.dispose();
  }
}
