---
okf_version: '0.3'
title: Quran App
---

# Quran App

* [Getting started](getting-started.md) - agent orientation and bundle map.
* [Application Architecture](architecture.md) - layered Flutter architecture, DI via `AppDependencies`/`AppScope`, and navigation.
* [Core Domain Models & Metadata](core-models-metadata.md) - domain models, page providers, and static Quran metadata.
* [Data & SQLite Layer](data-sqlite-layer.md) - SQLite databases, file management, and bundle download services.
* [State Stores](state-stores.md) - `ChangeNotifier` stores and `QuranContentService`.
* [Audio and Reader Flows](audio-reader-flows.md) - Mushaf reading, translation viewing, and synchronized audio playback.
* [Search & Bookmarks](search-bookmarks.md) - full-text search and persistent bookmark management.
* [Mushaf, Translation & Settings UI](mushaf-translation-settings-ui.md) - Mushaf downloads, edition selection, translations, and settings.
* [Localization & Theming](localization-theming.md) - ARB localization (`en`/`ar`) and Material theming.
* [Test Suite](test-suite.md) - unit and widget tests under `test/`.
* [Windows E2E Verification](windows-e2e-verification.md) - Flutter Driver E2E verification on Windows.
