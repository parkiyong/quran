---
type: Component
title: Core Domain Models & Metadata
description: Domain models, Mushaf page providers, and static Quran metadata under lib/core/.
tags:
  - core
  - models
  - metadata
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:23:00Z"
---

# Overview

`lib/core/` holds the domain models and static Quran/Mushaf metadata shared across data, state, and UI layers.

# Modules

| File | Responsibility |
| --- | --- |
| `lib/core/models/quran_models.dart` | Core value types such as `SuraAyah`, Mushaf types, and translation/bookmark/audio models. |
| `lib/core/data/quran_info.dart` | Static Quran structural metadata (sura counts, ayah counts, page/juz mappings). |
| `lib/core/data/quran_display_data.dart` | Display names and formatting helpers for suras, juz, and pages. |
| `lib/core/data/page_provider.dart` | Page-count and layout configuration per Mushaf edition. |
| `lib/core/data/quran_data_sources.dart` | Remote download endpoints and asset identifiers for Mushaf bundles, translations, and audio. |

# Related Concepts

- [Application Architecture](/architecture.md)
- [Data & SQLite Layer](/data-sqlite-layer.md)
