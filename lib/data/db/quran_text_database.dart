import 'package:sqlite3/sqlite3.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';

class QuranTextDatabase {
  QuranTextDatabase(this.dbPath);

  final String dbPath;

  T _withDb<T>(T Function(Database db) action) {
    final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
    try {
      return action(db);
    } finally {
      db.dispose();
    }
  }

  int getSchemaVersion() => _getProperty('schema_version');
  int getTextVersion() => _getProperty('text_version');

  int _getProperty(String prop) {
    try {
      return _withDb((db) {
        final rows = db.select(
          'SELECT value FROM properties WHERE property = ?',
          [prop],
        );
        if (rows.isEmpty) return 1;
        final raw = rows.first.columnAt(0);
        if (raw is num) return raw.toInt();
        return int.tryParse(raw?.toString() ?? '') ?? 1;
      });
    } catch (_) {
      return 1;
    }
  }

  String _resolveVerseTable(Database db, bool isArabic) {
    final candidates = isArabic
        ? const ['arabic_text', 'verses', 'share_text']
        : const ['verses', 'arabic_text'];
    for (final table in candidates) {
      final rows = db.select(
        "SELECT count(1) FROM sqlite_master WHERE type='table' AND name = ?",
        [table],
      );
      if (rows.isNotEmpty && (rows.first.columnAt(0) as num).toInt() > 0) {
        return table;
      }
    }
    return isArabic ? 'arabic_text' : 'verses';
  }

  (String, String) _resolveSuraAyahCols(Database db, String table) {
    final rows = db.select('PRAGMA table_info($table)');
    final cols = <String>{for (final r in rows) r.columnAt(1) as String};
    final suraCol = cols.contains('sura')
        ? 'sura'
        : (cols.contains('sura_number') ? 'sura_number' : 'sura');
    final ayahCol = cols.contains('ayah')
        ? 'ayah'
        : (cols.contains('ayah_number') ? 'ayah_number' : 'ayah');
    return (suraCol, ayahCol);
  }

  List<QuranText> getVerses(
    VerseRange verses, {
    required bool isArabic,
    int? translationId,
    String? translatorName,
  }) {
    try {
      return _withDb((db) {
        final table = _resolveVerseTable(db, isArabic);
        final (suraCol, ayahCol) = _resolveSuraAyahCols(db, table);
        final whereClause = _buildRangeWhereClause(verses, suraCol, ayahCol);
        final rows = db.select(
          'SELECT $suraCol, $ayahCol, text FROM $table WHERE $whereClause ORDER BY $suraCol ASC, $ayahCol ASC',
        );

        final rawList = <QuranText>[];
        final toLookup = <int>{};
        for (final r in rows) {
          final sura = (r.columnAt(0) as num).toInt();
          final ayah = (r.columnAt(1) as num).toInt();
          final text = (r.columnAt(2) as String?) ?? '';
          rawList.add(
            QuranText(
              sura: sura,
              ayah: ayah,
              text: text,
              translationId: translationId,
              translatorName: translatorName,
            ),
          );
          final linkId = int.tryParse(text.trim());
          if (linkId != null && linkId > 0) {
            toLookup.add(linkId);
          }
        }

        if (toLookup.isEmpty) return rawList;

        final expansions = <int, String>{};
        final ids = toLookup.join(',');
        final expRows =
            db.select('SELECT rowid, text FROM $table WHERE rowid IN ($ids)');
        for (final r in expRows) {
          expansions[(r.columnAt(0) as num).toInt()] =
              (r.columnAt(1) as String?) ?? '';
        }

        return rawList.map((q) {
          final linkId = int.tryParse(q.text.trim());
          if (linkId != null && expansions.containsKey(linkId)) {
            return q.copyWith(text: expansions[linkId], extraData: q.text);
          }
          return q;
        }).toList();
      });
    } catch (_) {
      return const [];
    }
  }

  List<QuranText> search(
    String query, {
    required bool isArabic,
    int? translationId,
    String? translatorName,
    int limit = 100,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    try {
      return _withDb((db) {
        final table = _resolveVerseTable(db, isArabic);
        final (suraCol, ayahCol) = _resolveSuraAyahCols(db, table);
        final results = <QuranText>[];

        if (isArabic) {
          final normalizedQuery =
              QuranDisplayData.normalizeArabicForSearch(trimmed).toLowerCase();
          final lowerTrimmed = trimmed.toLowerCase();
          final shareRows = db.select(
            "SELECT count(1) FROM sqlite_master WHERE type='table' AND name='share_text'",
          );
          final hasShareText = shareRows.isNotEmpty &&
              (shareRows.first.columnAt(0) as num).toInt() > 0;
          final searchTable = hasShareText ? 'share_text' : table;
          final (sCol, aCol) = _resolveSuraAyahCols(db, searchTable);

          final rows = db.select(
            'SELECT $sCol, $aCol, text FROM $searchTable ORDER BY $sCol ASC, $aCol ASC',
          );
          for (final r in rows) {
            if (results.length >= limit) break;
            final sura = (r.columnAt(0) as num).toInt();
            final ayah = (r.columnAt(1) as num).toInt();
            final text = (r.columnAt(2) as String?) ?? '';
            final normText =
                QuranDisplayData.normalizeArabicForSearch(text).toLowerCase();
            if (normText.contains(normalizedQuery) ||
                text.toLowerCase().contains(lowerTrimmed)) {
              results.add(
                QuranText(
                  sura: sura,
                  ayah: ayah,
                  text: text,
                  translationId: translationId,
                  translatorName: translatorName ?? 'Arabic Quran',
                ),
              );
            }
          }
        } else {
          final escaped = trimmed
              .replaceAll(r'\', r'\\')
              .replaceAll('%', r'\%')
              .replaceAll('_', r'\_');
          final rows = db.select(
            "SELECT $suraCol, $ayahCol, text FROM $table WHERE text LIKE ? ESCAPE '\\' ORDER BY $suraCol ASC, $ayahCol ASC LIMIT ?",
            ['%$escaped%', limit],
          );
          for (final r in rows) {
            final sura = (r.columnAt(0) as num).toInt();
            final ayah = (r.columnAt(1) as num).toInt();
            final text = (r.columnAt(2) as String?) ?? '';
            if (int.tryParse(text.trim()) == null) {
              results.add(
                QuranText(
                  sura: sura,
                  ayah: ayah,
                  text: text,
                  translationId: translationId,
                  translatorName: translatorName,
                ),
              );
            }
          }
        }
        return results;
      });
    } catch (_) {
      return const [];
    }
  }

  String _buildRangeWhereClause(
    VerseRange verses,
    String suraCol,
    String ayahCol,
  ) {
    if (verses.startSura == verses.endingSura) {
      return '($suraCol = ${verses.startSura} AND $ayahCol >= ${verses.startAyah} AND $ayahCol <= ${verses.endingAyah})';
    }
    return '(($suraCol = ${verses.startSura} AND $ayahCol >= ${verses.startAyah}) OR '
        '($suraCol = ${verses.endingSura} AND $ayahCol <= ${verses.endingAyah}) OR '
        '($suraCol > ${verses.startSura} AND $suraCol < ${verses.endingSura}))';
  }
}
