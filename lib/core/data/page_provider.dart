import '../models/quran_models.dart';
import 'quran_data_sources.dart';

abstract class PageProvider {
  MushafType get mushafType;
  QuranDataSource get dataSource;
  String get widthParam;
  int get imageVersion;
  String get imagesBaseUrl;
  String get imagesZipBaseUrl;
  String get ayahInfoBaseUrl;
  String get databasesBaseUrl;
  String get audioDatabasesBaseUrl;
  String get arabicDatabaseName;
  String get arabicDatabaseZipUrl;
  String get directoryPrefix;
  List<Qari> get qaris;
  int get defaultQariId;

  String get zipFileUrl => '${imagesZipBaseUrl}images$widthParam.zip';
  String get ayahInfoFileName => 'ayahinfo$widthParam.db';
  String get ayahInfoZipUrl => '${ayahInfoBaseUrl}ayahinfo$widthParam.zip';

  String pageImageUrl(int page) {
    final pageStr = page.toString().padLeft(3, '0');
    return '${imagesBaseUrl}width$widthParam/page$pageStr.png';
  }

  int get pageWidth =>
      int.tryParse(widthParam.replaceFirst('_', '')) ?? 1024;

  double get estimatedImagesMb;
  double get estimatedAyahInfoMb;
  double get estimatedArabicDbMb;
  double get estimatedTotalMb =>
      estimatedImagesMb + estimatedAyahInfoMb + estimatedArabicDbMb;
}

abstract final class DefaultQariCatalog {
  static const List<Qari> qaris = [
    Qari(
      id: 0,
      nameKey: 'qari_minshawi_murattal_gapless',
      defaultName: 'Minshawi Murattal',
      url: 'https://download.quranicaudio.com/quran/muhammad_siddeeq_al-minshaawee/',
      path: 'minshawi_murattal',
      db: 'minshawi_murattal',
    ),
    Qari(
      id: 1,
      nameKey: 'qari_husary_gapless',
      defaultName: 'Mahmoud Khalil Al-Husary',
      url: 'https://download.quranicaudio.com/quran/mahmood_khaleel_al-husaree/',
      path: 'husary',
      db: 'husary',
    ),
    Qari(
      id: 2,
      nameKey: 'qari_afasy_gapless',
      defaultName: 'Mishary Rashid Al-Afasy',
      url: 'https://download.quranicaudio.com/quran/mishaari_raashid_al_3afaasee/',
      path: 'mishari_alafasy',
      db: 'mishari_alafasy',
    ),
    Qari(
      id: 3,
      nameKey: 'qari_sudais_gapless',
      defaultName: 'Abdurrahman As-Sudais',
      url: 'https://download.quranicaudio.com/quran/abdurrahmaan_as-sudays/',
      path: 'abdurrahmaan_as-sudays',
      db: 'abdurrahmaan_as-sudays',
    ),
    Qari(
      id: 4,
      nameKey: 'qari_shuraym_gapless',
      defaultName: 'Saood Ash-Shuraym',
      url: 'https://download.quranicaudio.com/quran/sa3ood_al-shuraym/',
      path: 'sa3ood_al-shuraym',
      db: 'sa3ood_al-shuraym',
    ),
    Qari(
      id: 5,
      nameKey: 'qari_shatri_gapless',
      defaultName: 'Abu Bakr Ash-Shatri',
      url: 'https://download.quranicaudio.com/quran/abu_bakr_ash-shaatree/',
      path: 'abu_bakr_ash-shaatree',
      db: 'abu_bakr_ash-shaatree',
    ),
    Qari(
      id: 6,
      nameKey: 'qari_saad_al_ghamidi_gapless',
      defaultName: 'Saad Al-Ghamdi',
      url: 'https://download.quranicaudio.com/quran/sa3d_al-ghaamidi/complete/',
      path: 'sa3d_al-ghaamidi',
      db: 'sa3d_al-ghaamidi',
    ),
    Qari(
      id: 7,
      nameKey: 'qari_muaiqly_gapless',
      defaultName: 'Maher Al Muaiqly',
      url: 'https://download.quranicaudio.com/quran/maher_256/',
      path: 'maher_al_muaiqly',
      db: 'maher_al_muaiqly',
    ),
    Qari(
      id: 8,
      nameKey: 'qari_yasser_dussary_gapless',
      defaultName: 'Yasser Ad-Dussary',
      url: 'https://download.quranicaudio.com/quran/yasser_ad-dussary/',
      path: 'yasser_ad-dussary',
      db: 'yasser_ad-dussary',
    ),
    Qari(
      id: 9,
      nameKey: 'qari_ayyoub_gapless',
      defaultName: 'Muhammad Ayyoub',
      url: 'https://download.quranicaudio.com/quran/muhammad_ayyoob/',
      path: 'muhammad_ayyoob',
      db: 'muhammad_ayyoob',
    ),
    Qari(
      id: 10,
      nameKey: 'qari_hudhayfi_gapless',
      defaultName: 'Ali Al-Hudhaify',
      url: 'https://download.quranicaudio.com/quran/ali_al-hudhaify/',
      path: 'ali_al-hudhaify',
      db: 'ali_al-hudhaify',
    ),
    Qari(
      id: 11,
      nameKey: 'qari_abdulbaset_gapless',
      defaultName: 'Abd Al-Basit',
      url: 'https://download.quranicaudio.com/quran/abdul_basit_murattal/',
      path: 'abdul_basit_murattal',
      db: 'abdul_basit_murattal',
    ),
    Qari(
      id: 12,
      nameKey: 'qari_afasy',
      defaultName: 'Mishary Al-Afasy (Ayah-by-Ayah Gapped)',
      url: 'https://mirrors.quranicaudio.com/everyayah/Alafasy_128kbps/',
      path: 'afasy_gapped',
      hasGaplessAlternative: true,
    ),
    Qari(
      id: 13,
      nameKey: 'qari_husary_mujawwad',
      defaultName: 'Husary (Ayah-by-Ayah Gapped)',
      url: 'https://mirrors.quranicaudio.com/everyayah/Husary_128kbps/',
      path: 'husary_gapped',
      hasGaplessAlternative: true,
    ),
    Qari(
      id: 14,
      nameKey: 'qari_basfar',
      defaultName: 'Abdullah Basfar (Ayah-by-Ayah Gapped)',
      url: 'https://mirrors.quranicaudio.com/everyayah/Abdullah_Basfar_192kbps/',
      path: 'basfar_gapped',
    ),
    Qari(
      id: 15,
      nameKey: 'qari_abdulbaset',
      defaultName: 'Abd Al-Basit (Ayah-by-Ayah Gapped)',
      url: 'https://mirrors.quranicaudio.com/everyayah/Abdul_Basit_Murattal_192kbps/',
      path: 'abdulbaset_gapped',
      hasGaplessAlternative: true,
    ),
  ];

  static Qari byId(int id) =>
      qaris.firstWhere((q) => q.id == id, orElse: () => qaris.first);
}

class MadaniPageProvider extends PageProvider {
  @override
  MushafType get mushafType => MushafType.madani;
  @override
  final QuranDataSource dataSource = MadaniDataSource();
  @override
  String get widthParam => '_1024';
  @override
  int get imageVersion => 8;
  static const _baseUrl = 'https://android.quran.com/data';
  @override
  String get imagesBaseUrl => '$_baseUrl/';
  @override
  String get imagesZipBaseUrl => '$_baseUrl/zips/';
  @override
  String get ayahInfoBaseUrl => '$_baseUrl/databases/ayahinfo/';
  @override
  String get databasesBaseUrl => '$_baseUrl/databases/';
  @override
  String get audioDatabasesBaseUrl => '$_baseUrl/databases/audio/';
  @override
  String get arabicDatabaseName => 'quran.ar.uthmani.v2.db';
  @override
  String get arabicDatabaseZipUrl => '${databasesBaseUrl}quran.ar.uthmani.v2.db.zip';
  @override
  String get directoryPrefix => 'madani';
  @override
  List<Qari> get qaris => DefaultQariCatalog.qaris;
  @override
  int get defaultQariId => 2;
  @override
  double get estimatedImagesMb => 52.0;
  @override
  double get estimatedAyahInfoMb => 4.9;
  @override
  double get estimatedArabicDbMb => 3.6;
}

class TajweedPageProvider extends PageProvider {
  @override
  MushafType get mushafType => MushafType.tajweed;
  @override
  final QuranDataSource dataSource = TajweedDataSource();
  @override
  String get widthParam => '_1280';
  @override
  int get imageVersion => 2;
  static const _baseUrl = 'https://android.quran.com/data/tajweed';
  @override
  String get imagesBaseUrl => '$_baseUrl/';
  @override
  String get imagesZipBaseUrl => '$_baseUrl/zips/';
  @override
  String get ayahInfoBaseUrl => '$_baseUrl/databases/ayahinfo/';
  @override
  String get databasesBaseUrl => 'https://android.quran.com/data/databases/';
  @override
  String get audioDatabasesBaseUrl =>
      'https://android.quran.com/data/databases/audio/';
  @override
  String get arabicDatabaseName => 'quran.ar.uthmani.v2.db';
  @override
  String get arabicDatabaseZipUrl => '${databasesBaseUrl}quran.ar.uthmani.v2.db.zip';
  @override
  String get directoryPrefix => 'tajweed';
  @override
  List<Qari> get qaris => DefaultQariCatalog.qaris;
  @override
  int get defaultQariId => 2;
  @override
  double get estimatedImagesMb => 78.5;
  @override
  double get estimatedAyahInfoMb => 5.2;
  @override
  double get estimatedArabicDbMb => 3.6;
}

class WarshPageProvider extends PageProvider {
  @override
  MushafType get mushafType => MushafType.warsh;
  @override
  final QuranDataSource dataSource = WarshDataSource();
  @override
  String get widthParam => '_1188';
  @override
  int get imageVersion => 2;
  static const _baseUrl = 'https://android.quran.com/data/warsh/v2';
  @override
  String get imagesBaseUrl => '$_baseUrl/';
  @override
  String get imagesZipBaseUrl => '$_baseUrl/zips/';
  @override
  String get ayahInfoBaseUrl => '$_baseUrl/databases/ayahinfo/';
  @override
  String get databasesBaseUrl => 'https://android.quran.com/data/databases/';
  @override
  String get audioDatabasesBaseUrl =>
      'https://android.quran.com/data/databases/audio/';
  @override
  String get arabicDatabaseName => 'quran.ar.warsh.db';
  @override
  String get arabicDatabaseZipUrl => '${databasesBaseUrl}quran.ar.warsh.db.zip';
  @override
  String get directoryPrefix => 'warsh';
  @override
  List<Qari> get qaris => DefaultQariCatalog.qaris;
  @override
  int get defaultQariId => 1;
  @override
  double get estimatedImagesMb => 62.4;
  @override
  double get estimatedAyahInfoMb => 4.8;
  @override
  double get estimatedArabicDbMb => 3.8;
}

class QaloonPageProvider extends PageProvider {
  @override
  MushafType get mushafType => MushafType.qaloon;
  @override
  final QuranDataSource dataSource = QaloonDataSource();
  @override
  String get widthParam => '_1152';
  @override
  int get imageVersion => 2;
  static const _baseUrl = 'https://android.quran.com/data/qaloon/v2';
  @override
  String get imagesBaseUrl => '$_baseUrl/';
  @override
  String get imagesZipBaseUrl => '$_baseUrl/zips/';
  @override
  String get ayahInfoBaseUrl => '$_baseUrl/databases/ayahinfo/';
  @override
  String get databasesBaseUrl => 'https://android.quran.com/data/databases/';
  @override
  String get audioDatabasesBaseUrl =>
      'https://android.quran.com/data/databases/audio/';
  @override
  String get arabicDatabaseName => 'quran.ar.uthmani.v2.db';
  @override
  String get arabicDatabaseZipUrl => '${databasesBaseUrl}quran.ar.uthmani.v2.db.zip';
  @override
  String get directoryPrefix => 'qaloon';
  @override
  List<Qari> get qaris => DefaultQariCatalog.qaris;
  @override
  int get defaultQariId => 1;
  @override
  double get estimatedImagesMb => 58.2;
  @override
  double get estimatedAyahInfoMb => 4.6;
  @override
  double get estimatedArabicDbMb => 3.6;
}

class NaskhPageProvider extends PageProvider {
  @override
  MushafType get mushafType => MushafType.naskh;
  @override
  final QuranDataSource dataSource = NaskhDataSource();
  @override
  String get widthParam => '_1152';
  @override
  int get imageVersion => 2;
  static const _baseUrl = 'https://android.quran.com/data/naskh';
  @override
  String get imagesBaseUrl => '$_baseUrl/';
  @override
  String get imagesZipBaseUrl => '$_baseUrl/zips/';
  @override
  String get ayahInfoBaseUrl => '$_baseUrl/databases/ayahinfo/';
  @override
  String get databasesBaseUrl => 'https://android.quran.com/data/databases/';
  @override
  String get audioDatabasesBaseUrl =>
      'https://android.quran.com/data/databases/audio/';
  @override
  String get arabicDatabaseName => 'quran.ar.uthmani.v2.db';
  @override
  String get arabicDatabaseZipUrl => '${databasesBaseUrl}quran.ar.uthmani.v2.db.zip';
  @override
  String get directoryPrefix => 'naskh';
  @override
  List<Qari> get qaris => DefaultQariCatalog.qaris;
  @override
  int get defaultQariId => 2;
  @override
  double get estimatedImagesMb => 63.6;
  @override
  double get estimatedAyahInfoMb => 4.8;
  @override
  double get estimatedArabicDbMb => 3.6;
}

abstract final class PageProviderRegistry {
  static final Map<MushafType, PageProvider> _providers = {
    MushafType.madani: MadaniPageProvider(),
    MushafType.tajweed: TajweedPageProvider(),
    MushafType.warsh: WarshPageProvider(),
    MushafType.qaloon: QaloonPageProvider(),
    MushafType.naskh: NaskhPageProvider(),
  };

  static List<PageProvider> get allProviders =>
      List.unmodifiable(_providers.values);

  static PageProvider getProvider(MushafType type) =>
      _providers[type] ?? _providers[MushafType.madani]!;

  static PageProvider getProviderById(String id) =>
      getProvider(MushafType.fromId(id));
}
