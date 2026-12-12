---
type: Reference
title: Getting started — Quran App
description: Agent orientation and bundle map for the Quran Flutter codebase.
tags:
  - orientation
  - navigation
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T19:13:22+08:00"
---

# Key Entrypoints

- `lib/main.dart`: Application entrypoint.
- `lib/app.dart` (`QuranApp`): Top-level `MaterialApp` and route navigation.
- `lib/ui/app_scope.dart` (`AppDependencies`, `AppScope`): Dependency graph wiring and `InheritedWidget` provider.
- `.agents/skills/verify-quran/SKILL.md`: Windows desktop E2E verification harness (Flutter Driver + seeded Mushaf/SQLite data).

# How This App Was Developed

## Assessment

The app was migrated from the `quran_cmp` Kotlin Multiplatform project (32 Kotlin files, ~8,700 lines) to Flutter 3.50.3 / Dart 3.14.3:
- **Core domain:** 5 Mushaf editions (`Madani`, `Tajweed`, `Warsh`, `Qaloon`, `Naskh`), 16 Qaris (12 gapless, 4 gapped), static page/juz/surah/quarter tables, and ayah bounding-box consolidation.
- **Persistence & I/O:** 4 SQLite database types (`ayahinfo`, `quran_text`/translations, `quran_bookmarks.db`, and gapless `timings`), zip bundle downloads with atomic `.part` staging, and JSON settings.
- **UI & Localization:** 8 screens (`DataPrompt`, `Home`, `Pager`, `PageSelect`, `TranslationManager`, `AudioManager`, `Search`, `Settings`). The 42 `strings.xml` files in `quran_cmp` were unused in Kotlin, so Flutter ARB localization (`en` LTR + `ar` RTL) was built fresh.

## Architectural Decision

Two shapes were evaluated before writing code:
- **Shape A (chosen):** Focused `ChangeNotifier` stores (`SettingsStore`, `BookmarksStore`, `DownloadStore`, `TranslationsStore`, `AudioController`), `QuranContentService`, `AppScope` (`InheritedWidget`), and typed Flutter `Navigator` routes. Uses `sqlite3`, `http`, `archive`, `audioplayers`, `path_provider`, and `share_plus` with zero codegen frameworks.
- **Shape B (rejected):** `flutter_riverpod` + `go_router`, which would add framework indirection without simplifying an 8-screen local app.

## Skills Used

| Skill | Role in Development |
| --- | --- |
| `/pstack:poteto-mode` | Guided phased execution, domain modeling (`PlaybackPhase`, `DownloadPhase`), and deterministic tooling (`tool/port_static_data.py` to extract static tables from Kotlin). |
| `/pstack:architect` | Defined module boundaries (`lib/core/`, `lib/data/`, `lib/state/`, `lib/ui/`) and single-owner state stores before implementation. |
| `flutter-setup-localization` | Configured `l10n.yaml`, `app_en.arb`, `app_ar.arb`, and `GlobalMaterialLocalizations.delegates` for live English LTR and Arabic RTL switching. |
| `/pstack:create-verification-skill` | Generated `.agents/skills/verify-quran/` to launch an isolated Windows `quran.exe` with seeded data, drive UI flows via Flutter Driver, and verify SQLite/JSON side effects. |
| `okf` | Captured the resulting architecture, data layer, state stores, and workflows in `.okf/`. |

## Android Build Configuration

- **Built-in Kotlin (AGP 9.3.1 / Gradle 9.5.0):** `android/gradle.properties` enables AGP's built-in Kotlin and new DSL by default (`android.newDsl=false` and `android.builtInKotlin=false` removed) and sets `kotlin.incremental=false` to avoid cross-drive (`C:`/`D:`) Kotlin incremental cache errors on Windows.
- **Plugin compatibility:** `share_plus` is on `^13.3.1` for built-in Kotlin support; `android/settings.gradle.kts` retains `id("org.jetbrains.kotlin.android") version "2.4.20" apply false` for plugins that still apply KGP.
- **Permissions (`android/app/src/main/AndroidManifest.xml`):** Declares `android.permission.INTERNET` so release builds can download Mushaf bundles, translations, and audio recitations (app-private storage via `path_provider` requires no external storage permissions).
