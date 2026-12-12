---
type: Architecture
title: Application Architecture
description: Layered Flutter architecture, dependency injection via AppDependencies/AppScope, and screen navigation.
tags:
  - architecture
  - flutter
  - dependency-injection
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T09:51:00Z"
---

# Overview

The Quran app is structured into four primary layers under `lib/`:

| Layer | Directory | Responsibility |
| --- | --- | --- |
| Core | `lib/core/` | Domain models (`quran_models.dart`), page providers, and static Quran metadata (`quran_info.dart`, `quran_display_data.dart`, `quran_data_sources.dart`). |
| Data | `lib/data/` | SQLite databases (`db/`), file/bundle storage (`storage/`), HTTP downloads (`download/`), audio playback adapter (`audio/`), and sharing (`platform/`). |
| State | `lib/state/` | `ChangeNotifier` stores and `QuranContentService` coordinating UI state and data access. |
| UI | `lib/ui/` | Screens, widgets, theme (`quran_theme.dart`), localization helpers (`l10n_ext.dart`), and `AppScope`. |

# Dependency Injection

`AppDependencies` (`lib/ui/app_scope.dart`) instantiates and wires all services and stores from a single `rootDirectoryPath` (with optional `httpClient` and `audioPlayer` overrides for testing):

- `QuranFileManager` -> `QuranDownloadManager`, `ShareService`, `SettingsStore`, `DownloadStore`, `TranslationsStore`, `QuranContentService`, `AudioController`
- `BookmarksDatabase` -> `BookmarksStore`
- `AudioplayersAdapter` (default `AudioPlayerAdapter`) -> `AudioController`

`AppScope` (an `InheritedWidget`) exposes `AppDependencies` to the widget tree via `AppScope.of(context)`. `AppDependencies.dispose()` tears down all `ChangeNotifier` stores, `AudioController`, and the `http.Client`.

# Navigation

`QuranApp` (`lib/app.dart`) uses a `NavigatorState` (`_navKey`) to route between:
- `QuranHomeScreen` (home)
- `QuranDataScreen` (initial/missing Mushaf bundle download prompt)
- `PagerScreen` (Mushaf & translation reader; see [Audio and Reader Flows](/audio-reader-flows.md))
- `PageSelectScreen` (Mushaf edition selector)
- `TranslationManagerScreen`
- `AudioManagerScreen`
- `SearchScreen`
- `SettingsScreen`

Before opening `PagerScreen`, `QuranApp._openPager` checks `downloadStore.isMushafBundleReady(mushaf)` and redirects to `QuranDataScreen` if the bundle is not yet downloaded.

# Related Concepts

- [Data & SQLite Layer](/data-sqlite-layer.md)
- [State Stores](/state-stores.md)
- [Audio and Reader Flows](/audio-reader-flows.md)
