# Home navigation

Home navigation lets a user browse the 114 Surahs, expand the 30 Juz' and Hizb quarters, resume from Continue Reading, or jump directly to a page or Surah and Ayah.

## Sub-features

- `home-surahs` renders the 114 Surahs list with Continue Reading at the top.
- `home-juz` switches to the Juz' tab and expands a Juz' to reveal its Hizb quarters.
- `home-jump-page` opens the Jump dialog and navigates directly to a requested page.
- `home-open-sura` opens the Mushaf reader when tapping a Surah row.

## How to get to it (user POV)

- Launch the app with a ready Mushaf bundle to land on the Home screen.
- Tap the `Surahs`, `Juz'`, or `Bookmarks` tab in the top tab bar.
- Tap the `Jump to Page or Verse` icon button in the app bar.
- Tap `Continue Reading` or any Surah row.

## Driving it with control-quran

Preconditions:

- `control-quran.ps1 doctor -RunId $RunId` returns `DOCTOR_OK`.
- The app is on the Home screen (`Surahs` tab active, English locale).

- **Surahs list visible.** Run `control-quran.ps1 drive -RunId $RunId wait-for --text "Al-Fātihah"`. Surah Al-Fatihah is visible.
- **Switch to Juz' tab.** Run `control-quran.ps1 drive -RunId $RunId tap --text "Juz'"` then `control-quran.ps1 drive -RunId $RunId wait-for --text "Juz' 1"`. The 30 Juz' list appears.
- **Return to Surahs and open Surah 1.** Run `control-quran.ps1 drive -RunId $RunId tap --text "Surahs"` then `control-quran.ps1 drive -RunId $RunId tap --text "Al-Fātihah"`. The reader opens at page 1 (`Surah Al-Fātihah`).
- **Proof.** Run `control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\home-reader.png"` and `control-quran.ps1 db-check -RunId $RunId` to confirm `last_pages` recorded page `1`.

## Gotchas

- `Al-Fātihah` contains macrons (`ā`). Copy the literal Unicode string or use the `Continue Reading` card.
- Seeded offline data includes PNGs for pages `1, 2, 302, 604`; jumping to an unseeded page shows the missing-page prompt instead of a page image.
