# Search Quran

Search lets a user query Arabic verses (ignoring diacritics) and active translations, jump to a matching verse in the reader, and see empty or minimum-length feedback.

## Sub-features

- `search-open` opens Search from the Home app bar.
- `search-en-match` returns English translation hits without modifying data.
- `search-ar-match` returns Arabic matches even when the query omits tashkeel.
- `search-open-result` navigates to the matching page in the Mushaf reader.
- `search-empty` shows the empty-results message for unmatched queries.
- `search-clear` clears the query and restores the minimum-characters hint.

## How to get to it (user POV)

- Tap the `Search` icon button in the Home screen app bar.

## Driving it with control-quran

Preconditions:

- `control-quran.ps1 doctor -RunId $RunId` returns `DOCTOR_OK`.
- Seeded data contains `quran.ar.uthmani.v2.db` and active `quran.en.sahih.db`.

- **Open Search.** Run `control-quran.ps1 drive -RunId $RunId tap --key "home_search_button"`. The search field (`search_input`) appears with `Type at least 2 characters to search.`.
- **English match.** Run `control-quran.ps1 drive -RunId $RunId fill --key "search_input" --value "Merciful"` then `control-quran.ps1 drive -RunId $RunId wait-for --text "2 results"`. Matching verses from Surah Al-Fatihah appear.
- **Proof (populated results).** Run `control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\search-en.png"` and `control-quran.ps1 drive -RunId $RunId tree --path "artifacts\verify\$RunId\search-en.tree.txt"`.
- **Arabic tashkeel-insensitive match.** Run `control-quran.ps1 drive -RunId $RunId fill --key "search_input" --value "بسم الله"` then `control-quran.ps1 drive -RunId $RunId wait-for --text "1 results"`. Verse `1:1` appears.
- **Empty state.** Run `control-quran.ps1 drive -RunId $RunId fill --key "search_input" --value "zzzzzz"` then `control-quran.ps1 drive -RunId $RunId wait-for --text "No matching verses found."`.
- **Open result.** Run `control-quran.ps1 drive -RunId $RunId fill --key "search_input" --value "Sovereign"` then `control-quran.ps1 drive -RunId $RunId tap --text "Surah Al-Fātihah 1:4"`. The reader opens on page 1 with verse `1:4` highlighted.
- **Proof (opened reader).** Run `control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\search-opened-reader.png"`.

## Gotchas

- Queries shorter than 2 characters intentionally return 0 results and display `Type at least 2 characters to search.`.
- Search scans only active downloaded translations plus the current Mushaf Arabic database.
