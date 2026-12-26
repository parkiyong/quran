import 'package:sqlite3/sqlite3.dart';

class AyahTimingEntry {
  const AyahTimingEntry({
    required this.sura,
    required this.ayah,
    required this.timeMs,
  });

  final int sura;
  final int ayah;
  final int timeMs;
}

class SuraTimingDatabase {
  SuraTimingDatabase(this.dbPath);

  final String dbPath;

  List<AyahTimingEntry> getAyahTimingsForSura(int sura) {
    try {
      final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
      try {
        final rows = db.select(
          'SELECT sura, ayah, time FROM timings WHERE sura = ? ORDER BY ayah ASC',
          [sura],
        );
        return [
          for (final r in rows)
            AyahTimingEntry(
              sura: (r.columnAt(0) as num).toInt(),
              ayah: (r.columnAt(1) as num).toInt(),
              timeMs: (r.columnAt(2) as num).toInt(),
            ),
        ];
      } finally {
        db.dispose();
      }
    } catch (_) {
      return const [];
    }
  }

  int? findAyahAtTimeMs(List<AyahTimingEntry> timings, int positionMs) {
    if (timings.isEmpty) return null;
    var currentAyah = timings.first.ayah;
    for (final entry in timings) {
      if (entry.ayah == 999) break;
      if (positionMs >= entry.timeMs) {
        currentAyah = entry.ayah;
      } else {
        break;
      }
    }
    return (currentAyah >= 1 && currentAyah <= 286) ? currentAyah : null;
  }

  int findStartTimeMsForAyah(List<AyahTimingEntry> timings, int ayah) {
    for (final entry in timings) {
      if (entry.ayah == ayah) return entry.timeMs;
    }
    return 0;
  }

  int? findEndTimeMsForAyah(List<AyahTimingEntry> timings, int ayah) {
    for (var i = 0; i < timings.length - 1; i++) {
      final entry = timings[i];
      if (entry.ayah == ayah) {
        final next = timings[i + 1];
        if (next.timeMs > entry.timeMs) {
          return next.timeMs;
        }
        return null;
      }
    }
    return null;
  }
}
