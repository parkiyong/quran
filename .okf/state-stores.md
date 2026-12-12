---
type: Component
title: State Stores
description: ChangeNotifier stores and QuranContentService managing application state under lib/state/.
tags:
  - state
  - change-notifier
  - stores
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T09:51:00Z"
---

# Overview

Application state is managed by `ChangeNotifier` stores and a content service in `lib/state/`, wired together in `AppDependencies` (`lib/ui/app_scope.dart`).

# Stores & Services

| Class | File | Responsibility |
| --- | --- | --- |
| `SettingsStore` | `lib/state/settings_store.dart` | Persists and notifies listeners on user settings (selected `mushafType`, reader appearance, etc.). |
| `BookmarksStore` | `lib/state/bookmarks_store.dart` | Manages bookmarks backed by `BookmarksDatabase`. |
| `DownloadStore` | `lib/state/download_store.dart` | Tracks Mushaf bundle readiness (`isMushafBundleReady`) and download progress via `QuranDownloadManager`. |
| `TranslationsStore` | `lib/state/translations_store.dart` | Manages available, downloaded, and active translations. |
| `QuranContentService` | `lib/state/quran_content_service.dart` | Coordinates `QuranFileManager`, `SettingsStore`, and `TranslationsStore` to load page content and search results. |
| `AudioController` | `lib/state/audio_controller.dart` | Manages `AudioPlaybackState`, audio playback, and ayah timing synchronization. |

# Related Concepts

- [Application Architecture](/architecture.md)
- [Data & SQLite Layer](/data-sqlite-layer.md)
- [Audio and Reader Flows](/audio-reader-flows.md)
