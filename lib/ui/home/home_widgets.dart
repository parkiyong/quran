import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

/// Custom 8-pointed Islamic star badge (`44×44`) matching the prototype SVG.
class OctagramBadge extends StatelessWidget {
  const OctagramBadge({
    super.key,
    required this.label,
    this.size = 44,
    this.fillColor,
    this.strokeColor,
    this.textColor,
  });

  final String label;
  final double size;
  final Color? fillColor;
  final Color? strokeColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final palette = QuranHomePalette.of(context);
    final effectiveFill = fillColor ?? palette.octagramFill;
    final effectiveStroke = strokeColor ?? palette.octagramStroke;
    final effectiveText =
        textColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? palette.goldLight
            : palette.primary);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _OctagramPainter(
              fillColor: effectiveFill,
              strokeColor: effectiveStroke,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontFamily: QuranTheme.uiFontFamily,
              fontFamilyFallback: QuranTheme.uiFontFallback,
              fontSize: label.length >= 3 ? 11 : 12,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: effectiveText,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _OctagramPainter extends CustomPainter {
  const _OctagramPainter({required this.fillColor, required this.strokeColor});

  final Color fillColor;
  final Color strokeColor;

  static const List<Offset> _points = [
    Offset(20.0, 4.2),
    Offset(24.6, 8.8),
    Offset(31.2, 8.8),
    Offset(31.2, 15.4),
    Offset(35.8, 20.0),
    Offset(31.2, 24.6),
    Offset(31.2, 31.2),
    Offset(24.6, 31.2),
    Offset(20.0, 35.8),
    Offset(15.4, 31.2),
    Offset(8.8, 31.2),
    Offset(8.8, 24.6),
    Offset(4.2, 20.0),
    Offset(8.8, 15.4),
    Offset(8.8, 8.8),
    Offset(15.4, 8.8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 40.0;
    final sy = size.height / 40.0;
    final scale = math.min(sx, sy);

    final path = Path();
    for (var i = 0; i < _points.length; i++) {
      final pt = Offset(_points[i].dx * sx, _points[i].dy * sy);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fillColor;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor
      ..strokeWidth = 1.2 * scale
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(_OctagramPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor;
}

/// Crisp open-book icon matching Lucide's `BookOpen` `24×24` SVG stroke motif.
class BookOpenIcon extends StatelessWidget {
  const BookOpenIcon({
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 2.0,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BookOpenPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _BookOpenPainter extends CustomPainter {
  const _BookOpenPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    final scale = math.min(sx, sy);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = strokeWidth * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(12 * sx, 7 * sy)
      ..lineTo(12 * sx, 21 * sy)
      ..moveTo(3 * sx, 18 * sy)
      ..arcToPoint(
        Offset(2 * sx, 17 * sy),
        radius: Radius.elliptical(1 * sx, 1 * sy),
      )
      ..lineTo(2 * sx, 4 * sy)
      ..arcToPoint(
        Offset(3 * sx, 3 * sy),
        radius: Radius.elliptical(1 * sx, 1 * sy),
      )
      ..lineTo(8 * sx, 3 * sy)
      ..arcToPoint(
        Offset(12 * sx, 7 * sy),
        radius: Radius.elliptical(4 * sx, 4 * sy),
      )
      ..arcToPoint(
        Offset(16 * sx, 3 * sy),
        radius: Radius.elliptical(4 * sx, 4 * sy),
      )
      ..lineTo(21 * sx, 3 * sy)
      ..arcToPoint(
        Offset(22 * sx, 4 * sy),
        radius: Radius.elliptical(1 * sx, 1 * sy),
      )
      ..lineTo(22 * sx, 17 * sy)
      ..arcToPoint(
        Offset(21 * sx, 18 * sy),
        radius: Radius.elliptical(1 * sx, 1 * sy),
      )
      ..lineTo(15 * sx, 18 * sy)
      ..arcToPoint(
        Offset(12 * sx, 21 * sy),
        radius: Radius.elliptical(3 * sx, 3 * sy),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(9 * sx, 18 * sy),
        radius: Radius.elliptical(3 * sx, 3 * sy),
        clockwise: false,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BookOpenPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Low-opacity geometric corner watermark motif for the Continue Reading hero card.
class HeroGeometricWatermark extends StatelessWidget {
  const HeroGeometricWatermark({super.key, this.size = 176});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _HeroGeometricWatermarkPainter(),
    );
  }
}

class _HeroGeometricWatermarkPainter extends CustomPainter {
  const _HeroGeometricWatermarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 180.0;
    canvas.save();
    canvas.scale(scale, scale);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.5;

    final rect = Rect.fromLTWH(45, 45, 90, 90);
    canvas.drawRect(rect, paint);

    canvas.save();
    canvas.translate(90, 90);
    canvas.rotate(math.pi / 4);
    canvas.translate(-90, -90);
    canvas.drawRect(rect, paint);
    canvas.restore();

    canvas.drawCircle(const Offset(90, 90), 64, paint);
    canvas.drawCircle(const Offset(90, 90), 34, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroGeometricWatermarkPainter oldDelegate) => false;
}

/// 3-column equal-width segmented pill control for Surahs / Juz' / Bookmarks.
class HomeSegmentedTabs extends StatelessWidget {
  const HomeSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = QuranHomePalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTextColor = isDark ? palette.goldLight : palette.primary;

    return Semantics(
      container: true,
      label: 'Quran Navigation',
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: palette.tabTrack,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: _SegmentedTabItem(
                  label: labels[i],
                  isActive: i == selectedIndex,
                  activeSurface: palette.surface,
                  activeTextColor: activeTextColor,
                  inactiveTextColor: palette.textSecondary,
                  activeShadow: palette.tabActiveShadow,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentedTabItem extends StatelessWidget {
  const _SegmentedTabItem({
    required this.label,
    required this.isActive,
    required this.activeSurface,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.activeShadow,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final Color activeSurface;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final Color activeShadow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isActive,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: isActive ? activeSurface : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: activeShadow,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? activeTextColor : inactiveTextColor,
                height: 1.25,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Unified deep-emerald Continue Reading hero card with geometric watermark and Recent chips strip.
class ContinueReadingHeroCard extends StatelessWidget {
  const ContinueReadingHeroCard({
    super.key,
    required this.info,
    required this.lastPage,
    required this.recentPages,
    required this.isWide,
    required this.onResume,
    required this.onSelectRecentPage,
  });

  final QuranInfo info;
  final int lastPage;
  final List<RecentPage> recentPages;
  final bool isWide;
  final VoidCallback onResume;
  final ValueChanged<int> onSelectRecentPage;

  @override
  Widget build(BuildContext context) {
    final palette = QuranHomePalette.of(context);
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final isRtl = context.isRtl;
    final safePage = info.isValidPage(lastPage) ? lastPage : info.firstPage;
    final bounds = info.getPageBounds(safePage);
    final headerTitle = QuranDisplayData.getPageHeaderTitle(
      info,
      safePage,
      useArabicNames: useArabic,
    );
    final ayahRange = bounds[0] == bounds[2]
        ? (bounds[1] == bounds[3]
              ? l10n.singleAyahLabel(bounds[1])
              : l10n.ayahRangeLabel(bounds[1], bounds[3]))
        : l10n.ayahRangeLabel(bounds[1], bounds[3]);
    final detailLine = '${l10n.pageNumber(safePage)} • $ayahRange';
    final horizontalPad = isWide ? 24.0 : 20.0;

    return Container(
      decoration: BoxDecoration(
        color: QuranColors.emeraldPrimary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: palette.heroShadow,
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const PositionedDirectional(
              end: -40,
              top: -40,
              child: IgnorePointer(child: HeroGeometricWatermark(size: 176)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const ValueKey('home_continue_reading_card'),
                    onTap: onResume,
                    hoverColor: Colors.white.withValues(alpha: 0.03),
                    splashColor: Colors.white.withValues(alpha: 0.06),
                    highlightColor: Colors.white.withValues(alpha: 0.05),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        20,
                        horizontalPad,
                        16,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const BookOpenIcon(
                              size: 20,
                              color: QuranColors.goldLight,
                              strokeWidth: 1.8,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  useArabic
                                      ? l10n.continueReading
                                      : l10n.continueReading.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: QuranTheme.uiFontFamily,
                                    fontFamilyFallback:
                                        QuranTheme.uiFontFallback,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: useArabic ? 0 : 1.54,
                                    color: QuranColors.goldLight,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  headerTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: useArabic
                                        ? QuranTheme.arabicFontFamily
                                        : QuranTheme.uiFontFamily,
                                    fontFamilyFallback:
                                        QuranTheme.uiFontFallback,
                                    fontSize: isWide ? 20 : 18,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: useArabic ? 0 : -0.3,
                                    color: Colors.white,
                                    height: useArabic ? 1.4 : 1.25,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  detailLine,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: QuranTheme.uiFontFamily,
                                    fontFamilyFallback:
                                        QuranTheme.uiFontFallback,
                                    fontSize: isWide ? 14 : 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.75),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              isRtl
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (recentPages.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.10),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          l10n.recentLabel,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontFamily: QuranTheme.uiFontFamily,
                            fontFamilyFallback: QuranTheme.uiFontFallback,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: useArabic ? 0 : 0.2,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => LinearGradient(
                              begin: isRtl
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              end: isRtl
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              colors: const [
                                Colors.white,
                                Colors.white,
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.90, 1.0],
                            ).createShader(bounds),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsetsDirectional.only(
                                end: 16,
                              ),
                              child: Row(
                                children: [
                                  for (
                                    var i = 0;
                                    i < recentPages.length;
                                    i++
                                  ) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    _RecentPagePill(
                                      label: l10n.pageNumber(
                                        recentPages[i].page,
                                      ),
                                      selected: recentPages[i].page == safePage,
                                      onTap: () => onSelectRecentPage(
                                        recentPages[i].page,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentPagePill extends StatelessWidget {
  const _RecentPagePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: selected
                ? QuranColors.goldLight
                : Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.15)),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: QuranTheme.uiFontFamily,
              fontFamilyFallback: QuranTheme.uiFontFallback,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? QuranColors.emeraldPrimary
                  : Colors.white.withValues(alpha: 0.90),
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pure-Dart Surah filtering helper supporting diacritic-stripped Latin,
/// Arabic names, Surah numbers, and page numbers (Western and Arabic-Indic digits).
abstract final class SurahSearchHelper {
  static final RegExp _latinCombiningRegex = RegExp(r'[\u0300-\u036f]');
  static final RegExp _punctuationRegex = RegExp(r"['’‘ʿʾ\-–—\s]");

  static String normalizeDigits(String input) {
    final sb = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 0x0660 && code <= 0x0669) {
        sb.writeCharCode(code - 0x0660 + 0x30);
      } else if (code >= 0x06F0 && code <= 0x06F9) {
        sb.writeCharCode(code - 0x06F0 + 0x30);
      } else {
        sb.writeCharCode(code);
      }
    }
    return sb.toString();
  }

  static String normalizeLatin(String input) {
    final lower = input.toLowerCase();
    final sb = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      sb.write(switch (ch) {
        'ā' || 'à' || 'á' || 'â' || 'ã' || 'ä' || 'å' => 'a',
        'ī' || 'ì' || 'í' || 'î' || 'ï' => 'i',
        'ū' || 'ù' || 'ú' || 'û' || 'ü' => 'u',
        'ē' || 'è' || 'é' || 'ê' || 'ë' => 'e',
        'ō' || 'ò' || 'ó' || 'ô' || 'õ' || 'ö' => 'o',
        'ḥ' => 'h',
        'ṣ' => 's',
        'ṭ' => 't',
        'ḍ' => 'd',
        'ẓ' => 'z',
        'ḏ' => 'd',
        'ṯ' => 't',
        _ => ch,
      });
    }
    return sb
        .toString()
        .replaceAll(_latinCombiningRegex, '')
        .replaceAll(_punctuationRegex, '');
  }

  static List<int> filterSurahs(QuranInfo info, String query) {
    final raw = query.trim();
    if (raw.isEmpty) {
      return List<int>.generate(QuranConstants.numberOfSuras, (i) => i + 1);
    }

    final qLower = raw.toLowerCase();
    final qDigits = normalizeDigits(raw);
    final qLatinNorm = normalizeLatin(raw);
    final qArabicNorm = QuranDisplayData.normalizeArabicForSearch(raw);

    final matches = <int>[];
    for (var sura = 1; sura <= QuranConstants.numberOfSuras; sura++) {
      final name = QuranDisplayData.getSuraName(sura);
      final arabicName = QuranDisplayData.getSuraArabicName(sura);
      final page = info.getPageNumberForSura(sura);

      final latinMatch =
          name.toLowerCase().contains(qLower) ||
          (qLatinNorm.isNotEmpty && normalizeLatin(name).contains(qLatinNorm));
      final arabicMatch =
          qArabicNorm.isNotEmpty &&
          QuranDisplayData.normalizeArabicForSearch(arabicName)
              .contains(qArabicNorm);
      final numberMatch = '$sura' == qDigits || '$page' == qDigits;

      if (latinMatch || arabicMatch || numberMatch) {
        matches.add(sura);
      }
    }
    return matches;
  }
}

/// Traditional Arabic and transliterated names for all 30 Juz', paired with
/// dynamic range derivation from [QuranInfo.quarters].
abstract final class JuzMetadata {
  static const List<String> transliteratedNames = [
    'Alif-Lām-Mīm',
    'Sayaqūlu',
    'Tilka r-Rusul',
    'Lan Tanālū',
    'Wal-Muḥṣanāt',
    'Lā Yuḥibbullāh',
    'Wa Idhā Samiʿū',
    'Wa Law Annanā',
    'Qāla l-Malaʾu',
    'Waʿlamū',
    'Yaʿtadhirūna',
    'Wa Mā Min Dābbah',
    'Wa Mā Ubarriʾu',
    'Rubamā',
    'Subḥāna l-Ladhī',
    'Qāla Alam',
    'Iqtaraba',
    'Qad Aflaḥa',
    'Wa Qāla l-Ladhīna',
    'Amman Khalaqa',
    'Utlu Mā Ūḥiya',
    'Wa Man Yaqnut',
    'Wa Mā Liya',
    'Faman Aẓlamu',
    'Ilayhi Yuraddu',
    'Ḥā-Mīm',
    'Qāla Famā Khaṭbukum',
    'Qad Samiʿallāh',
    'Tabāraka l-Ladhī',
    'ʿAmma',
  ];

  static const List<String> arabicNames = [
    'الم',
    'سَيَقُولُ',
    'تِلْكَ الرُّسُلُ',
    'لَنْ تَنَالُوا',
    'وَالْمُحْصَنَاتُ',
    'لَا يُحِبُّ اللَّهُ',
    'وَإِذَا سَمِعُوا',
    'وَلَوْ أَنَّنَا',
    'قَالَ الْمَلَأُ',
    'وَاعْلَمُوا',
    'يَعْتَذِرُونَ',
    'وَمَا مِنْ دَابَّةٍ',
    'وَمَا أُبَرِّئُ',
    'رُبَمَا',
    'سُبْحَانَ الَّذِي',
    'قَالَ أَلَمْ',
    'اقْتَرَبَ',
    'قَدْ أَفْلَحَ',
    'وَقَالَ الَّذِينَ',
    'أَمَّنْ خَلَقَ',
    'اتْلُ مَا أُوحِيَ',
    'وَمَنْ يَقْنُتْ',
    'وَمَا لِيَ',
    'فَمَنْ أَظْلَمُ',
    'إِلَيْهِ يُرَدُّ',
    'حم',
    'قَالَ فَمَا خَطْبُكُمْ',
    'قَدْ سَمِعَ اللَّهُ',
    'تَبَارَكَ الَّذِي',
    'عَمَّ',
  ];

  static String getTransliteratedName(int juz) {
    if (juz < 1 || juz > transliteratedNames.length) return '';
    return transliteratedNames[juz - 1];
  }

  static String getArabicName(int juz) {
    if (juz < 1 || juz > arabicNames.length) return '';
    return arabicNames[juz - 1];
  }

  static (SuraAyah start, SuraAyah end) getVerseRange(QuranInfo info, int juz) {
    final startIdx = (juz - 1) * 8;
    final start = startIdx < info.quarters.length
        ? info.quarters[startIdx]
        : const SuraAyah(1, 1);

    final nextStartIdx = juz * 8;
    SuraAyah end;
    if (juz < QuranConstants.juzCount && nextStartIdx < info.quarters.length) {
      end =
          info.getPreviousAyah(info.quarters[nextStartIdx]) ??
          SuraAyah(
            QuranConstants.lastSura,
            info.getNumberOfAyahs(QuranConstants.lastSura),
          );
    } else {
      end = SuraAyah(
        QuranConstants.lastSura,
        info.getNumberOfAyahs(QuranConstants.lastSura),
      );
    }
    return (start, end);
  }
}
