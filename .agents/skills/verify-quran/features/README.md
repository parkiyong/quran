# Quran verification map

This directory is the maintained source for verifying user-facing behavior of the Quran Windows desktop app. Read this index before driving the app, then follow the matching feature file.

## Baseline preconditions

- Launch Quran with `control-quran.ps1 launch -RunId $RunId` using a disposable `QURAN_DATA_DIR` under `%TEMP%\quran-verify-$RunId\data`.
- Seeded data contains Madani pages `1, 2, 302, 604`, `.complete_v8` completion marker, `ayahinfo_1024.db` (page 1 glyphs for `1:1` through `1:7`), `quran.ar.uthmani.v2.db` (Surah Al-Fatihah and Ayat al-Kursi `2:255`), `quran.en.sahih.db` (matching English verses), and `quran_settings.json` with `appLocaleCode: "en"` and `quran.en.sahih.db` active.
- Run `control-quran.ps1 doctor -RunId $RunId` and require `DOCTOR_OK` before driving.
- Never drive a `quran.exe` instance that was not started by this verification run.

## Driving conventions

- Start every recipe from the baseline home screen unless its preconditions state otherwise.
- Prefer `ValueKey`s, tooltips, and visible labels over screen coordinates.
- Treat every command as literal and keep quoted arguments unchanged.
- Save all screenshots and render-tree snapshots under `artifacts\verify\$RunId\` so `cleanup` does not remove them.
- Always run `control-quran.ps1 cleanup -RunId $RunId` after verification and confirm proof artifacts remain on disk.

## Proof and skip reporting

- Capture both the user action and the resulting state.
- UI proof includes a PNG screenshot (`screenshot`) and a render-tree snapshot (`tree`) or explicit `wait-for` confirmation.
- Mutation proof (bookmarks, tags, locale/theme settings) includes a read-only `db-check` verifying `quran_bookmarks.db` or `quran_settings.json`.
- Report any unreachable path with the attempted command and the unmet precondition. Do not claim an online download or audio stream verified through offline seeded data.

## Feature entry contract

Each feature file starts with an H1 title and one paragraph describing the user-visible behavior, followed by four H2 sections in order:

1. `Sub-features`
2. `How to get to it (user POV)`
3. `Driving it with control-quran`
4. `Gotchas`

## Features

- [Home navigation](./home-navigation.md) covers Surahs, Juz', Bookmarks tabs, Continue Reading, and Jump to Page or Verse.
- [Search Quran](./search.md) covers English and Arabic diacritic-insensitive search, opening a match in the reader, empty state, and clearing the query.
- [Bookmarks and tags](./bookmarks-and-tags.md) covers bookmarking a page in the reader, viewing it on the Bookmarks tab, creating a tag, and verifying SQLite persistence.
- [Reader and Arabic RTL](./reader-and-rtl.md) covers opening the Mushaf reader, switching Translation/Split modes, and toggling live English LTR and Arabic RTL in Settings.
