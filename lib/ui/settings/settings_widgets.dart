import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

/// Color tokens used by the miniature page theme swatches and live verse preview.
class SettingsPaperColors {
  const SettingsPaperColors({
    required this.backgroundColor,
    required this.textColor,
    required this.borderColor,
  });

  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
}

/// Resolves exact swatch and live preview colors matching the Bento Settings design.
SettingsPaperColors resolveSettingsPaperColors(
  PageAppearance appearance, {
  int nightTextBrightness = 255,
  int nightBgBrightness = 0,
}) {
  switch (appearance) {
    case PageAppearance.lightCream:
      return const SettingsPaperColors(
        backgroundColor: Color(0xFFFAF5E8),
        textColor: Color(0xFF2A2419),
        borderColor: Color(0xFFE6DEC8),
      );
    case PageAppearance.white:
      return const SettingsPaperColors(
        backgroundColor: Color(0xFFFFFFFF),
        textColor: Color(0xFF0F172A),
        borderColor: Color(0xFFE2E8F0),
      );
    case PageAppearance.sepia:
      return const SettingsPaperColors(
        backgroundColor: Color(0xFFF1E6D0),
        textColor: Color(0xFF3E2F1C),
        borderColor: Color(0xFFDFCEAE),
      );
    case PageAppearance.green:
      return const SettingsPaperColors(
        backgroundColor: Color(0xFFECFDF5),
        textColor: Color(0xFF064E3B),
        borderColor: Color(0xFFA7F3D0),
      );
    case PageAppearance.night:
      if (nightTextBrightness == 255 && nightBgBrightness == 0) {
        return const SettingsPaperColors(
          backgroundColor: Color(0xFF111827),
          textColor: Color(0xFFF8FAFC),
          borderColor: Color(0xFF334155),
        );
      }
      final resolved = resolvePageThemeColors(
        PageAppearance.night,
        nightTextBrightness: nightTextBrightness,
        nightBgBrightness: nightBgBrightness,
      );
      return SettingsPaperColors(
        backgroundColor: resolved.backgroundColor,
        textColor: resolved.primaryTextColor,
        borderColor: const Color(0xFF334155),
      );
  }
}

/// Sticky frosted translucent top app bar for the Settings screen.
class SettingsTopBar extends StatelessWidget {
  const SettingsTopBar({
    super.key,
    required this.isDarkUi,
    required this.palette,
    required this.onBack,
    required this.onToggleUiTheme,
  });

  final bool isDarkUi;
  final QuranReaderPalette palette;
  final VoidCallback onBack;
  final VoidCallback onToggleUiTheme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final hPad = isWide ? 24.0 : 16.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: palette.headerBackdrop,
            border: Border(bottom: BorderSide(color: palette.headerBorder)),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 768),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        _CircularBackButton(
                          key: const ValueKey('settings_back_button'),
                          tooltip: l10n.back,
                          palette: palette,
                          onPressed: onBack,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.settings,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: QuranTheme.displayFontFamily,
                              fontFamilyFallback:
                                  QuranTheme.displayFontFallback,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: context.isArabicLocale ? 0 : -0.4,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Tooltip(
                          message: l10n.toggleUiThemeTooltip,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: palette.border),
                              boxShadow: [
                                BoxShadow(
                                  color: palette.cardShadow,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                key: const ValueKey('settings_ui_theme_toggle'),
                                onTap: onToggleUiTheme,
                                borderRadius: BorderRadius.circular(999),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 40,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isDarkUi
                                              ? Icons.light_mode_rounded
                                              : Icons.dark_mode_rounded,
                                          size: 15,
                                          color: isDarkUi
                                              ? const Color(0xFFFCD34D)
                                              : palette.textSecondary,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isDarkUi
                                              ? l10n.lightModeLabel
                                              : l10n.darkModeLabel,
                                          style: TextStyle(
                                            fontFamily: QuranTheme.uiFontFamily,
                                            fontFamilyFallback:
                                                QuranTheme.uiFontFallback,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isDarkUi
                                                ? palette.textPrimary
                                                : palette.textSecondary,
                                            height: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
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
        ),
      ),
    );
  }
}

class _CircularBackButton extends StatelessWidget {
  const _CircularBackButton({
    super.key,
    required this.tooltip,
    required this.palette,
    required this.onPressed,
  });

  final String tooltip;
  final QuranReaderPalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Uppercase tracked section header with optional leading icon and trailing label.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.title,
    required this.palette,
    this.leadingIcon,
    this.trailing,
  });

  final String title;
  final QuranReaderPalette palette;
  final IconData? leadingIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLocale;
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 10),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 15, color: palette.accentDark),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              isArabic ? title : title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: QuranTheme.displayFontFamily,
                fontFamilyFallback: QuranTheme.displayFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: isArabic ? 0 : 1.0,
                color: palette.textMuted,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Grouped `rounded-3xl` bento card container.
class SettingsBentoCard extends StatelessWidget {
  const SettingsBentoCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding,
  });

  final QuranReaderPalette palette;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Material(type: MaterialType.transparency, child: content),
      ),
    );
  }
}

/// Modern animated emerald pill switch with a >=44x48 touch target.
class SettingsPillSwitch extends StatelessWidget {
  const SettingsPillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.palette,
    required this.isDarkUi,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final trackColor = value
        ? palette.accent
        : (isDarkUi ? const Color(0x26FFFFFF) : const Color(0xFFE2E8F0));

    return Semantics(
      toggled: value,
      enabled: true,
      label: semanticLabel,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
          child: Center(
            widthFactor: 1.0,
            heightFactor: 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive settings row combining a title/subtitle with a pill switch.
class SettingsToggleRow extends StatelessWidget {
  const SettingsToggleRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.palette,
    required this.isDarkUi,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final QuranReaderPalette palette;
  final bool isDarkUi;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return InkWell(
      onTap: () => onChanged(!value),
      hoverColor: palette.subtleSurface.withValues(alpha: 0.55),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 20 : 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: palette.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SettingsPillSwitch(
                value: value,
                onChanged: onChanged,
                palette: palette,
                isDarkUi: isDarkUi,
                semanticLabel: title,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom-styled emerald slider paired with a live numeric pill badge.
class SettingsEmeraldSlider extends StatelessWidget {
  const SettingsEmeraldSlider({
    super.key,
    required this.label,
    required this.badgeValue,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.palette,
    required this.isDarkUi,
    this.sliderKey,
    this.badgeKey,
  });

  final String label;
  final int badgeValue;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final Key? sliderKey;
  final Key? badgeKey;

  @override
  Widget build(BuildContext context) {
    final badgeBg = isDarkUi
        ? const Color(0x3310B981)
        : const Color(0x1F10B981);
    final inactiveTrack = isDarkUi
        ? const Color(0x1FFFFFFF)
        : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$badgeValue',
                key: badgeKey,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accentDeep,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 44,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: palette.accent,
              inactiveTrackColor: inactiveTrack,
              thumbColor: Colors.white,
              overlayColor: const Color(0x2410B981),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
              thumbShape: const _EmeraldRingThumbShape(),
              trackShape: const RoundedRectSliderTrackShape(),
              tickMarkShape: SliderTickMarkShape.noTickMark,
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              key: sliderKey,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmeraldRingThumbShape extends SliderComponentShape {
  const _EmeraldRingThumbShape();

  static const double _radius = 10.0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_radius + 2);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    final shadowPaint = Paint()
      ..color = const Color(0x5910B981)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center.translate(0, 2), _radius, shadowPaint);

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, _radius, fillPaint);

    final ringPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, _radius - 1.25, ringPaint);
  }
}

/// 5-column visual paper preview swatch grid with no orphan row.
class SettingsPageThemeSwatches extends StatelessWidget {
  const SettingsPageThemeSwatches({
    super.key,
    required this.selectedAppearance,
    required this.nightTextBrightness,
    required this.nightBgBrightness,
    required this.palette,
    required this.onSelect,
  });

  final PageAppearance selectedAppearance;
  final int nightTextBrightness;
  final int nightBgBrightness;
  final QuranReaderPalette palette;
  final ValueChanged<PageAppearance> onSelect;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final gap = isWide ? 12.0 : 8.0;
    const appearances = PageAppearance.values;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < appearances.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(
              child: _PageThemeSwatchCard(
                key: ValueKey('settings_theme_swatch_${appearances[i].id}'),
                appearance: appearances[i],
                active: selectedAppearance == appearances[i],
                nightTextBrightness: nightTextBrightness,
                nightBgBrightness: nightBgBrightness,
                palette: palette,
                isWide: isWide,
                onTap: () => onSelect(appearances[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PageThemeSwatchCard extends StatelessWidget {
  const _PageThemeSwatchCard({
    super.key,
    required this.appearance,
    required this.active,
    required this.nightTextBrightness,
    required this.nightBgBrightness,
    required this.palette,
    required this.isWide,
    required this.onTap,
  });

  final PageAppearance appearance;
  final bool active;
  final int nightTextBrightness;
  final int nightBgBrightness;
  final QuranReaderPalette palette;
  final bool isWide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final paper = resolveSettingsPaperColors(
      appearance,
      nightTextBrightness: nightTextBrightness,
      nightBgBrightness: nightBgBrightness,
    );
    final shortLabel = context.pageAppearanceShortLabel(appearance);
    final fullLabel = context.pageAppearanceLabel(appearance);

    return Semantics(
      button: true,
      selected: active,
      label: fullLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  height: isWide ? 78 : 64,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: paper.backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? palette.accent : paper.borderColor,
                      width: 2,
                    ),
                    boxShadow: active
                        ? const [
                            BoxShadow(
                              color: Color(0x4D10B981),
                              blurRadius: 0,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Color(0x220F172A),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: palette.cardShadow,
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'بِسْمِ',
                        textDirection: TextDirection.rtl,
                        style: QuranTheme.arabicUiStyle(
                          fontSize: isWide ? 17 : 15,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          color: paper.textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Aa',
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: paper.textColor.withValues(alpha: 0.6),
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                if (active)
                  PositionedDirectional(
                    top: -6,
                    end: -6,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              shortLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: active ? palette.accentDark : palette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Content & Downloads navigation row with a `rounded-2xl` tinted icon badge.
class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({
    super.key,
    required this.icon,
    required this.iconBackgroundColor,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    required this.palette,
    required this.onTap,
  });

  final Widget icon;
  final Color iconBackgroundColor;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final QuranReaderPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return InkWell(
      onTap: onTap,
      hoverColor: palette.subtleSurface.withValues(alpha: 0.55),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 20 : 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    if (subtitleWidget != null) ...[
                      const SizedBox(height: 6),
                      subtitleWidget!,
                    ] else if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: palette.textMuted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                context.isRtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: palette.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
