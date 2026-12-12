---
type: Workflow
title: Audio and Reader Flows
description: How Mushaf reading, translation viewing, and synchronized audio playback interact.
tags:
  - reader
  - audio
  - playback
  - mushaf
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T09:51:00Z"
---

# Reader Flow

1. **Bundle Check**: Opening the reader via `QuranApp._openPager(page, verse)` checks `downloadStore.isMushafBundleReady(mushaf)`. If not ready, the app navigates to `QuranDataScreen` to download the Mushaf bundle.
2. **Page Rendering**: `PagerScreen` (`lib/ui/reader/pager_screen.dart`) displays Mushaf pages or translations using `QuranContentService` and `AyahInfoDatabase` for ayah bounds/highlighting.
3. **Verse Selection**: Tapping or navigating to a `SuraAyah` highlights the verse on the page and can trigger bookmarking, sharing (`ShareService`), or audio playback.

# Audio Playback Flow

1. **Controller**: `AudioController` (`lib/state/audio_controller.dart`) exposes `AudioPlaybackState` to `AudioBar` (`lib/ui/audio/audio_bar.dart`) and `PagerScreen`.
2. **Adapter**: Playback commands are delegated to `AudioPlayerAdapter` (`AudioplayersAdapter` in production, or a mock in tests).
3. **Timing Sync**: `SuraTimingDatabase` provides `AyahTimingEntry` records so `AudioController` can track and highlight the currently recited ayah as audio progresses.
4. **Downloads**: Missing recitation audio is fetched via `QuranDownloadManager` and stored/resolved through `QuranFileManager`.

# Related Concepts

- [Application Architecture](/architecture.md)
- [Data & SQLite Layer](/data-sqlite-layer.md)
- [State Stores](/state-stores.md)
