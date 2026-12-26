import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';

abstract final class QuranColors {
  static const Color tealPrimary = Color(0xFF1B6B52);
  static const Color tealDark = Color(0xFF0E4936);
  static const Color tealLight = Color(0xFF43987C);
  static const Color goldAccent = Color(0xFFD4AF37);

  static const Color warmPaper = Color(0xFFFAF8F3);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color borderSubtle = Color(0xFFEAE4D8);
  static const Color emeraldPrimary = Color(0xFF0F4C3A);
  static const Color emeraldHover = Color(0xFF16654E);
  static const Color goldMuted = Color(0xFFC29B48);
  static const Color goldLight = Color(0xFFE0C078);
  static const Color tabTrack = Color(0xFFF0ECE3);
  static const Color dividerHairline = Color(0xFFEDE8DD);
  static const Color textPrimary = Color(0xFF1C2321);
  static const Color textSecondary = Color(0xFF64706B);
  static const Color rowPressed = Color(0xFFF3EFE6);

  static const Color ayahSelectionHighlight = Color(0x4D388E3C);
  static const Color ayahAudioHighlight = Color(0x4DFFA000);
  static const Color ayahBookmarkHighlight = Color(0x4D1976D2);
}

@immutable
class QuranHomePalette extends ThemeExtension<QuranHomePalette> {
  const QuranHomePalette({
    required this.canvas,
    required this.surface,
    required this.border,
    required this.divider,
    required this.tabTrack,
    required this.primary,
    required this.primaryHover,
    required this.gold,
    required this.goldLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.rowHover,
    required this.rowPressed,
    required this.cardShadow,
    required this.heroShadow,
    required this.activeRowTint,
    required this.octagramFill,
    required this.octagramStroke,
    required this.bookmarkTileFill,
    required this.tabActiveShadow,
  });

  final Color canvas;
  final Color surface;
  final Color border;
  final Color divider;
  final Color tabTrack;
  final Color primary;
  final Color primaryHover;
  final Color gold;
  final Color goldLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color rowHover;
  final Color rowPressed;
  final Color cardShadow;
  final Color heroShadow;
  final Color activeRowTint;
  final Color octagramFill;
  final Color octagramStroke;
  final Color bookmarkTileFill;
  final Color tabActiveShadow;

  static const QuranHomePalette light = QuranHomePalette(
    canvas: Color(0xFFF5F7F8),
    surface: Color(0xFFFFFFFF),
    border: Color(0xCCE2E8F0),
    divider: Color(0xFFF1F5F9),
    tabTrack: Color(0xFFF1F5F9),
    primary: Color(0xFF059669),
    primaryHover: Color(0xFF047857),
    gold: QuranColors.goldMuted,
    goldLight: QuranColors.goldLight,
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    rowHover: Color(0xFFF8FAFC),
    rowPressed: Color(0xFFF1F5F9),
    cardShadow: Color(0x0F0F172A),
    heroShadow: Color(0x26064E3B),
    activeRowTint: Color(0x80ECFDF5),
    octagramFill: Color(0x1A10B981),
    octagramStroke: Color(0x4D10B981),
    bookmarkTileFill: Color(0x1A10B981),
    tabActiveShadow: Color(0x0F0F172A),
  );

  static const QuranHomePalette dark = QuranHomePalette(
    canvas: Color(0xFF090D10),
    surface: Color(0xFF12181E),
    border: Color(0x14FFFFFF),
    divider: Color(0x0FFFFFFF),
    tabTrack: Color(0x12FFFFFF),
    primary: Color(0xFF10B981),
    primaryHover: Color(0xFF34D399),
    gold: QuranColors.goldMuted,
    goldLight: QuranColors.goldLight,
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    rowHover: Color(0x14FFFFFF),
    rowPressed: Color(0x1FFFFFFF),
    cardShadow: Color(0x66000000),
    heroShadow: Color(0x73051913),
    activeRowTint: Color(0x1410B981),
    octagramFill: Color(0x2610B981),
    octagramStroke: Color(0x6610B981),
    bookmarkTileFill: Color(0x2610B981),
    tabActiveShadow: Color(0x4D000000),
  );

  static QuranHomePalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<QuranHomePalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  QuranHomePalette copyWith({
    Color? canvas,
    Color? surface,
    Color? border,
    Color? divider,
    Color? tabTrack,
    Color? primary,
    Color? primaryHover,
    Color? gold,
    Color? goldLight,
    Color? textPrimary,
    Color? textSecondary,
    Color? rowHover,
    Color? rowPressed,
    Color? cardShadow,
    Color? heroShadow,
    Color? activeRowTint,
    Color? octagramFill,
    Color? octagramStroke,
    Color? bookmarkTileFill,
    Color? tabActiveShadow,
  }) {
    return QuranHomePalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      tabTrack: tabTrack ?? this.tabTrack,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      gold: gold ?? this.gold,
      goldLight: goldLight ?? this.goldLight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      rowHover: rowHover ?? this.rowHover,
      rowPressed: rowPressed ?? this.rowPressed,
      cardShadow: cardShadow ?? this.cardShadow,
      heroShadow: heroShadow ?? this.heroShadow,
      activeRowTint: activeRowTint ?? this.activeRowTint,
      octagramFill: octagramFill ?? this.octagramFill,
      octagramStroke: octagramStroke ?? this.octagramStroke,
      bookmarkTileFill: bookmarkTileFill ?? this.bookmarkTileFill,
      tabActiveShadow: tabActiveShadow ?? this.tabActiveShadow,
    );
  }

  @override
  QuranHomePalette lerp(ThemeExtension<QuranHomePalette>? other, double t) {
    if (other is! QuranHomePalette) return this;
    return QuranHomePalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      tabTrack: Color.lerp(tabTrack, other.tabTrack, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldLight: Color.lerp(goldLight, other.goldLight, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      rowHover: Color.lerp(rowHover, other.rowHover, t)!,
      rowPressed: Color.lerp(rowPressed, other.rowPressed, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      heroShadow: Color.lerp(heroShadow, other.heroShadow, t)!,
      activeRowTint: Color.lerp(activeRowTint, other.activeRowTint, t)!,
      octagramFill: Color.lerp(octagramFill, other.octagramFill, t)!,
      octagramStroke: Color.lerp(octagramStroke, other.octagramStroke, t)!,
      bookmarkTileFill: Color.lerp(
        bookmarkTileFill,
        other.bookmarkTileFill,
        t,
      )!,
      tabActiveShadow: Color.lerp(tabActiveShadow, other.tabActiveShadow, t)!,
    );
  }
}

@immutable
class QuranReaderPalette extends ThemeExtension<QuranReaderPalette> {
  const QuranReaderPalette({
    required this.canvas,
    required this.glowStart,
    required this.glowMid,
    required this.headerBackdrop,
    required this.headerBorder,
    required this.surface,
    required this.surfaceGlass,
    required this.border,
    required this.dockBorder,
    required this.subtleSurface,
    required this.subtleDivider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentDark,
    required this.accentDeep,
    required this.accentTeal,
    required this.accentTealLight,
    required this.accentTint,
    required this.accentRing,
    required this.activeCardBg,
    required this.activeCardBorder,
    required this.cardShadow,
    required this.dockShadow,
    required this.toastBg,
    required this.toastText,
    required this.surfaceHover,
    required this.connectedTonalBg,
    required this.segmentedActiveBg,
    required this.segmentedActiveRing,
  });

  final Color canvas;
  final Color glowStart;
  final Color glowMid;
  final Color headerBackdrop;
  final Color headerBorder;
  final Color surface;
  final Color surfaceGlass;
  final Color border;
  final Color dockBorder;
  final Color subtleSurface;
  final Color subtleDivider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentDark;
  final Color accentDeep;
  final Color accentTeal;
  final Color accentTealLight;
  final Color accentTint;
  final Color accentRing;
  final Color activeCardBg;
  final Color activeCardBorder;
  final Color cardShadow;
  final Color dockShadow;
  final Color toastBg;
  final Color toastText;
  final Color surfaceHover;
  final Color connectedTonalBg;
  final Color segmentedActiveBg;
  final Color segmentedActiveRing;

  static const QuranReaderPalette light = QuranReaderPalette(
    canvas: Color(0xFFF5F7F8),
    glowStart: Color(0x1A10B981),
    glowMid: Color(0x0D14B8A6),
    headerBackdrop: Color(0xD9F5F7F8),
    headerBorder: Color(0xB3E2E8F0),
    surface: Color(0xFFFFFFFF),
    surfaceGlass: Color(0xE6FFFFFF),
    border: Color(0xCCE2E8F0),
    dockBorder: Color(0xE6E2E8F0),
    subtleSurface: Color(0xFFF1F5F9),
    subtleDivider: Color(0xFFF1F5F9),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF10B981),
    accentDark: Color(0xFF059669),
    accentDeep: Color(0xFF047857),
    accentTeal: Color(0xFF0D9488),
    accentTealLight: Color(0xFF2DD4BF),
    accentTint: Color(0x2610B981),
    accentRing: Color(0x4D10B981),
    activeCardBg: Color(0x80ECFDF5),
    activeCardBorder: Color(0x8010B981),
    cardShadow: Color(0x0F0F172A),
    dockShadow: Color(0x1A0F172A),
    toastBg: Color(0xFF0F172A),
    toastText: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFF8FAFC),
    connectedTonalBg: Color(0xBFE2E8F0),
    segmentedActiveBg: Color(0x1F10B981),
    segmentedActiveRing: Color(0x6610B981),
  );

  static const QuranReaderPalette dark = QuranReaderPalette(
    canvas: Color(0xFF090D10),
    glowStart: Color(0x2610B981),
    glowMid: Color(0x0D14B8A6),
    headerBackdrop: Color(0xD9090D10),
    headerBorder: Color(0x0FFFFFFF),
    surface: Color(0xFF12181E),
    surfaceGlass: Color(0xE612181E),
    border: Color(0x14FFFFFF),
    dockBorder: Color(0x1AFFFFFF),
    subtleSurface: Color(0x12FFFFFF),
    subtleDivider: Color(0x0FFFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF10B981),
    accentDark: Color(0xFF34D399),
    accentDeep: Color(0xFF6EE7B7),
    accentTeal: Color(0xFF0D9488),
    accentTealLight: Color(0xFF2DD4BF),
    accentTint: Color(0x2610B981),
    accentRing: Color(0x4D10B981),
    activeCardBg: Color(0x1410B981),
    activeCardBorder: Color(0x6610B981),
    cardShadow: Color(0x66000000),
    dockShadow: Color(0x80000000),
    toastBg: Color(0xFFFFFFFF),
    toastText: Color(0xFF0F172A),
    surfaceHover: Color(0xFF182026),
    connectedTonalBg: Color(0x14FFFFFF),
    segmentedActiveBg: Color(0x2610B981),
    segmentedActiveRing: Color(0x6610B981),
  );

  static QuranReaderPalette forDark(bool isDark) => isDark ? dark : light;

  static QuranReaderPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<QuranReaderPalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  QuranReaderPalette copyWith({
    Color? canvas,
    Color? glowStart,
    Color? glowMid,
    Color? headerBackdrop,
    Color? headerBorder,
    Color? surface,
    Color? surfaceGlass,
    Color? border,
    Color? dockBorder,
    Color? subtleSurface,
    Color? subtleDivider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentDark,
    Color? accentDeep,
    Color? accentTeal,
    Color? accentTealLight,
    Color? accentTint,
    Color? accentRing,
    Color? activeCardBg,
    Color? activeCardBorder,
    Color? cardShadow,
    Color? dockShadow,
    Color? toastBg,
    Color? toastText,
    Color? surfaceHover,
    Color? connectedTonalBg,
    Color? segmentedActiveBg,
    Color? segmentedActiveRing,
  }) {
    return QuranReaderPalette(
      canvas: canvas ?? this.canvas,
      glowStart: glowStart ?? this.glowStart,
      glowMid: glowMid ?? this.glowMid,
      headerBackdrop: headerBackdrop ?? this.headerBackdrop,
      headerBorder: headerBorder ?? this.headerBorder,
      surface: surface ?? this.surface,
      surfaceGlass: surfaceGlass ?? this.surfaceGlass,
      border: border ?? this.border,
      dockBorder: dockBorder ?? this.dockBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      subtleDivider: subtleDivider ?? this.subtleDivider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      accentDeep: accentDeep ?? this.accentDeep,
      accentTeal: accentTeal ?? this.accentTeal,
      accentTealLight: accentTealLight ?? this.accentTealLight,
      accentTint: accentTint ?? this.accentTint,
      accentRing: accentRing ?? this.accentRing,
      activeCardBg: activeCardBg ?? this.activeCardBg,
      activeCardBorder: activeCardBorder ?? this.activeCardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      dockShadow: dockShadow ?? this.dockShadow,
      toastBg: toastBg ?? this.toastBg,
      toastText: toastText ?? this.toastText,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      connectedTonalBg: connectedTonalBg ?? this.connectedTonalBg,
      segmentedActiveBg: segmentedActiveBg ?? this.segmentedActiveBg,
      segmentedActiveRing: segmentedActiveRing ?? this.segmentedActiveRing,
    );
  }

  @override
  QuranReaderPalette lerp(ThemeExtension<QuranReaderPalette>? other, double t) {
    if (other is! QuranReaderPalette) return this;
    return QuranReaderPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      glowStart: Color.lerp(glowStart, other.glowStart, t)!,
      glowMid: Color.lerp(glowMid, other.glowMid, t)!,
      headerBackdrop: Color.lerp(headerBackdrop, other.headerBackdrop, t)!,
      headerBorder: Color.lerp(headerBorder, other.headerBorder, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceGlass: Color.lerp(surfaceGlass, other.surfaceGlass, t)!,
      border: Color.lerp(border, other.border, t)!,
      dockBorder: Color.lerp(dockBorder, other.dockBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      subtleDivider: Color.lerp(subtleDivider, other.subtleDivider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      accentDeep: Color.lerp(accentDeep, other.accentDeep, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      accentTealLight: Color.lerp(accentTealLight, other.accentTealLight, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      accentRing: Color.lerp(accentRing, other.accentRing, t)!,
      activeCardBg: Color.lerp(activeCardBg, other.activeCardBg, t)!,
      activeCardBorder: Color.lerp(
        activeCardBorder,
        other.activeCardBorder,
        t,
      )!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      dockShadow: Color.lerp(dockShadow, other.dockShadow, t)!,
      toastBg: Color.lerp(toastBg, other.toastBg, t)!,
      toastText: Color.lerp(toastText, other.toastText, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      connectedTonalBg: Color.lerp(
        connectedTonalBg,
        other.connectedTonalBg,
        t,
      )!,
      segmentedActiveBg: Color.lerp(
        segmentedActiveBg,
        other.segmentedActiveBg,
        t,
      )!,
      segmentedActiveRing: Color.lerp(
        segmentedActiveRing,
        other.segmentedActiveRing,
        t,
      )!,
    );
  }
}

class PageThemeColors {
  const PageThemeColors({
    required this.backgroundColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.headerFooterColor,
    required this.cardSurfaceColor,
    required this.borderColor,
    required this.highlightColor,
    required this.markerBgColor,
    required this.isNight,
  });

  final Color backgroundColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color headerFooterColor;
  final Color cardSurfaceColor;
  final Color borderColor;
  final Color highlightColor;
  final Color markerBgColor;
  final bool isNight;
}

PageThemeColors resolvePageThemeColors(
  PageAppearance appearance, {
  int nightTextBrightness = 255,
  int nightBgBrightness = 0,
}) {
  switch (appearance) {
    case PageAppearance.lightCream:
      return const PageThemeColors(
        backgroundColor: Color(0xFFFAF5E8),
        primaryTextColor: Color(0xFF1F1B14),
        secondaryTextColor: Color(0xFF574E3E),
        headerFooterColor: Color(0xFF7A705C),
        cardSurfaceColor: Color(0xFFF3ECDC),
        borderColor: Color(0xFFE6DEC8),
        highlightColor: Color(0x47F5B44B),
        markerBgColor: Color(0x1F10B981),
        isNight: false,
      );
    case PageAppearance.white:
      return const PageThemeColors(
        backgroundColor: Color(0xFFFFFFFF),
        primaryTextColor: Color(0xFF0F172A),
        secondaryTextColor: Color(0xFF475569),
        headerFooterColor: Color(0xFF64748B),
        cardSurfaceColor: Color(0xFFF8FAFC),
        borderColor: Color(0xFFE2E8F0),
        highlightColor: Color(0x2610B981),
        markerBgColor: Color(0x1F10B981),
        isNight: false,
      );
    case PageAppearance.sepia:
      return const PageThemeColors(
        backgroundColor: Color(0xFFF1E6D0),
        primaryTextColor: Color(0xFF352817),
        secondaryTextColor: Color(0xFF5E4A32),
        headerFooterColor: Color(0xFF7C674B),
        cardSurfaceColor: Color(0xFFE8D9BC),
        borderColor: Color(0xFFDFCEAE),
        highlightColor: Color(0x40D99230),
        markerBgColor: Color(0x24B47323),
        isNight: false,
      );
    case PageAppearance.green:
      return const PageThemeColors(
        backgroundColor: Color(0xFFECFDF5),
        primaryTextColor: Color(0xFF064E3B),
        secondaryTextColor: Color(0xFF286352),
        headerFooterColor: Color(0xFF3B7A67),
        cardSurfaceColor: Color(0xFFD9F7E9),
        borderColor: Color(0xFFA7F3D0),
        highlightColor: Color(0x3810B981),
        markerBgColor: Color(0x24059669),
        isNight: false,
      );
    case PageAppearance.night:
      final bgT = nightBgBrightness.clamp(0, 150) / 150.0;
      final fgScale = nightTextBrightness.clamp(50, 255) / 255.0;
      final bgColor = Color.lerp(
        const Color(0xFF12181E),
        const Color.fromARGB(255, 150, 156, 162),
        bgT,
      )!;
      final fgColor = Color.from(
        alpha: 1,
        red: (0xF1 / 255.0 * fgScale).clamp(0.0, 1.0),
        green: (0xF5 / 255.0 * fgScale).clamp(0.0, 1.0),
        blue: (0xF9 / 255.0 * fgScale).clamp(0.0, 1.0),
      );
      final secColor = Color.from(
        alpha: 1,
        red: (0xCB / 255.0 * fgScale).clamp(0.0, 1.0),
        green: (0xD5 / 255.0 * fgScale).clamp(0.0, 1.0),
        blue: (0xE1 / 255.0 * fgScale).clamp(0.0, 1.0),
      );
      final hdrColor = Color.from(
        alpha: 1,
        red: (0x94 / 255.0 * fgScale).clamp(0.0, 1.0),
        green: (0xA3 / 255.0 * fgScale).clamp(0.0, 1.0),
        blue: (0xB8 / 255.0 * fgScale).clamp(0.0, 1.0),
      );
      final cardColor = Color.lerp(
        const Color(0xFF19222B),
        const Color.fromARGB(255, 166, 172, 178),
        bgT,
      )!;
      return PageThemeColors(
        backgroundColor: bgColor,
        primaryTextColor: fgColor,
        secondaryTextColor: secColor,
        headerFooterColor: hdrColor,
        cardSurfaceColor: cardColor,
        borderColor: const Color(0x1AFFFFFF),
        highlightColor: const Color(0x3810B981),
        markerBgColor: const Color(0x3310B981),
        isNight: true,
      );
  }
}

ColorFilter? buildMushafImageColorFilter(
  PageAppearance appearance, {
  required int nightTextBrightness,
  required int nightBgBrightness,
}) {
  if (appearance != PageAppearance.night) return null;
  final colors = resolvePageThemeColors(
    appearance,
    nightTextBrightness: nightTextBrightness,
    nightBgBrightness: nightBgBrightness,
  );
  final fgR = colors.primaryTextColor.r * 255.0;
  final fgG = colors.primaryTextColor.g * 255.0;
  final fgB = colors.primaryTextColor.b * 255.0;
  final bgR = colors.backgroundColor.r * 255.0;
  final bgG = colors.backgroundColor.g * 255.0;
  final bgB = colors.backgroundColor.b * 255.0;
  return ColorFilter.matrix([
    (bgR - fgR) / 255.0,
    0,
    0,
    0,
    fgR,
    0,
    (bgG - fgG) / 255.0,
    0,
    0,
    fgG,
    0,
    0,
    (bgB - fgB) / 255.0,
    0,
    fgB,
    0,
    0,
    0,
    1,
    0,
  ]);
}

abstract final class QuranTheme {
  static const String displayFontFamily = 'Outfit';
  static const String uiFontFamily = 'Plus Jakarta Sans';
  static const String arabicUiFontFamily = 'IBM Plex Sans Arabic';
  static const String arabicFontFamily = 'Amiri';
  static const List<String> uiFontFallback = [arabicFontFamily];
  static const List<String> displayFontFallback = [
    uiFontFamily,
    arabicFontFamily,
  ];

  static TextStyle arabicUiStyle({
    double fontSize = 16,
    double? height,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return TextStyle(
      fontFamily: arabicUiFontFamily,
      fontFamilyFallback: const [arabicFontFamily],
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
    );
  }

  static TextStyle arabicCalligraphyStyle({
    double fontSize = 24,
    double height = 1.55,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: arabicFontFamily,
      fontSize: fontSize,
      height: height,
      color: color,
      fontWeight: fontWeight,
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 48, height: 56 / 48),
    displayMedium: TextStyle(fontSize: 38, height: 46 / 38),
    displaySmall: TextStyle(fontSize: 30, height: 38 / 30),
    headlineLarge: TextStyle(fontSize: 28, height: 36 / 28),
    headlineMedium: TextStyle(fontSize: 24, height: 32 / 24),
    headlineSmall: TextStyle(fontSize: 20, height: 28 / 20),
    titleLarge: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(fontSize: 15, height: 22 / 15),
    bodyMedium: TextStyle(fontSize: 13, height: 18 / 13),
    bodySmall: TextStyle(fontSize: 11, height: 16 / 11),
    labelLarge: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      fontSize: 10,
      height: 14 / 10,
      fontWeight: FontWeight.w500,
    ),
  );

  static bool isDarkUiFor(BuildContext context, UiThemeMode mode) =>
      switch (mode) {
        UiThemeMode.dark => true,
        UiThemeMode.light => false,
        UiThemeMode.system =>
          MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      };

  static SystemUiOverlayStyle systemOverlayStyleFor({required bool isDarkUi}) {
    final base = isDarkUi
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return base.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkUi ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkUi ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDarkUi ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: uiFontFamily,
    fontFamilyFallback: uiFontFallback,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF059669),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD1FAE5),
      onPrimaryContainer: Color(0xFF064E3B),
      secondary: Color(0xFF0D9488),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFCCFBF1),
      onSecondaryContainer: Color(0xFF115E59),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF64748B),
      outline: Color(0xFFE2E8F0),
      outlineVariant: Color(0xFFF1F5F9),
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F7F8),
    appBarTheme: AppBarTheme(
      systemOverlayStyle: systemOverlayStyleFor(isDarkUi: false),
    ),
    textTheme: _textTheme.apply(
      fontFamily: uiFontFamily,
      fontFamilyFallback: uiFontFallback,
      bodyColor: const Color(0xFF0F172A),
      displayColor: const Color(0xFF0F172A),
    ),
    extensions: const [QuranHomePalette.light, QuranReaderPalette.light],
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    fontFamily: uiFontFamily,
    fontFamilyFallback: uiFontFallback,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF10B981),
      onPrimary: Color(0xFF022C22),
      primaryContainer: Color(0xFF064E3B),
      onPrimaryContainer: Color(0xFFA7F3D0),
      secondary: Color(0xFF2DD4BF),
      onSecondary: Color(0xFF042F2E),
      secondaryContainer: Color(0xFF1E293B),
      onSecondaryContainer: Color(0xFFCCFBF1),
      surface: Color(0xFF12181E),
      onSurface: Color(0xFFF8FAFC),
      onSurfaceVariant: Color(0xFF94A3B8),
      outline: Color(0x1FFFFFFF),
      outlineVariant: Color(0x14FFFFFF),
    ),
    scaffoldBackgroundColor: const Color(0xFF090D10),
    appBarTheme: AppBarTheme(
      systemOverlayStyle: systemOverlayStyleFor(isDarkUi: true),
    ),
    textTheme: _textTheme.apply(
      fontFamily: uiFontFamily,
      fontFamilyFallback: uiFontFallback,
      bodyColor: const Color(0xFFF8FAFC),
      displayColor: const Color(0xFFF8FAFC),
    ),
    extensions: const [QuranHomePalette.dark, QuranReaderPalette.dark],
  );
}
