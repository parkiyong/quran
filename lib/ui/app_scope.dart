import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../core/data/quran_data_sources.dart';
import '../core/data/quran_info.dart';
import '../data/audio/audio_player_adapter.dart';
import '../data/db/bookmarks_database.dart';
import '../data/download/quran_download_manager.dart';
import '../data/platform/share_service.dart';
import '../data/storage/quran_file_manager.dart';
import '../state/audio_controller.dart';
import '../state/bookmarks_store.dart';
import '../state/download_store.dart';
import '../state/quran_content_service.dart';
import '../state/settings_store.dart';
import '../state/translations_store.dart';

class AppDependencies {
  AppDependencies({
    required String rootDirectoryPath,
    http.Client? httpClient,
    AudioPlayerAdapter? audioPlayer,
  }) : httpClient = httpClient ?? http.Client() {
    fileManager = QuranFileManager(rootDirectoryPath: rootDirectoryPath);
    downloadManager = QuranDownloadManager(
      httpClient: this.httpClient,
      fileManager: fileManager,
    );
    shareService = ShareService(fileManager);
    settingsStore = SettingsStore(fileManager);
    bookmarksStore = BookmarksStore(
      BookmarksDatabase(fileManager.getBookmarksDatabasePath()),
    );
    downloadStore = DownloadStore(
      fileManager: fileManager,
      downloadManager: downloadManager,
    );
    translationsStore = TranslationsStore(
      httpClient: this.httpClient,
      fileManager: fileManager,
      downloadManager: downloadManager,
      settingsStore: settingsStore,
    );
    contentService = QuranContentService(
      fileManager: fileManager,
      settingsStore: settingsStore,
      translationsStore: translationsStore,
    );
    audioController = AudioController(
      fileManager: fileManager,
      downloadManager: downloadManager,
      settingsStore: settingsStore,
      quranInfo: QuranInfo(MadaniDataSource()),
      player: audioPlayer ?? AudioplayersAdapter(),
    );
  }

  final http.Client httpClient;
  late final QuranFileManager fileManager;
  late final QuranDownloadManager downloadManager;
  late final ShareService shareService;
  late final SettingsStore settingsStore;
  late final BookmarksStore bookmarksStore;
  late final DownloadStore downloadStore;
  late final TranslationsStore translationsStore;
  late final QuranContentService contentService;
  late final AudioController audioController;

  void dispose() {
    audioController.dispose();
    settingsStore.dispose();
    bookmarksStore.dispose();
    downloadStore.dispose();
    translationsStore.dispose();
    httpClient.close();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.deps,
    required super.child,
  });

  final AppDependencies deps;

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.deps;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}
