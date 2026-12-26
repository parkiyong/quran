// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'القرآن الكريم';

  @override
  String get surahs => 'السور';

  @override
  String get juz => 'الأجزاء';

  @override
  String get bookmarks => 'العلامات';

  @override
  String get search => 'بحث';

  @override
  String get settings => 'الإعدادات';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String get recentPages => 'الصفحات الأخيرة';

  @override
  String pageNumber(int page) {
    return 'صفحة $page';
  }

  @override
  String juzNumber(int juz) {
    return 'الجزء $juz';
  }

  @override
  String ayahCount(int count) {
    return '$count آية';
  }

  @override
  String get makki => 'مكية';

  @override
  String get madani => 'مدنية';

  @override
  String get jumpToPageOrVerse => 'الانتقال إلى صفحة أو آية';

  @override
  String get pageTab => 'صفحة';

  @override
  String get surahAyahTab => 'سورة وآية';

  @override
  String get go => 'انتقال';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get close => 'إغلاق';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get ok => 'موافق';

  @override
  String get addTag => 'إضافة وسم';

  @override
  String get newTag => 'وسم جديد';

  @override
  String get tagName => 'اسم الوسم';

  @override
  String get editTag => 'تعديل الوسم';

  @override
  String get deleteTag => 'حذف الوسم';

  @override
  String get tags => 'الوسوم';

  @override
  String get allBookmarks => 'الكل';

  @override
  String get noBookmarksYet => 'لا توجد علامات مرجعية بعد';

  @override
  String get noBookmarksSubtitle =>
      'اضغط على أيقونة العلامة لحفظ الصفحة أو اضغط مطولاً على آية لحفظها.';

  @override
  String pageBookmark(int page) {
    return 'صفحة $page';
  }

  @override
  String get mushafEdition => 'نسخة المصحف';

  @override
  String get selectMushafEdition => 'اختر نسخة المصحف';

  @override
  String get downloaded => 'تم التنزيل';

  @override
  String get notDownloaded => 'غير منزل';

  @override
  String get active => 'نشط';

  @override
  String get downloadMushafTitle => 'تنزيل بيانات المصحف';

  @override
  String get downloadMushafDescription =>
      'قم بتنزيل صور صفحات المصحف عالية الدقة وإحداثيات الآيات وقاعدة النص العربي للقراءة دون اتصال.';

  @override
  String get downloadNow => 'تنزيل الآن';

  @override
  String get downloading => 'جاري التنزيل...';

  @override
  String get extracting => 'جاري الاستخراج...';

  @override
  String get downloadComplete => 'جاهز';

  @override
  String get downloadFailed =>
      'فشل التنزيل. تحقق من اتصال الإنترنت وحاول مرة أخرى.';

  @override
  String get changeMushaf => 'تغيير المصحف';

  @override
  String get translations => 'الترجمات والتفاسير';

  @override
  String get translationManager => 'إدارة الترجمات';

  @override
  String get refreshCatalog => 'تحديث';

  @override
  String get activeTranslations => 'الترجمات النشطة';

  @override
  String get availableTranslations => 'الترجمات المتاحة';

  @override
  String get noActiveTranslations =>
      'لم يتم اختيار ترجمة نشطة. افتح إدارة الترجمات لتنزيل ترجمة.';

  @override
  String get openTranslationManager => 'فتح إدارة الترجمات';

  @override
  String get download => 'تنزيل';

  @override
  String get audioManager => 'إدارة الصوتيات';

  @override
  String get selectQari => 'اختر القارئ';

  @override
  String get gapless => 'متصل';

  @override
  String get gapped => 'آية بآية';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get stop => 'إيقاف';

  @override
  String get previousAyah => 'الآية السابقة';

  @override
  String get nextAyah => 'الآية التالية';

  @override
  String get playbackSpeed => 'السرعة';

  @override
  String get repeatVerse => 'تكرار الآية';

  @override
  String get repeatRange => 'تكرار النطاق';

  @override
  String get repeatOff => 'إيقاف';

  @override
  String get repeatInfinite => 'مستمر';

  @override
  String get preparingRecitation => 'جاري تجهيز التلاوة...';

  @override
  String loadingReciter(String qari) {
    return 'جاري تحميل $qari...';
  }

  @override
  String downloadingTimingDb(String qari) {
    return 'جاري تنزيل بيانات التوقيت لـ $qari...';
  }

  @override
  String get searchQuran => 'البحث في القرآن';

  @override
  String get searchHint => 'ابحث في النص العربي أو الترجمات النشطة...';

  @override
  String get searchMinChars => 'أدخل حرفين على الأقل للبحث.';

  @override
  String get noSearchResults => 'لم يتم العثور على آيات مطابقة.';

  @override
  String searchResultsCount(int count) {
    return '$count نتيجة';
  }

  @override
  String get readerAppearance => 'مظهر القارئ';

  @override
  String get pageTheme => 'سمة الصفحة';

  @override
  String get themeCream => 'كريمي كلاسيكي';

  @override
  String get themeWhite => 'أبيض نقي';

  @override
  String get themeSepia => 'بني دافئ';

  @override
  String get themeGreen => 'أخضر هادئ';

  @override
  String get themeNight => 'الوضع الليلي';

  @override
  String nightTextBrightness(int value) {
    return 'سطوع النص الليلي ($value)';
  }

  @override
  String nightBgBrightness(int value) {
    return 'سطوع الخلفية الليلية ($value)';
  }

  @override
  String get dualPageMode => 'وضع الصفحتين';

  @override
  String get dualPageModeDesc => 'عرض صفحتين جنباً إلى جنب على الشاشات العريضة';

  @override
  String get showPageInfoOverlay => 'إظهار ترويسة وتذييل الصفحة';

  @override
  String get showPageInfoOverlayDesc =>
      'اسم السورة والجزء ورقم الصفحة في كل صفحة';

  @override
  String get translationDisplay => 'عرض الترجمة';

  @override
  String arabicFontSize(int size) {
    return 'حجم الخط العربي ($size)';
  }

  @override
  String translationFontSize(int size) {
    return 'حجم خط الترجمة ($size)';
  }

  @override
  String get showArabicInTranslation => 'إظهار النص العربي في عرض الترجمة';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get contentAndDownloads => 'المحتوى والتنزيلات';

  @override
  String get manageMushafData => 'تنزيل / التحقق من بيانات المصحف';

  @override
  String get viewModeMushaf => 'المصحف';

  @override
  String get viewModeTranslation => 'الترجمة';

  @override
  String get viewModeSplit => 'مقسم';

  @override
  String get copyAyah => 'نسخ';

  @override
  String get shareText => 'مشاركة نص';

  @override
  String get shareImage => 'مشاركة صورة';

  @override
  String get bookmarkAyah => 'حفظ';

  @override
  String get tagAyah => 'وسوم';

  @override
  String get playFromHere => 'استماع';

  @override
  String get quickTranslation => 'الترجمة';

  @override
  String get ayahCopied => 'تم نسخ الآية إلى الحافظة';

  @override
  String get shareAyahImageCard => 'مشاركة بطاقة الآية';

  @override
  String get shareOrSavePng => 'مشاركة / حفظ الصورة';

  @override
  String get assignTags => 'تعيين الوسوم';

  @override
  String get mushafNotDownloaded => 'صفحة المصحف غير منزلة بعد.';

  @override
  String get downloadMushafBundle => 'تنزيل حزمة المصحف';

  @override
  String hizbQuarter(int hizb, int quarter) {
    return 'الحزب $hizb، الربع $quarter';
  }

  @override
  String get surahLabel => 'السورة';

  @override
  String get ayahLabel => 'الآية';

  @override
  String enterPageRange(int maxPage) {
    return 'الصفحة (1 - $maxPage)';
  }

  @override
  String get filterTranslations => 'تصفية حسب اللغة أو الاسم...';

  @override
  String get filterSurahsHint => 'تصفية حسب اسم السورة أو الرقم أو الصفحة...';

  @override
  String jumpToMushafPageHint(int maxPage) {
    return 'الانتقال إلى صفحة المصحف (1–$maxPage)...';
  }

  @override
  String get recentLabel => 'الأخيرة:';

  @override
  String get allSurahs => 'جميع السور';

  @override
  String get juzIndex => 'فهرس الأجزاء';

  @override
  String get savedBookmarks => 'العلامات المحفوظة';

  @override
  String savedCount(int count) {
    return '$count محفوظة';
  }

  @override
  String showingRange(int count) {
    return 'عرض 1–$count';
  }

  @override
  String resultsWithCount(int count) {
    return 'النتائج ($count)';
  }

  @override
  String noSurahsMatched(String query) {
    return 'لم تطابق أي سورة «$query»';
  }

  @override
  String get resetFilter => 'إعادة التصفية';

  @override
  String appearanceWithTheme(String theme) {
    return 'المظهر: $theme';
  }

  @override
  String juzCountLabel(int count) {
    return '$count جزءاً';
  }

  @override
  String ayahRangeLabel(int start, int end) {
    return 'الآيات $start–$end';
  }

  @override
  String singleAyahLabel(int ayah) {
    return 'آية $ayah';
  }

  @override
  String get savedToday => 'حُفظت اليوم';

  @override
  String get savedYesterday => 'حُفظت أمس';

  @override
  String savedDaysAgo(int days) {
    return 'حُفظت منذ $days أيام';
  }

  @override
  String get quartersLabel => 'الأرباع';

  @override
  String invalidPageRange(int minPage, int maxPage) {
    return 'أدخل رقم صفحة من $minPage إلى $maxPage';
  }

  @override
  String get themeSwatchCream => 'كريمي';

  @override
  String get themeSwatchWhite => 'أبيض';

  @override
  String get themeSwatchSepia => 'بني';

  @override
  String get themeSwatchMint => 'نعناعي';

  @override
  String get themeSwatchNight => 'ليلي';

  @override
  String get lightUiLabel => 'واجهة فاتحة';

  @override
  String get darkUiLabel => 'واجهة داكنة';

  @override
  String get scriptSize => 'حجم الخط';

  @override
  String get playingNow => 'قيد التشغيل';

  @override
  String get back => 'رجوع';

  @override
  String get switchReadingMode => 'تبديل وضع القراءة';

  @override
  String pageBookmarkedToast(int page) {
    return 'تمت إضافة صفحة $page إلى العلامات';
  }

  @override
  String get bookmarkRemovedToast => 'تمت إزالة العلامة';

  @override
  String get decreaseFontSize => 'تصغير الخط';

  @override
  String get increaseFontSize => 'تكبير الخط';

  @override
  String surahNumberBadge(int number) {
    return 'سورة $number';
  }

  @override
  String get lightModeLabel => 'فاتح';

  @override
  String get darkModeLabel => 'داكن';

  @override
  String get toggleUiThemeTooltip => 'تبديل المظهر الفاتح والداكن';

  @override
  String get livePreviewLabel => 'معاينة مباشرة';

  @override
  String get arabicFontSizeLabel => 'حجم الخط العربي';

  @override
  String get translationFontSizeLabel => 'حجم خط الترجمة';

  @override
  String get nightTextBrightnessLabel => 'سطوع النص الليلي';

  @override
  String get nightBgBrightnessLabel => 'سطوع الخلفية الليلية';

  @override
  String get verifyMushafDataDesc =>
      'التحقق من سلامة الملفات والصفحات المفقودة';

  @override
  String mushafDataVerifiedToast(int count) {
    return 'تم التحقق من جميع صفحات المصحف ($count)';
  }

  @override
  String get activeReciterLabel => 'القارئ النشط';

  @override
  String surahsSavedSummary(int saved, int total) {
    return 'تم حفظ $saved من $total سورة';
  }

  @override
  String get translationsAndTafseerLabel => 'الترجمات والتفاسير';

  @override
  String activeTranslationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ترجمة نشطة',
      few: '$count ترجمات نشطة',
      two: 'ترجمتان نشطتان',
      one: 'ترجمة نشطة واحدة',
      zero: '0 ترجمة نشطة',
    );
    return '$_temp0';
  }

  @override
  String downloadedForOfflineSummary(int count) {
    return '$count منزّلة للقراءة دون اتصال';
  }

  @override
  String get viewSaved => 'عرض المحفوظ';

  @override
  String get showingSaved => 'المحفوظة فقط';

  @override
  String get filterAudioSurahsHint => 'تصفية حسب اسم السورة أو الرقم...';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterPending => 'غير منزل';

  @override
  String get savedLabel => 'محفوظ';

  @override
  String get enableLabel => 'تفعيل';

  @override
  String get resetFilters => 'إعادة التصفية';

  @override
  String get noMatchingSurahs => 'لا توجد سور مطابقة';

  @override
  String get noMatchingTranslations => 'لا توجد ترجمات مطابقة';

  @override
  String downloadedItemToast(String name) {
    return 'تم تنزيل $name';
  }

  @override
  String removedAudioToast(String name) {
    return 'تم حذف صوت $name';
  }

  @override
  String switchedReciterToast(String name) {
    return 'تم تغيير القارئ إلى $name';
  }

  @override
  String enabledItemToast(String name) {
    return 'تم تفعيل $name';
  }

  @override
  String disabledItemToast(String name) {
    return 'تم تعطيل $name';
  }

  @override
  String deletedItemToast(String name) {
    return 'تم حذف $name';
  }

  @override
  String get catalogUpToDateToast => 'قائمة الترجمات محدثة';

  @override
  String get resume => 'متابعة';

  @override
  String percentComplete(int percent) {
    return 'اكتمل $percent%';
  }

  @override
  String get recentShortLabel => 'الأخيرة';

  @override
  String streakDays(int days) {
    return 'سلسلة $days أيام';
  }

  @override
  String get dailyReadingGoal => 'هدف القراءة اليومي';

  @override
  String minutesGoal(int minutes) {
    return '/ $minutes د';
  }

  @override
  String get tapToListen => 'اضغط للاستماع';

  @override
  String recitingWithQari(String qari) {
    return 'تلاوة • $qari';
  }

  @override
  String savedTabCount(int count) {
    return 'المحفوظة ($count)';
  }

  @override
  String get noSurahsFoundTitle => 'لم يتم العثور على سور';

  @override
  String get noSurahsFoundSubtitle => 'جرّب مسح البحث أو تغيير عامل التصفية.';

  @override
  String get noSavedSurahsYet => 'لا توجد سور محفوظة بعد';

  @override
  String get noSavedSurahsSubtitle =>
      'اضغط على أيقونة العلامة في أي بطاقة سورة لحفظها هنا.';

  @override
  String get savedToBookmarksToast => 'تم الحفظ في العلامات';

  @override
  String get removedFromBookmarksToast => 'تمت الإزالة من العلامات';

  @override
  String get bookmarkedLabel => 'محفوظة';

  @override
  String get listenToRecitation => 'الاستماع للتلاوة';

  @override
  String get openFullReader => 'فتح المصحف';

  @override
  String jumpedToPageToast(int page) {
    return 'تم الانتقال إلى صفحة $page';
  }

  @override
  String loadedJuzToast(int juz, int page) {
    return 'تم تحميل الجزء $juz (صفحة $page)';
  }

  @override
  String playingRecitationToast(String surah, String qari) {
    return 'تشغيل $surah • $qari';
  }

  @override
  String get audioPausedToast => 'تم إيقاف الصوت مؤقتاً';

  @override
  String recitingSurahToast(String surah) {
    return 'تلاوة سورة $surah';
  }

  @override
  String openPageAction(int page) {
    return 'فتح صفحة $page';
  }

  @override
  String get quickActionsTooltip => 'إجراءات سريعة';

  @override
  String get recentPagesTooltip => 'الصفحات الأخيرة';

  @override
  String get mushafReadyTitle => 'المصحف جاهز';

  @override
  String get startReading => 'ابدأ القراءة';

  @override
  String get downloadPaused => 'تم إيقاف التنزيل مؤقتاً';

  @override
  String get offlinePackageLabel => 'حزمة دون اتصال';

  @override
  String get queuedLabel => 'في الانتظار';

  @override
  String get packagePageImages => 'صور الصفحات عالية الدقة';

  @override
  String mushafPagesCount(int count) {
    return '$count صفحة';
  }

  @override
  String get packageAyahCoordinates => 'إحداثيات الآيات';

  @override
  String get packageAyahCoordinatesDetail => 'اللمس ومزامنة الصوت';

  @override
  String get packageArabicDatabase => 'قاعدة النص العربي';

  @override
  String get packageArabicDatabaseDetail => 'البحث والنسخ دون اتصال';
}
