import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/models/quran_models.dart';
import '../data/storage/quran_file_manager.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._fileManager) {
    _settings = _loadFromDisk();
  }

  final QuranFileManager _fileManager;
  late QuranAppSettings _settings;

  QuranAppSettings get settings => _settings;

  QuranAppSettings _loadFromDisk() {
    try {
      final file = File(_fileManager.getSettingsFilePath());
      if (file.existsSync()) {
        final raw = file.readAsStringSync();
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return QuranAppSettings.fromJson(decoded);
        }
      }
    } catch (_) {}
    return const QuranAppSettings();
  }

  void _persist(QuranAppSettings updated) {
    File? tmpFile;
    try {
      final file = File(_fileManager.getSettingsFilePath());
      file.parent.createSync(recursive: true);
      const encoder = JsonEncoder.withIndent('  ');
      tmpFile = File('${file.path}.tmp');
      tmpFile.writeAsStringSync(encoder.convert(updated.toJson()), flush: true);
      try {
        tmpFile.renameSync(file.path);
      } on FileSystemException {
        if (file.existsSync()) {
          file.deleteSync();
        }
        tmpFile.renameSync(file.path);
      }
    } catch (_) {
      if (tmpFile != null && tmpFile.existsSync()) {
        try {
          tmpFile.deleteSync();
        } catch (_) {}
      }
    }
  }

  void _update(QuranAppSettings Function(QuranAppSettings current) transform) {
    _settings = transform(_settings);
    _persist(_settings);
    notifyListeners();
  }

  void setMushafType(MushafType type) =>
      _update((s) => s.copyWith(mushafType: type));

  void setPageAppearance(PageAppearance appearance) =>
      _update((s) => s.copyWith(pageAppearance: appearance));

  void setUiThemeMode(UiThemeMode mode) =>
      _update((s) => s.copyWith(uiThemeMode: mode));

  void setNightModeBrightness(int textBrightness, int bgBrightness) => _update(
        (s) => s.copyWith(
          nightModeTextBrightness: textBrightness.clamp(50, 255),
          nightModeBackgroundBrightness: bgBrightness.clamp(0, 150),
        ),
      );

  void setReaderViewMode(ReaderViewMode mode) =>
      _update((s) => s.copyWith(readerViewMode: mode));

  void setDualPageEnabled(bool enabled) =>
      _update((s) => s.copyWith(isDualPageEnabled: enabled));

  void setShowPageInfoOverlay(bool show) =>
      _update((s) => s.copyWith(showPageInfoOverlay: show));

  void setFontSizes({required double arabicSize, required double translationSize}) =>
      _update(
        (s) => s.copyWith(
          arabicFontSize: arabicSize.clamp(14, 48),
          translationFontSize: translationSize.clamp(12, 32),
        ),
      );

  void setShowArabicInTranslation(bool show) =>
      _update((s) => s.copyWith(showArabicInTranslation: show));

  void setActiveTranslations(List<String> fileNames) {
    final seen = <String>{};
    final unique = [for (final f in fileNames) if (seen.add(f)) f];
    _update((s) => s.copyWith(activeTranslationFileNames: unique));
  }

  void toggleActiveTranslation(String fileName) {
    _update((current) {
      final list = List<String>.from(current.activeTranslationFileNames);
      if (list.contains(fileName)) {
        list.remove(fileName);
      } else {
        list.add(fileName);
      }
      return current.copyWith(activeTranslationFileNames: list);
    });
  }

  void moveActiveTranslation(String fileName, int direction) {
    _update((current) {
      final list = List<String>.from(current.activeTranslationFileNames);
      final idx = list.indexOf(fileName);
      final target = idx + direction;
      if (idx >= 0 && target >= 0 && target < list.length) {
        final item = list.removeAt(idx);
        list.insert(target, item);
      }
      return current.copyWith(activeTranslationFileNames: list);
    });
  }

  void setSelectedQariId(int qariId) =>
      _update((s) => s.copyWith(selectedQariId: qariId));

  void setAudioPlaybackSpeed(double speed) =>
      _update((s) => s.copyWith(audioPlaybackSpeed: speed.clamp(0.5, 2.0)));

  void setAudioRepeat({required int verseRepeat, required int rangeRepeat}) =>
      _update(
        (s) => s.copyWith(
          audioRepeatVerseCount: verseRepeat,
          audioRepeatRangeCount: rangeRepeat,
        ),
      );

  void setLastPage(MushafType type, int page) {
    _update((current) {
      final map = Map<String, int>.from(current.lastPageByMushaf);
      map[type.id] = page;
      return current.copyWith(lastPageByMushaf: map);
    });
  }

  int getLastPage(MushafType type) => _settings.lastPageByMushaf[type.id] ?? 1;

  void setAppLocaleCode(String? localeCode) =>
      _update((s) => s.copyWith(appLocaleCode: localeCode));
}
