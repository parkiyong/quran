import '../models/quran_models.dart';
import 'quran_data_sources.dart';

class QuranInfo {
  QuranInfo(QuranDataSource source)
      : suraPageStart = source.pageForSuraArray,
        _pageSuraStart = source.suraForPageArray,
        _pageAyahStart = source.ayahForPageArray,
        _juzPageStart = source.pageForJuzArray,
        _juzPageOverride = source.juzDisplayPageArrayOverride,
        _pageRub3Start = source.quarterStartByPage,
        _suraNumAyahs = source.numberOfAyahsForSuraArray,
        _suraIsMakki = source.isMakkiBySuraArray,
        _manazil = source.manzilPageArray,
        quarters = source.quartersArray,
        skip = source.pagesToSkip,
        firstPage = QuranConstants.pagesFirst + source.pagesToSkip,
        numberOfPages = source.numberOfPages,
        numberOfPagesConsideringSkipped =
            source.numberOfPages - source.pagesToSkip;

  final List<int> suraPageStart;
  final List<int> _pageSuraStart;
  final List<int> _pageAyahStart;
  final List<int> _juzPageStart;
  final Map<int, int> _juzPageOverride;
  final List<int> _pageRub3Start;
  final List<int> _suraNumAyahs;
  final List<bool> _suraIsMakki;
  final List<int> _manazil;
  final List<SuraAyah> quarters;

  final int skip;
  final int firstPage;
  final int numberOfPages;
  final int numberOfPagesConsideringSkipped;

  int getStartingPageForJuz(int juz) {
    if (juz < 1 || juz > _juzPageStart.length) return 1;
    return _juzPageStart[juz - 1];
  }

  int getPageNumberForSura(int sura) {
    if (sura < 1 || sura > QuranConstants.numberOfSuras) return 1;
    return suraPageStart[sura - 1];
  }

  int manzilForPage(int page) {
    final idx = _manazil.indexWhere((p) => p > page);
    if (idx == -1 && _manazil.isNotEmpty && page >= _manazil.last) {
      return _manazil.length;
    }
    return idx;
  }

  bool isValidPage(int page) => page >= firstPage && page <= numberOfPages;

  bool isMakki(int sura) {
    if (sura < 1 || sura > QuranConstants.numberOfSuras) return true;
    return _suraIsMakki[sura - 1];
  }

  int getSuraNumberFromPage(int page) {
    var sura = -1;
    for (var i = 0; i < QuranConstants.numberOfSuras; i++) {
      if (suraPageStart[i] == page) {
        sura = i + 1;
        break;
      } else if (suraPageStart[i] > page) {
        sura = i;
        break;
      }
    }
    if (sura == -1 && isValidPage(page)) {
      final idx = (page - 1).clamp(0, _pageSuraStart.length - 1);
      sura = _pageSuraStart[idx];
    }
    return sura;
  }

  List<int> getListOfSurahStartingOnPage(int page) {
    if (!isValidPage(page)) return const [];
    final startIndex = (_pageSuraStart[page - 1] - 1).clamp(0, QuranConstants.numberOfSuras - 1);
    final result = <int>[];
    for (var i = startIndex; i < QuranConstants.numberOfSuras; i++) {
      if (suraPageStart[i] == page) {
        result.add(i + 1);
      } else if (suraPageStart[i] > page) {
        break;
      }
    }
    return result;
  }

  VerseRange getVerseRangeForPage(int page) {
    final bounds = getPageBounds(page);
    final versesInRange =
        1 +
        (getAyahId(bounds.startSura, bounds.startAyah) -
                getAyahId(bounds.endSura, bounds.endAyah))
            .abs();
    return VerseRange(
      startSura: bounds.startSura,
      startAyah: bounds.startAyah,
      endingSura: bounds.endSura,
      endingAyah: bounds.endAyah,
      versesInRange: versesInRange,
    );
  }

  int getFirstAyahOnPage(int page) {
    if (!isValidPage(page)) return 1;
    return _pageAyahStart[page - 1];
  }

  ({int startSura, int startAyah, int endSura, int endAyah}) getPageBounds(
    int inputPage,
  ) {
    final page = inputPage.clamp(firstPage, numberOfPages);
    final startSura = _pageSuraStart[page - 1];
    final startAyah = _pageAyahStart[page - 1];
    int endSura;
    int endAyah;
    if (page == numberOfPages) {
      endSura = QuranConstants.lastSura;
      endAyah = 6;
    } else {
      final nextPageSura = _pageSuraStart[page];
      final nextPageAyah = _pageAyahStart[page];
      if (nextPageSura == startSura) {
        endSura = startSura;
        endAyah = nextPageAyah - 1;
      } else if (nextPageAyah > 1) {
        endSura = nextPageSura;
        endAyah = nextPageAyah - 1;
      } else {
        endSura = nextPageSura - 1;
        endAyah = _suraNumAyahs[endSura - 1];
      }
    }
    return (
      startSura: startSura,
      startAyah: startAyah,
      endSura: endSura,
      endAyah: endAyah,
    );
  }

  int getSuraOnPage(int page) {
    final idx = (page - 1).clamp(0, _pageSuraStart.length - 1);
    return _pageSuraStart[idx];
  }

  int getJuzFromPage(int page) {
    for (var i = 0; i < _juzPageStart.length; i++) {
      if (_juzPageStart[i] > page) return i;
      if (_juzPageStart[i] == page) return i + 1;
    }
    return 30;
  }

  int getJuzForDisplayFromPage(int page) {
    final actual = getJuzFromPage(page);
    return _juzPageOverride[page] ?? actual;
  }

  int getRub3FromPage(int page) {
    if (page > numberOfPages || page < 1) return -1;
    return _pageRub3Start[page - 1];
  }

  int getPageFromSuraAyah(int sura, int ayah) {
    final currentAyah = ayah == 0 ? 1 : ayah;
    if (sura < 1 ||
        sura > QuranConstants.numberOfSuras ||
        currentAyah < QuranConstants.minAyah ||
        currentAyah > QuranConstants.maxAyah) {
      return -1;
    }
    var index = suraPageStart[sura - 1] - 1;
    while (index < numberOfPages) {
      final ss = _pageSuraStart[index];
      if (ss > sura || (ss == sura && _pageAyahStart[index] > currentAyah)) {
        break;
      }
      index++;
    }
    return index;
  }

  int getAyahId(int sura, int ayah) {
    var ayahId = 0;
    final limit = (sura - 1).clamp(0, QuranConstants.numberOfSuras);
    for (var i = 0; i < limit; i++) {
      ayahId += _suraNumAyahs[i];
    }
    return ayahId + ayah;
  }

  SuraAyah getSuraAyahFromAyahId(int ayahId) {
    if (ayahId <= 1) return const SuraAyah(1, 1);
    var sura = 1;
    var remaining = ayahId;
    while (sura <= QuranConstants.numberOfSuras &&
        remaining > _suraNumAyahs[sura - 1]) {
      remaining -= _suraNumAyahs[sura - 1];
      sura++;
    }
    if (sura > QuranConstants.numberOfSuras) {
      return SuraAyah(QuranConstants.lastSura, _suraNumAyahs.last);
    }
    return SuraAyah(sura, remaining < 1 ? 1 : remaining);
  }

  int diff(SuraAyah start, SuraAyah end) =>
      getAyahId(end.sura, end.ayah) - getAyahId(start.sura, start.ayah);

  int getNumberOfAyahs(int sura) {
    if (sura < 1 || sura > QuranConstants.numberOfSuras) return -1;
    return _suraNumAyahs[sura - 1];
  }

  int getNumberOfAyahsInQuran() => _suraNumAyahs.fold(0, (a, b) => a + b);

  SuraAyah? getNextAyah(SuraAyah current) {
    final maxAyah = getNumberOfAyahs(current.sura);
    if (current.ayah < maxAyah) {
      return SuraAyah(current.sura, current.ayah + 1);
    }
    if (current.sura < QuranConstants.lastSura) {
      return SuraAyah(current.sura + 1, 1);
    }
    return null;
  }

  SuraAyah? getPreviousAyah(SuraAyah current) {
    if (current.ayah > 1) {
      return SuraAyah(current.sura, current.ayah - 1);
    }
    if (current.sura > 1) {
      final prevSura = current.sura - 1;
      return SuraAyah(prevSura, getNumberOfAyahs(prevSura));
    }
    return null;
  }

  List<SuraAyah> getAyahsOnPage(int page) {
    if (!isValidPage(page)) return const [];
    final bounds = getPageBounds(page);
    final end = SuraAyah(bounds.endSura, bounds.endAyah);
    final list = <SuraAyah>[];
    SuraAyah? curr = SuraAyah(bounds.startSura, bounds.startAyah);
    while (curr != null && curr <= end) {
      list.add(curr);
      curr = getNextAyah(curr);
    }
    return list;
  }
}
