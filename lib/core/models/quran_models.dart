import 'dart:math' as math;

abstract final class QuranConstants {
  static const int pagesFirst = 1;
  static const int firstSura = 1;
  static const int lastSura = 114;
  static const int numberOfSuras = 114;
  static const int juzCount = 30;
  static const int minAyah = 1;
  static const int maxAyah = 286;
  static const int noPage = -1;
  static const int maxRecentPages = 5;
  static const String translationHost = 'https://quran.app/';
  static const String androidQuranDataHost = 'https://android.quran.com/data';
}

class SuraAyah implements Comparable<SuraAyah> {
  const SuraAyah(this.sura, this.ayah);

  final int sura;
  final int ayah;

  String get key => '$sura:$ayah';

  @override
  int compareTo(SuraAyah other) {
    if (sura != other.sura) return sura.compareTo(other.sura);
    return ayah.compareTo(other.ayah);
  }

  bool operator <(SuraAyah other) => compareTo(other) < 0;
  bool operator <=(SuraAyah other) => compareTo(other) <= 0;
  bool operator >(SuraAyah other) => compareTo(other) > 0;
  bool operator >=(SuraAyah other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SuraAyah && sura == other.sura && ayah == other.ayah;

  @override
  int get hashCode => Object.hash(sura, ayah);

  @override
  String toString() => '($sura:$ayah)';
}

class VerseRange {
  const VerseRange({
    required this.startSura,
    required this.startAyah,
    required this.endingSura,
    required this.endingAyah,
    this.versesInRange = -1,
  });

  final int startSura;
  final int startAyah;
  final int endingSura;
  final int endingAyah;
  final int versesInRange;

  SuraAyah get start => SuraAyah(startSura, startAyah);
  SuraAyah get end => SuraAyah(endingSura, endingAyah);

  bool contains(int sura, int ayah) {
    final target = SuraAyah(sura, ayah);
    return target >= start && target <= end;
  }
}

class QuranText {
  const QuranText({
    required this.sura,
    required this.ayah,
    required this.text,
    this.extraData,
    this.translationId,
    this.translatorName,
  });

  final int sura;
  final int ayah;
  final String text;
  final String? extraData;
  final int? translationId;
  final String? translatorName;

  QuranText copyWith({
    int? sura,
    int? ayah,
    String? text,
    String? extraData,
    int? translationId,
    String? translatorName,
  }) {
    return QuranText(
      sura: sura ?? this.sura,
      ayah: ayah ?? this.ayah,
      text: text ?? this.text,
      extraData: extraData ?? this.extraData,
      translationId: translationId ?? this.translationId,
      translatorName: translatorName ?? this.translatorName,
    );
  }
}

enum MushafType {
  madani(
    id: 'madani',
    defaultTitle: 'Madani (1405H)',
    defaultDescription: 'Classic King Fahd Complex Madani Mushaf (604 pages)',
  ),
  tajweed(
    id: 'tajweed',
    defaultTitle: 'Madani Tajweed',
    defaultDescription:
        'Color-coded Tajweed rules on the 604-page Madani Mushaf',
  ),
  warsh(
    id: 'warsh',
    defaultTitle: 'Warsh (Nafiʻ)',
    defaultDescription: 'Riwayat Warsh ʻan Nafiʻ Mushaf edition (604 pages)',
  ),
  qaloon(
    id: 'qaloon',
    defaultTitle: 'Qaloon (Nafiʻ)',
    defaultDescription: 'Riwayat Qaloon ʻan Nafiʻ Mushaf edition (604 pages)',
  ),
  naskh(
    id: 'naskh',
    defaultTitle: 'IndoPak / Naskh (15-line)',
    defaultDescription: '15-line Naskh script Mushaf (610 pages)',
  );

  const MushafType({
    required this.id,
    required this.defaultTitle,
    required this.defaultDescription,
  });

  final String id;
  final String defaultTitle;
  final String defaultDescription;

  static MushafType fromId(String id) {
    return MushafType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => MushafType.madani,
    );
  }
}

enum PageAppearance {
  lightCream(id: 'cream', label: 'Classic Cream'),
  white(id: 'white', label: 'Pure White'),
  sepia(id: 'sepia', label: 'Warm Sepia'),
  green(id: 'green', label: 'Soft Mint'),
  night(id: 'night', label: 'Night Mode');

  const PageAppearance({required this.id, required this.label});

  final String id;
  final String label;

  static PageAppearance fromId(String id) {
    return PageAppearance.values.firstWhere(
      (e) => e.id == id,
      orElse: () => PageAppearance.lightCream,
    );
  }
}

enum UiThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const UiThemeMode(this.id);

  final String id;

  static UiThemeMode fromId(String id) {
    return UiThemeMode.values.firstWhere(
      (e) => e.id == id,
      orElse: () => UiThemeMode.system,
    );
  }
}

enum ReaderViewMode {
  mushafPage('mushaf_page'),
  translation('translation'),
  splitMushafAndTranslation('split');

  const ReaderViewMode(this.id);

  final String id;

  static ReaderViewMode fromId(String id) {
    return ReaderViewMode.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ReaderViewMode.mushafPage,
    );
  }
}

class AyahRect {
  const AyahRect({
    this.left = 0,
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;
  bool get isEmpty => left >= right || top >= bottom;

  bool containsPoint(double x, double y) =>
      !isEmpty && x >= left && x <= right && y >= top && y <= bottom;

  bool containsRect(AyahRect other) =>
      !isEmpty &&
      !other.isEmpty &&
      left <= other.left &&
      top <= other.top &&
      right >= other.right &&
      bottom >= other.bottom;

  AyahRect union(AyahRect other) {
    if (other.isEmpty) return this;
    if (isEmpty) return other;
    return AyahRect(
      left: math.min(left, other.left),
      top: math.min(top, other.top),
      right: math.max(right, other.right),
      bottom: math.max(bottom, other.bottom),
    );
  }

  AyahRect copyWith({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return AyahRect(
      left: left ?? this.left,
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahRect &&
          left == other.left &&
          top == other.top &&
          right == other.right &&
          bottom == other.bottom;

  @override
  int get hashCode => Object.hash(left, top, right, bottom);
}

class AyahBounds {
  const AyahBounds({
    required this.line,
    required this.position,
    required this.bounds,
  });

  factory AyahBounds.fromInts({
    required int line,
    required int position,
    required int minX,
    required int minY,
    required int maxX,
    required int maxY,
  }) {
    return AyahBounds(
      line: line,
      position: position,
      bounds: AyahRect(
        left: minX.toDouble(),
        top: minY.toDouble(),
        right: maxX.toDouble(),
        bottom: maxY.toDouble(),
      ),
    );
  }

  final int line;
  final int position;
  final AyahRect bounds;

  AyahBounds engulf(AyahBounds other) => AyahBounds(
    line: line,
    position: position,
    bounds: bounds.union(other.bounds),
  );

  AyahBounds withBounds(AyahRect newBounds) =>
      AyahBounds(line: line, position: position, bounds: newBounds);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahBounds &&
          line == other.line &&
          position == other.position &&
          bounds == other.bounds;

  @override
  int get hashCode => Object.hash(line, position, bounds);
}

class SuraHeaderLocation {
  const SuraHeaderLocation({
    required this.sura,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final int sura;
  final int x;
  final int y;
  final int width;
  final int height;
}

class AyahMarkerLocation {
  const AyahMarkerLocation({
    required this.sura,
    required this.ayah,
    required this.x,
    required this.y,
  });

  final int sura;
  final int ayah;
  final int x;
  final int y;
}

class PageCoordinates {
  const PageCoordinates({
    required this.page,
    required this.pageBounds,
    this.suraHeaders = const [],
    this.ayahMarkers = const [],
  });

  final int page;
  final AyahRect pageBounds;
  final List<SuraHeaderLocation> suraHeaders;
  final List<AyahMarkerLocation> ayahMarkers;
}

class AyahCoordinates {
  const AyahCoordinates({
    required this.page,
    required this.ayahCoordinates,
    this.ayahLineCoordinates = const {},
    this.underlineRaiseRatio = 0,
  });

  final int page;
  final Map<String, List<AyahBounds>> ayahCoordinates;
  final Map<String, List<AyahBounds>> ayahLineCoordinates;
  final double underlineRaiseRatio;

  SuraAyah? findAyahAt(double imageX, double imageY) {
    for (final entry in ayahCoordinates.entries) {
      for (final b in entry.value) {
        if (b.bounds.containsPoint(imageX, imageY)) {
          return _parseKey(entry.key);
        }
      }
    }

    String? bestKey;
    double bestDist = 24;
    for (final entry in ayahCoordinates.entries) {
      for (final b in entry.value) {
        final r = b.bounds;
        final dx = imageX < r.left
            ? r.left - imageX
            : (imageX > r.right ? imageX - r.right : 0.0);
        final dy = imageY < r.top
            ? r.top - imageY
            : (imageY > r.bottom ? imageY - r.bottom : 0.0);
        final dist = dx + dy;
        if (dist < bestDist) {
          bestDist = dist;
          bestKey = entry.key;
        }
      }
    }
    return bestKey == null ? null : _parseKey(bestKey);
  }

  static SuraAyah? _parseKey(String key) {
    final parts = key.split(':');
    if (parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null) return null;
    return SuraAyah(s, a);
  }

  static Map<String, List<AyahBounds>> consolidateByLine(
    Map<String, List<AyahBounds>> raw,
  ) {
    return raw.map((key, list) {
      final merged = <AyahBounds>[];
      for (final b in list) {
        if (merged.isNotEmpty && merged.last.line == b.line) {
          merged[merged.length - 1] = merged.last.engulf(b);
        } else {
          merged.add(b);
        }
      }
      return MapEntry(key, merged);
    });
  }
}

class Bookmark {
  const Bookmark({
    required this.id,
    this.sura,
    this.ayah,
    required this.page,
    this.timestamp = 0,
    this.tags = const [],
    this.ayahText,
  });

  final int id;
  final int? sura;
  final int? ayah;
  final int page;
  final int timestamp;
  final List<int> tags;
  final String? ayahText;

  bool get isPageBookmark => sura == null || ayah == null;
  SuraAyah? get suraAyah =>
      sura != null && ayah != null ? SuraAyah(sura!, ayah!) : null;
}

class Tag {
  const Tag({required this.id, required this.name, this.timestamp = 0});

  final int id;
  final String name;
  final int timestamp;
}

class RecentPage {
  const RecentPage({required this.page, required this.timestamp});

  final int page;
  final int timestamp;
}

class Qari {
  const Qari({
    required this.id,
    required this.nameKey,
    required this.defaultName,
    required this.url,
    required this.path,
    this.hasGaplessAlternative = false,
    this.db,
  });

  final int id;
  final String nameKey;
  final String defaultName;
  final String url;
  final String path;
  final bool hasGaplessAlternative;
  final String? db;

  String get name => defaultName;
  bool get isGapless => db != null && db!.isNotEmpty;
  String? get databaseName {
    final value = db;
    if (value == null || value.isEmpty) return null;
    return value.endsWith('.db') ? value : '$value.db';
  }

  String gaplessSuraUrl(int sura) =>
      '$url${sura.toString().padLeft(3, '0')}.mp3';

  String gappedAyahUrl(int sura, int ayah) =>
      '$url${sura.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}

class Translation {
  const Translation({
    required this.id,
    this.minimumVersion = 1,
    this.currentVersion = 1,
    this.displayName = '',
    this.downloadType = 'translation',
    this.fileName = '',
    this.fileUrl = '',
    this.saveTo = 'databases',
    this.languageCode = 'en',
    this.translator,
    this.translatorForeign,
    this.fileSizeBytes,
  });

  factory Translation.fromJson(Map<String, dynamic> json) {
    return Translation(
      id: (json['id'] as num?)?.toInt() ?? 0,
      minimumVersion: (json['minimum_version'] as num?)?.toInt() ?? 1,
      currentVersion: (json['current_version'] as num?)?.toInt() ?? 1,
      displayName: (json['displayName'] as String?) ?? '',
      downloadType: (json['downloadType'] as String?) ?? 'translation',
      fileName: (json['fileName'] as String?) ?? '',
      fileUrl: (json['fileUrl'] as String?) ?? '',
      saveTo: (json['saveTo'] as String?) ?? 'databases',
      languageCode: json['languageCode'] as String?,
      translator: json['translator'] as String?,
      translatorForeign: json['translator_foreign'] as String?,
      fileSizeBytes:
          (json['fileSize'] as num?)?.toInt() ??
          (json['file_size'] as num?)?.toInt() ??
          (json['size'] as num?)?.toInt(),
    );
  }

  final int id;
  final int minimumVersion;
  final int currentVersion;
  final String displayName;
  final String downloadType;
  final String fileName;
  final String fileUrl;
  final String saveTo;
  final String? languageCode;
  final String? translator;
  final String? translatorForeign;
  final int? fileSizeBytes;

  String get displayTranslator {
    if (translatorForeign != null && translatorForeign!.trim().isNotEmpty) {
      return translatorForeign!;
    }
    if (translator != null && translator!.trim().isNotEmpty) {
      return translator!;
    }
    return displayName;
  }
}

class TranslationItem {
  const TranslationItem({
    required this.translation,
    this.localVersion = -1,
    this.displayOrder = -1,
    this.isActive = false,
  });

  final Translation translation;
  final int localVersion;
  final int displayOrder;
  final bool isActive;

  bool get isDownloaded => localVersion > 0;
  bool get needsUpgrade =>
      isDownloaded && translation.currentVersion > localVersion;
}

class SearchResultItem {
  const SearchResultItem({
    required this.sura,
    required this.ayah,
    required this.page,
    required this.text,
    required this.sourceTitle,
    required this.isArabic,
  });

  final int sura;
  final int ayah;
  final int page;
  final String text;
  final String sourceTitle;
  final bool isArabic;
}

class VerseTranslationEntry {
  const VerseTranslationEntry({
    required this.translatorName,
    required this.text,
  });

  final String translatorName;
  final QuranText text;
}

class VerseWithTranslations {
  const VerseWithTranslations({
    required this.sura,
    required this.ayah,
    required this.arabicText,
    required this.translations,
  });

  final int sura;
  final int ayah;
  final String arabicText;
  final List<VerseTranslationEntry> translations;
}

class QuranAppSettings {
  const QuranAppSettings({
    this.mushafType = MushafType.madani,
    this.pageAppearance = PageAppearance.lightCream,
    this.uiThemeMode = UiThemeMode.system,
    this.nightModeTextBrightness = 255,
    this.nightModeBackgroundBrightness = 0,
    this.readerViewMode = ReaderViewMode.mushafPage,
    this.isDualPageEnabled = false,
    this.showPageInfoOverlay = true,
    this.showSidelines = false,
    this.arabicFontSize = 26,
    this.translationFontSize = 15,
    this.showArabicInTranslation = true,
    this.activeTranslationFileNames = const [],
    this.selectedQariId = 0,
    this.audioPlaybackSpeed = 1.0,
    this.audioRepeatVerseCount = 0,
    this.audioRepeatRangeCount = 0,
    this.lastPageByMushaf = const {},
    this.showSuraTranslatedName = true,
    this.useArabicNames = false,
    this.appLocaleCode,
  });

  factory QuranAppSettings.fromJson(Map<String, dynamic> json) {
    final rawLastPages = json['lastPageByMushaf'];
    final lastPages = <String, int>{};
    if (rawLastPages is Map) {
      for (final entry in rawLastPages.entries) {
        final v = entry.value;
        if (entry.key is String && v is num) {
          lastPages[entry.key as String] = v.toInt();
        }
      }
    }

    final rawActive = json['activeTranslationFileNames'];
    final activeList = <String>[];
    if (rawActive is List) {
      for (final item in rawActive) {
        if (item is String) activeList.add(item);
      }
    }

    return QuranAppSettings(
      mushafType: MushafType.fromId(
        (json['mushafType'] as String?) ?? 'madani',
      ),
      pageAppearance: PageAppearance.fromId(
        (json['pageAppearance'] as String?) ?? 'cream',
      ),
      uiThemeMode: UiThemeMode.fromId(
        (json['uiThemeMode'] as String?) ?? 'system',
      ),
      nightModeTextBrightness:
          ((json['nightModeTextBrightness'] as num?)?.toInt() ?? 255).clamp(
            50,
            255,
          ),
      nightModeBackgroundBrightness:
          ((json['nightModeBackgroundBrightness'] as num?)?.toInt() ?? 0).clamp(
            0,
            150,
          ),
      readerViewMode: ReaderViewMode.fromId(
        (json['readerViewMode'] as String?) ?? 'mushaf_page',
      ),
      isDualPageEnabled: (json['isDualPageEnabled'] as bool?) ?? false,
      showPageInfoOverlay: (json['showPageInfoOverlay'] as bool?) ?? true,
      showSidelines: (json['showSidelines'] as bool?) ?? false,
      arabicFontSize: ((json['arabicFontSize'] as num?)?.toDouble() ?? 26.0)
          .clamp(14, 48),
      translationFontSize:
          ((json['translationFontSize'] as num?)?.toDouble() ?? 15.0).clamp(
            12,
            32,
          ),
      showArabicInTranslation:
          (json['showArabicInTranslation'] as bool?) ?? true,
      activeTranslationFileNames: activeList,
      selectedQariId: (json['selectedQariId'] as num?)?.toInt() ?? 0,
      audioPlaybackSpeed:
          ((json['audioPlaybackSpeed'] as num?)?.toDouble() ?? 1.0).clamp(
            0.5,
            2.0,
          ),
      audioRepeatVerseCount:
          (json['audioRepeatVerseCount'] as num?)?.toInt() ?? 0,
      audioRepeatRangeCount:
          (json['audioRepeatRangeCount'] as num?)?.toInt() ?? 0,
      lastPageByMushaf: lastPages,
      showSuraTranslatedName: (json['showSuraTranslatedName'] as bool?) ?? true,
      useArabicNames: (json['useArabicNames'] as bool?) ?? false,
      appLocaleCode: json['appLocaleCode'] as String?,
    );
  }

  final MushafType mushafType;
  final PageAppearance pageAppearance;
  final UiThemeMode uiThemeMode;
  final int nightModeTextBrightness;
  final int nightModeBackgroundBrightness;
  final ReaderViewMode readerViewMode;
  final bool isDualPageEnabled;
  final bool showPageInfoOverlay;
  final bool showSidelines;
  final double arabicFontSize;
  final double translationFontSize;
  final bool showArabicInTranslation;
  final List<String> activeTranslationFileNames;
  final int selectedQariId;
  final double audioPlaybackSpeed;
  final int audioRepeatVerseCount;
  final int audioRepeatRangeCount;
  final Map<String, int> lastPageByMushaf;
  final bool showSuraTranslatedName;
  final bool useArabicNames;
  final String? appLocaleCode;

  Map<String, dynamic> toJson() => {
    'mushafType': mushafType.id,
    'pageAppearance': pageAppearance.id,
    'uiThemeMode': uiThemeMode.id,
    'nightModeTextBrightness': nightModeTextBrightness,
    'nightModeBackgroundBrightness': nightModeBackgroundBrightness,
    'readerViewMode': readerViewMode.id,
    'isDualPageEnabled': isDualPageEnabled,
    'showPageInfoOverlay': showPageInfoOverlay,
    'showSidelines': showSidelines,
    'arabicFontSize': arabicFontSize,
    'translationFontSize': translationFontSize,
    'showArabicInTranslation': showArabicInTranslation,
    'activeTranslationFileNames': activeTranslationFileNames,
    'selectedQariId': selectedQariId,
    'audioPlaybackSpeed': audioPlaybackSpeed,
    'audioRepeatVerseCount': audioRepeatVerseCount,
    'audioRepeatRangeCount': audioRepeatRangeCount,
    'lastPageByMushaf': lastPageByMushaf,
    'showSuraTranslatedName': showSuraTranslatedName,
    'useArabicNames': useArabicNames,
    'appLocaleCode': appLocaleCode,
  };

  static const Object _unset = Object();

  QuranAppSettings copyWith({
    MushafType? mushafType,
    PageAppearance? pageAppearance,
    UiThemeMode? uiThemeMode,
    int? nightModeTextBrightness,
    int? nightModeBackgroundBrightness,
    ReaderViewMode? readerViewMode,
    bool? isDualPageEnabled,
    bool? showPageInfoOverlay,
    bool? showSidelines,
    double? arabicFontSize,
    double? translationFontSize,
    bool? showArabicInTranslation,
    List<String>? activeTranslationFileNames,
    int? selectedQariId,
    double? audioPlaybackSpeed,
    int? audioRepeatVerseCount,
    int? audioRepeatRangeCount,
    Map<String, int>? lastPageByMushaf,
    bool? showSuraTranslatedName,
    bool? useArabicNames,
    Object? appLocaleCode = _unset,
  }) {
    return QuranAppSettings(
      mushafType: mushafType ?? this.mushafType,
      pageAppearance: pageAppearance ?? this.pageAppearance,
      uiThemeMode: uiThemeMode ?? this.uiThemeMode,
      nightModeTextBrightness:
          nightModeTextBrightness ?? this.nightModeTextBrightness,
      nightModeBackgroundBrightness:
          nightModeBackgroundBrightness ?? this.nightModeBackgroundBrightness,
      readerViewMode: readerViewMode ?? this.readerViewMode,
      isDualPageEnabled: isDualPageEnabled ?? this.isDualPageEnabled,
      showPageInfoOverlay: showPageInfoOverlay ?? this.showPageInfoOverlay,
      showSidelines: showSidelines ?? this.showSidelines,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      showArabicInTranslation:
          showArabicInTranslation ?? this.showArabicInTranslation,
      activeTranslationFileNames:
          activeTranslationFileNames ?? this.activeTranslationFileNames,
      selectedQariId: selectedQariId ?? this.selectedQariId,
      audioPlaybackSpeed: audioPlaybackSpeed ?? this.audioPlaybackSpeed,
      audioRepeatVerseCount:
          audioRepeatVerseCount ?? this.audioRepeatVerseCount,
      audioRepeatRangeCount:
          audioRepeatRangeCount ?? this.audioRepeatRangeCount,
      lastPageByMushaf: lastPageByMushaf ?? this.lastPageByMushaf,
      showSuraTranslatedName:
          showSuraTranslatedName ?? this.showSuraTranslatedName,
      useArabicNames: useArabicNames ?? this.useArabicNames,
      appLocaleCode: identical(appLocaleCode, _unset)
          ? this.appLocaleCode
          : appLocaleCode as String?,
    );
  }
}
