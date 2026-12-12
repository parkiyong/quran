import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';

abstract final class QuranColors {
  static const Color tealPrimary = Color(0xFF1B6B52);
  static const Color tealDark = Color(0xFF0E4936);
  static const Color tealLight = Color(0xFF43987C);
  static const Color goldAccent = Color(0xFFD4AF37);

  static const Color ayahSelectionHighlight = Color(0x4D388E3C);
  static const Color ayahAudioHighlight = Color(0x4DFFA000);
  static const Color ayahBookmarkHighlight = Color(0x4D1976D2);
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
        secondaryTextColor:
            Color.from(alpha: 1, red: sec, green: sec, blue: sec),
        headerFooterColor:
            Color.from(alpha: 1, red: hdr, green: hdr, blue: hdr),
        cardSurfaceColor:
            Color.from(alpha: 1, red: card, green: card, blue: card),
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
    scale, 0, 0, 0, offset,
    0, scale, 0, 0, offset,
    0, 0, scale, 0, offset,
    0, 0, 0, 1, 0,
  ]);
}

abstract final class QuranTheme {
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 48, height: 56 / 48),
    displayMedium: TextStyle(fontSize: 38, height: 46 / 38),
    displaySmall: TextStyle(fontSize: 30, height: 38 / 30),
    headlineLarge: TextStyle(fontSize: 28, height: 36 / 28),
    headlineMedium: TextStyle(fontSize: 24, height: 32 / 24),
    headlineSmall: TextStyle(fontSize: 20, height: 28 / 20),
    titleLarge: TextStyle(fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w500),
    titleMedium: TextStyle(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w500),
    titleSmall: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 15, height: 22 / 15),
    bodyMedium: TextStyle(fontSize: 13, height: 18 / 13),
    bodySmall: TextStyle(fontSize: 11, height: 16 / 11),
    labelLarge: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500),
    labelMedium: TextStyle(fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 10, height: 14 / 10, fontWeight: FontWeight.w500),
  );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: QuranColors.tealPrimary,
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFD5EFE6),
          onPrimaryContainer: QuranColors.tealDark,
          secondary: QuranColors.goldAccent,
          onSecondary: Colors.black,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF9FBF9),
        textTheme: _textTheme,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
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
        textTheme: _textTheme,
      );
}
