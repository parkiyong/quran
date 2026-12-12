---
type: Workflow
title: Windows E2E Verification
description: End-to-end verification of the Quran Windows desktop app using Flutter Driver and seeded data.
tags:
  - testing
  - e2e
  - windows
  - flutter-driver
status: stable
generated:
  by: antigravity/1.0
  at: "2026-12-12T10:23:00Z"
---

# Overview

The repository includes a dedicated Windows desktop end-to-end verification skill at `.agents/skills/verify-quran/SKILL.md`.

# Workflow

1. Launch an isolated Windows desktop instance with seeded Mushaf and SQLite data.
2. Drive UI flows (navigation, search, bookmarks, reader, Arabic RTL rendering) through `flutter_driver`.
3. Capture screenshots and SQLite DB evidence, then clean up the isolated environment.

# Related Concepts

- [Application Architecture](/architecture.md)
- [Audio and Reader Flows](/audio-reader-flows.md)
