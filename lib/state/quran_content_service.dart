import '../core/data/page_provider.dart';
import '../core/data/quran_display_data.dart';
import '../core/data/quran_info.dart';
import '../core/models/quran_models.dart';
import '../data/db/ayah_info_database.dart';
import '../data/db/quran_text_database.dart';
import '../data/storage/quran_file_manager.dart';
import 'settings_store.dart';
import 'translations_store.dart';

class QuranContentService {
  QuranContentService({
    required this._fileManager,
    required this._settingsStore,
    required this._translationsStore,
  });

  final QuranFileManager _fileManager;
  final SettingsStore _settingsStore;
  final TranslationsStore _translationsStore;

  final Map<String, AyahInfoDatabase> _ayahInfoCache = {};
  final Map<String, QuranTextDatabase> _textDbCache = {};

  MushafType get currentMushafType => _settingsStore.settings.mushafType;

  PageProvider getPageProvider([MushafType? type]) =>
      PageProviderRegistry.getProvider(type ?? currentMushafType);

  QuranInfo getQuranInfo([MushafType? type]) =>
      QuranInfo(getPageProvider(type).dataSource);

  bool isMushafBundleReady([MushafType? type]) =>
      _fileManager.isMushafBundleComplete(getPageProvider(type));

  String getPageImageFilePath(int page, [MushafType? type]) =>
      _fileManager.resolvePageImagePath(getPageProvider(type), page);

  bool hasPageImage(int page, [MushafType? type]) =>
      _fileManager.hasPageImage(getPageProvider(type), page);

  AyahInfoDatabase? _getAyahInfoDb(MushafType type) {
    final provider = getPageProvider(type);
    final path = _fileManager.getAyahInfoDatabasePath(provider);
    if (!_fileManager.fileExists(path)) return null;
    return _ayahInfoCache.putIfAbsent(
      path,
      () => AyahInfoDatabase(path, pageWidth: provider.pageWidth),
    );
  }

  QuranTextDatabase? _getTextDb(String fileName) {
    final path = _fileManager.getTranslationDatabasePath(fileName);
    if (!_fileManager.fileExists(path)) return null;
    return _textDbCache.putIfAbsent(path, () => QuranTextDatabase(path));
  }

  PageCoordinates? getPageCoordinates(int page, [MushafType? type]) =>
      _getAyahInfoDb(type ?? currentMushafType)?.getPageCoordinates(page);

  AyahCoordinates? getAyahCoordinates(int page, [MushafType? type]) =>
      _getAyahInfoDb(type ?? currentMushafType)?.getAyahCoordinates(page);

  List<VerseWithTranslations> getVersesForPage(int page, [MushafType? type]) {
    final mushaf = type ?? currentMushafType;
    final info = getQuranInfo(mushaf);
    final range = info.getVerseRangeForPage(page);
    final provider = getPageProvider(mushaf);

    final arabicDb = _getTextDb(provider.arabicDatabaseName);
    final arabicMap = <String, QuranText>{};
    if (arabicDb != null) {
      for (final v in arabicDb.getVerses(range, isArabic: true)) {
        arabicMap['${v.sura}:${v.ayah}'] = v;
      }
    }

    final activeFiles = _settingsStore.settings.activeTranslationFileNames;
    final catalogByFile = {
      for (final item in _translationsStore.translations)
        item.translation.fileName: item.translation.displayName,
    };

    final translationMaps = <(String, Map<String, QuranText>)>[];
    for (final fileName in activeFiles) {
      final db = _getTextDb(fileName);
      if (db == null) continue;
      final name = catalogByFile[fileName] ??
          fileName.replaceFirst('quran.', '').replaceFirst('.db', '');
      final verses = db.getVerses(range, isArabic: false, translatorName: name);
      translationMaps.add((
        name,
        {for (final v in verses) '${v.sura}:${v.ayah}': v},
      ));
    }

    final results = <VerseWithTranslations>[];
    for (var sura = range.startSura; sura <= range.endingSura; sura++) {
      final firstAyah = sura == range.startSura ? range.startAyah : 1;
      final lastAyah = sura == range.endingSura
          ? range.endingAyah
          : info.getNumberOfAyahs(sura);
      for (var ayah = firstAyah; ayah <= lastAyah; ayah++) {
        final key = '$sura:$ayah';
        final arabicText = arabicMap[key]?.text ?? '';
        final transList = <VerseTranslationEntry>[];
        for (final (name, map) in translationMaps) {
          final qText = map[key];
          if (qText != null) {
            transList.add(VerseTranslationEntry(translatorName: name, text: qText));
          }
        }
        results.add(
          VerseWithTranslations(
            sura: sura,
            ayah: ayah,
            arabicText: arabicText,
            translations: transList,
          ),
        );
      }
    }
    return results;
  }

  VerseWithTranslations getSingleVerseWithTranslations(
    int sura,
    int ayah, [
    MushafType? type,
  ]) {
    final mushaf = type ?? currentMushafType;
    final range = VerseRange(
      startSura: sura,
      startAyah: ayah,
      endingSura: sura,
      endingAyah: ayah,
      versesInRange: 1,
    );
    final provider = getPageProvider(mushaf);
    final arabicDb = _getTextDb(provider.arabicDatabaseName);
    final arabicText =
        arabicDb?.getVerses(range, isArabic: true).firstOrNull?.text ?? '';

    final activeFiles = _settingsStore.settings.activeTranslationFileNames;
    final catalogByFile = {
      for (final item in _translationsStore.translations)
        item.translation.fileName: item.translation.displayName,
    };

    final transList = <VerseTranslationEntry>[];
    for (final fileName in activeFiles) {
      final db = _getTextDb(fileName);
      if (db == null) continue;
      final name = catalogByFile[fileName] ??
          fileName.replaceFirst('quran.', '').replaceFirst('.db', '');
      final verse =
          db.getVerses(range, isArabic: false, translatorName: name).firstOrNull;
      if (verse != null) {
        transList.add(VerseTranslationEntry(translatorName: name, text: verse));
      }
    }

    return VerseWithTranslations(
      sura: sura,
      ayah: ayah,
      arabicText: arabicText,
      translations: transList,
    );
  }

  List<SearchResultItem> searchAcrossDatabases(
    String query, [
    MushafType? type,
  ]) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final mushaf = type ?? currentMushafType;
    final info = getQuranInfo(mushaf);
    final provider = getPageProvider(mushaf);
    final results = <SearchResultItem>[];

    final arabicDb = _getTextDb(provider.arabicDatabaseName);
    if (arabicDb != null) {
      final sourceLabel = 'Arabic (${mushaf.defaultTitle})';
      for (final hit
          in arabicDb.search(trimmed, isArabic: true, translatorName: sourceLabel)) {
        results.add(
          SearchResultItem(
            sura: hit.sura,
            ayah: hit.ayah,
            page: info.getPageFromSuraAyah(hit.sura, hit.ayah),
            text: hit.text,
            sourceTitle: sourceLabel,
            isArabic: true,
          ),
        );
      }
    }

    final activeFiles = _settingsStore.settings.activeTranslationFileNames;
    final catalogByFile = {
      for (final item in _translationsStore.translations)
        item.translation.fileName: item.translation.displayName,
    };
    for (final fileName in activeFiles) {
      final db = _getTextDb(fileName);
      if (db == null) continue;
      final name = catalogByFile[fileName] ??
          fileName.replaceFirst('quran.', '').replaceFirst('.db', '');
      for (final hit in db.search(trimmed, isArabic: false, translatorName: name)) {
        results.add(
          SearchResultItem(
            sura: hit.sura,
            ayah: hit.ayah,
            page: info.getPageFromSuraAyah(hit.sura, hit.ayah),
            text: hit.text,
            sourceTitle: name,
            isArabic: false,
          ),
        );
      }
    }

    return results;
  }

  String formatShareableVerseText(VerseWithTranslations verse) {
    final suraName = QuranDisplayData.getSuraName(verse.sura, wantPrefix: true);
    final arabicName = QuranDisplayData.getSuraArabicName(verse.sura);
    final sb = StringBuffer();
    if (verse.arabicText.trim().isNotEmpty) {
      sb.writeln(verse.arabicText);
      sb.writeln();
    }
    for (final entry in verse.translations) {
      sb.writeln(entry.text.text);
      sb.writeln('— ${entry.translatorName}');
      sb.writeln();
    }
    sb.write('[$suraName ($arabicName) ${verse.sura}:${verse.ayah}]');
    return sb.toString();
  }
}
