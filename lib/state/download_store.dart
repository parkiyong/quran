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

  bool isMushafBundleReady(MushafType type) {
    final provider = PageProviderRegistry.getProvider(type);
    return _fileManager.isMushafBundleComplete(provider);
  }

  Future<bool> downloadMushafBundle(MushafType type) async {
    final provider = PageProviderRegistry.getProvider(type);
    return _downloadManager.downloadFullMushafBundle(
      provider,
      onStateChanged: (next) {
        _state = next;
        notifyListeners();
      },
    );
  }

  void reset() {
    _state = const DownloadProgressState();
    notifyListeners();
  }
}
