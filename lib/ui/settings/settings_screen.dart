import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../../data/download/quran_download_manager.dart';
import '../app_scope.dart';
import '../home/home_widgets.dart';
import '../l10n_ext.dart';
import '../reader/reader_widgets.dart';
import '../theme/quran_theme.dart';
import 'reader_appearance_settings.dart';
import 'settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenMushafSelector,
    required this.onOpenTranslationsManager,
    required this.onOpenAudioManager,
    required this.onOpenDataPrompt,
  });

  final VoidCallback onOpenMushafSelector;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenAudioManager;
  final VoidCallback onOpenDataPrompt;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _sampleArabicVerse =
      'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ';
  static const String _sampleTranslationVerse =
      'All praise is due to Allah, Lord of the worlds.';

  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    _toastTimer = null;
    super.dispose();
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  Future<void> _handleVerifyData(
    AppDependencies deps,
    MushafType mushafType,
  ) async {
    final phase = deps.downloadStore.state.phase;
    if (phase == DownloadPhase.downloading ||
        phase == DownloadPhase.extracting) {
      widget.onOpenDataPrompt();
      return;
    }
    if (phase == DownloadPhase.verifying) return;

    final ok = await deps.downloadStore.verifyMushafBundle(mushafType);
    if (!mounted) return;
    if (ok) {
      final pageCount = PageProviderRegistry.getProvider(
        mushafType,
      ).dataSource.numberOfPages;
      _showToast(context.l10n.mushafDataVerifiedToast(pageCount));
    } else {
      widget.onOpenDataPrompt();
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final mediaPadding = MediaQuery.paddingOf(context);
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final hPad = isWide ? 24.0 : 16.0;

    return ListenableBuilder(
      listenable: Listenable.merge([deps.settingsStore, deps.downloadStore]),
      builder: (context, _) {
        final s = deps.settingsStore.settings;
        final downloadState = deps.downloadStore.state;
        final isDarkUi = switch (s.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system => Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);
        final paper = resolveSettingsPaperColors(
          s.pageAppearance,
          nightTextBrightness: s.nightModeTextBrightness,
          nightBgBrightness: s.nightModeBackgroundBrightness,
        );
        final activeQari = DefaultQariCatalog.byId(s.selectedQariId);

        final progressValue = downloadState.overallProgress;
        final progressPctText = progressValue != null
            ? '${(progressValue * 100).round()}%'
            : '…';

        return Scaffold(
          backgroundColor: palette.canvas,
          body: Stack(
            children: [
              // Subtle top ambient emerald radial glow
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 256,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topCenter,
                        radius: 1.15,
                        colors: [
                          palette.glowStart,
                          palette.glowMid,
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Main scrollable Bento content
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    mediaPadding.top + 64 + 20,
                    hPad,
                    mediaPadding.bottom + 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 768),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Section 1: Language
                          SettingsSectionHeader(
                            title: l10n.language,
                            leadingIcon: Icons.language_rounded,
                            palette: palette,
                          ),
                          SettingsBentoCard(
                            palette: palette,
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _LanguagePillButton(
                                    key: const ValueKey('settings_lang_system'),
                                    label: l10n.languageSystem,
                                    selected: s.appLocaleCode == null,
                                    isArabic: false,
                                    isWide: isWide,
                                    palette: palette,
                                    onTap: () => deps.settingsStore
                                        .setAppLocaleCode(null),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _LanguagePillButton(
                                    key: const ValueKey('settings_lang_en'),
                                    label: l10n.languageEnglish,
                                    selected: s.appLocaleCode == 'en',
                                    isArabic: false,
                                    isWide: isWide,
                                    palette: palette,
                                    onTap: () => deps.settingsStore
                                        .setAppLocaleCode('en'),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: _LanguagePillButton(
                                    key: const ValueKey('settings_lang_ar'),
                                    label: l10n.languageArabic,
                                    selected: s.appLocaleCode == 'ar',
                                    isArabic: true,
                                    isWide: isWide,
                                    palette: palette,
                                    onTap: () => deps.settingsStore
                                        .setAppLocaleCode('ar'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Section 2: Reader Appearance
                          SettingsSectionHeader(
                            title: l10n.readerAppearance,
                            palette: palette,
                            trailing: Text(
                              context.pageAppearanceLabel(s.pageAppearance),
                              key: const ValueKey('settings_active_theme_label'),
                              style: TextStyle(
                                fontFamily: QuranTheme.displayFontFamily,
                                fontFamilyFallback:
                                    QuranTheme.displayFontFallback,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.accentDark,
                              ),
                            ),
                          ),
                          const ReaderAppearanceSettings(),
                          const SizedBox(height: 24),

                          // Section 3: Translation Display
                          SettingsSectionHeader(
                            title: l10n.translationDisplay,
                            palette: palette,
                            trailing: Text(
                              l10n.livePreviewLabel,
                              style: TextStyle(
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: palette.textMuted,
                              ),
                            ),
                          ),
                          SettingsBentoCard(
                            palette: palette,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Live Interactive Verse Preview Box
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    isWide ? 20 : 16,
                                    isWide ? 20 : 16,
                                    isWide ? 20 : 16,
                                    isWide ? 12 : 8,
                                  ),
                                  child: AnimatedContainer(
                                    key: const ValueKey(
                                      'settings_verse_preview_box',
                                    ),
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOutCubic,
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: paper.backgroundColor,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: paper.borderColor,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        if (s.showArabicInTranslation) ...[
                                          Text(
                                            _sampleArabicVerse,
                                            key: const ValueKey(
                                              'settings_preview_arabic',
                                            ),
                                            textDirection: TextDirection.rtl,
                                            textAlign: TextAlign.right,
                                            style: QuranTheme.arabicUiStyle(
                                              fontSize: s.arabicFontSize,
                                              height: 1.9,
                                              fontWeight: FontWeight.w600,
                                              color: paper.textColor,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        Text(
                                          _sampleTranslationVerse,
                                          key: const ValueKey(
                                            'settings_preview_translation',
                                          ),
                                          textDirection: TextDirection.ltr,
                                          textAlign: TextAlign.left,
                                          style: TextStyle(
                                            fontFamily: QuranTheme.uiFontFamily,
                                            fontFamilyFallback:
                                                QuranTheme.uiFontFallback,
                                            fontSize: s.translationFontSize,
                                            height: 1.55,
                                            fontWeight: FontWeight.w500,
                                            color: paper.textColor.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Font size sliders
                                Padding(
                                  padding: EdgeInsets.all(isWide ? 20 : 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SettingsEmeraldSlider(
                                        sliderKey: const ValueKey(
                                          'settings_arabic_font_slider',
                                        ),
                                        badgeKey: const ValueKey(
                                          'settings_arabic_font_badge',
                                        ),
                                        label: l10n.arabicFontSizeLabel,
                                        badgeValue: s.arabicFontSize.round(),
                                        value: s.arabicFontSize.clamp(
                                          14.0,
                                          36.0,
                                        ),
                                        min: 14,
                                        max: 36,
                                        divisions: 22,
                                        palette: palette,
                                        isDarkUi: isDarkUi,
                                        onChanged: (v) =>
                                            deps.settingsStore.setFontSizes(
                                              arabicSize: v.roundToDouble(),
                                              translationSize:
                                                  s.translationFontSize,
                                            ),
                                      ),
                                      const SizedBox(height: 16),
                                      SettingsEmeraldSlider(
                                        sliderKey: const ValueKey(
                                          'settings_translation_font_slider',
                                        ),
                                        badgeKey: const ValueKey(
                                          'settings_translation_font_badge',
                                        ),
                                        label: l10n.translationFontSizeLabel,
                                        badgeValue:
                                            s.translationFontSize.round(),
                                        value: s.translationFontSize.clamp(
                                          12.0,
                                          24.0,
                                        ),
                                        min: 12,
                                        max: 24,
                                        divisions: 12,
                                        palette: palette,
                                        isDarkUi: isDarkUi,
                                        onChanged: (v) =>
                                            deps.settingsStore.setFontSizes(
                                              arabicSize: s.arabicFontSize,
                                              translationSize:
                                                  v.roundToDouble(),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: palette.subtleDivider,
                                ),
                                SettingsToggleRow(
                                  key: const ValueKey(
                                    'settings_show_arabic_toggle',
                                  ),
                                  title: l10n.showArabicInTranslation,
                                  value: s.showArabicInTranslation,
                                  onChanged: deps
                                      .settingsStore
                                      .setShowArabicInTranslation,
                                  palette: palette,
                                  isDarkUi: isDarkUi,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Section 4: Content & Downloads
                          SettingsSectionHeader(
                            title: l10n.contentAndDownloads,
                            palette: palette,
                          ),
                          SettingsBentoCard(
                            palette: palette,
                            child: Column(
                              children: [
                                SettingsActionRow(
                                  key: const ValueKey('settings_row_mushaf'),
                                  icon: BookOpenIcon(
                                    size: 18,
                                    strokeWidth: 2.0,
                                    color: palette.accentDark,
                                  ),
                                  iconBackgroundColor: const Color(0x1A10B981),
                                  title: l10n.mushafEdition,
                                  subtitle: s.mushafType.defaultTitle,
                                  palette: palette,
                                  onTap: widget.onOpenMushafSelector,
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: palette.subtleDivider,
                                ),
                                SettingsActionRow(
                                  key: const ValueKey(
                                    'settings_row_translations',
                                  ),
                                  icon: Icon(
                                    Icons.translate_rounded,
                                    size: 18,
                                    color: isDarkUi
                                        ? const Color(0xFF2DD4BF)
                                        : const Color(0xFF0D9488),
                                  ),
                                  iconBackgroundColor: const Color(0x1A14B8A6),
                                  title: l10n.translationManager,
                                  subtitle:
                                      '${s.activeTranslationFileNames.length} ${l10n.active}',
                                  palette: palette,
                                  onTap: widget.onOpenTranslationsManager,
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: palette.subtleDivider,
                                ),
                                SettingsActionRow(
                                  key: const ValueKey('settings_row_audio'),
                                  icon: Icon(
                                    Icons.headphones_rounded,
                                    size: 18,
                                    color: isDarkUi
                                        ? const Color(0xFF818CF8)
                                        : const Color(0xFF4F46E5),
                                  ),
                                  iconBackgroundColor: const Color(0x1A6366F1),
                                  title: l10n.audioManager,
                                  subtitle: activeQari.name,
                                  palette: palette,
                                  onTap: widget.onOpenAudioManager,
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: palette.subtleDivider,
                                ),
                                SettingsActionRow(
                                  key: const ValueKey(
                                    'settings_row_verify_data',
                                  ),
                                  icon: Icon(
                                    Icons.download_rounded,
                                    size: 18,
                                    color: isDarkUi
                                        ? const Color(0xFFFBBF24)
                                        : const Color(0xFFD97706),
                                  ),
                                  iconBackgroundColor: const Color(0x1AF59E0B),
                                  title: l10n.manageMushafData,
                                  subtitle: downloadState.isBusy
                                      ? null
                                      : (downloadState.phase ==
                                                DownloadPhase.error
                                            ? (downloadState.errorMessage ??
                                                  l10n.downloadFailed)
                                            : l10n.verifyMushafDataDesc),
                                  subtitleWidget: downloadState.isBusy
                                      ? Row(
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                child: SizedBox(
                                                  height: 6,
                                                  child:
                                                      LinearProgressIndicator(
                                                        key: const ValueKey(
                                                          'settings_verify_progress_bar',
                                                        ),
                                                        value: progressValue,
                                                        backgroundColor:
                                                            isDarkUi
                                                            ? const Color(
                                                                0x1AFFFFFF,
                                                              )
                                                            : const Color(
                                                                0xFFE2E8F0,
                                                              ),
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(palette.accent),
                                                      ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              progressPctText,
                                              key: const ValueKey(
                                                'settings_verify_progress_pct',
                                              ),
                                              style: TextStyle(
                                                fontFamily: QuranTheme
                                                    .displayFontFamily,
                                                fontFamilyFallback: QuranTheme
                                                    .displayFontFallback,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: palette.accentDark,
                                              ),
                                            ),
                                          ],
                                        )
                                      : null,
                                  palette: palette,
                                  onTap: () =>
                                      _handleVerifyData(deps, s.mushafType),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Sticky Frosted Top App Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SettingsTopBar(
                  isDarkUi: isDarkUi,
                  palette: palette,
                  onBack: () => Navigator.of(context).maybePop(),
                  onToggleUiTheme: () {
                    deps.settingsStore.setUiThemeMode(
                      isDarkUi ? UiThemeMode.light : UiThemeMode.dark,
                    );
                  },
                ),
              ),
              // Floating Pill Toast
              if (_toastMessage != null)
                Positioned(
                  bottom: mediaPadding.bottom + 20,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: ReaderFloatingToast(
                      message: _toastMessage!,
                      palette: palette,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguagePillButton extends StatelessWidget {
  const _LanguagePillButton({
    super.key,
    required this.label,
    required this.selected,
    required this.isArabic,
    required this.isWide,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isArabic;
  final bool isWide;
  final QuranReaderPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? Colors.white : palette.textSecondary;
    final textStyle = isArabic
        ? QuranTheme.arabicUiStyle(
            fontSize: isWide ? 16 : 15,
            fontWeight: FontWeight.w600,
            color: textColor,
            height: 1.2,
          )
        : TextStyle(
            fontFamily: QuranTheme.uiFontFamily,
            fontFamilyFallback: QuranTheme.uiFontFallback,
            fontSize: isWide ? 13 : 12,
            fontWeight: FontWeight.w600,
            color: textColor,
            height: 1.2,
          );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? palette.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x3310B981),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            hoverColor: selected ? Colors.transparent : palette.subtleSurface,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 10 : 6,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          textDirection: isArabic ? TextDirection.rtl : null,
                          style: textStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
