import 'dart:math' as math;

import 'package:sqlite3/sqlite3.dart';

import '../../core/models/quran_models.dart';

class AyahInfoDatabase {
  AyahInfoDatabase(this.dbPath, {this.pageWidth = 1024});

  final String dbPath;
  final int pageWidth;

  T _withDb<T>(T Function(Database db) action) {
    final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
    try {
      return action(db);
    } finally {
      db.dispose();
    }
  }

  PageCoordinates getPageCoordinates(int page, {bool wantBounds = true}) {
    return _withDb((db) {
      final bounds = wantBounds ? _queryPageBounds(db, page) : const AyahRect();
      final headers = _tableExists(db, 'sura_headers')
          ? _querySuraHeaders(db, page)
          : const <SuraHeaderLocation>[];
      final markers = _tableExists(db, 'ayah_markers')
          ? _queryAyahMarkers(db, page)
          : const <AyahMarkerLocation>[];
      return PageCoordinates(
        page: page,
        pageBounds: bounds,
        suraHeaders: headers,
        ayahMarkers: markers,
      );
    });
  }

  AyahCoordinates getAyahCoordinates(int page, {double underlineRaiseRatio = 0}) {
    return _withDb((db) {
      final rawMap = <String, List<AyahBounds>>{};
      final rows = db.select(
        '''
        SELECT line_number, sura_number, ayah_number, position, min_x, min_y, max_x, max_y
        FROM glyphs
        WHERE page_number = ?
        ORDER BY sura_number ASC, ayah_number ASC, position ASC
        ''',
        [page],
      );

      for (final row in rows) {
        final line = (row.columnAt(0) as num).toInt();
        final sura = (row.columnAt(1) as num).toInt();
        final ayah = (row.columnAt(2) as num).toInt();
        final position = (row.columnAt(3) as num).toInt();
        final bound = AyahBounds.fromInts(
          line: line,
          position: position,
          minX: (row.columnAt(4) as num).toInt(),
          minY: (row.columnAt(5) as num).toInt(),
          maxX: (row.columnAt(6) as num).toInt(),
          maxY: (row.columnAt(7) as num).toInt(),
        );
        final key = '$sura:$ayah';
        final list = rawMap.putIfAbsent(key, () => <AyahBounds>[]);
        if (list.isNotEmpty && list.last.line == bound.line) {
          list[list.length - 1] = list.last.engulf(bound);
        } else {
          list.add(bound);
        }
      }

      return _normalizePageAyahs(page, rawMap, underlineRaiseRatio);
    });
  }

  AyahRect _queryPageBounds(Database db, int page) {
    final rows = db.select(
      'SELECT MIN(min_x), MIN(min_y), MAX(max_x), MAX(max_y) FROM glyphs WHERE page_number = ?',
      [page],
    );
    if (rows.isNotEmpty && rows.first.columnAt(0) != null) {
      final r = rows.first;
      return AyahRect(
        left: (r.columnAt(0) as num).toDouble(),
        top: (r.columnAt(1) as num).toDouble(),
        right: (r.columnAt(2) as num).toDouble(),
        bottom: (r.columnAt(3) as num).toDouble(),
      );
    }
    return AyahRect(
      left: 0,
      top: 0,
      right: pageWidth.toDouble(),
      bottom: pageWidth * 1.6,
    );
  }

  bool _tableExists(Database db, String tableName) {
    final rows = db.select(
      'SELECT count(1) FROM sqlite_master WHERE name = ?',
      [tableName],
    );
    return rows.isNotEmpty && (rows.first.columnAt(0) as num).toInt() > 0;
  }

  List<SuraHeaderLocation> _querySuraHeaders(Database db, int page) {
    final rows = db.select(
      'SELECT sura_number, x, y, width, height FROM sura_headers WHERE page_number = ? ORDER BY sura_number ASC',
      [page],
    );
    return [
      for (final r in rows)
        SuraHeaderLocation(
          sura: (r.columnAt(0) as num).toInt(),
          x: (r.columnAt(1) as num).toInt(),
          y: (r.columnAt(2) as num).toInt(),
          width: (r.columnAt(3) as num).toInt(),
          height: (r.columnAt(4) as num).toInt(),
        ),
    ];
  }

  List<AyahMarkerLocation> _queryAyahMarkers(Database db, int page) {
    final rows = db.select(
      'SELECT sura_number, ayah_number, x, y FROM ayah_markers WHERE page_number = ? ORDER BY sura_number, ayah_number ASC',
      [page],
    );
    return [
      for (final r in rows)
        AyahMarkerLocation(
          sura: (r.columnAt(0) as num).toInt(),
          ayah: (r.columnAt(1) as num).toInt(),
          x: (r.columnAt(2) as num).toInt(),
          y: (r.columnAt(3) as num).toInt(),
        ),
    ];
  }

  AyahCoordinates _normalizePageAyahs(
    int page,
    Map<String, List<AyahBounds>> original,
    double underlineRaiseRatio,
  ) {
    final lineCoords = _alignWithLines(original);
    final normalizedMap = <String, List<AyahBounds>>{};
    for (final entry in original.entries) {
      normalizedMap[entry.key] = _normalizeAyahBounds(entry.value);
    }
    return AyahCoordinates(
      page: page,
      ayahCoordinates: normalizedMap,
      ayahLineCoordinates: lineCoords,
      underlineRaiseRatio: underlineRaiseRatio,
    );
  }

  Map<String, List<AyahBounds>> _alignWithLines(
    Map<String, List<AyahBounds>> ayahCoordinates,
  ) {
    final lineBounds = <int, AyahRect>{};
    for (final list in ayahCoordinates.values) {
      for (final b in list) {
        final existing = lineBounds[b.line];
        lineBounds[b.line] =
            existing == null ? b.bounds : existing.union(b.bounds);
      }
    }
    return ayahCoordinates.map((key, list) {
      return MapEntry(
        key,
        list.map((b) {
          final line = lineBounds[b.line] ?? b.bounds;
          return b.withBounds(
            AyahRect(
              left: b.bounds.left,
              top: line.top,
              right: b.bounds.right,
              bottom: line.bottom,
            ),
          );
        }).toList(),
      );
    });
  }

  List<AyahBounds> _normalizeAyahBounds(List<AyahBounds> ayahBounds) {
    final total = ayahBounds.length;
    if (total < 2) return ayahBounds;
    if (total < 3) return _consolidatePair(ayahBounds[0], ayahBounds[1]);

    var middle = ayahBounds[1];
    for (var i = 2; i < total - 1; i++) {
      middle = middle.engulf(ayahBounds[i]);
    }
    var top = _consolidatePair(ayahBounds[0], middle);
    final topSize = top.length;
    final bottom = _consolidatePair(top[topSize - 1], ayahBounds[total - 1]);

    if (topSize == 1) return bottom;
    if (topSize + bottom.length > 4) {
      final result = <AyahBounds>[];
      for (var i = 0; i < topSize - 1; i++) {
        result.add(top[i]);
      }
      final lastTop = top[topSize - 1];
      final firstBottom = bottom[0];
      if (lastTop == firstBottom || lastTop.bounds.containsRect(firstBottom.bounds)) {
        result.add(lastTop);
      } else if (firstBottom.bounds.containsRect(lastTop.bounds)) {
        result.add(firstBottom);
      } else {
        result.add(lastTop);
        result.add(firstBottom);
      }
      for (var i = 1; i < bottom.length; i++) {
        result.add(bottom[i]);
      }
      return result;
    }

    final result = <AyahBounds>[];
    top = _consolidatePair(top[0], bottom[0]);
    result.addAll(top);
    if (bottom.length > 1) {
      result.add(bottom[1]);
    }
    return result;
  }

  List<AyahBounds> _consolidatePair(AyahBounds topIn, AyahBounds bottomIn) {
    var firstRect = topIn.bounds;
    var lastRect = bottomIn.bounds;
    var top = topIn;
    var bottom = bottomIn;
    AyahBounds? middle;

    final threshold = (0.015 * pageWidth).toInt();
    final firstIsFullLine = (firstRect.right - lastRect.right).abs() < threshold;
    final secondIsFullLine = (firstRect.left - lastRect.left).abs() < threshold;

    if (firstIsFullLine && secondIsFullLine) {
      return [top.engulf(bottom)];
    } else if (firstIsFullLine) {
      final bestStartOfLine = math.max(firstRect.right, lastRect.right);
      firstRect = firstRect.copyWith(right: bestStartOfLine);
      lastRect = lastRect.copyWith(top: firstRect.bottom, right: bestStartOfLine);
      top = top.withBounds(firstRect);
      bottom = bottom.withBounds(lastRect);
    } else if (secondIsFullLine) {
      final bestEndOfLine = math.min(firstRect.left, lastRect.left);
      firstRect = firstRect.copyWith(bottom: lastRect.top, left: bestEndOfLine);
      lastRect = lastRect.copyWith(left: bestEndOfLine);
      top = top.withBounds(firstRect);
      bottom = bottom.withBounds(lastRect);
    } else if (lastRect.left < firstRect.right) {
      middle = AyahBounds(
        line: top.line,
        position: top.position,
        bounds: AyahRect(
          left: lastRect.left,
          top: firstRect.bottom,
          right: math.min(firstRect.right, lastRect.right),
          bottom: lastRect.top,
        ),
      );
    }

    return [top, ?middle, bottom];
  }
}
