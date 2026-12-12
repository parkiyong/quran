# Quran

<p align="center">
  <img src="assets/icon/app_icon.png" alt="Quran App Icon" width="128" style="border-radius: 50%;" />
</p>

A multi-edition Quran Mushaf reader, translation viewer, search, bookmarks, and audio recitation app built with Flutter.

## Features

- **Multi-edition Mushaf reader**: View Quran pages with Arabic RTL rendering.
- **Translations**: Browse and read Quran translations.
- **Search**: Search across Quran text and translations.
- **Bookmarks**: Save and manage bookmarked verses/pages.
- **Audio recitation**: Stream or play Quran recitations with `audioplayers`.
- **Localization**: Multi-language UI support via `flutter_localizations` and `intl`.

## Project Structure

```text
lib/
├── app.dart        # Application root and theme/routing setup
├── main.dart       # Entrypoint
├── core/           # Core utilities and constants
├── data/           # SQLite databases, repositories, and network/download services
├── l10n/           # Localization files
├── state/          # Application state stores
└── ui/             # Screens and widgets
```

## Getting Started

### Prerequisites

- Flutter SDK (Dart `^3.14.3`)

### Setup & Run

```bash
flutter pub get
flutter run
```

### Testing & Analysis

```bash
flutter analyze
flutter test
```

## Documentation

Architecture, data/SQLite layer, state stores, and audio/reader flows are documented in the [OKF Knowledge Bundle](.okf/index.md) ([interactive graph](.okf/viz.html)).

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.
