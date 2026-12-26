import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';
import 'settings_widgets.dart';

class ReaderAppearanceSettings extends StatelessWidget {
  const ReaderAppearanceSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsStore = AppScope.of(context).settingsStore;
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return ListenableBuilder(
      listenable: settingsStore,
      builder: (context, _) {
        final s = settingsStore.settings;
        final isDarkUi = switch (s.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system => Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);

        return SettingsBentoCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(isWide ? 20 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.pageTheme,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsPageThemeSwatches(
                      selectedAppearance: s.pageAppearance,
                      nightTextBrightness: s.nightModeTextBrightness,
                      nightBgBrightness: s.nightModeBackgroundBrightness,
                      palette: palette,
                      onSelect: settingsStore.setPageAppearance,
                    ),
                    if (s.pageAppearance == PageAppearance.night) ...[
                      const SizedBox(height: 18),
                      SettingsEmeraldSlider(
                        sliderKey: const ValueKey(
                          'settings_night_text_brightness_slider',
                        ),
                        badgeKey: const ValueKey(
                          'settings_night_text_brightness_badge',
                        ),
                        label: l10n.nightTextBrightnessLabel,
                        badgeValue: s.nightModeTextBrightness,
                        value: s.nightModeTextBrightness.toDouble(),
                        min: 50,
                        max: 255,
                        divisions: 205,
                        palette: palette,
                        isDarkUi: isDarkUi,
                        onChanged: (v) => settingsStore.setNightModeBrightness(
                          v.round(),
                          s.nightModeBackgroundBrightness,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SettingsEmeraldSlider(
                        sliderKey: const ValueKey(
                          'settings_night_bg_brightness_slider',
                        ),
                        badgeKey: const ValueKey(
                          'settings_night_bg_brightness_badge',
                        ),
                        label: l10n.nightBgBrightnessLabel,
                        badgeValue: s.nightModeBackgroundBrightness,
                        value: s.nightModeBackgroundBrightness.toDouble(),
                        min: 0,
                        max: 150,
                        divisions: 150,
                        palette: palette,
                        isDarkUi: isDarkUi,
                        onChanged: (v) => settingsStore.setNightModeBrightness(
                          s.nightModeTextBrightness,
                          v.round(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: palette.subtleDivider),
              SettingsToggleRow(
                key: const ValueKey('settings_dual_page_toggle'),
                title: l10n.dualPageMode,
                subtitle: l10n.dualPageModeDesc,
                value: s.isDualPageEnabled,
                onChanged: settingsStore.setDualPageEnabled,
                palette: palette,
                isDarkUi: isDarkUi,
              ),
              Divider(height: 1, thickness: 1, color: palette.subtleDivider),
              SettingsToggleRow(
                key: const ValueKey('settings_header_footer_toggle'),
                title: l10n.showPageInfoOverlay,
                subtitle: l10n.showPageInfoOverlayDesc,
                value: s.showPageInfoOverlay,
                onChanged: settingsStore.setShowPageInfoOverlay,
                palette: palette,
                isDarkUi: isDarkUi,
              ),
            ],
          ),
        );
      },
    );
  }
}
