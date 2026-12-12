import 'package:flutter/foundation.dart';

import '../core/models/quran_models.dart';
import '../data/db/bookmarks_database.dart';

class BookmarksStore extends ChangeNotifier {
  BookmarksStore(this._db) {
    refresh();
  }

  final BookmarksDatabase _db;

  List<Bookmark> _bookmarks = const [];
  List<Tag> _tags = const [];
  List<RecentPage> _recentPages = const [];

  List<Bookmark> get bookmarks => _bookmarks;
  List<Tag> get tags => _tags;
  List<RecentPage> get recentPages => _recentPages;

  void refresh() {
    _tags = _db.queryTags();
    _bookmarks = _db.queryBookmarks();
    _recentPages = _db.queryRecentPages();
    notifyListeners();
  }

  bool isPageBookmarked(int page) =>
      _bookmarks.any((b) => b.isPageBookmark && b.page == page);

  bool isAyahBookmarked(int sura, int ayah) =>
      _bookmarks.any((b) => b.sura == sura && b.ayah == ayah);

  bool togglePageBookmark(int page) {
    final existing = _bookmarks
        .where((b) => b.isPageBookmark && b.page == page)
        .firstOrNull;
    if (existing != null) {
      removeBookmark(existing.id);
      return false;
    }
    _db.addBookmark(page: page);
    refresh();
    return true;
  }

  int? toggleAyahBookmark(int sura, int ayah, int page) {
    final existing = _bookmarks
        .where((b) => b.sura == sura && b.ayah == ayah)
        .firstOrNull;
    if (existing != null) {
      removeBookmark(existing.id);
      return null;
    }
    final id = _db.addBookmark(sura: sura, ayah: ayah, page: page);
    refresh();
    return id;
  }

  int addOrGetAyahBookmark(int sura, int ayah, int page) {
    final existing = _bookmarks
        .where((b) => b.sura == sura && b.ayah == ayah)
        .firstOrNull;
    if (existing != null) return existing.id;
    final id = _db.addBookmark(sura: sura, ayah: ayah, page: page);
    refresh();
    return id;
  }

  void removeBookmark(int bookmarkId) {
    _db.removeBookmark(bookmarkId);
    refresh();
  }

  int addTag(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return -1;
    final existing = _tags
        .where((t) => t.name.toLowerCase() == clean.toLowerCase())
        .firstOrNull;
    if (existing != null) return existing.id;
    final id = _db.addTag(clean);
    refresh();
    return id;
  }

  bool renameTag(int tagId, String newName) {
    final clean = newName.trim();
    if (clean.isEmpty) return false;
    final conflict = _tags.any(
      (t) => t.id != tagId && t.name.toLowerCase() == clean.toLowerCase(),
    );
    if (conflict) return false;
    final ok = _db.renameTag(tagId, clean);
    if (ok) {
      refresh();
    }
    return ok;
  }

  void deleteTag(int tagId) {
    _db.deleteTag(tagId);
    refresh();
  }

  void setBookmarkTags(int bookmarkId, Set<int> tagIds) {
    _db.updateBookmarkTags(bookmarkId, tagIds);
    refresh();
  }

  void recordRecentPage(int page) {
    _db.recordRecentPage(page);
    refresh();
  }
}
