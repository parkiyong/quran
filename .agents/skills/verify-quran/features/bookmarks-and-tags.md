# Bookmarks and tags

Bookmarks and tags let a user save pages or ayahs, organize them under named tags, filter by tag on the Home screen, and persist everything in SQLite.

## Sub-features

- `bookmark-page-toggle` toggles a page bookmark from the reader app bar.
- `bookmark-list-view` displays saved bookmarks on the Home `Bookmarks` tab.
- `tag-create` adds a new tag chip on the `Bookmarks` tab.
- `bookmark-persist` writes bookmark and tag rows to `quran_bookmarks.db`.

## How to get to it (user POV)

- Open any page in the Mushaf reader and tap the `Bookmark` icon in the top app bar.
- Open the `Bookmarks` tab on the Home screen and tap `Add Tag`.

## Driving it with control-quran

Preconditions:

- `control-quran.ps1 doctor -RunId $RunId` returns `DOCTOR_OK`.
- The app is on the Home screen with an empty `quran_bookmarks.db`.

- **Bookmark page 1.** Run `control-quran.ps1 drive -RunId $RunId tap --text "Continue Reading"`, then `control-quran.ps1 drive -RunId $RunId tap --key "reader_bookmark_button"`. The bookmark icon fills.
- **Verify DB write.** Run `control-quran.ps1 db-check -RunId $RunId -Sql "SELECT page FROM bookmarks"`. Output contains `[[1]]`.
- **View on Bookmarks tab.** Navigate back (`control-quran.ps1 drive -RunId $RunId tap --type "BackButton"`), then run `control-quran.ps1 drive -RunId $RunId tap --text "Bookmarks"` and `control-quran.ps1 drive -RunId $RunId wait-for --text "Page 1"`.
- **Proof.** Run `control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\bookmarks-tab.png"`.

## Gotchas

- Prefer `--key "reader_bookmark_button"` over `--tooltip` because `material_ui`'s `Tooltip` widget is separate from `package:flutter/material.dart`.
- Deleting a bookmark removes rows from both `bookmarks` and `bookmark_tag`.
