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
    canvas: QuranColors.warmPaper,
    surface: QuranColors.surfaceWhite,
    border: QuranColors.borderSubtle,
    divider: QuranColors.dividerHairline,
    tabTrack: QuranColors.tabTrack,
    primary: QuranColors.emeraldPrimary,
    primaryHover: QuranColors.emeraldHover,
    gold: QuranColors.goldMuted,
    goldLight: QuranColors.goldLight,
    textPrimary: QuranColors.textPrimary,
    textSecondary: QuranColors.textSecondary,
    rowHover: Color(0xCCFAF8F3),
    rowPressed: QuranColors.rowPressed,
    cardShadow: Color(0x091C2321), // rgba(28,35,33,0.035)
    heroShadow: Color(0x420F4C3A), // soft emerald shadow
    activeRowTint: Color(0x090F4C3A), // rgba(15,76,58,0.035)
    octagramFill: Color(0x110F4C3A), // rgba(15,76,58,0.065)
    octagramStroke: Color(0x8CC29B48), // rgba(194,155,72,0.55)
    bookmarkTileFill: Color(0x120F4C3A), // rgba(15,76,58,0.07)
    tabActiveShadow: Color(0x0F1C2321), // rgba(28,35,33,0.06)
  );

  static const QuranHomePalette dark = QuranHomePalette(
    canvas: Color(0xFF101513),
    surface: Color(0xFF18201D),
    border: Color(0xFF28342F),
    divider: Color(0xFF232E2A),
    tabTrack: Color(0xFF1D2723),
    primary: QuranColors.emeraldPrimary,
    primaryHover: QuranColors.emeraldHover,
    gold: QuranColors.goldMuted,
    goldLight: QuranColors.goldLight,
    textPrimary: Color(0xFFF2EFE8),
    textSecondary: Color(0xFF9AA7A1),
    rowHover: Color(0xFF1E2925),
    rowPressed: Color(0xFF24312C),
    cardShadow: Color(0x40000000),
    heroShadow: Color(0x73051913),
    activeRowTint: Color(0x2643987C),
    octagramFill: Color(0x2943987C),
    octagramStroke: Color(0x99C29B48),
    bookmarkTileFill: Color(0x2943987C),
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

class PageThemeColors {
  const PageThemeColors({
    required this.backgroundColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.headerFooterColor,
    required this.cardSurfaceColor,
    required this.isNight,
  });

  final Color backgroundColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color headerFooterColor;
  final Color cardSurfaceColor;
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
        backgroundColor: Color(0xFFFFF8E8),
        primaryTextColor: Color(0xFF1A1A1A),
        secondaryTextColor: Color(0xFF4A4A4A),
        headerFooterColor: Color(0xFF5D4037),
        cardSurfaceColor: Color(0xFFF7EED8),
        isNight: false,
      );
    case PageAppearance.white:
      return const PageThemeColors(
        backgroundColor: Color(0xFFFFFFFF),
        primaryTextColor: Color(0xFF141414),
        secondaryTextColor: Color(0xFF505050),
        headerFooterColor: Color(0xFF37474F),
        cardSurfaceColor: Color(0xFFF4F6F8),
        isNight: false,
      );
    case PageAppearance.sepia:
      return const PageThemeColors(
        backgroundColor: Color(0xFFF4ECD8),
        primaryTextColor: Color(0xFF3B2E1E),
        secondaryTextColor: Color(0xFF5C4B37),
        headerFooterColor: Color(0xFF5A4632),
        cardSurfaceColor: Color(0xFFEADFC5),
        isNight: false,
      );
    case PageAppearance.green:
      return const PageThemeColors(
        backgroundColor: Color(0xFFE8F5E9),
        primaryTextColor: Color(0xFF1B3B22),
        secondaryTextColor: Color(0xFF3E6347),
        headerFooterColor: Color(0xFF2E5736),
        cardSurfaceColor: Color(0xFFDCECDD),
        isNight: false,
      );
    case PageAppearance.night:
      final bg = nightBgBrightness.clamp(0, 150) / 255.0;
      final fg = nightTextBrightness.clamp(50, 255) / 255.0;
      final sec = (fg * 0.78).clamp(0.2, 1.0);
      final hdr = (fg * 0.70).clamp(0.2, 1.0);
      final card = (bg + 0.08).clamp(0.0, 0.4);
      return PageThemeColors(
        backgroundColor: Color.from(alpha: 1, red: bg, green: bg, blue: bg),
        primaryTextColor: Color.from(alpha: 1, red: fg, green: fg, blue: fg),
        secondaryTextColor: Color.from(
          alpha: 1,
          red: sec,
          green: sec,
          blue: sec,
        ),
        headerFooterColor: Color.from(
          alpha: 1,
          red: hdr,
          green: hdr,
          blue: hdr,
        ),
        cardSurfaceColor: Color.from(
          alpha: 1,
          red: card,
          green: card,
          blue: card,
        ),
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
  final fg = nightTextBrightness.clamp(50, 255).toDouble();
  final bg = nightBgBrightness.clamp(0, 150).toDouble();
  final scale = -(fg - bg) / 255.0;
  final offset = fg;
  return ColorFilter.matrix([
    scale,
    0,
    0,
    0,
    offset,
    0,
    scale,
    0,
    0,
    offset,
    0,
    0,
    scale,
    0,
    offset,
    0,
    0,
    0,
    1,
    0,
  ]);
}

abstract final class QuranTheme {
  static const String uiFontFamily = 'Plus Jakarta Sans';
  static const String arabicFontFamily = 'Amiri';
  static const List<String> uiFontFallback = [arabicFontFamily];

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

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: uiFontFamily,
    fontFamilyFallback: uiFontFallback,
    colorScheme: const ColorScheme.light(
      primary: QuranColors.emeraldPrimary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD5EFE6),
      onPrimaryContainer: QuranColors.emeraldPrimary,
      secondary: QuranColors.goldMuted,
      onSecondary: Colors.black,
      surface: QuranColors.surfaceWhite,
      onSurface: QuranColors.textPrimary,
      onSurfaceVariant: QuranColors.textSecondary,
      outline: QuranColors.borderSubtle,
      outlineVariant: QuranColors.dividerHairline,
    ),
    scaffoldBackgroundColor: QuranColors.warmPaper,
    textTheme: _textTheme.apply(
      fontFamily: uiFontFamily,
      fontFamilyFallback: uiFontFallback,
      bodyColor: QuranColors.textPrimary,
      displayColor: QuranColors.textPrimary,
    ),
    extensions: const [QuranHomePalette.light],
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    fontFamily: uiFontFamily,
    fontFamilyFallback: uiFontFallback,
    colorScheme: const ColorScheme.dark(
      primary: QuranColors.tealLight,
      onPrimary: Color(0xFF06291D),
      primaryContainer: QuranColors.tealDark,
      onPrimaryContainer: Color(0xFFD5EFE6),
      secondary: QuranColors.goldAccent,
      onSecondary: Colors.black,
      surface: Color(0xFF181E1B),
    ),
    scaffoldBackgroundColor: const Color(0xFF101412),
    textTheme: _textTheme.apply(
      fontFamily: uiFontFamily,
      fontFamilyFallback: uiFontFallback,
    ),
    extensions: const [QuranHomePalette.dark],
  );
}
