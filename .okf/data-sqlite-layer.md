---
type: Component
title: Data & SQLite Layer
description: Local SQLite databases, file management, and bundle download services under lib/data/.
tags:
  - data
  - sqlite
  - storage
  - downloads
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T09:51:00Z"
---

# Overview

The data layer (`lib/data/`) manages local persistence, SQLite queries, file paths, and remote asset downloads.

# SQLite Databases (`lib/data/db/`)

All databases use `sqlite3` (`sqlite3_flutter_libs` on native platforms):

| Class | File | Purpose |
| --- | --- | --- |
| `QuranTextDatabase` | `lib/data/db/quran_text_database.dart` | Queries Arabic Quran text and translation databases. |
| `AyahInfoDatabase` | `lib/data/db/ayah_info_database.dart` | Stores/queries ayah coordinate bounds for Mushaf page rendering and tap/highlight hit-testing. |
| `BookmarksDatabase` | `lib/data/db/bookmarks_database.dart` | Persists user bookmarks and tags/collections. |
| `SuraTimingDatabase` | `lib/data/db/sura_timing_database.dart` | Provides `AyahTimingEntry` records mapping audio timestamps to sura/ayah for synchronized playback. |

# Storage, Downloads & Platform

- **`QuranFileManager`** (`lib/data/storage/quran_file_manager.dart`): Resolves all local directory and database paths under `rootDirectoryPath` (e.g., `getBookmarksDatabasePath()`, Mushaf bundles, translations, and audio files).
- **`QuranDownloadManager`** (`lib/data/download/quran_download_manager.dart`): Downloads and extracts Mushaf/translation/audio archives using `http` and `archive`.
- **`AudioPlayerAdapter`** (`lib/data/audio/audio_player_adapter.dart`): Abstraction over `audioplayers` (`AudioplayersAdapter`) for testability and lifecycle isolation.
- **`ShareService`** (`lib/data/platform/share_service.dart`): Shares verses/pages via `share_plus`.

# Related Concepts

- [Application Architecture](/architecture.md)
- [State Stores](/state-stores.md)
