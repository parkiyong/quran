---
type: Component
title: Mushaf, Translation & Settings UI
description: Screens for Mushaf bundle downloads, edition selection, translation management, and reader settings.
tags:
  - ui
  - mushaf
  - translations
  - settings
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:24:00Z"
---

# Screens

| Screen / Widget | File | Purpose |
| --- | --- | --- |
| `QuranDataScreen` | `lib/ui/dataprompt/quran_data_screen.dart` | Prompts and tracks downloading the active Mushaf bundle when not yet ready. |
| `PageSelectScreen` | `lib/ui/pageselect/page_select_screen.dart` | Allows switching between Mushaf editions and triggers data prompts if needed. |
| `TranslationManagerScreen` | `lib/ui/translations/translation_manager_screen.dart` | Lists, downloads, and toggles available translations via `TranslationsStore`. |
| `SettingsScreen` | `lib/ui/settings/settings_screen.dart` | App-wide preferences backed by `SettingsStore`. |
| `ReaderAppearanceSettings` | `lib/ui/settings/reader_appearance_settings.dart` | Reader typography, theme, and display controls. |

# Related Concepts

- [Application Architecture](/architecture.md)
- [State Stores](/state-stores.md)
- [Localization & Theming](/localization-theming.md)
