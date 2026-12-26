import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/models/quran_models.dart';
import '../data/download/quran_download_manager.dart';
import '../data/storage/quran_file_manager.dart';
import 'settings_store.dart';

class TranslationsStore extends ChangeNotifier {
  TranslationsStore({
    required this._httpClient,
    required this._fileManager,
    required this._downloadManager,
    required this._settingsStore,
  }) {
    _loadCachedCatalog();
  }

  final http.Client _httpClient;
  final QuranFileManager _fileManager;
  final QuranDownloadManager _downloadManager;
  final SettingsStore _settingsStore;

  List<TranslationItem> _translations = const [];
  bool _isLoading = false;
  String? _errorMessage;
  final Set<int> _downloadingIds = {};
  final Map<int, double?> _downloadProgress = {};

  List<TranslationItem> get translations => _translations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool isDownloading(int id) => _downloadingIds.contains(id);
  double? downloadProgress(int id) => _downloadProgress[id];

  void _loadCachedCatalog() {
    try {
      final file = File(_fileManager.getTranslationsCachePath());
      if (file.existsSync()) {
        final raw = file.readAsStringSync();
        final parsed = _parseCatalog(raw);
        _rebuildItems(parsed);
      }
    } catch (_) {}
  }

  List<Translation> _parseCatalog(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic> && decoded['data'] is List) {
      return [
        for (final item in decoded['data'] as List)
          if (item is Map<String, dynamic>) Translation.fromJson(item),
      ];
    }
    return const [];
  }

  Future<void> refreshCatalog({
    String endpoint = 'https://quran.app/data/translations.php?v=5',
  }) {
    final existing = _refreshInFlight;
    if (existing != null) return existing;
    final future = _performRefreshCatalog(endpoint: endpoint).whenComplete(() {
      _refreshInFlight = null;
    });
    _refreshInFlight = future;
    return future;
  }

  Future<void> _performRefreshCatalog({required String endpoint}) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      final response = await _httpClient.get(Uri.parse(endpoint));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final parsed = _parseCatalog(response.body);
      final cacheFile = File(_fileManager.getTranslationsCachePath());
      cacheFile.parent.createSync(recursive: true);
      cacheFile.writeAsStringSync(response.body);
      _rebuildItems(parsed);
    } catch (e) {
      if (_translations.isEmpty) {
        _errorMessage = e.toString();
      }
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  bool _disposed = false;
  Future<void>? _refreshInFlight;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void syncInstalledStatus() {
    if (_translations.isEmpty) return;
    _rebuildItems([for (final item in _translations) item.translation]);
    _safeNotify();
  }

  void _rebuildItems(List<Translation> rawList) {
    final activeNames = _settingsStore.settings.activeTranslationFileNames;
    final items = rawList.map((tr) {
      final dbPath = _fileManager.getTranslationDatabasePath(tr.fileName);
      final isDownloaded = _fileManager.fileExists(dbPath);
      final orderIndex = activeNames.indexOf(tr.fileName);
      return TranslationItem(
        translation: tr,
        localVersion: isDownloaded ? tr.currentVersion : 0,
        displayOrder: orderIndex >= 0 ? orderIndex : 1 << 30,
        isActive: isDownloaded && orderIndex >= 0,
      );
    }).toList();

    items.sort((a, b) {
      if (a.isDownloaded != b.isDownloaded) {
        return a.isDownloaded ? -1 : 1;
      }
      final orderCmp = a.displayOrder.compareTo(b.displayOrder);
      if (orderCmp != 0) return orderCmp;
      final langCmp = (a.translation.languageCode ?? 'zz')
          .compareTo(b.translation.languageCode ?? 'zz');
      if (langCmp != 0) return langCmp;
      return a.translation.displayName.compareTo(b.translation.displayName);
    });

    _translations = items;
  }

  Future<bool> downloadTranslation(Translation translation) async {
    if (_downloadingIds.contains(translation.id)) return false;
    _downloadingIds.add(translation.id);
    _downloadProgress[translation.id] = null;
    _safeNotify();
    final isZip = translation.fileUrl.toLowerCase().endsWith('.zip');
    try {
      final ok = await _downloadManager.downloadTranslation(
        translation.fileUrl,
        translation.fileName,
        onProgress: (read, total) {
          if (total <= 0) return;
          final raw = (read / total).clamp(0.0, 1.0);
          final next = isZip ? raw.clamp(0.0, 0.95) : raw;
          final prev = _downloadProgress[translation.id];
          if (prev == null || (next * 100).round() != (prev * 100).round()) {
            _downloadProgress[translation.id] = next;
            _safeNotify();
          }
        },
      );
      if (ok) {
        final current = _settingsStore.settings.activeTranslationFileNames;
        if (!current.contains(translation.fileName)) {
          _settingsStore.setActiveTranslations([...current, translation.fileName]);
        }
        syncInstalledStatus();
      }
      return ok;
    } finally {
      _downloadingIds.remove(translation.id);
      _downloadProgress.remove(translation.id);
      _safeNotify();
    }
  }

  void deleteTranslation(Translation translation) {
    _fileManager.deletePath(
      _fileManager.getTranslationDatabasePath(translation.fileName),
    );
    final current = _settingsStore.settings.activeTranslationFileNames;
    if (current.contains(translation.fileName)) {
      _settingsStore.setActiveTranslations(
        current.where((f) => f != translation.fileName).toList(),
      );
    }
    syncInstalledStatus();
  }

  void toggleActive(Translation translation) {
    _settingsStore.toggleActiveTranslation(translation.fileName);
    syncInstalledStatus();
  }

  void moveOrder(Translation translation, int direction) {
    _settingsStore.moveActiveTranslation(translation.fileName, direction);
    syncInstalledStatus();
  }
}
