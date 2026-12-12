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
