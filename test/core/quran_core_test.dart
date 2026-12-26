import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/data/page_provider.dart';
import 'package:quran/core/data/quran_data_sources.dart';
import 'package:quran/core/data/quran_display_data.dart';
import 'package:quran/core/data/quran_info.dart';
import 'package:quran/core/models/quran_models.dart';

void main() {
  group('QuranInfo', () {
    test('Madani page, sura, ayah, and juz mappings match specification', () {
      final info = QuranInfo(MadaniDataSource());
      expect(info.numberOfPages, 604);
      expect(info.getPageNumberForSura(1), 1);
      expect(info.getPageNumberForSura(2), 2);
      expect(info.getPageNumberForSura(114), 604);
      expect(info.getNumberOfAyahs(1), 7);
      expect(info.getNumberOfAyahs(2), 286);
      expect(info.getNumberOfAyahs(114), 6);
      expect(info.getJuzFromPage(1), 1);
      expect(info.getJuzFromPage(22), 2);
      expect(info.getJuzFromPage(582), 30);
      expect(info.getPageFromSuraAyah(114, 6), 604);
      expect(info.getNumberOfAyahsInQuran(), 6236);
    });

    test('verse range and next/previous ayah navigation across sura boundaries', () {
      final info = QuranInfo(MadaniDataSource());
      final range = info.getVerseRangeForPage(1);
      expect(range.start, const SuraAyah(1, 1));
      expect(range.end, const SuraAyah(1, 7));
      expect(range.versesInRange, 7);

      expect(info.getNextAyah(const SuraAyah(1, 7)), const SuraAyah(2, 1));
      expect(info.getPreviousAyah(const SuraAyah(2, 1)), const SuraAyah(1, 7));
      expect(info.getPreviousAyah(const SuraAyah(1, 1)), isNull);
      expect(info.getNextAyah(const SuraAyah(114, 6)), isNull);
    });
  });

  group('PageProviderRegistry', () {
    test('registers all 5 mushaf editions with expected page counts', () {
      expect(PageProviderRegistry.allProviders.length, 5);
      expect(
        PageProviderRegistry.getProvider(MushafType.madani)
            .dataSource
            .numberOfPages,
        604,
      );
      expect(
        PageProviderRegistry.getProvider(MushafType.tajweed)
            .dataSource
            .numberOfPages,
        604,
      );
      expect(
        PageProviderRegistry.getProvider(MushafType.warsh)
            .dataSource
            .numberOfPages,
        604,
      );
      expect(
        PageProviderRegistry.getProvider(MushafType.qaloon)
            .dataSource
            .numberOfPages,
        604,
      );
      expect(
        PageProviderRegistry.getProvider(MushafType.naskh)
            .dataSource
            .numberOfPages,
        610,
      );
    });
  });

  group('QuranDisplayData', () {
    test('normalizes Arabic diacritics and letter variants for search', () {
      const withTashkeel = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      final normalized = QuranDisplayData.normalizeArabicForSearch(withTashkeel);
      expect(normalized, contains('بسم'));
      expect(normalized, contains('الله'));
    });

    test('converts Western digits to Arabic-Indic digits', () {
      expect(QuranDisplayData.toArabicNumber(604), '٦٠٤');
    });
  });

  group('AyahCoordinates', () {
    test('consolidates bounds on the same line and hit-tests taps', () {
      final raw = {
        '1:1': [
          const AyahBounds(
            line: 1,
            position: 1,
            bounds: AyahRect(left: 100, top: 50, right: 200, bottom: 90),
          ),
          const AyahBounds(
            line: 1,
            position: 2,
            bounds: AyahRect(left: 50, top: 52, right: 100, bottom: 88),
          ),
        ],
      };
      final consolidated = AyahCoordinates.consolidateByLine(raw);
      final list = consolidated['1:1']!;
      expect(list.length, 1);
      expect(list.first.bounds.left, 50);
      expect(list.first.bounds.right, 200);

      final coords = AyahCoordinates(page: 1, ayahCoordinates: consolidated);
      expect(coords.findAyahAt(120, 70), const SuraAyah(1, 1));
      expect(coords.findAyahAt(60, 100), const SuraAyah(1, 1));
      expect(coords.findAyahAt(500, 500), isNull);
    });
  });

  group('QuranAppSettings', () {
    test('round-trips JSON including locale and clamped values', () {
      const original = QuranAppSettings(
        mushafType: MushafType.tajweed,
        pageAppearance: PageAppearance.night,
        nightModeTextBrightness: 210,
        nightModeBackgroundBrightness: 20,
        readerViewMode: ReaderViewMode.splitMushafAndTranslation,
        isDualPageEnabled: true,
        activeTranslationFileNames: ['quran.en.sahih.db'],
        lastPageByMushaf: {'tajweed': 42},
        appLocaleCode: 'ar',
      );
      final decoded = QuranAppSettings.fromJson(original.toJson());
      expect(decoded.mushafType, MushafType.tajweed);
      expect(decoded.pageAppearance, PageAppearance.night);
      expect(decoded.nightModeTextBrightness, 210);
      expect(decoded.nightModeBackgroundBrightness, 20);
      expect(decoded.readerViewMode, ReaderViewMode.splitMushafAndTranslation);
      expect(decoded.isDualPageEnabled, isTrue);
      expect(decoded.activeTranslationFileNames, ['quran.en.sahih.db']);
      expect(decoded.lastPageByMushaf, {'tajweed': 42});
      expect(decoded.appLocaleCode, 'ar');
    });
  });

  group('QaloonDataSource and NaskhDataSource', () {
    test('QaloonDataSource page bounds and quarters stay within Qaloon ayah counts', () {
      final info = QuranInfo(QaloonDataSource());
      for (var p = info.firstPage; p <= info.numberOfPages; p++) {
        final bounds = info.getPageBounds(p);
        expect(bounds.startAyah, lessThanOrEqualTo(info.getNumberOfAyahs(bounds.startSura)),
            reason: 'Page $p start ayah out of bounds');
        expect(bounds.endAyah, lessThanOrEqualTo(info.getNumberOfAyahs(bounds.endSura)),
            reason: 'Page $p end ayah out of bounds');
      }
      for (final q in info.quarters) {
        expect(q.ayah, lessThanOrEqualTo(info.getNumberOfAyahs(q.sura)),
            reason: 'Quarter $q out of bounds');
      }
    });

    test('NaskhDataSource pads quarterStartByPage with -1 and maps Sura 114 to page 605', () {
      final naskh = NaskhDataSource();
      final info = QuranInfo(naskh);
      for (var idx = 604; idx <= 609; idx++) {
        expect(naskh.quarterStartByPage[idx], -1);
      }
      expect(info.getPageNumberForSura(114), 605);
    });

    test('QuranInfo.getSuraAyahFromAyahId clamps out-of-range ayahIds', () {
      final info = QuranInfo(MadaniDataSource());
      expect(info.getSuraAyahFromAyahId(0), const SuraAyah(1, 1));
      expect(info.getSuraAyahFromAyahId(99999), const SuraAyah(114, 6));
    });
  });
}
