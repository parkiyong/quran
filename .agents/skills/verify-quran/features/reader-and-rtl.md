# Reader and Arabic RTL

The reader displays Mushaf pages with RTL swipe navigation, Translation and Split view modes, page themes, and live English LTR to Arabic RTL locale switching from Settings.

## Sub-features

- `reader-view-modes` cycles between Mushaf, Translation, and Split modes.
- `settings-arabic-rtl` switches the app locale to Arabic (`العربية`) and flips layout directionality to RTL.
- `settings-persist` persists `appLocaleCode: "ar"` in `quran_settings.json`.

## How to get to it (user POV)

- Open the overflow menu (`Show menu`) on the Home screen and choose `Settings`.
- Choose `العربية` in the `Language` segmented button.
- Open a page and tap the view-mode icon in the reader app bar.

## Driving it with control-quran

Preconditions:

- `control-quran.ps1 doctor -RunId $RunId` returns `DOCTOR_OK`.
- The app is on the Home screen in English (`en`).

- **Open Settings.** Run `control-quran.ps1 drive -RunId $RunId tap --key "home_menu_button"` then `control-quran.ps1 drive -RunId $RunId tap --text "Settings"`.
- **Switch to Arabic RTL.** Run `control-quran.ps1 drive -RunId $RunId tap --text "العربية"` then `control-quran.ps1 drive -RunId $RunId wait-for --text "الإعدادات"`. The app switches to Arabic strings and RTL layout.
- **Verify settings persistence.** Run `control-quran.ps1 db-check -RunId $RunId`. `quran_settings.json` contains `"appLocaleCode": "ar"`.
- **Proof.** Run `control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\settings-ar-rtl.png"`.

## Gotchas

- After switching to Arabic, tooltips and labels change to Arabic (`بحث`, `الإعدادات`, `السور`). Subsequent commands in the same run must use Arabic text or stable `ValueKey`s.
- The Mushaf `PageView` is always RTL regardless of UI locale so page 1 advances left-ward like a physical Mushaf.
