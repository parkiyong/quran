---
type: Workflow
title: Search & Bookmarks
description: Full-text search across Quran/translations and persistent bookmark management.
tags:
  - search
  - bookmarks
  - sqlite
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:23:00Z"
---

# Search

- `SearchScreen` (`lib/ui/search/search_screen.dart`) queries `QuranContentService` (`lib/state/quran_content_service.dart`), which searches Arabic Quran text and downloaded translations via `QuranTextDatabase`.
- Selecting a search result navigates to `PagerScreen` at the matching page and highlights the target `SuraAyah`.

# Bookmarks

- `BookmarksStore` (`lib/state/bookmarks_store.dart`) manages bookmark state and notifies UI listeners.
- Persistence is backed by `BookmarksDatabase` (`lib/data/db/bookmarks_database.dart`), stored at `QuranFileManager.getBookmarksDatabasePath()`.

# Related Concepts

- [Data & SQLite Layer](/data-sqlite-layer.md)
- [State Stores](/state-stores.md)
- [Audio and Reader Flows](/audio-reader-flows.md)
