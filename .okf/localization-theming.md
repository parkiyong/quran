---
type: Component
title: Localization & Theming
description: Multi-language ARB localization and Material theming under lib/l10n/ and lib/ui/theme/.
tags:
  - l10n
  - localization
  - theming
  - rtl
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:23:00Z"
---

# Localization (`lib/l10n/`)

- **ARB Sources**: `lib/l10n/app_en.arb` (English) and `lib/l10n/app_ar.arb` (Arabic).
- **Generated Code**: `lib/l10n/generated/app_localizations.dart` (plus `_en.dart` and `_ar.dart`), generated via `flutter: generate: true` in `pubspec.yaml`.
- **UI Helper**: `lib/ui/l10n_ext.dart` provides `BuildContext` extensions for concise localized string access.

# Theming (`lib/ui/theme/`)

- `lib/ui/theme/quran_theme.dart` defines the application's light/dark Material themes and reader typography/color tokens, driven by `SettingsStore`.

# Related Concepts

- [Application Architecture](/architecture.md)
- [State Stores](/state-stores.md)
