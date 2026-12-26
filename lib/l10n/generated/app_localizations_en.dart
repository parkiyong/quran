// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Quran';

  @override
  String get surahs => 'Surahs';

  @override
  String get juz => 'Juz\'';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get search => 'Search';

  @override
  String get settings => 'Settings';

  @override
  String get continueReading => 'Continue Reading';

  @override
  String get recentPages => 'Recent Pages';

  @override
  String pageNumber(int page) {
    return 'Page $page';
  }

  @override
  String juzNumber(int juz) {
    return 'Juz\' $juz';
  }

  @override
  String ayahCount(int count) {
    return '$count Ayahs';
  }

  @override
  String get makki => 'Makki';

  @override
  String get madani => 'Madani';

  @override
  String get jumpToPageOrVerse => 'Jump to Page or Verse';

  @override
  String get pageTab => 'Page';

  @override
  String get surahAyahTab => 'Surah & Ayah';

  @override
  String get go => 'Go';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get addTag => 'Add Tag';

  @override
  String get newTag => 'New Tag';

  @override
  String get tagName => 'Tag Name';

  @override
  String get editTag => 'Edit Tag';

  @override
  String get deleteTag => 'Delete Tag';

  @override
  String get tags => 'Tags';

  @override
  String get allBookmarks => 'All';

  @override
  String get noBookmarksYet => 'No bookmarks yet';

  @override
  String get noBookmarksSubtitle =>
      'Tap the bookmark icon on a page or long press an ayah to save it.';

  @override
  String pageBookmark(int page) {
    return 'Page $page';
  }

  @override
  String get mushafEdition => 'Mushaf Edition';

  @override
  String get selectMushafEdition => 'Select Mushaf Edition';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get notDownloaded => 'Not downloaded';

  @override
  String get active => 'Active';

  @override
  String get downloadMushafTitle => 'Download Mushaf Data';

  @override
  String get downloadMushafDescription =>
      'Download the high-resolution Mushaf page images, ayah coordinates, and Arabic text database for offline reading.';

  @override
  String get downloadNow => 'Download Now';

  @override
  String get downloading => 'Downloading...';

  @override
  String get extracting => 'Extracting...';

  @override
  String get downloadComplete => 'Ready';

  @override
  String get downloadFailed =>
      'Download failed. Check your internet connection and try again.';

  @override
  String get changeMushaf => 'Change Mushaf';

  @override
  String get translations => 'Translations';

  @override
  String get translationManager => 'Translation Manager';

  @override
  String get refreshCatalog => 'Refresh';

  @override
  String get activeTranslations => 'Active Translations';

  @override
  String get availableTranslations => 'Available Translations';

  @override
  String get noActiveTranslations =>
      'No active translations selected. Open Translation Manager to download one.';

  @override
  String get openTranslationManager => 'Open Translation Manager';

  @override
  String get download => 'Download';

  @override
  String get audioManager => 'Audio Manager';

  @override
  String get selectQari => 'Select Reciter';

  @override
  String get gapless => 'Gapless';

  @override
  String get gapped => 'Ayah-by-Ayah';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get stop => 'Stop';

  @override
  String get previousAyah => 'Previous Ayah';

  @override
  String get nextAyah => 'Next Ayah';

  @override
  String get playbackSpeed => 'Speed';

  @override
  String get repeatVerse => 'Verse Repeat';

  @override
  String get repeatRange => 'Range Repeat';

  @override
  String get repeatOff => 'Off';

  @override
  String get repeatInfinite => 'Loop';

  @override
  String get preparingRecitation => 'Preparing recitation...';

  @override
  String loadingReciter(String qari) {
    return 'Loading $qari...';
  }

  @override
  String downloadingTimingDb(String qari) {
    return 'Downloading timing DB for $qari...';
  }

  @override
  String get searchQuran => 'Search Quran';

  @override
  String get searchHint => 'Search Arabic text or active translations...';

  @override
  String get searchMinChars => 'Type at least 2 characters to search.';

  @override
  String get noSearchResults => 'No matching verses found.';

  @override
  String searchResultsCount(int count) {
    return '$count results';
  }

  @override
  String get readerAppearance => 'Reader Appearance';

  @override
  String get pageTheme => 'Page Theme';

  @override
  String get themeCream => 'Classic Cream';

  @override
  String get themeWhite => 'Pure White';

  @override
  String get themeSepia => 'Warm Sepia';

  @override
  String get themeGreen => 'Soft Mint';

  @override
  String get themeNight => 'Night Mode';

  @override
  String nightTextBrightness(int value) {
    return 'Night Mode Text Brightness ($value)';
  }

  @override
  String nightBgBrightness(int value) {
    return 'Night Mode Background Brightness ($value)';
  }

  @override
  String get dualPageMode => 'Dual-Page Spread Mode';

  @override
  String get dualPageModeDesc => 'Show two pages side by side on wide screens';

  @override
  String get showPageInfoOverlay => 'Show Page Header & Footer Info';

  @override
  String get showPageInfoOverlayDesc =>
      'Surah, Juz\' and page number on each page';

  @override
  String get translationDisplay => 'Translation Display';

  @override
  String arabicFontSize(int size) {
    return 'Arabic Font Size ($size)';
  }

  @override
  String translationFontSize(int size) {
    return 'Translation Font Size ($size)';
  }

  @override
  String get showArabicInTranslation => 'Show Arabic Text in Translation View';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get contentAndDownloads => 'Content & Downloads';

  @override
  String get manageMushafData => 'Download / Verify Mushaf Data';

  @override
  String get viewModeMushaf => 'Mushaf';

  @override
  String get viewModeTranslation => 'Translation';

  @override
  String get viewModeSplit => 'Split';

  @override
  String get copyAyah => 'Copy';

  @override
  String get shareText => 'Share Text';

  @override
  String get shareImage => 'Share Image';

  @override
  String get bookmarkAyah => 'Bookmark';

  @override
  String get tagAyah => 'Tags';

  @override
  String get playFromHere => 'Play';

  @override
  String get quickTranslation => 'Translation';

  @override
  String get ayahCopied => 'Ayah copied to clipboard';

  @override
  String get shareAyahImageCard => 'Share Ayah Image Card';

  @override
  String get shareOrSavePng => 'Share / Save PNG';

  @override
  String get assignTags => 'Assign Tags';

  @override
  String get mushafNotDownloaded => 'Mushaf page not downloaded yet.';

  @override
  String get downloadMushafBundle => 'Download Mushaf Bundle';

  @override
  String hizbQuarter(int hizb, int quarter) {
    return 'Hizb $hizb, Quarter $quarter';
  }

  @override
  String get surahLabel => 'Surah';

  @override
  String get ayahLabel => 'Ayah';

  @override
  String enterPageRange(int maxPage) {
    return 'Page (1 - $maxPage)';
  }

  @override
  String get filterTranslations => 'Filter by language or name...';

  @override
  String get filterSurahsHint => 'Filter by Surah name, number, or page...';

  @override
  String jumpToMushafPageHint(int maxPage) {
    return 'Jump to Mushaf page (1–$maxPage)...';
  }

  @override
  String get recentLabel => 'Recent:';

  @override
  String get allSurahs => 'All Surahs';

  @override
  String get juzIndex => 'Juz\' Index';

  @override
  String get savedBookmarks => 'Saved Bookmarks';

  @override
  String savedCount(int count) {
    return '$count saved';
  }

  @override
  String showingRange(int count) {
    return 'Showing 1–$count';
  }

  @override
  String resultsWithCount(int count) {
    return 'Results ($count)';
  }

  @override
  String noSurahsMatched(String query) {
    return 'No Surahs matched “$query”';
  }

  @override
  String get resetFilter => 'Reset filter';

  @override
  String appearanceWithTheme(String theme) {
    return 'Appearance: $theme';
  }

  @override
  String juzCountLabel(int count) {
    return '$count Juz\'';
  }

  @override
  String ayahRangeLabel(int start, int end) {
    return 'Ayah $start–$end';
  }

  @override
  String singleAyahLabel(int ayah) {
    return 'Ayah $ayah';
  }

  @override
  String get savedToday => 'Saved today';

  @override
  String get savedYesterday => 'Saved yesterday';

  @override
  String savedDaysAgo(int days) {
    return 'Saved $days days ago';
  }

  @override
  String get quartersLabel => 'Quarters';

  @override
  String invalidPageRange(int minPage, int maxPage) {
    return 'Enter a page from $minPage to $maxPage';
  }

  @override
  String get themeSwatchCream => 'Cream';

  @override
  String get themeSwatchWhite => 'White';

  @override
  String get themeSwatchSepia => 'Sepia';

  @override
  String get themeSwatchMint => 'Mint';

  @override
  String get themeSwatchNight => 'Night';

  @override
  String get lightUiLabel => 'Light UI';

  @override
  String get darkUiLabel => 'Dark UI';

  @override
  String get scriptSize => 'Script Size';

  @override
  String get playingNow => 'Playing';

  @override
  String get back => 'Back';

  @override
  String get switchReadingMode => 'Switch reading mode';

  @override
  String pageBookmarkedToast(int page) {
    return 'Page $page bookmarked';
  }

  @override
  String get bookmarkRemovedToast => 'Bookmark removed';

  @override
  String get decreaseFontSize => 'Decrease script size';

  @override
  String get increaseFontSize => 'Increase script size';

  @override
  String surahNumberBadge(int number) {
    return 'Surah $number';
  }

  @override
  String get lightModeLabel => 'Light';

  @override
  String get darkModeLabel => 'Dark';

  @override
  String get toggleUiThemeTooltip => 'Toggle Light / Dark UI';

  @override
  String get livePreviewLabel => 'Live preview';

  @override
  String get arabicFontSizeLabel => 'Arabic Font Size';

  @override
  String get translationFontSizeLabel => 'Translation Font Size';

  @override
  String get nightTextBrightnessLabel => 'Night Text Brightness';

  @override
  String get nightBgBrightnessLabel => 'Night Background Brightness';

  @override
  String get verifyMushafDataDesc => 'Check offline integrity & missing pages';

  @override
  String mushafDataVerifiedToast(int count) {
    return 'All $count Mushaf pages verified';
  }

  @override
  String get activeReciterLabel => 'Active Reciter';

  @override
  String surahsSavedSummary(int saved, int total) {
    return '$saved of $total Surahs saved';
  }

  @override
  String get translationsAndTafseerLabel => 'Translations & Tafseer';

  @override
  String activeTranslationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Active Translations',
      one: '1 Active Translation',
    );
    return '$_temp0';
  }

  @override
  String downloadedForOfflineSummary(int count) {
    return '$count downloaded for offline reading';
  }

  @override
  String get viewSaved => 'View Saved';

  @override
  String get showingSaved => 'Showing Saved';

  @override
  String get filterAudioSurahsHint => 'Filter by Surah name or number...';

  @override
  String get filterAll => 'All';

  @override
  String get filterPending => 'Pending';

  @override
  String get savedLabel => 'Saved';

  @override
  String get enableLabel => 'Enable';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String get noMatchingSurahs => 'No matching Surahs';

  @override
  String get noMatchingTranslations => 'No matching translations';

  @override
  String downloadedItemToast(String name) {
    return 'Downloaded $name';
  }

  @override
  String removedAudioToast(String name) {
    return 'Removed $name audio';
  }

  @override
  String switchedReciterToast(String name) {
    return 'Switched reciter to $name';
  }

  @override
  String enabledItemToast(String name) {
    return 'Enabled $name';
  }

  @override
  String disabledItemToast(String name) {
    return 'Disabled $name';
  }

  @override
  String deletedItemToast(String name) {
    return 'Deleted $name';
  }

  @override
  String get catalogUpToDateToast => 'Translation catalog is up to date';

  @override
  String get resume => 'Resume';

  @override
  String percentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get recentShortLabel => 'Recent';

  @override
  String streakDays(int days) {
    return '${days}d streak';
  }

  @override
  String get dailyReadingGoal => 'Daily reading goal';

  @override
  String minutesGoal(int minutes) {
    return '/ $minutes min';
  }

  @override
  String get tapToListen => 'Tap to listen';

  @override
  String recitingWithQari(String qari) {
    return 'Reciting • $qari';
  }

  @override
  String savedTabCount(int count) {
    return 'Saved ($count)';
  }

  @override
  String get noSurahsFoundTitle => 'No Surahs found';

  @override
  String get noSurahsFoundSubtitle =>
      'Try clearing your search or switching the filter.';

  @override
  String get noSavedSurahsYet => 'No saved Surahs yet';

  @override
  String get noSavedSurahsSubtitle =>
      'Tap the bookmark icon on any Surah card to save it here.';

  @override
  String get savedToBookmarksToast => 'Saved to bookmarks';

  @override
  String get removedFromBookmarksToast => 'Removed from bookmarks';

  @override
  String get bookmarkedLabel => 'Bookmarked';

  @override
  String get listenToRecitation => 'Listen to Recitation';

  @override
  String get openFullReader => 'Open Reader';

  @override
  String jumpedToPageToast(int page) {
    return 'Jumped to Page $page';
  }

  @override
  String loadedJuzToast(int juz, int page) {
    return 'Loaded Juz\' $juz (Page $page)';
  }

  @override
  String playingRecitationToast(String surah, String qari) {
    return 'Playing $surah • $qari';
  }

  @override
  String get audioPausedToast => 'Audio paused';

  @override
  String recitingSurahToast(String surah) {
    return 'Reciting Surah $surah';
  }

  @override
  String openPageAction(int page) {
    return 'Open Page $page';
  }

  @override
  String get quickActionsTooltip => 'Quick Actions';

  @override
  String get recentPagesTooltip => 'Recent pages';

  @override
  String get mushafReadyTitle => 'Mushaf Ready';

  @override
  String get startReading => 'Start Reading';

  @override
  String get downloadPaused => 'Download paused';

  @override
  String get offlinePackageLabel => 'Offline Package';

  @override
  String get queuedLabel => 'Queued';

  @override
  String get packagePageImages => 'High-Res Page Images';

  @override
  String mushafPagesCount(int count) {
    return '$count pages';
  }

  @override
  String get packageAyahCoordinates => 'Ayah Coordinates';

  @override
  String get packageAyahCoordinatesDetail => 'Touch & audio sync';

  @override
  String get packageArabicDatabase => 'Arabic Text Database';

  @override
  String get packageArabicDatabaseDetail => 'Offline search & copy';
}
