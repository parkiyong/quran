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

    final provider = PageProviderRegistry.getProvider(type);
    final future = _downloadManager.downloadFullMushafBundle(
      provider,
      onStateChanged: (next) {
        if (_disposed) return;
        _state = next;
        _safeNotify();
      },
    ).whenComplete(() {
      _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<bool> verifyMushafBundle(
    MushafType type, {
    Duration stepDelay = const Duration(milliseconds: 120),
  }) {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _performVerifyMushafBundle(type, stepDelay: stepDelay)
        .whenComplete(() {
      _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<bool> _performVerifyMushafBundle(
    MushafType type, {
    required Duration stepDelay,
  }) async {
    final provider = PageProviderRegistry.getProvider(type);

    bool emitAndCheck(
      int step,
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
      );
      _safeNotify();
      return check();
    }

    final hasImages = emitAndCheck(
      1,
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

    final hasAyahInfo = emitAndCheck(
      2,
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

    final hasArabicDb = emitAndCheck(
      3,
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

    _state = const DownloadProgressState(
      phase: DownloadPhase.completed,
      stageTitle: 'Ready',
      stepIndex: 3,
      totalSteps: 3,
      bytesDownloaded: 3,
      totalBytes: 3,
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
    super.dispose();
  }
}
