---
name: verify-quran
description: "Verify the Quran Flutter Windows desktop app end to end: launch an isolated instance with seeded Mushaf and SQLite data, drive UI flows through Flutter Driver, capture screenshots and DB evidence, and clean up. Use whenever proving UI, navigation, search, bookmark, reader, or Arabic RTL behavior on Windows."
---

# Verify Quran (Windows desktop)

Drive the real `Quran` Windows desktop app (`build\windows\x64\runner\Debug\quran.exe`) in an isolated disposable data directory, exercise user-facing flows through Flutter Driver, capture rendered screenshots and SQLite/JSON side-effect proof, and tear down only the process this run started.

Read [features/README.md](./features/README.md) before driving a feature.

## Launch

Run the control script from the repo root (`c:\GitHub\quran`). Choose a unique `$RunId` per verification run so concurrent runs never share state or ports.

```powershell
$RunId = "run-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 launch -RunId $RunId
```

What `launch` does:
- Seeds `%TEMP%\quran-verify-$RunId\data` using `seed_verify_data.py` if not already seeded (creates Madani page PNGs `1, 2, 302, 604`, `ayahinfo_1024.db`, `quran.ar.uthmani.v2.db`, `quran.en.sahih.db`, and `quran_settings.json`).
- Starts `flutter run -d windows -t test_driver/main_verify.dart --debug --host-vmservice-port <free-port> --disable-service-auth-codes --no-dds` with `QURAN_DATA_DIR` set to the disposable data directory.
- Records `flutterPid`, `appPid`, `vmUrl`, `wsUrl`, and `dataDir` in `%TEMP%\quran-verify-$RunId\instance.json`.
- Waits until Flutter Driver `health` returns `health=ok` (ready means widgets are mounted and responding, not merely that a process spawned).
- Prints `READY runId=... appPid=... vmUrl=... dataDir=...`.

Two instances can run side by side as long as each uses a distinct `-RunId` (each gets its own `QURAN_DATA_DIR` and free loopback VM Service port). Never drive an instance whose `instance.json` was not created by your run.

## Doctor

Run this read-only check before driving or whenever anything looks off:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 doctor -RunId $RunId
```

Doctor verifies that `appPid` from `instance.json` is still running, `dataDir` exists, and Flutter Driver `health` returns `health=ok`. It prints `DOCTOR_OK ...` or exits non-zero with the failing condition.

## Drive

Drive the live app through `control-quran.ps1 drive` (which invokes `drive_quran.py` against the instance's `vmUrl`). Prefer stable `ValueKey`s, tooltips, and visible text over coordinates.

```powershell
# Wait for a widget by visible text, tooltip, or ValueKey
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId wait-for --text "Al-Fātihah"

# Tap by ValueKey or visible text (prefer ValueKey over tooltip because material_ui Tooltip is separate from flutter/material)
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId tap --key "home_search_button"
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId tap --key "search_input"

# Fill a focused text input
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId fill --key "search_input" --value "Merciful"

# Assert a widget is gone
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId wait-absent --text "No matching verses found."

# Capture a live rendered PNG screenshot
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId screenshot --path "artifacts\verify\$RunId\search-results.png"

# Capture the live render tree snapshot
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 drive -RunId $RunId tree --path "artifacts\verify\$RunId\search-results.tree.txt"
```

## Evidence

Store proof artifacts outside `%TEMP%\quran-verify-$RunId`, for example under `artifacts\verify\$RunId\` (or the conversation's artifact directory), so cleanup never deletes them.

Proof standards:
- Exercise the real user path (tapping toolbar buttons, tabs, list rows, and inputs), never internal state setters.
- Capture both the action and the resulting state (for example, the search result screenshot AND opening a result in the reader).
- Verify persisted side effects alongside UI output with `db-check`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 db-check -RunId $RunId
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 db-check -RunId $RunId -Sql "SELECT _id, sura, ayah, page FROM bookmarks"
```

- External network calls (Mushaf zip downloads, online translation catalog, streaming audio) are isolated by seeded local files in `QURAN_DATA_DIR`. Report any unseeded online path as skipped rather than claiming it verified.

## Cleanup

Always tear down the instance you started, even after a failed run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .agents\skills\verify-quran\scripts\control-quran.ps1 cleanup -RunId $RunId
```

Cleanup kills only the recorded `appPid` and `flutterPid` from `instance.json` (never kills by process name) and removes `%TEMP%\quran-verify-$RunId`. Confirm your proof artifacts in `artifacts\verify\$RunId\` still exist after cleanup.

## Helpers

All helpers live under `.agents\skills\verify-quran\scripts\`:
- `control-quran.ps1`: orchestrates `seed`, `launch`, `doctor`, `drive`, `db-check`, and `cleanup`.
- `seed_verify_data.py`: creates an offline Madani bundle (`page001/002/302/604.png`, `ayahinfo_1024.db`, `quran.ar.uthmani.v2.db`, `quran.en.sahih.db`, `quran_settings.json`). Invoked automatically by `launch` or manually via `control-quran.ps1 seed -RunId $RunId`.
- `drive_quran.py`: zero-dependency Python HTTP client for Flutter Driver (`ext.flutter.driver`) supporting `health`, `tap`, `fill`, `wait-for`, `wait-absent`, `get-text`, `screenshot` (via root `RepaintBoundary` `request_data`), and `tree`. Invoked via `control-quran.ps1 drive -RunId $RunId <subcommand> ...`.
