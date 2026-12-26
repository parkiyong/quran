import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../../state/bookmarks_store.dart';
import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
import '../theme/quran_theme.dart';

/// Filter options for Makki / Madani revelation period pills.
enum SurahRevelationFilter { all, makki, madani }

/// Curated opening verse Arabic + English text shown in the Reader Preview sheet.
@immutable
class SurahOpeningPreview {
  const SurahOpeningPreview({required this.arabic, required this.english});

  final String arabic;
  final String english;
}

/// Curated opening previews for Surahs 1–10 with live DB preference and safe fallback.
abstract final class SurahPreviewData {
  static const String _bismillah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  static const Map<int, SurahOpeningPreview> _curated = {
    1: SurahOpeningPreview(
      arabic:
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      english:
          'In the name of Allah, the Entirely Merciful, the Especially Merciful. All praise is due to Allah, Lord of the worlds.',
    ),
    2: SurahOpeningPreview(
      arabic:
          'الم ۝ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
      english:
          'Alif, Lam, Meem. This is the Book about which there is no doubt, a guidance for those conscious of Allah.',
    ),
    3: SurahOpeningPreview(
      arabic: 'الم ۝ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
      english:
          'Alif, Lam, Meem. Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence.',
    ),
    4: SurahOpeningPreview(
      arabic:
          'يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ',
      english:
          'O mankind, fear your Lord, who created you from one soul and created from it its mate.',
    ),
    5: SurahOpeningPreview(
      arabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا أَوْفُوا بِالْعُقُودِ',
      english: 'O you who have believed, fulfill all contracts.',
    ),
    6: SurahOpeningPreview(
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي خَلَقَ السَّمَاوَاتِ وَالْأَرْضَ وَجَعَلَ الظُّلُمَاتِ وَالنُّورَ',
      english:
          'All praise is due to Allah, who created the heavens and the earth and made the darkness and the light.',
    ),
    7: SurahOpeningPreview(
      arabic:
          'المص ۝ كِتَابٌ أُنزِلَ إِلَيْكَ فَلَا يَكُن فِي صَدْرِكَ حَرَجٌ مِّنْهُ',
      english:
          'Alif, Lam, Meem, Sad. A Book revealed to you — so let there not be in your breast any distress therefrom.',
    ),
    8: SurahOpeningPreview(
      arabic:
          'يَسْأَلُونَكَ عَنِ الْأَنفَالِ ۖ قُلِ الْأَنفَالُ لِلَّهِ وَالرَّسُولِ',
      english:
          "They ask you about the bounties of war. Say, 'The bounties belong to Allah and the Messenger.'",
    ),
    9: SurahOpeningPreview(
      arabic:
          'بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ إِلَى الَّذِينَ عَاهَدتُّم مِّنَ الْمُشْرِكِينَ',
      english:
          'A declaration of disassociation from Allah and His Messenger to those with whom you had made a treaty.',
    ),
    10: SurahOpeningPreview(
      arabic: 'الر ۚ تِلْكَ آيَاتُ الْكِتَابِ الْحَكِيمِ',
      english: 'Alif, Lam, Ra. These are the verses of the wise Book.',
    ),
  };

  /// Prefers non-empty verse data from [dbVerse] when available; falls back to
  /// curated Surahs 1–10 previews, then Bismillah + Surah translation title.
  static SurahOpeningPreview resolve(int sura, {VerseWithTranslations? dbVerse}) {
    final curated = _curated[sura];
    final dbArabic = dbVerse?.arabicText.trim() ?? '';
    final dbEnglish = dbVerse?.translations.isNotEmpty == true
        ? dbVerse!.translations.first.text.text.trim()
        : '';

    final arabic = dbArabic.isNotEmpty
        ? dbArabic
        : (curated?.arabic ?? _bismillah);
    final english = dbEnglish.isNotEmpty
        ? dbEnglish
        : (curated?.english ?? QuranDisplayData.getSuraTranslation(sura));

    return SurahOpeningPreview(arabic: arabic, english: english);
  }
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

/// Emerald-to-teal diagonal gradient Continue Reading hero card with pulsing
/// badge, M3E SplitButton (Resume + Recent Pages dropdown), and progress bar.
class ContinueReadingHeroCard extends StatefulWidget {
  const ContinueReadingHeroCard({
    super.key,
    required this.palette,
    required this.info,
    required this.activePage,
    required this.recentPages,
    required this.isWide,
    required this.onResume,
    required this.onSelectRecentPage,
  });

  final QuranReaderPalette palette;
  final QuranInfo info;
  final int activePage;
  final List<int> recentPages;
  final bool isWide;
  final VoidCallback onResume;
  final ValueChanged<int> onSelectRecentPage;

  @override
  State<ContinueReadingHeroCard> createState() =>
      _ContinueReadingHeroCardState();
}

class _ContinueReadingHeroCardState extends State<ContinueReadingHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _animationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.35,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable = MediaQuery.disableAnimationsOf(context);
    _animationsEnabled = !disable;
    if (_animationsEnabled) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final info = widget.info;
    final safePage = info.isValidPage(widget.activePage)
        ? widget.activePage
        : info.firstPage;
    final bounds = info.getPageBounds(safePage);
    final suraNum = info.getSuraOnPage(safePage);
    final juzNum = info.getJuzForDisplayFromPage(safePage);
    final totalAyahs = math.max(1, info.getNumberOfAyahs(suraNum));
    final endAyahInSura = bounds[0] == bounds[2] ? bounds[3] : totalAyahs;
    final progressPct = ((endAyahInSura / totalAyahs) * 100)
        .round()
        .clamp(1, 100);
    final progressFraction = progressPct / 100.0;

    final headerTitle = QuranDisplayData.getSuraName(
      suraNum,
      wantPrefix: true,
      useArabicNames: useArabic,
    );
    final ayahLabel = bounds[0] == bounds[2]
        ? (bounds[1] == bounds[3]
              ? l10n.singleAyahLabel(bounds[1])
              : l10n.ayahRangeLabel(bounds[1], bounds[3]))
        : l10n.ayahRangeLabel(bounds[1], totalAyahs);
    final detailLine =
        '${l10n.pageNumber(safePage)} • $ayahLabel • ${l10n.juzNumber(juzNum)}';
    final pad = widget.isWide ? 24.0 : 20.0;

    final splitOptions = [
      for (final p in widget.recentPages)
        SplitMenuOption(
          key: ValueKey('hero_recent_page_$p'),
          label: QuranDisplayData.getSuraName(
            info.getSuraOnPage(p),
            useArabicNames: useArabic,
          ),
          trailing: l10n.pageNumber(p),
          selected: p == safePage,
          onSelected: () => widget.onSelectRecentPage(p),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF064E3B),
            Color(0xFF047857),
            Color(0xFF0D9488),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E064E3B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -52,
              top: -52,
              child: IgnorePointer(
                child: Container(
                  width: 176,
                  height: 176,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x3D6EE7B7), Color(0x006EE7B7)],
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 36,
              bottom: -64,
              child: IgnorePointer(
                child: Container(
                  width: 156,
                  height: 156,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x335EEAD4), Color(0x005EEAD4)],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pulsing "Continue Reading" pill badge
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x26FFFFFF),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FadeTransition(
                            opacity: _pulseController,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6EE7B7),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              useArabic
                                  ? l10n.continueReading
                                  : l10n.continueReading.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: useArabic ? 0 : 0.85,
                                color: const Color(0xFFD1FAE5),
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: widget.isWide ? 440 : 320,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              headerTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: useArabic
                                    ? QuranTheme.arabicUiFontFamily
                                    : QuranTheme.displayFontFamily,
                                fontFamilyFallback: useArabic
                                    ? const [QuranTheme.arabicFontFamily]
                                    : QuranTheme.displayFontFallback,
                                fontSize: widget.isWide ? 28 : 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: useArabic ? 0 : -0.4,
                                color: Colors.white,
                                height: useArabic ? 1.3 : 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              detailLine,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                                fontSize: widget.isWide ? 13 : 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xD9D1FAE5),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SplitButton(
                        primaryKey: const ValueKey('home_continue_reading_card'),
                        triggerKey: const ValueKey('home_recent_pages_dropdown'),
                        menuKey: const ValueKey('home_recent_pages_menu'),
                        primaryLabel: l10n.resume,
                        primaryIcon: Icons.play_arrow_rounded,
                        dropdownTooltip: l10n.recentPagesTooltip,
                        onPrimaryTap: widget.onResume,
                        options: splitOptions,
                        palette: widget.palette,
                        primaryBackgroundColor: Colors.white,
                        primaryForegroundColor: const Color(0xFF064E3B),
                        triggerBackgroundColor: const Color(0xEBFFFFFF),
                        triggerForegroundColor: const Color(0xFF064E3B),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Rounded linear reading progress bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.pageNumber(safePage),
                            style: TextStyle(
                              fontFamily: QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xCCD1FAE5),
                            ),
                          ),
                          Text(
                            l10n.percentComplete(progressPct),
                            style: TextStyle(
                              fontFamily: QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xCCD1FAE5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0x33000000),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AnimatedContainer(
                                duration: M3EMotion.durationFor(
                                  context,
                                  const Duration(milliseconds: 350),
                                ),
                                curve: Curves.easeOutCubic,
                                width: math.max(
                                  6.0,
                                  constraints.maxWidth * progressFraction,
                                ),
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFA7F3D0),
                                      Colors.white,
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Material 3 Expressive connected tab switcher for `Surahs`, `Juz'`, and `Bookmarks`.
class HomeSegmentedTabs extends StatelessWidget {
  const HomeSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    required this.palette,
    required this.isDarkUi,
    this.expand = true,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final bool expand;

  static const List<Key> _tabKeys = [
    ValueKey('home_tab_surahs'),
    ValueKey('home_tab_juz'),
    ValueKey('home_tab_saved'),
  ];

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLocale;
    return Semantics(
      container: true,
      label: 'Quran Navigation',
      child: ConnectedButtonGroup(
        palette: palette,
        variant: ConnectedButtonVariant.surface,
        expand: expand,
        items: [
          for (var i = 0; i < labels.length; i++)
            ConnectedButtonItem(
              key: i < _tabKeys.length ? _tabKeys[i] : null,
              label: labels[i],
              active: i == selectedIndex,
              minHeight: 42.0,
              fontSize: 13.0,
              isArabicLabel: isArabic,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

/// Connected revelation filter chips (`All`, `Makki`, `Madani`) shown on the Surahs tab.
class RevelationFilterPills extends StatelessWidget {
  const RevelationFilterPills({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.palette,
    required this.isDarkUi,
  });

  final SurahRevelationFilter selected;
  final ValueChanged<SurahRevelationFilter> onSelected;
  final QuranReaderPalette palette;
  final bool isDarkUi;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isArabic = context.isArabicLocale;
    final options = [
      (
        SurahRevelationFilter.all,
        l10n.filterAll,
        const ValueKey('home_filter_all'),
      ),
      (
        SurahRevelationFilter.makki,
        l10n.makki,
        const ValueKey('home_filter_makki'),
      ),
      (
        SurahRevelationFilter.madani,
        l10n.madani,
        const ValueKey('home_filter_madani'),
      ),
    ];

    return ConnectedButtonGroup(
      palette: palette,
      variant: ConnectedButtonVariant.surface,
      expand: false,
      items: [
        for (final (filter, label, key) in options)
          ConnectedButtonItem(
            key: key,
            label: label,
            active: selected == filter,
            minHeight: 40.0,
            fontSize: 12.0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            isArabicLabel: isArabic,
            activeBackgroundColor: isDarkUi
                ? const Color(0x4010B981)
                : const Color(0xFF0F172A),
            activeForegroundColor: isDarkUi
                ? const Color(0xFF6EE7B7)
                : Colors.white,
            onTap: () => onSelected(filter),
          ),
      ],
    );
  }
}

/// M3E segmented Surah row with scalloped Cookie-8 [M3ShapeBadge], bold
/// `Outfit` English title, RTL `IBM Plex Sans Arabic` name, page label, and
/// bookmark toggle.
class SurahBentoCard extends StatelessWidget {
  const SurahBentoCard({
    super.key,
    required this.palette,
    required this.isDarkUi,
    required this.info,
    required this.sura,
    required this.isCurrent,
    required this.isBookmarked,
    required this.useArabic,
    required this.onTap,
    required this.onToggleBookmark,
    this.onLongPress,
    this.index = 0,
    this.total = 1,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final QuranInfo info;
  final int sura;
  final bool isCurrent;
  final bool isBookmarked;
  final bool useArabic;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onLongPress;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = info.getPageNumberForSura(sura);
    final ayahs = info.getNumberOfAyahs(sura);
    final typeLabel = info.isMakki(sura) ? l10n.makki : l10n.madani;
    final badgeText = useArabic
        ? QuranDisplayData.toArabicNumber(sura)
        : sura.toString().padLeft(2, '0');

    return SegmentedListItem(
      index: index,
      total: total,
      isActive: isCurrent,
      palette: palette,
      tapKey: ValueKey('surah_card_$sura'),
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          M3ShapeBadge(
            label: badgeText,
            active: isCurrent,
            isDarkUi: isDarkUi,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  QuranDisplayData.getSuraName(
                    sura,
                    useArabicNames: useArabic,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: useArabic
                        ? QuranTheme.arabicUiFontFamily
                        : QuranTheme.displayFontFamily,
                    fontFamilyFallback: useArabic
                        ? const [QuranTheme.arabicFontFamily]
                        : QuranTheme.displayFontFallback,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: useArabic ? 0 : -0.2,
                    color: palette.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$typeLabel • ${l10n.ayahCount(ayahs)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.textMuted,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                QuranDisplayData.getSuraArabicName(sura),
                textDirection: TextDirection.rtl,
                maxLines: 1,
                style: QuranTheme.arabicUiStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.pageNumber(page),
                maxLines: 1,
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: palette.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: isBookmarked ? l10n.bookmarkedLabel : l10n.bookmarkAyah,
            child: Material(
              color: isBookmarked
                  ? const Color(0x2610B981)
                  : Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('surah_bookmark_$sura'),
                customBorder: const CircleBorder(),
                onTap: onToggleBookmark,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: isBookmarked
                        ? (isDarkUi
                              ? const Color(0xFF34D399)
                              : const Color(0xFF059669))
                        : palette.textMuted.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded empty-state card used for Surahs search misses and empty Saved tab.
class HomeEmptyStateCard extends StatelessWidget {
  const HomeEmptyStateCard({
    super.key,
    required this.palette,
    required this.title,
    required this.subtitle,
    this.icon,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final QuranReaderPalette palette;
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 28, color: palette.textMuted),
            const SizedBox(height: 10),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: QuranTheme.displayFontFamily,
              fontFamilyFallback: QuranTheme.displayFontFallback,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: QuranTheme.uiFontFamily,
              fontFamilyFallback: QuranTheme.uiFontFallback,
              fontSize: 12.5,
              color: palette.textMuted,
            ),
          ),
          if (primaryLabel != null && onPrimary != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                Material(
                  color: const Color(0xFF059669),
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onPrimary,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      child: Text(
                        primaryLabel!,
                        style: TextStyle(
                          fontFamily: QuranTheme.displayFontFamily,
                          fontFamilyFallback: QuranTheme.displayFontFallback,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                if (secondaryLabel != null && onSecondary != null)
                  OutlinedButton(
                    onPressed: onSecondary,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.textSecondary,
                      side: BorderSide(color: palette.border),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                    ),
                    child: Text(
                      secondaryLabel!,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Sleek modal bottom sheet Reader Preview showing the Surah opening verse,
/// live Bookmark toggle, `Listen to Recitation`, and `Open Reader` actions.
Future<void> showSurahReaderPreviewSheet({
  required BuildContext context,
  required QuranReaderPalette palette,
  required bool isDarkUi,
  required QuranInfo info,
  required BookmarksStore bookmarksStore,
  required int sura,
  required int page,
  required SurahOpeningPreview preview,
  required VoidCallback onToggleBookmark,
  required VoidCallback onListen,
  required VoidCallback onOpenFullReader,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x80020617),
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      final useArabic = sheetContext.isArabicLocale;
      final surahName = QuranDisplayData.getSuraName(
        sura,
        useArabicNames: useArabic,
      );
      final arabicName = QuranDisplayData.getSuraArabicName(sura);
      final typeLabel = info.isMakki(sura) ? l10n.makki : l10n.madani;
      final accentText = isDarkUi
          ? const Color(0xFF6EE7B7)
          : const Color(0xFF047857);

      return Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Container(
            key: const ValueKey('surah_preview_sheet'),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(color: palette.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 32,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    // Top meta pills + close button
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x2610B981),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.surahNumberBadge(sura),
                            style: TextStyle(
                              fontFamily: QuranTheme.displayFontFamily,
                              fontFamilyFallback:
                                  QuranTheme.displayFontFallback,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: accentText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${l10n.pageNumber(page)} • $typeLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: palette.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: palette.subtleSurface,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const ValueKey('preview_sheet_close'),
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(sheetContext).pop(),
                            child: SizedBox(
                              width: 34,
                              height: 34,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Surah heading + Arabic title
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            surahName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: useArabic
                                  ? QuranTheme.arabicUiFontFamily
                                  : QuranTheme.displayFontFamily,
                              fontFamilyFallback: useArabic
                                  ? const [QuranTheme.arabicFontFamily]
                                  : QuranTheme.displayFontFallback,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: useArabic ? 0 : -0.4,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          arabicName,
                          textDirection: TextDirection.rtl,
                          style: QuranTheme.arabicUiStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: isDarkUi
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: palette.subtleDivider),
                    const SizedBox(height: 16),
                    // Opening verse preview container
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.subtleSurface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            preview.arabic,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: QuranTheme.arabicUiStyle(
                              fontSize: 22,
                              height: 2.0,
                              fontWeight: FontWeight.w500,
                              color: palette.textPrimary,
                            ),
                          ),
                          if (preview.english.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              preview.english,
                              style: TextStyle(
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                                fontSize: 13.5,
                                height: 1.6,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Bookmark toggle + Listen to Recitation
                    Row(
                      children: [
                        ListenableBuilder(
                          listenable: bookmarksStore,
                          builder: (context, _) {
                            final saved = bookmarksStore.bookmarks.any(
                              (b) => b.sura == sura,
                            );
                            return OutlinedButton.icon(
                              key: const ValueKey('preview_sheet_bookmark'),
                              onPressed: onToggleBookmark,
                              icon: Icon(
                                saved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 17,
                                color: const Color(0xFF10B981),
                              ),
                              label: Text(
                                saved
                                    ? l10n.bookmarkedLabel
                                    : l10n.bookmarkAyah,
                                style: TextStyle(
                                  fontFamily: QuranTheme.uiFontFamily,
                                  fontFamilyFallback: QuranTheme.uiFontFallback,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: palette.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('preview_sheet_listen'),
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              onListen();
                            },
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: Text(
                              l10n.listenToRecitation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: QuranTheme.displayFontFamily,
                                fontFamilyFallback:
                                    QuranTheme.displayFontFallback,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Secondary full reader navigation button
                    TextButton.icon(
                      key: const ValueKey('preview_sheet_open_reader'),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        onOpenFullReader();
                      },
                      icon: Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: accentText,
                      ),
                      label: Text(
                        l10n.openFullReader,
                        style: TextStyle(
                          fontFamily: QuranTheme.displayFontFamily,
                          fontFamilyFallback: QuranTheme.displayFontFallback,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: accentText,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Pure-Dart Surah filtering helper supporting diacritic-stripped Latin,
/// Arabic names, Surah numbers, page numbers (Western and Arabic-Indic digits),
/// and Makki / Madani revelation filtering.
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

  static List<int> filterSurahs(
    QuranInfo info,
    String query, {
    SurahRevelationFilter revelationFilter = SurahRevelationFilter.all,
  }) {
    final raw = query.trim();
    final qLower = raw.toLowerCase();
    final qDigits = normalizeDigits(raw);
    final qLatinNorm = normalizeLatin(raw);
    final qArabicNorm = QuranDisplayData.normalizeArabicForSearch(raw);

    final matches = <int>[];
    for (var sura = 1; sura <= QuranConstants.numberOfSuras; sura++) {
      if (revelationFilter == SurahRevelationFilter.makki &&
          !info.isMakki(sura)) {
        continue;
      }
      if (revelationFilter == SurahRevelationFilter.madani &&
          info.isMakki(sura)) {
        continue;
      }

      if (raw.isEmpty) {
        matches.add(sura);
        continue;
      }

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
