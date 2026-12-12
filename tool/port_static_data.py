#!/usr/bin/env python3
"""Deterministically extracts static Quran page tables and sura display data
from quran_cmp Kotlin sources into pure Dart files in lib/core/data/."""

from pathlib import Path
import re
import sys

SRC_ROOT = Path(r"C:\GitHub\quran_cmp\shared\src\data")
OUT_ROOT = Path(r"c:\GitHub\quran\lib\core\data")


def extract_block(text: str, marker: str, open_ch: str, close_ch: str) -> str:
    idx = text.index(marker)
    start = text.index(open_ch, idx + len(marker))
    depth = 0
    in_str = False
    escape = False
    for i in range(start, len(text)):
        ch = text[i]
        if in_str:
            if escape:
                escape = False
            elif ch == "\\":
                escape = True
            elif ch == '"':
                in_str = False
        else:
            if ch == '"':
                in_str = True
            elif ch == open_ch:
                depth += 1
            elif ch == close_ch:
                depth -= 1
                if depth == 0:
                    return text[start + 1 : i]
    raise ValueError(f"Unclosed block for {marker}")


def strip_block_comments(s: str) -> str:
    return re.sub(r"/\*.*?\*/", "", s, flags=re.S)


def parse_ints(raw: str) -> list[int]:
    cleaned = strip_block_comments(raw)
    return [int(x) for x in re.findall(r"-?\d+", cleaned)]


def parse_bools(raw: str) -> list[bool]:
    cleaned = strip_block_comments(raw)
    return [x == "true" for x in re.findall(r"\b(?:true|false)\b", cleaned)]


def parse_sura_ayahs(raw: str) -> list[tuple[int, int]]:
    cleaned = strip_block_comments(raw)
    return [(int(a), int(b)) for a, b in re.findall(r"SuraAyah\(\s*(\d+)\s*,\s*(\d+)\s*\)", cleaned)]


def parse_string_list(raw: str) -> list[str]:
    results = []
    i = 0
    n = len(raw)
    while i < n:
        if raw[i] == '"':
            i += 1
            buf = []
            while i < n:
                ch = raw[i]
                if ch == "\\":
                    i += 1
                    if i < n:
                        esc = raw[i]
                        if esc == '"':
                            buf.append('"')
                        elif esc == "\\":
                            buf.append("\\")
                        elif esc == "n":
                            buf.append("\n")
                        else:
                            buf.append(esc)
                elif ch == '"':
                    break
                else:
                    buf.append(ch)
                i += 1
            results.append("".join(buf))
        i += 1
    return results


def dart_str(s: str) -> str:
    escaped = s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$")
    return f"'{escaped}'"


def fmt_int_list(vals: list[int], per_line: int = 16) -> str:
    lines = []
    for i in range(0, len(vals), per_line):
        chunk = ", ".join(str(v) for v in vals[i : i + per_line])
        lines.append(f"    {chunk},")
    return "\n".join(lines)


def fmt_bool_list(vals: list[bool], per_line: int = 12) -> str:
    lines = []
    for i in range(0, len(vals), per_line):
        chunk = ", ".join("true" if v else "false" for v in vals[i : i + per_line])
        lines.append(f"    {chunk},")
    return "\n".join(lines)


def fmt_sura_ayah_list(vals: list[tuple[int, int]], per_line: int = 4) -> str:
    lines = []
    for i in range(0, len(vals), per_line):
        chunk = ", ".join(f"SuraAyah({s}, {a})" for s, a in vals[i : i + per_line])
        lines.append(f"    {chunk},")
    return "\n".join(lines)


def fmt_string_list(vals: list[str]) -> str:
    return "\n".join(f"    {dart_str(v)}," for v in vals)


def port_data_sources() -> None:
    kt = (SRC_ROOT / "source" / "QuranDataSources.kt").read_text(encoding="utf-8")

    madani_part = kt[kt.index("open class MadaniDataSource") : kt.index("class TajweedDataSource")]
    warsh_part = kt[kt.index("class WarshDataSource") : kt.index("class QaloonDataSource")]
    qaloon_part = kt[kt.index("class QaloonDataSource") : kt.index("class NaskhDataSource")]

    m_page_for_sura = parse_ints(extract_block(madani_part, "pageForSuraArray = intArrayOf", "(", ")"))
    m_sura_for_page = parse_ints(extract_block(madani_part, "suraForPageArray = intArrayOf", "(", ")"))
    m_ayah_for_page = parse_ints(extract_block(madani_part, "ayahForPageArray = intArrayOf", "(", ")"))
    m_page_for_juz = parse_ints(extract_block(madani_part, "pageForJuzArray = intArrayOf", "(", ")"))
    m_num_ayahs = parse_ints(extract_block(madani_part, "numberOfAyahsForSuraArray = intArrayOf", "(", ")"))
    m_is_makki = parse_bools(extract_block(madani_part, "isMakkiBySuraArray = booleanArrayOf", "(", ")"))
    m_quarter_by_page = parse_ints(extract_block(madani_part, "quarterStartByPage = intArrayOf", "(", ")"))
    m_quarters = parse_sura_ayahs(extract_block(madani_part, "quartersArray = arrayOf", "(", ")"))

    w_num_ayahs = parse_ints(extract_block(warsh_part, "numberOfAyahsForSuraArray = intArrayOf", "(", ")"))
    w_ayah_for_page = parse_ints(extract_block(warsh_part, "ayahForPageArray = intArrayOf", "(", ")"))
    w_quarters = parse_sura_ayahs(extract_block(warsh_part, "quartersArray = arrayOf", "(", ")"))

    q_num_ayahs = parse_ints(extract_block(qaloon_part, "numberOfAyahsForSuraArray = intArrayOf", "(", ")"))

    assert len(m_page_for_sura) == 114
    assert len(m_sura_for_page) == 604
    assert len(m_ayah_for_page) == 604
    assert len(m_page_for_juz) == 30
    assert len(m_num_ayahs) == 114
    assert len(m_is_makki) == 114
    assert len(m_quarter_by_page) == 604
    assert len(m_quarters) == 240
    assert len(w_num_ayahs) == 114
    assert len(w_ayah_for_page) == 604
    assert len(w_quarters) == 240
    assert len(q_num_ayahs) == 114

    out = f"""// GENERATED BY tool/port_static_data.py FROM quran_cmp/shared/src/data/source/QuranDataSources.kt
import '../models/quran_models.dart';

abstract class QuranDataSource {{
  int get numberOfPages;
  List<int> get pageForSuraArray;
  List<int> get suraForPageArray;
  List<int> get ayahForPageArray;
  List<int> get pageForJuzArray;
  Map<int, int> get juzDisplayPageArrayOverride;
  List<int> get numberOfAyahsForSuraArray;
  List<bool> get isMakkiBySuraArray;
  List<int> get quarterStartByPage;
  List<SuraAyah> get quartersArray;
  List<int> get manzilPageArray;
  bool get haveSidelines;
  int get pagesToSkip;
}}

class MadaniDataSource implements QuranDataSource {{
  @override
  int get numberOfPages => 604;

  @override
  List<int> get pageForSuraArray => _pageForSuraArray;

  @override
  List<int> get suraForPageArray => _suraForPageArray;

  @override
  List<int> get ayahForPageArray => _ayahForPageArray;

  @override
  List<int> get pageForJuzArray => _pageForJuzArray;

  @override
  Map<int, int> get juzDisplayPageArrayOverride => const {{121: 6, 201: 10}};

  @override
  List<int> get numberOfAyahsForSuraArray => _numberOfAyahsForSuraArray;

  @override
  List<bool> get isMakkiBySuraArray => _isMakkiBySuraArray;

  @override
  List<int> get quarterStartByPage => _quarterStartByPage;

  @override
  List<SuraAyah> get quartersArray => _quartersArray;

  @override
  List<int> get manzilPageArray => const [1, 77, 187, 282, 367, 446, 518];

  @override
  bool get haveSidelines => false;

  @override
  int get pagesToSkip => 0;

  static const List<int> _pageForSuraArray = [
{fmt_int_list(m_page_for_sura)}
  ];

  static const List<int> _suraForPageArray = [
{fmt_int_list(m_sura_for_page)}
  ];

  static const List<int> _ayahForPageArray = [
{fmt_int_list(m_ayah_for_page)}
  ];

  static const List<int> _pageForJuzArray = [
{fmt_int_list(m_page_for_juz)}
  ];

  static const List<int> _numberOfAyahsForSuraArray = [
{fmt_int_list(m_num_ayahs)}
  ];

  static const List<bool> _isMakkiBySuraArray = [
{fmt_bool_list(m_is_makki)}
  ];

  static const List<int> _quarterStartByPage = [
{fmt_int_list(m_quarter_by_page)}
  ];

  static const List<SuraAyah> _quartersArray = [
{fmt_sura_ayah_list(m_quarters)}
  ];
}}

class TajweedDataSource extends MadaniDataSource {{}}

class WarshDataSource extends MadaniDataSource {{
  @override
  List<int> get numberOfAyahsForSuraArray => _warshNumAyahs;

  @override
  List<int> get ayahForPageArray => _warshAyahForPage;

  @override
  List<SuraAyah> get quartersArray => _warshQuarters;

  static const List<int> _warshNumAyahs = [
{fmt_int_list(w_num_ayahs)}
  ];

  static const List<int> _warshAyahForPage = [
{fmt_int_list(w_ayah_for_page)}
  ];

  static const List<SuraAyah> _warshQuarters = [
{fmt_sura_ayah_list(w_quarters)}
  ];
}}

class QaloonDataSource extends MadaniDataSource {{
  @override
  List<int> get numberOfAyahsForSuraArray => _qaloonNumAyahs;

  static const List<int> _qaloonNumAyahs = [
{fmt_int_list(q_num_ayahs)}
  ];
}}

class NaskhDataSource extends MadaniDataSource {{
  @override
  int get numberOfPages => 610;

  @override
  bool get haveSidelines => true;

  @override
  late final List<int> suraForPageArray = List.unmodifiable([
    ...super.suraForPageArray,
    114, 114, 114, 114, 114, 114,
  ]);

  @override
  late final List<int> ayahForPageArray = List.unmodifiable([
    ...super.ayahForPageArray,
    1, 2, 3, 4, 5, 6,
  ]);

  @override
  late final List<int> quarterStartByPage = List.unmodifiable([
    ...super.quarterStartByPage,
    0, 0, 0, 0, 0, 0,
  ]);
}}
"""
    (OUT_ROOT / "quran_data_sources.dart").write_text(out, encoding="utf-8")


def port_display_data() -> None:
    kt = (SRC_ROOT / "core" / "QuranDisplayData.kt").read_text(encoding="utf-8")

    translit = parse_string_list(extract_block(kt, "suraNamesTransliterated: List<String> = listOf", "(", ")"))
    translation = parse_string_list(extract_block(kt, "suraNamesTranslation: List<String> = listOf", "(", ")"))
    arabic = parse_string_list(extract_block(kt, "suraNamesArabic: List<String> = listOf", "(", ")"))
    quarters = parse_string_list(extract_block(kt, "quarterPrefixArray: List<String> = listOf", "(", ")"))

    assert len(translit) == 114
    assert len(translation) == 114
    assert len(arabic) == 114
    assert len(quarters) == 240

    out = f"""// GENERATED BY tool/port_static_data.py FROM quran_cmp/shared/src/data/core/QuranDisplayData.kt
import '../models/quran_models.dart';
import 'quran_info.dart';

abstract final class QuranDisplayData {{
  static const List<String> suraNamesTransliterated = [
{fmt_string_list(translit)}
  ];

  static const List<String> suraNamesTranslation = [
{fmt_string_list(translation)}
  ];

  static const List<String> suraNamesArabic = [
{fmt_string_list(arabic)}
  ];

  static const List<String> quarterPrefixArray = [
{fmt_string_list(quarters)}
  ];

  static String getSuraName(
    int sura, {{
    bool wantPrefix = false,
    bool wantTranslation = false,
    bool useArabicNames = false,
  }}) {{
    if (sura < QuranConstants.firstSura || sura > QuranConstants.lastSura) {{
      return '';
    }}
    final base = useArabicNames
        ? suraNamesArabic[sura - 1]
        : suraNamesTransliterated[sura - 1];
    final prefixed = wantPrefix
        ? (useArabicNames ? 'سورة $base' : 'Surah $base')
        : base;
    if (wantTranslation && !useArabicNames) {{
      final tr = suraNamesTranslation[sura - 1];
      return tr.isNotEmpty ? '$prefixed ($tr)' : prefixed;
    }}
    return prefixed;
  }}

  static String getSuraTranslation(int sura) {{
    if (sura < 1 || sura > suraNamesTranslation.length) return '';
    return suraNamesTranslation[sura - 1];
  }}

  static String getSuraArabicName(int sura) {{
    if (sura < 1 || sura > suraNamesArabic.length) return '';
    return suraNamesArabic[sura - 1];
  }}

  static String getSuraArabicTitle(int sura) {{
    if (sura < 1 || sura > suraNamesArabic.length) return '';
    return 'سورة ${{suraNamesArabic[sura - 1]}}';
  }}

  static String getQuarterPrefix(int quarterIndex) {{
    if (quarterIndex < 0 || quarterIndex >= quarterPrefixArray.length) return '';
    return quarterPrefixArray[quarterIndex];
  }}

  static String getPageHeaderTitle(
    QuranInfo quranInfo,
    int page, {{
    bool useArabicNames = false,
  }}) {{
    if (!quranInfo.isValidPage(page)) return '';
    final bounds = quranInfo.getPageBounds(page);
    final names = <String>[];
    for (var s = bounds[0]; s <= bounds[2]; s++) {{
      names.add(
        getSuraName(s, wantPrefix: true, useArabicNames: useArabicNames),
      );
    }}
    return names.join(useArabicNames ? '، ' : ', ');
  }}

  static String getJuzDisplayString(
    QuranInfo quranInfo,
    int page, {{
    bool arabic = false,
  }}) {{
    final juz = quranInfo.getJuzForDisplayFromPage(page);
    final rub3 = quranInfo.getRub3FromPage(page);
    var hizbPart = '';
    if (rub3 >= 0) {{
      final hizb = (rub3 ~/ 4) + 1;
      final rem = rub3 % 4;
      if (arabic) {{
        hizbPart = switch (rem) {{
          1 => ' • ربع الحزب ${{toArabicNumber(hizb)}}',
          2 => ' • نصف الحزب ${{toArabicNumber(hizb)}}',
          3 => ' • ثلاثة أرباع الحزب ${{toArabicNumber(hizb)}}',
          _ => ' • الحزب ${{toArabicNumber(hizb)}}',
        }};
      }} else {{
        hizbPart = switch (rem) {{
          1 => ' • ¼ Hizb $hizb',
          2 => ' • ½ Hizb $hizb',
          3 => ' • ¾ Hizb $hizb',
          _ => ' • Hizb $hizb',
        }};
      }}
    }}
    return arabic ? 'الجزء ${{toArabicNumber(juz)}}$hizbPart' : "Juz' $juz$hizbPart";
  }}

  static String toArabicNumber(int n) {{
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final s = n.toString();
    final sb = StringBuffer();
    for (var i = 0; i < s.length; i++) {{
      final code = s.codeUnitAt(i);
      if (code >= 48 && code <= 57) {{
        sb.write(digits[code - 48]);
      }} else {{
        sb.writeCharCode(code);
      }}
    }}
    return sb.toString();
  }}

  static final RegExp _arabicDiacriticsRegex = RegExp(
    r'[\\u0610-\\u061A\\u064B-\\u065F\\u0670\\u06D6-\\u06ED\\u0640]',
  );

  static String normalizeArabicForSearch(String input) {{
    final withoutDiacritics = input.replaceAll(_arabicDiacriticsRegex, '');
    final sb = StringBuffer();
    for (var i = 0; i < withoutDiacritics.length; i++) {{
      final ch = withoutDiacritics[i];
      sb.write(switch (ch) {{
        'أ' || 'إ' || 'آ' || 'ٱ' => 'ا',
        'ة' => 'ه',
        'ى' => 'ي',
        'ؤ' => 'و',
        'ئ' => 'ي',
        _ => ch,
      }});
    }}
    return sb.toString();
  }}
}}
"""
    (OUT_ROOT / "quran_display_data.dart").write_text(out, encoding="utf-8")


if __name__ == "__main__":
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    port_data_sources()
    port_display_data()
    print("Generated quran_data_sources.dart and quran_display_data.dart successfully.")
