import 'package:sqlite3/sqlite3.dart';

import '../../core/models/quran_models.dart';

class BookmarksDatabase {
  BookmarksDatabase(this.dbPath) {
    _initializeSchema();
  }

  final String dbPath;

  T _withDb<T>(T Function(Database db) action) {
    final db = sqlite3.open(dbPath);
    try {
      return action(db);
    } finally {
      db.dispose();
    }
  }

  T _inTransaction<T>(Database db, T Function() action) {
    db.execute('BEGIN');
    try {
      final result = action();
      db.execute('COMMIT');
      return result;
    } catch (_) {
      try {
        db.execute('ROLLBACK');
      } catch (_) {}
      rethrow;
    }
  }

  void _initializeSchema() {
    _withDb((db) {
      db.execute('''
        CREATE TABLE IF NOT EXISTS bookmarks(
          _id INTEGER PRIMARY KEY AUTOINCREMENT,
          sura INTEGER,
          ayah INTEGER,
          page INTEGER NOT NULL,
          added_date INTEGER DEFAULT (strftime('%s', 'now'))
        )
      ''');
      db.execute('''
        CREATE TABLE IF NOT EXISTS tags(
          _id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          added_date INTEGER DEFAULT (strftime('%s', 'now'))
        )
      ''');
      db.execute('''
        CREATE TABLE IF NOT EXISTS bookmark_tag(
          _id INTEGER PRIMARY KEY AUTOINCREMENT,
          bookmark_id INTEGER NOT NULL,
          tag_id INTEGER NOT NULL,
          added_date INTEGER DEFAULT (strftime('%s', 'now')),
          UNIQUE(bookmark_id, tag_id)
        )
      ''');
      db.execute('''
        CREATE TABLE IF NOT EXISTS last_pages(
          _id INTEGER PRIMARY KEY AUTOINCREMENT,
          page INTEGER NOT NULL UNIQUE,
          added_date INTEGER DEFAULT (strftime('%s', 'now'))
        )
      ''');
    });
  }

  List<Tag> queryTags() {
    return _withDb((db) {
      final rows =
          db.select('SELECT _id, name, added_date FROM tags ORDER BY name ASC');
      return [
        for (final r in rows)
          Tag(
            id: (r.columnAt(0) as num).toInt(),
            name: r.columnAt(1) as String,
            timestamp: (r.columnAt(2) as num?)?.toInt() ?? 0,
          ),
      ];
    });
  }

  List<Bookmark> queryBookmarks() {
    return _withDb((db) {
      final tagMap = <int, List<int>>{};
      final tagRows = db.select(
        'SELECT bookmark_id, tag_id FROM bookmark_tag ORDER BY tag_id ASC',
      );
      for (final r in tagRows) {
        final bId = (r.columnAt(0) as num).toInt();
        final tId = (r.columnAt(1) as num).toInt();
        tagMap.putIfAbsent(bId, () => <int>[]).add(tId);
      }

      final rows = db.select(
        'SELECT _id, sura, ayah, page, added_date FROM bookmarks ORDER BY added_date DESC, _id DESC',
      );
      return [
        for (final r in rows)
          Bookmark(
            id: (r.columnAt(0) as num).toInt(),
            sura: (r.columnAt(1) as num?)?.toInt(),
            ayah: (r.columnAt(2) as num?)?.toInt(),
            page: (r.columnAt(3) as num).toInt(),
            timestamp: (r.columnAt(4) as num?)?.toInt() ?? 0,
            tags: tagMap[(r.columnAt(0) as num).toInt()] ?? const [],
          ),
      ];
    });
  }

  List<RecentPage> queryRecentPages() {
    return _withDb((db) {
      final rows = db.select(
        'SELECT page, added_date FROM last_pages ORDER BY added_date DESC, _id DESC LIMIT ${QuranConstants.maxRecentPages}',
      );
      return [
        for (final r in rows)
          RecentPage(
            page: (r.columnAt(0) as num).toInt(),
            timestamp: (r.columnAt(1) as num?)?.toInt() ?? 0,
          ),
      ];
    });
  }

  int addBookmark({int? sura, int? ayah, required int page}) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return _withDb((db) {
      db.execute(
        'INSERT INTO bookmarks(sura, ayah, page, added_date) VALUES (?, ?, ?, ?)',
        [sura, ayah, page, now],
      );
      return db.lastInsertRowId;
    });
  }

  void removeBookmark(int bookmarkId) {
    _withDb((db) {
      _inTransaction(db, () {
        db.execute('DELETE FROM bookmark_tag WHERE bookmark_id = ?', [bookmarkId]);
        db.execute('DELETE FROM bookmarks WHERE _id = ?', [bookmarkId]);
      });
    });
  }

  int addTag(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return -1;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return _withDb((db) {
      db.execute(
        'INSERT OR IGNORE INTO tags(name, added_date) VALUES (?, ?)',
        [clean, now],
      );
      final rows = db.select('SELECT _id FROM tags WHERE name = ?', [clean]);
      return rows.isEmpty ? -1 : (rows.first.columnAt(0) as num).toInt();
    });
  }

  bool renameTag(int tagId, String newName) {
    final clean = newName.trim();
    if (clean.isEmpty) return false;
    return _withDb((db) {
      try {
        db.execute('UPDATE tags SET name = ? WHERE _id = ?', [clean, tagId]);
        return true;
      } on SqliteException {
        return false;
      }
    });
  }

  void deleteTag(int tagId) {
    _withDb((db) {
      _inTransaction(db, () {
        db.execute('DELETE FROM bookmark_tag WHERE tag_id = ?', [tagId]);
        db.execute('DELETE FROM tags WHERE _id = ?', [tagId]);
      });
    });
  }

  void updateBookmarkTags(int bookmarkId, Set<int> tagIds) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _withDb((db) {
      _inTransaction(db, () {
        db.execute('DELETE FROM bookmark_tag WHERE bookmark_id = ?', [bookmarkId]);
        for (final tagId in tagIds) {
          db.execute(
            'INSERT OR IGNORE INTO bookmark_tag(bookmark_id, tag_id, added_date) VALUES (?, ?, ?)',
            [bookmarkId, tagId, now],
          );
        }
      });
    });
  }

  void recordRecentPage(int page) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _withDb((db) {
      _inTransaction(db, () {
        db.execute(
          'INSERT OR REPLACE INTO last_pages(page, added_date) VALUES (?, ?)',
          [page, now],
        );
        db.execute('''
          DELETE FROM last_pages WHERE page NOT IN (
            SELECT page FROM last_pages ORDER BY added_date DESC, _id DESC LIMIT ${QuranConstants.maxRecentPages}
          )
        ''');
      });
    });
  }
}
