---
type: Component
title: Test Suite
description: Unit and widget tests under test/ covering core models, SQLite/stores, downloads, audio, and localization.
tags:
  - testing
  - unit-tests
  - widget-tests
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:24:00Z"
---

# Overview

Automated tests live under `test/` and run via `flutter test`.

# Test Files

| File | Coverage |
| --- | --- |
| `test/core/quran_core_test.dart` | Core domain models (`SuraAyah`, Mushaf metadata) and page/sura calculations. |
| `test/data/database_and_stores_test.dart` | SQLite database queries and `ChangeNotifier` store state transitions. |
| `test/data/download_and_storage_test.dart` | `QuranDownloadManager` and `QuranFileManager` path/archive handling. |
| `test/state/audio_controller_test.dart` | `AudioController` playback state and `AudioPlayerAdapter` interactions. |
| `test/ui/app_localization_and_rtl_test.dart` | English/Arabic localization and RTL widget rendering. |

# Related Concepts

- [Windows E2E Verification](/windows-e2e-verification.md)
- [Application Architecture](/architecture.md)
