import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get appTitle;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz\''**
  String get juz;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue Reading'**
  String get continueReading;

  /// No description provided for @recentPages.
  ///
  /// In en, this message translates to:
  /// **'Recent Pages'**
  String get recentPages;

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageNumber(int page);

  /// No description provided for @juzNumber.
  ///
  /// In en, this message translates to:
  /// **'Juz\' {juz}'**
  String juzNumber(int juz);

  /// No description provided for @ayahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Ayahs'**
  String ayahCount(int count);

  /// No description provided for @makki.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get makki;

  /// No description provided for @madani.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get madani;

  /// No description provided for @jumpToPageOrVerse.
  ///
  /// In en, this message translates to:
  /// **'Jump to Page or Verse'**
  String get jumpToPageOrVerse;

  /// No description provided for @pageTab.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pageTab;

  /// No description provided for @surahAyahTab.
  ///
  /// In en, this message translates to:
  /// **'Surah & Ayah'**
  String get surahAyahTab;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get addTag;

  /// No description provided for @newTag.
  ///
  /// In en, this message translates to:
  /// **'New Tag'**
  String get newTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagName;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit Tag'**
  String get editTag;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get deleteTag;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @allBookmarks.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allBookmarks;

  /// No description provided for @noBookmarksYet.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet'**
  String get noBookmarksYet;

  /// No description provided for @noBookmarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on a page or long press an ayah to save it.'**
  String get noBookmarksSubtitle;

  /// No description provided for @pageBookmark.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String pageBookmark(int page);

  /// No description provided for @mushafEdition.
  ///
  /// In en, this message translates to:
  /// **'Mushaf Edition'**
  String get mushafEdition;

  /// No description provided for @selectMushafEdition.
  ///
  /// In en, this message translates to:
  /// **'Select Mushaf Edition'**
  String get selectMushafEdition;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @notDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get notDownloaded;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @downloadMushafTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Mushaf Data'**
  String get downloadMushafTitle;

  /// No description provided for @downloadMushafDescription.
  ///
  /// In en, this message translates to:
  /// **'Download the high-resolution Mushaf page images, ayah coordinates, and Arabic text database for offline reading.'**
  String get downloadMushafDescription;

  /// No description provided for @downloadNow.
  ///
  /// In en, this message translates to:
  /// **'Download Now'**
  String get downloadNow;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading;

  /// No description provided for @extracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting...'**
  String get extracting;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get downloadComplete;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your internet connection and try again.'**
  String get downloadFailed;

  /// No description provided for @changeMushaf.
  ///
  /// In en, this message translates to:
  /// **'Change Mushaf'**
  String get changeMushaf;

  /// No description provided for @translations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get translations;

  /// No description provided for @translationManager.
  ///
  /// In en, this message translates to:
  /// **'Translation Manager'**
  String get translationManager;

  /// No description provided for @refreshCatalog.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshCatalog;

  /// No description provided for @activeTranslations.
  ///
  /// In en, this message translates to:
  /// **'Active Translations'**
  String get activeTranslations;

  /// No description provided for @availableTranslations.
  ///
  /// In en, this message translates to:
  /// **'Available Translations'**
  String get availableTranslations;

  /// No description provided for @noActiveTranslations.
  ///
  /// In en, this message translates to:
  /// **'No active translations selected. Open Translation Manager to download one.'**
  String get noActiveTranslations;

  /// No description provided for @openTranslationManager.
  ///
  /// In en, this message translates to:
  /// **'Open Translation Manager'**
  String get openTranslationManager;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @audioManager.
  ///
  /// In en, this message translates to:
  /// **'Audio Manager'**
  String get audioManager;

  /// No description provided for @selectQari.
  ///
  /// In en, this message translates to:
  /// **'Select Reciter'**
  String get selectQari;

  /// No description provided for @gapless.
  ///
  /// In en, this message translates to:
  /// **'Gapless'**
  String get gapless;

  /// No description provided for @gapped.
  ///
  /// In en, this message translates to:
  /// **'Ayah-by-Ayah'**
  String get gapped;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @previousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous Ayah'**
  String get previousAyah;

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next Ayah'**
  String get nextAyah;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playbackSpeed;

  /// No description provided for @repeatVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse Repeat'**
  String get repeatVerse;

  /// No description provided for @repeatRange.
  ///
  /// In en, this message translates to:
  /// **'Range Repeat'**
  String get repeatRange;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get repeatOff;

  /// No description provided for @repeatInfinite.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get repeatInfinite;

  /// No description provided for @preparingRecitation.
  ///
  /// In en, this message translates to:
  /// **'Preparing recitation...'**
  String get preparingRecitation;

  /// No description provided for @loadingReciter.
  ///
  /// In en, this message translates to:
  /// **'Loading {qari}...'**
  String loadingReciter(String qari);

  /// No description provided for @downloadingTimingDb.
  ///
  /// In en, this message translates to:
  /// **'Downloading timing DB for {qari}...'**
  String downloadingTimingDb(String qari);

  /// No description provided for @searchQuran.
  ///
  /// In en, this message translates to:
  /// **'Search Quran'**
  String get searchQuran;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Arabic text or active translations...'**
  String get searchHint;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get searchMinChars;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching verses found.'**
  String get noSearchResults;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String searchResultsCount(int count);

  /// No description provided for @readerAppearance.
  ///
  /// In en, this message translates to:
  /// **'Reader Appearance'**
  String get readerAppearance;

  /// No description provided for @pageTheme.
  ///
  /// In en, this message translates to:
  /// **'Page Theme'**
  String get pageTheme;

  /// No description provided for @themeCream.
  ///
  /// In en, this message translates to:
  /// **'Classic Cream'**
  String get themeCream;

  /// No description provided for @themeWhite.
  ///
  /// In en, this message translates to:
  /// **'Pure White'**
  String get themeWhite;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Warm Sepia'**
  String get themeSepia;

  /// No description provided for @themeGreen.
  ///
  /// In en, this message translates to:
  /// **'Soft Mint'**
  String get themeGreen;

  /// No description provided for @themeNight.
  ///
  /// In en, this message translates to:
  /// **'Night Mode'**
  String get themeNight;

  /// No description provided for @nightTextBrightness.
  ///
  /// In en, this message translates to:
  /// **'Night Mode Text Brightness ({value})'**
  String nightTextBrightness(int value);

  /// No description provided for @nightBgBrightness.
  ///
  /// In en, this message translates to:
  /// **'Night Mode Background Brightness ({value})'**
  String nightBgBrightness(int value);

  /// No description provided for @dualPageMode.
  ///
  /// In en, this message translates to:
  /// **'Dual-Page Spread Mode'**
  String get dualPageMode;

  /// No description provided for @dualPageModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Show two pages side by side on wide screens'**
  String get dualPageModeDesc;

  /// No description provided for @showPageInfoOverlay.
  ///
  /// In en, this message translates to:
  /// **'Show Page Header & Footer Info'**
  String get showPageInfoOverlay;

  /// No description provided for @showPageInfoOverlayDesc.
  ///
  /// In en, this message translates to:
  /// **'Surah, Juz\' and page number on each page'**
  String get showPageInfoOverlayDesc;

  /// No description provided for @translationDisplay.
  ///
  /// In en, this message translates to:
  /// **'Translation Display'**
  String get translationDisplay;

  /// No description provided for @arabicFontSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic Font Size ({size})'**
  String arabicFontSize(int size);

  /// No description provided for @translationFontSize.
  ///
  /// In en, this message translates to:
  /// **'Translation Font Size ({size})'**
  String translationFontSize(int size);

  /// No description provided for @showArabicInTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show Arabic Text in Translation View'**
  String get showArabicInTranslation;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @contentAndDownloads.
  ///
  /// In en, this message translates to:
  /// **'Content & Downloads'**
  String get contentAndDownloads;

  /// No description provided for @manageMushafData.
  ///
  /// In en, this message translates to:
  /// **'Download / Verify Mushaf Data'**
  String get manageMushafData;

  /// No description provided for @viewModeMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get viewModeMushaf;

  /// No description provided for @viewModeTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get viewModeTranslation;

  /// No description provided for @viewModeSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get viewModeSplit;

  /// No description provided for @copyAyah.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAyah;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Share Text'**
  String get shareText;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share Image'**
  String get shareImage;

  /// No description provided for @bookmarkAyah.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmarkAyah;

  /// No description provided for @tagAyah.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagAyah;

  /// No description provided for @playFromHere.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playFromHere;

  /// No description provided for @quickTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get quickTranslation;

  /// No description provided for @ayahCopied.
  ///
  /// In en, this message translates to:
  /// **'Ayah copied to clipboard'**
  String get ayahCopied;

  /// No description provided for @shareAyahImageCard.
  ///
  /// In en, this message translates to:
  /// **'Share Ayah Image Card'**
  String get shareAyahImageCard;

  /// No description provided for @shareOrSavePng.
  ///
  /// In en, this message translates to:
  /// **'Share / Save PNG'**
  String get shareOrSavePng;

  /// No description provided for @assignTags.
  ///
  /// In en, this message translates to:
  /// **'Assign Tags'**
  String get assignTags;

  /// No description provided for @mushafNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Mushaf page not downloaded yet.'**
  String get mushafNotDownloaded;

  /// No description provided for @downloadMushafBundle.
  ///
  /// In en, this message translates to:
  /// **'Download Mushaf Bundle'**
  String get downloadMushafBundle;

  /// No description provided for @hizbQuarter.
  ///
  /// In en, this message translates to:
  /// **'Hizb {hizb}, Quarter {quarter}'**
  String hizbQuarter(int hizb, int quarter);

  /// No description provided for @surahLabel.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surahLabel;

  /// No description provided for @ayahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayahLabel;

  /// No description provided for @enterPageRange.
  ///
  /// In en, this message translates to:
  /// **'Page (1 - {maxPage})'**
  String enterPageRange(int maxPage);

  /// No description provided for @filterTranslations.
  ///
  /// In en, this message translates to:
  /// **'Filter by language or name...'**
  String get filterTranslations;

  /// No description provided for @filterSurahsHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by Surah name, number, or page...'**
  String get filterSurahsHint;

  /// No description provided for @jumpToMushafPageHint.
  ///
  /// In en, this message translates to:
  /// **'Jump to Mushaf page (1–{maxPage})...'**
  String jumpToMushafPageHint(int maxPage);

  /// No description provided for @recentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent:'**
  String get recentLabel;

  /// No description provided for @allSurahs.
  ///
  /// In en, this message translates to:
  /// **'All Surahs'**
  String get allSurahs;

  /// No description provided for @juzIndex.
  ///
  /// In en, this message translates to:
  /// **'Juz\' Index'**
  String get juzIndex;

  /// No description provided for @savedBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Saved Bookmarks'**
  String get savedBookmarks;

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String savedCount(int count);

  /// No description provided for @showingRange.
  ///
  /// In en, this message translates to:
  /// **'Showing 1–{count}'**
  String showingRange(int count);

  /// No description provided for @resultsWithCount.
  ///
  /// In en, this message translates to:
  /// **'Results ({count})'**
  String resultsWithCount(int count);

  /// No description provided for @noSurahsMatched.
  ///
  /// In en, this message translates to:
  /// **'No Surahs matched “{query}”'**
  String noSurahsMatched(String query);

  /// No description provided for @resetFilter.
  ///
  /// In en, this message translates to:
  /// **'Reset filter'**
  String get resetFilter;

  /// No description provided for @appearanceWithTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance: {theme}'**
  String appearanceWithTheme(String theme);

  /// No description provided for @juzCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Juz\''**
  String juzCountLabel(int count);

  /// No description provided for @ayahRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah {start}–{end}'**
  String ayahRangeLabel(int start, int end);

  /// No description provided for @singleAyahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah {ayah}'**
  String singleAyahLabel(int ayah);

  /// No description provided for @savedToday.
  ///
  /// In en, this message translates to:
  /// **'Saved today'**
  String get savedToday;

  /// No description provided for @savedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Saved yesterday'**
  String get savedYesterday;

  /// No description provided for @savedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Saved {days} days ago'**
  String savedDaysAgo(int days);

  /// No description provided for @quartersLabel.
  ///
  /// In en, this message translates to:
  /// **'Quarters'**
  String get quartersLabel;

  /// No description provided for @invalidPageRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a page from {minPage} to {maxPage}'**
  String invalidPageRange(int minPage, int maxPage);

  /// No description provided for @themeSwatchCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get themeSwatchCream;

  /// No description provided for @themeSwatchWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get themeSwatchWhite;

  /// No description provided for @themeSwatchSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSwatchSepia;

  /// No description provided for @themeSwatchMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get themeSwatchMint;

  /// No description provided for @themeSwatchNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeSwatchNight;

  /// No description provided for @lightUiLabel.
  ///
  /// In en, this message translates to:
  /// **'Light UI'**
  String get lightUiLabel;

  /// No description provided for @darkUiLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark UI'**
  String get darkUiLabel;

  /// No description provided for @scriptSize.
  ///
  /// In en, this message translates to:
  /// **'Script Size'**
  String get scriptSize;

  /// No description provided for @playingNow.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get playingNow;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @switchReadingMode.
  ///
  /// In en, this message translates to:
  /// **'Switch reading mode'**
  String get switchReadingMode;

  /// No description provided for @pageBookmarkedToast.
  ///
  /// In en, this message translates to:
  /// **'Page {page} bookmarked'**
  String pageBookmarkedToast(int page);

  /// No description provided for @bookmarkRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemovedToast;

  /// No description provided for @decreaseFontSize.
  ///
  /// In en, this message translates to:
  /// **'Decrease script size'**
  String get decreaseFontSize;

  /// No description provided for @increaseFontSize.
  ///
  /// In en, this message translates to:
  /// **'Increase script size'**
  String get increaseFontSize;

  /// No description provided for @surahNumberBadge.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}'**
  String surahNumberBadge(int number);

  /// No description provided for @lightModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightModeLabel;

  /// No description provided for @darkModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkModeLabel;

  /// No description provided for @toggleUiThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle Light / Dark UI'**
  String get toggleUiThemeTooltip;

  /// No description provided for @livePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get livePreviewLabel;

  /// No description provided for @arabicFontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Arabic Font Size'**
  String get arabicFontSizeLabel;

  /// No description provided for @translationFontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation Font Size'**
  String get translationFontSizeLabel;

  /// No description provided for @nightTextBrightnessLabel.
  ///
  /// In en, this message translates to:
  /// **'Night Text Brightness'**
  String get nightTextBrightnessLabel;

  /// No description provided for @nightBgBrightnessLabel.
  ///
  /// In en, this message translates to:
  /// **'Night Background Brightness'**
  String get nightBgBrightnessLabel;

  /// No description provided for @verifyMushafDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Check offline integrity & missing pages'**
  String get verifyMushafDataDesc;

  /// No description provided for @mushafDataVerifiedToast.
  ///
  /// In en, this message translates to:
  /// **'All {count} Mushaf pages verified'**
  String mushafDataVerifiedToast(int count);

  /// No description provided for @activeReciterLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Reciter'**
  String get activeReciterLabel;

  /// No description provided for @surahsSavedSummary.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {total} Surahs saved'**
  String surahsSavedSummary(int saved, int total);

  /// No description provided for @translationsAndTafseerLabel.
  ///
  /// In en, this message translates to:
  /// **'Translations & Tafseer'**
  String get translationsAndTafseerLabel;

  /// No description provided for @activeTranslationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Active Translation} other{{count} Active Translations}}'**
  String activeTranslationsCount(int count);

  /// No description provided for @downloadedForOfflineSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} downloaded for offline reading'**
  String downloadedForOfflineSummary(int count);

  /// No description provided for @viewSaved.
  ///
  /// In en, this message translates to:
  /// **'View Saved'**
  String get viewSaved;

  /// No description provided for @showingSaved.
  ///
  /// In en, this message translates to:
  /// **'Showing Saved'**
  String get showingSaved;

  /// No description provided for @filterAudioSurahsHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by Surah name or number...'**
  String get filterAudioSurahsHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// No description provided for @savedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedLabel;

  /// No description provided for @enableLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableLabel;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @noMatchingSurahs.
  ///
  /// In en, this message translates to:
  /// **'No matching Surahs'**
  String get noMatchingSurahs;

  /// No description provided for @noMatchingTranslations.
  ///
  /// In en, this message translates to:
  /// **'No matching translations'**
  String get noMatchingTranslations;

  /// No description provided for @downloadedItemToast.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {name}'**
  String downloadedItemToast(String name);

  /// No description provided for @removedAudioToast.
  ///
  /// In en, this message translates to:
  /// **'Removed {name} audio'**
  String removedAudioToast(String name);

  /// No description provided for @switchedReciterToast.
  ///
  /// In en, this message translates to:
  /// **'Switched reciter to {name}'**
  String switchedReciterToast(String name);

  /// No description provided for @enabledItemToast.
  ///
  /// In en, this message translates to:
  /// **'Enabled {name}'**
  String enabledItemToast(String name);

  /// No description provided for @disabledItemToast.
  ///
  /// In en, this message translates to:
  /// **'Disabled {name}'**
  String disabledItemToast(String name);

  /// No description provided for @deletedItemToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String deletedItemToast(String name);

  /// No description provided for @catalogUpToDateToast.
  ///
  /// In en, this message translates to:
  /// **'Translation catalog is up to date'**
  String get catalogUpToDateToast;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @percentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String percentComplete(int percent);

  /// No description provided for @recentShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentShortLabel;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d streak'**
  String streakDays(int days);

  /// No description provided for @dailyReadingGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily reading goal'**
  String get dailyReadingGoal;

  /// No description provided for @minutesGoal.
  ///
  /// In en, this message translates to:
  /// **'/ {minutes} min'**
  String minutesGoal(int minutes);

  /// No description provided for @tapToListen.
  ///
  /// In en, this message translates to:
  /// **'Tap to listen'**
  String get tapToListen;

  /// No description provided for @recitingWithQari.
  ///
  /// In en, this message translates to:
  /// **'Reciting • {qari}'**
  String recitingWithQari(String qari);

  /// No description provided for @savedTabCount.
  ///
  /// In en, this message translates to:
  /// **'Saved ({count})'**
  String savedTabCount(int count);

  /// No description provided for @noSurahsFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No Surahs found'**
  String get noSurahsFoundTitle;

  /// No description provided for @noSurahsFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or switching the filter.'**
  String get noSurahsFoundSubtitle;

  /// No description provided for @noSavedSurahsYet.
  ///
  /// In en, this message translates to:
  /// **'No saved Surahs yet'**
  String get noSavedSurahsYet;

  /// No description provided for @noSavedSurahsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any Surah card to save it here.'**
  String get noSavedSurahsSubtitle;

  /// No description provided for @savedToBookmarksToast.
  ///
  /// In en, this message translates to:
  /// **'Saved to bookmarks'**
  String get savedToBookmarksToast;

  /// No description provided for @removedFromBookmarksToast.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get removedFromBookmarksToast;

  /// No description provided for @bookmarkedLabel.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarkedLabel;

  /// No description provided for @listenToRecitation.
  ///
  /// In en, this message translates to:
  /// **'Listen to Recitation'**
  String get listenToRecitation;

  /// No description provided for @openFullReader.
  ///
  /// In en, this message translates to:
  /// **'Open Reader'**
  String get openFullReader;

  /// No description provided for @jumpedToPageToast.
  ///
  /// In en, this message translates to:
  /// **'Jumped to Page {page}'**
  String jumpedToPageToast(int page);

  /// No description provided for @loadedJuzToast.
  ///
  /// In en, this message translates to:
  /// **'Loaded Juz\' {juz} (Page {page})'**
  String loadedJuzToast(int juz, int page);

  /// No description provided for @playingRecitationToast.
  ///
  /// In en, this message translates to:
  /// **'Playing {surah} • {qari}'**
  String playingRecitationToast(String surah, String qari);

  /// No description provided for @audioPausedToast.
  ///
  /// In en, this message translates to:
  /// **'Audio paused'**
  String get audioPausedToast;

  /// No description provided for @recitingSurahToast.
  ///
  /// In en, this message translates to:
  /// **'Reciting Surah {surah}'**
  String recitingSurahToast(String surah);

  /// No description provided for @openPageAction.
  ///
  /// In en, this message translates to:
  /// **'Open Page {page}'**
  String openPageAction(int page);

  /// No description provided for @quickActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActionsTooltip;

  /// No description provided for @recentPagesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Recent pages'**
  String get recentPagesTooltip;

  /// No description provided for @mushafReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Mushaf Ready'**
  String get mushafReadyTitle;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start Reading'**
  String get startReading;

  /// No description provided for @downloadPaused.
  ///
  /// In en, this message translates to:
  /// **'Download paused'**
  String get downloadPaused;

  /// No description provided for @offlinePackageLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline Package'**
  String get offlinePackageLabel;

  /// No description provided for @queuedLabel.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queuedLabel;

  /// No description provided for @packagePageImages.
  ///
  /// In en, this message translates to:
  /// **'High-Res Page Images'**
  String get packagePageImages;

  /// No description provided for @mushafPagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String mushafPagesCount(int count);

  /// No description provided for @packageAyahCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Ayah Coordinates'**
  String get packageAyahCoordinates;

  /// No description provided for @packageAyahCoordinatesDetail.
  ///
  /// In en, this message translates to:
  /// **'Touch & audio sync'**
  String get packageAyahCoordinatesDetail;

  /// No description provided for @packageArabicDatabase.
  ///
  /// In en, this message translates to:
  /// **'Arabic Text Database'**
  String get packageArabicDatabase;

  /// No description provided for @packageArabicDatabaseDetail.
  ///
  /// In en, this message translates to:
  /// **'Offline search & copy'**
  String get packageArabicDatabaseDetail;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
