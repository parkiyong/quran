import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';
import '../home/home_widgets.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

/// Sticky frosted translucent top app bar for the Surah Reader.
class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.viewMode,
    required this.isBookmarked,
    required this.isAppearanceOpen,
    required this.isDarkUi,
    required this.palette,
    required this.appearanceLink,
    required this.onBack,
    required this.onToggleViewMode,
    required this.onToggleBookmark,
    required this.onToggleAppearance,
  });

  final String title;
  final String subtitle;
  final ReaderViewMode viewMode;
  final bool isBookmarked;
  final bool isAppearanceOpen;
  final bool isDarkUi;
  final QuranReaderPalette palette;
  final LayerLink appearanceLink;
  final VoidCallback onBack;
  final VoidCallback onToggleViewMode;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleAppearance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final hPad = isWide ? 24.0 : 12.0;
    final isViewModeActive = viewMode != ReaderViewMode.mushafPage;
    final viewModeTooltip = switch (viewMode) {
      ReaderViewMode.mushafPage => l10n.viewModeMushaf,
      ReaderViewMode.translation => l10n.viewModeTranslation,
      ReaderViewMode.splitMushafAndTranslation => l10n.viewModeSplit,
    };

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
                          key: const ValueKey('reader_back_button'),
                          tooltip: l10n.back,
                          palette: palette,
                          onPressed: onBack,
                        ),
                        SizedBox(width: isWide ? 12 : 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: QuranTheme.displayFontFamily,
                                  fontFamilyFallback:
                                      QuranTheme.displayFontFallback,
                                  fontSize: isWide ? 18 : 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: context.isArabicLocale
                                      ? 0
                                      : -0.3,
                                  color: palette.textPrimary,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: QuranTheme.uiFontFamily,
                                  fontFamilyFallback: QuranTheme.uiFontFallback,
                                  fontSize: isWide ? 12 : 11,
                                  fontWeight: FontWeight.w500,
                                  color: palette.textMuted,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CompositedTransformTarget(
                          link: appearanceLink,
                          child: Container(
                            padding: const EdgeInsets.all(3),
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _PillClusterButton(
                                  key: const ValueKey(
                                    'reader_view_mode_button',
                                  ),
                                  tooltip: viewModeTooltip,
                                  backgroundColor: isViewModeActive
                                      ? palette.accent
                                      : Colors.transparent,
                                  hoverColor: palette.subtleSurface,
                                  onPressed: onToggleViewMode,
                                  child:
                                      viewMode ==
                                          ReaderViewMode
                                              .splitMushafAndTranslation
                                      ? Icon(
                                          Icons.vertical_split_rounded,
                                          size: 18,
                                          color: isViewModeActive
                                              ? Colors.white
                                              : palette.textSecondary,
                                        )
                                      : BookOpenIcon(
                                          size: 17,
                                          strokeWidth: 2.0,
                                          color: isViewModeActive
                                              ? Colors.white
                                              : palette.textSecondary,
                                        ),
                                ),
                                const SizedBox(width: 2),
                                _PillClusterButton(
                                  key: const ValueKey('reader_bookmark_button'),
                                  tooltip: l10n.bookmarks,
                                  backgroundColor: isBookmarked
                                      ? palette.accent.withValues(alpha: 0.15)
                                      : Colors.transparent,
                                  hoverColor: palette.subtleSurface,
                                  onPressed: onToggleBookmark,
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 18,
                                    color: isBookmarked
                                        ? palette.accentDark
                                        : palette.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                _PillClusterButton(
                                  key: const ValueKey('reader_theme_button'),
                                  tooltip: l10n.pageTheme,
                                  backgroundColor: isAppearanceOpen
                                      ? (isDarkUi
                                            ? Colors.white
                                            : const Color(0xFF0F172A))
                                      : Colors.transparent,
                                  hoverColor: palette.subtleSurface,
                                  onPressed: onToggleAppearance,
                                  child: Icon(
                                    Icons.palette_outlined,
                                    size: 18,
                                    color: isAppearanceOpen
                                        ? (isDarkUi
                                              ? const Color(0xFF0F172A)
                                              : Colors.white)
                                        : palette.textSecondary,
                                  ),
                                ),
                              ],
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

class _PillClusterButton extends StatelessWidget {
  const _PillClusterButton({
    super.key,
    required this.tooltip,
    required this.backgroundColor,
    required this.hoverColor,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final Color backgroundColor;
  final Color hoverColor;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          hoverColor: hoverColor,
          child: SizedBox(width: 40, height: 40, child: Center(child: child)),
        ),
      ),
    );
  }
}

/// Inline floating appearance popover anchored beneath the top bar pill cluster.
class ReaderAppearancePopover extends StatelessWidget {
  const ReaderAppearancePopover({
    super.key,
    required this.link,
    required this.isDarkUi,
    required this.palette,
    required this.activeAppearance,
    required this.arabicFontSize,
    required this.onToggleUiTheme,
    required this.onSelectAppearance,
    required this.onDecreaseFontSize,
    required this.onIncreaseFontSize,
  });

  final LayerLink link;
  final bool isDarkUi;
  final QuranReaderPalette palette;
  final PageAppearance activeAppearance;
  final double arabicFontSize;
  final VoidCallback onToggleUiTheme;
  final ValueChanged<PageAppearance> onSelectAppearance;
  final VoidCallback onDecreaseFontSize;
  final VoidCallback onIncreaseFontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRtl = context.isRtl;

    return CompositedTransformFollower(
      link: link,
      showWhenUnlinked: false,
      targetAnchor: isRtl ? Alignment.bottomLeft : Alignment.bottomRight,
      followerAnchor: isRtl ? Alignment.topLeft : Alignment.topRight,
      offset: const Offset(0, 8),
      child: Material(
        color: Colors.transparent,
        child: Container(
          key: const ValueKey('reader_appearance_popover'),
          width: 288,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: isDarkUi
                    ? Colors.black.withValues(alpha: 0.55)
                    : const Color(0xFF0F172A).withValues(alpha: 0.14),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      context.isArabicLocale
                          ? l10n.pageTheme
                          : l10n.pageTheme.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: context.isArabicLocale ? 0 : 0.8,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    key: const ValueKey('reader_ui_theme_toggle'),
                    onTap: onToggleUiTheme,
                    borderRadius: BorderRadius.circular(999),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Center(
                        heightFactor: 1.0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: palette.subtleSurface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDarkUi
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                size: 13,
                                color: isDarkUi
                                    ? const Color(0xFFFCD34D)
                                    : palette.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isDarkUi ? l10n.lightUiLabel : l10n.darkUiLabel,
                                style: TextStyle(
                                  fontFamily: QuranTheme.uiFontFamily,
                                  fontFamilyFallback: QuranTheme.uiFontFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < PageAppearance.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _ThemeSwatchButton(
                        key: ValueKey(
                          'reader_theme_swatch_${PageAppearance.values[i].id}',
                        ),
                        appearance: PageAppearance.values[i],
                        label: context.pageAppearanceShortLabel(
                          PageAppearance.values[i],
                        ),
                        active: activeAppearance == PageAppearance.values[i],
                        palette: palette,
                        onTap: () =>
                            onSelectAppearance(PageAppearance.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Divider(height: 1, thickness: 1, color: palette.subtleDivider),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.scriptSize,
                    style: TextStyle(
                      fontFamily: QuranTheme.uiFontFamily,
                      fontFamilyFallback: QuranTheme.uiFontFallback,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FontStepButton(
                        key: const ValueKey('reader_font_decrease'),
                        label: 'A-',
                        tooltip: l10n.decreaseFontSize,
                        palette: palette,
                        enabled: arabicFontSize > 18,
                        onTap: onDecreaseFontSize,
                      ),
                      SizedBox(
                        width: 32,
                        child: Text(
                          '${arabicFontSize.round()}',
                          key: const ValueKey('reader_font_size_value'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.accentDark,
                          ),
                        ),
                      ),
                      _FontStepButton(
                        key: const ValueKey('reader_font_increase'),
                        label: 'A+',
                        tooltip: l10n.increaseFontSize,
                        palette: palette,
                        enabled: arabicFontSize < 48,
                        onTap: onIncreaseFontSize,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatchButton extends StatelessWidget {
  const _ThemeSwatchButton({
    super.key,
    required this.appearance,
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final PageAppearance appearance;
  final String label;
  final bool active;
  final QuranReaderPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = resolvePageThemeColors(appearance);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 40,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? palette.accent : colors.borderColor,
                width: 2,
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: palette.accent.withValues(alpha: 0.28),
                        blurRadius: 0,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: active
                ? Icon(Icons.check_rounded, size: 16, color: palette.accent)
                : Text(
                    'Aa',
                    style: TextStyle(
                      fontFamily: QuranTheme.uiFontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryTextColor,
                    ),
                  ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: QuranTheme.uiFontFamily,
              fontFamilyFallback: QuranTheme.uiFontFallback,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FontStepButton extends StatelessWidget {
  const _FontStepButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.palette,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final QuranReaderPalette palette;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.subtleSurface,
                shape: BoxShape.circle,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: enabled
                      ? palette.textPrimary
                      : palette.textMuted.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern pill Surah header badge and optional centered Bismillah.
class SurahOpeningBanner extends StatelessWidget {
  const SurahOpeningBanner({
    super.key,
    required this.sura,
    required this.arabicFontSize,
    required this.textColor,
    required this.mutedColor,
    required this.borderColor,
    required this.accentColor,
    this.backgroundColor,
  });

  final int sura;
  final double arabicFontSize;
  final Color textColor;
  final Color mutedColor;
  final Color borderColor;
  final Color accentColor;
  final Color? backgroundColor;

  static const String _bismillah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showBismillah = sura != 1 && sura != 9;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.isArabicLocale
                      ? l10n.surahNumberBadge(sura)
                      : l10n.surahNumberBadge(sura).toUpperCase(),
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: context.isArabicLocale ? 0 : 1.4,
                    color: accentColor,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '•',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                ),
                Flexible(
                  child: Text(
                    QuranDisplayData.getSuraArabicTitle(sura),
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QuranTheme.arabicCalligraphyStyle(
                      fontSize: 18,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showBismillah) ...[
            const SizedBox(height: 12),
            Text(
              _bismillah,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: QuranTheme.arabicCalligraphyStyle(
                fontSize: math.max(22, arabicFontSize - 1),
                height: 1.8,
                color: textColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Circular Arabic-Indic Ayah end marker filled in emerald when active.
class AyahEndBadge extends StatelessWidget {
  const AyahEndBadge({
    super.key,
    required this.ayah,
    required this.isActive,
    required this.activeColor,
    required this.inactiveBgColor,
    required this.inactiveTextColor,
  });

  final int ayah;
  final bool isActive;
  final Color activeColor;
  final Color inactiveBgColor;
  final Color inactiveTextColor;

  @override
  Widget build(BuildContext context) {
    final label = QuranDisplayData.toArabicNumber(ayah);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveBgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: QuranTheme.uiFontFamily,
          fontFamilyFallback: QuranTheme.uiFontFallback,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isActive ? Colors.white : inactiveTextColor,
          height: 1.6,
        ),
      ),
    );
  }
}

/// Floating glassmorphic action pill for the selected Ayah.
class GlassAyahActionBar extends StatelessWidget {
  const GlassAyahActionBar({
    super.key,
    required this.verse,
    required this.isBookmarked,
    required this.palette,
    required this.onPlay,
    required this.onToggleBookmark,
    required this.onTag,
    required this.onTranslation,
    required this.onCopy,
    required this.onShareText,
    required this.onShareImage,
    required this.onDismiss,
  });

  final SuraAyah verse;
  final bool isBookmarked;
  final QuranReaderPalette palette;
  final VoidCallback onPlay;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTag;
  final VoidCallback onTranslation;
  final VoidCallback onCopy;
  final VoidCallback onShareText;
  final VoidCallback onShareImage;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final hPad = isWide ? 24.0 : 12.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 768),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: palette.dockShadow,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceGlass,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.dockBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          margin: const EdgeInsetsDirectional.only(
                            start: 4,
                            end: 4,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accentTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${verse.sura}:${verse.ayah}',
                            style: TextStyle(
                              fontFamily: QuranTheme.displayFontFamily,
                              fontFamilyFallback:
                                  QuranTheme.displayFontFallback,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: palette.accentDeep,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _ActionBarIconButton(
                                  tooltip: l10n.playFromHere,
                                  icon: Icons.play_arrow_rounded,
                                  color: palette.accentDark,
                                  onPressed: onPlay,
                                ),
                                _ActionBarIconButton(
                                  key: const ValueKey('ayah_bookmark_button'),
                                  tooltip: l10n.bookmarks,
                                  icon: isBookmarked
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: isBookmarked
                                      ? palette.accentDark
                                      : palette.textSecondary,
                                  onPressed: onToggleBookmark,
                                ),
                                _ActionBarIconButton(
                                  tooltip: l10n.tagAyah,
                                  icon: Icons.label_outline_rounded,
                                  color: palette.textSecondary,
                                  onPressed: onTag,
                                ),
                                _ActionBarIconButton(
                                  tooltip: l10n.quickTranslation,
                                  icon: Icons.translate_rounded,
                                  color: palette.textSecondary,
                                  onPressed: onTranslation,
                                ),
                                _ActionBarIconButton(
                                  tooltip: l10n.copyAyah,
                                  icon: Icons.copy_rounded,
                                  color: palette.textSecondary,
                                  onPressed: onCopy,
                                ),
                                _ActionBarIconButton(
                                  tooltip: l10n.shareText,
                                  icon: Icons.share_rounded,
                                  color: palette.textSecondary,
                                  onPressed: onShareText,
                                ),
                                _ActionBarIconButton(
                                  tooltip: l10n.shareImage,
                                  icon: Icons.image_outlined,
                                  color: palette.textSecondary,
                                  onPressed: onShareImage,
                                ),
                              ],
                            ),
                          ),
                        ),
                        _ActionBarIconButton(
                          tooltip: l10n.close,
                          icon: Icons.close_rounded,
                          color: palette.textMuted,
                          onPressed: onDismiss,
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

class _ActionBarIconButton extends StatelessWidget {
  const _ActionBarIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 19, color: color),
        ),
      ),
    );
  }
}

/// Floating pill toast notification matching the reader design system.
class ReaderFloatingToast extends StatelessWidget {
  const ReaderFloatingToast({
    super.key,
    required this.message,
    required this.palette,
  });

  final String message;
  final QuranReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: palette.toastBg,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: palette.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.toastText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle pulsing emerald "Playing" badge for active Translation View cards.
class PlayingIndicatorBadge extends StatefulWidget {
  const PlayingIndicatorBadge({
    super.key,
    required this.label,
    required this.color,
    required this.dotColor,
  });

  final String label;
  final Color color;
  final Color dotColor;

  @override
  State<PlayingIndicatorBadge> createState() => _PlayingIndicatorBadgeState();
}

class _PlayingIndicatorBadgeState extends State<PlayingIndicatorBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.35,
      upperBound: 1.0,
      value: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: _controller,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: widget.dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          widget.label,
          style: TextStyle(
            fontFamily: QuranTheme.uiFontFamily,
            fontFamilyFallback: QuranTheme.uiFontFallback,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: widget.color,
          ),
        ),
      ],
    );
  }
}
