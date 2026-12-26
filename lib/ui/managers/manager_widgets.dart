import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../l10n_ext.dart';
import '../reader/reader_widgets.dart';
import '../theme/quran_theme.dart';

/// Download lifecycle state shared by Audio Manager and Translation Manager items.
enum ManagerItemStatus { notDownloaded, downloading, downloaded }

/// Filter pill definition rendered inside [ManagerSearchFilterStrip].
@immutable
class ManagerFilterOption {
  const ManagerFilterOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// Shared page shell for Audio Manager and Translation Manager screens.
///
/// Mirrors the sticky frosted top bar, ambient emerald top aura, responsive
/// `max-w-3xl` content column, and floating toast pill design system.
class ManagerScaffold extends StatelessWidget {
  const ManagerScaffold({
    super.key,
    required this.palette,
    required this.isDarkUi,
    required this.title,
    required this.onBack,
    required this.onToggleUiTheme,
    required this.slivers,
    this.onRefresh,
    this.isRefreshing = false,
    this.backButtonKey,
    this.refreshButtonKey,
    this.themeToggleKey,
    this.toastMessage,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final String title;
  final VoidCallback onBack;
  final VoidCallback onToggleUiTheme;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final Key? backButtonKey;
  final Key? refreshButtonKey;
  final Key? themeToggleKey;
  final List<Widget> slivers;
  final String? toastMessage;

  static const double _maxOuterWidth = 768.0;
  static const double topBarHeight = 64.0;

  /// Computes horizontal padding matching Tailwind `max-w-3xl mx-auto px-4 sm:px-6`.
  static double horizontalInsetForWidth(double screenWidth) {
    final hPad = screenWidth >= 640 ? 24.0 : 16.0;
    final contentMaxWidth = _maxOuterWidth - 2 * hPad;
    return math.max(hPad, (screenWidth - contentMaxWidth) / 2);
  }

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.paddingOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalInset = horizontalInsetForWidth(screenWidth);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Stack(
        children: [
          // Top ambient emerald radial glow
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
          // Main scrollable content column
          Positioned.fill(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(height: mediaPadding.top + topBarHeight + 20),
                ),
                for (final sliver in slivers)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                    sliver: sliver,
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(height: mediaPadding.bottom + 48),
                ),
              ],
            ),
          ),
          // Sticky frosted top app bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ManagerTopBar(
              title: title,
              palette: palette,
              isDarkUi: isDarkUi,
              onBack: onBack,
              onToggleUiTheme: onToggleUiTheme,
              onRefresh: onRefresh,
              isRefreshing: isRefreshing,
              backButtonKey: backButtonKey,
              refreshButtonKey: refreshButtonKey,
              themeToggleKey: themeToggleKey,
            ),
          ),
          // Floating pill toast
          if (toastMessage != null)
            Positioned(
              bottom: mediaPadding.bottom + 20,
              left: 16,
              right: 16,
              child: Center(
                child: ReaderFloatingToast(
                  message: toastMessage!,
                  palette: palette,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sticky frosted top app bar with circular back button, bold `Outfit` title,
/// and right pill cluster holding optional Refresh and Light/Dark toggle buttons.
class ManagerTopBar extends StatelessWidget {
  const ManagerTopBar({
    super.key,
    required this.title,
    required this.palette,
    required this.isDarkUi,
    required this.onBack,
    required this.onToggleUiTheme,
    this.onRefresh,
    this.isRefreshing = false,
    this.backButtonKey,
    this.refreshButtonKey,
    this.themeToggleKey,
  });

  final String title;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final VoidCallback onBack;
  final VoidCallback onToggleUiTheme;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final Key? backButtonKey;
  final Key? refreshButtonKey;
  final Key? themeToggleKey;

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
                constraints: const BoxConstraints(
                  maxWidth: ManagerScaffold._maxOuterWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: SizedBox(
                    height: ManagerScaffold.topBarHeight,
                    child: Row(
                      children: [
                        _CircularBackButton(
                          key: backButtonKey,
                          tooltip: l10n.back,
                          palette: palette,
                          onPressed: onBack,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title,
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
                        Container(
                          padding: const EdgeInsets.all(2),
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
                              if (onRefresh != null)
                                _RefreshIconButton(
                                  buttonKey: refreshButtonKey,
                                  tooltip: l10n.refreshCatalog,
                                  isRefreshing: isRefreshing,
                                  color: palette.textSecondary,
                                  hoverColor: palette.subtleSurface,
                                  onPressed: onRefresh!,
                                ),
                              Tooltip(
                                message: l10n.toggleUiThemeTooltip,
                                child: Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    key: themeToggleKey,
                                    onTap: onToggleUiTheme,
                                    customBorder: const CircleBorder(),
                                    hoverColor: palette.subtleSurface,
                                    child: SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: Icon(
                                        isDarkUi
                                            ? Icons.light_mode_rounded
                                            : Icons.dark_mode_rounded,
                                        size: 18,
                                        color: isDarkUi
                                            ? const Color(0xFFFCD34D)
                                            : palette.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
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
            hoverColor: palette.subtleSurface,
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

class _RefreshIconButton extends StatefulWidget {
  const _RefreshIconButton({
    required this.tooltip,
    required this.isRefreshing,
    required this.color,
    required this.hoverColor,
    required this.onPressed,
    this.buttonKey,
  });

  final Key? buttonKey;
  final String tooltip;
  final bool isRefreshing;
  final Color color;
  final Color hoverColor;
  final VoidCallback onPressed;

  @override
  State<_RefreshIconButton> createState() => _RefreshIconButtonState();
}

class _RefreshIconButtonState extends State<_RefreshIconButton> {
  double _turns = 0;

  @override
  void didUpdateWidget(covariant _RefreshIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !oldWidget.isRefreshing) {
      _turns += 1;
    }
  }

  void _handleTap() {
    setState(() => _turns += 1);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          key: widget.buttonKey,
          onTap: _handleTap,
          customBorder: const CircleBorder(),
          hoverColor: widget.hoverColor,
          child: SizedBox(
            width: 40,
            height: 40,
            child: AnimatedRotation(
              turns: _turns,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              child: Icon(
                Icons.refresh_rounded,
                size: 18,
                color: widget.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emerald-to-teal aurora hero bento summary card shared across both managers.
class ManagerAuroraSummaryCard extends StatelessWidget {
  const ManagerAuroraSummaryCard({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCtaTap,
    this.ctaHighlighted = false,
    this.ctaKey,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final Widget subtitle;
  final String ctaLabel;
  final VoidCallback onCtaTap;
  final bool ctaHighlighted;
  final Key? ctaKey;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;
    final isArabic = context.isArabicLocale;

    final infoRow = Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x1AFFFFFF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x26FFFFFF)),
          ),
          child: Icon(icon, size: 22, color: const Color(0xFFA7F3D0)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isArabic ? eyebrow : eyebrow.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: isArabic ? 0 : 0.8,
                  color: const Color(0xCCA7F3D0),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: isWide ? 20 : 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: isArabic ? 0 : -0.3,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              subtitle,
            ],
          ),
        ),
      ],
    );

    final ctaButton = Material(
      color: ctaHighlighted ? const Color(0xFFA7F3D0) : Colors.white,
      borderRadius: BorderRadius.circular(999),
      elevation: ctaHighlighted ? 0 : 2,
      shadowColor: const Color(0x33000000),
      child: InkWell(
        key: ctaKey,
        onTap: onCtaTap,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: Text(
                ctaLabel,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ctaHighlighted
                      ? const Color(0xFF022C22)
                      : const Color(0xFF064E3B),
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(20),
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
            color: Color(0x26064E3B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: infoRow),
                const SizedBox(width: 16),
                ctaButton,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                infoRow,
                const SizedBox(height: 14),
                ctaButton,
              ],
            ),
    );
  }
}

/// Unified `rounded-2xl` search input paired with scrollable filter pills.
class ManagerSearchFilterStrip extends StatelessWidget {
  const ManagerSearchFilterStrip({
    super.key,
    required this.controller,
    required this.hintText,
    required this.filters,
    required this.selectedFilterId,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onFilterSelected,
    required this.palette,
    required this.isDarkUi,
    required this.chipKeyPrefix,
    this.searchFieldKey,
    this.clearButtonKey,
  });

  final TextEditingController controller;
  final String hintText;
  final List<ManagerFilterOption> filters;
  final String selectedFilterId;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<String> onFilterSelected;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final String chipKeyPrefix;
  final Key? searchFieldKey;
  final Key? clearButtonKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            return TextField(
              key: searchFieldKey,
              controller: controller,
              onChanged: onQueryChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 14,
                color: palette.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 14,
                  color: palette.textMuted,
                ),
                filled: true,
                fillColor: palette.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: palette.textMuted,
                ),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        key: clearButtonKey,
                        tooltip: l10n.close,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: palette.textMuted,
                        ),
                        onPressed: onClearQuery,
                      ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.accent, width: 1.5),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.border),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < filters.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                _FilterPill(
                  key: ValueKey('${chipKeyPrefix}_${filters[i].id}'),
                  label: filters[i].label,
                  selected: selectedFilterId == filters[i].id,
                  palette: palette,
                  isDarkUi: isDarkUi,
                  onTap: () => onFilterSelected(filters[i].id),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.isDarkUi,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? (isDarkUi ? const Color(0xFF10B981) : const Color(0xFF0F172A))
        : palette.surface;
    final fgColor = selected
        ? (isDarkUi ? const Color(0xFF020617) : Colors.white)
        : palette.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          hoverColor: palette.subtleSurface,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Center(
              widthFactor: 1.0,
              heightFactor: 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(999),
                  border: selected ? null : Border.all(color: palette.border),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: palette.cardShadow,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                    height: 1.0,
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

/// Shared reusable list-item card used by both Audio Manager and Translation Manager.
class ManagerListCard extends StatelessWidget {
  const ManagerListCard({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    this.isArabicSubtitle = false,
    this.metaChip,
    required this.status,
    this.progress,
    this.showActiveToggle = false,
    this.isActive = false,
    required this.palette,
    required this.isDarkUi,
    this.onDownload,
    this.onDelete,
    this.onToggleActive,
    this.footer,
    this.badgeKey,
    this.downloadButtonKey,
    this.deleteButtonKey,
    this.activeToggleKey,
    this.progressKey,
    this.savedPillKey,
  });

  final String badge;
  final String title;
  final String subtitle;
  final bool isArabicSubtitle;
  final String? metaChip;
  final ManagerItemStatus status;
  final double? progress;
  final bool showActiveToggle;
  final bool isActive;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleActive;
  final Widget? footer;
  final Key? badgeKey;
  final Key? downloadButtonKey;
  final Key? deleteButtonKey;
  final Key? activeToggleKey;
  final Key? progressKey;
  final Key? savedPillKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDownloaded = status == ManagerItemStatus.downloaded;
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    final cardBg = isDownloaded
        ? (isDarkUi ? const Color(0x0F10B981) : const Color(0x66ECFDF5))
        : palette.surface;
    final cardBorder = isDownloaded
        ? (isDarkUi ? const Color(0x4D10B981) : const Color(0x5910B981))
        : palette.border;

    final badgeBg = isDownloaded
        ? palette.accent
        : (isDarkUi ? const Color(0x0FFFFFFF) : const Color(0xFFF1F5F9));
    final badgeFg = isDownloaded
        ? Colors.white
        : (isDarkUi ? const Color(0xFFE2E8F0) : const Color(0xFF334155));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left squircle badge
                AnimatedContainer(
                  key: badgeKey,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDownloaded
                        ? const [
                            BoxShadow(
                              color: Color(0x4010B981),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      badge,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: badgeFg,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Middle title & subtitle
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
                          fontWeight: FontWeight.w700,
                          letterSpacing: context.isArabicLocale ? 0 : -0.2,
                          color: palette.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isArabicSubtitle)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            subtitle,
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: QuranTheme.arabicUiStyle(
                              fontSize: 14,
                              height: 1.25,
                              fontWeight: FontWeight.w500,
                              color: palette.textMuted,
                            ),
                          ),
                        )
                      else
                        Text(
                          subtitle,
                          maxLines: 1,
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
                  ),
                ),
                const SizedBox(width: 10),
                // Right 3-state action area
                switch (status) {
                  ManagerItemStatus.notDownloaded => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isWide && metaChip != null && metaChip!.isNotEmpty) ...[
                        Text(
                          metaChip!,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: QuranTheme.uiFontFamily,
                            fontFamilyFallback: QuranTheme.uiFontFallback,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: palette.textMuted,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Semantics(
                        button: true,
                        label: '${l10n.download} $title',
                        child: Tooltip(
                          message: l10n.download,
                          child: Material(
                            color: isDarkUi
                                ? const Color(0x12FFFFFF)
                                : const Color(0xFFF1F5F9),
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: downloadButtonKey,
                              onTap: onDownload,
                              customBorder: const CircleBorder(),
                              hoverColor: palette.accent,
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.download_rounded,
                                  size: 18,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ManagerItemStatus.downloading => Container(
                    key: progressKey,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x1A10B981),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 44,
                          height: 6,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress?.clamp(0.0, 1.0),
                              backgroundColor: const Color(0x3310B981),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          progress != null
                              ? '${(progress!.clamp(0.0, 1.0) * 100).round()}%'
                              : '…',
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDarkUi
                                ? const Color(0xFF34D399)
                                : const Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ManagerItemStatus.downloaded => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showActiveToggle)
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            key: activeToggleKey,
                            onTap: onToggleActive,
                            borderRadius: BorderRadius.circular(999),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 40),
                              child: Center(
                                widthFactor: 1.0,
                                heightFactor: 1.0,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? palette.accent
                                        : (isDarkUi
                                              ? const Color(0x1AFFFFFF)
                                              : const Color(0xCCE2E8F0)),
                                    borderRadius: BorderRadius.circular(999),
                                    boxShadow: isActive
                                        ? const [
                                            BoxShadow(
                                              color: Color(0x3310B981),
                                              blurRadius: 6,
                                              offset: Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Text(
                                    isActive ? l10n.active : l10n.enableLabel,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: QuranTheme.displayFontFamily,
                                      fontFamilyFallback:
                                          QuranTheme.displayFontFallback,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isActive
                                          ? Colors.white
                                          : (isDarkUi
                                                ? const Color(0xFFE2E8F0)
                                                : const Color(0xFF334155)),
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          key: savedPillKey,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x2610B981),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: isDarkUi
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF047857),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.savedLabel,
                                style: TextStyle(
                                  fontFamily: QuranTheme.displayFontFamily,
                                  fontFamilyFallback:
                                      QuranTheme.displayFontFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDarkUi
                                      ? const Color(0xFF6EE7B7)
                                      : const Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 4),
                      Semantics(
                        button: true,
                        label: '${l10n.delete} $title',
                        child: Tooltip(
                          message: l10n.delete,
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: deleteButtonKey,
                              onTap: onDelete,
                              customBorder: const CircleBorder(),
                              hoverColor: const Color(0x1AEF4444),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: palette.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                },
              ],
            ),
            if (footer != null) ...[
              const SizedBox(height: 8),
              Divider(height: 1, thickness: 1, color: palette.subtleDivider),
              const SizedBox(height: 6),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Builds a lazily virtualized 1-column (`< 768px`) or 2-column (`>= 768px`)
/// card sliver with uniform `10px` gaps matching `grid-cols-1 md:grid-cols-2 gap-2.5`.
Widget buildManagerResponsiveCardSliver({
  required BuildContext context,
  required int itemCount,
  required IndexedWidgetBuilder itemBuilder,
}) {
  final isTwoColumn = MediaQuery.sizeOf(context).width >= 768;

  if (!isTwoColumn) {
    return SliverList.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: itemBuilder(context, index),
      ),
    );
  }

  final rowCount = (itemCount + 1) ~/ 2;
  return SliverList.builder(
    itemCount: rowCount,
    itemBuilder: (context, rowIndex) {
      final firstIndex = rowIndex * 2;
      final secondIndex = firstIndex + 1;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: itemBuilder(context, firstIndex)),
              const SizedBox(width: 10),
              Expanded(
                child: secondIndex < itemCount
                    ? itemBuilder(context, secondIndex)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Rounded empty-state card with a centered message and emerald filter reset pill.
class ManagerEmptyStateCard extends StatelessWidget {
  const ManagerEmptyStateCard({
    super.key,
    required this.message,
    required this.onReset,
    required this.palette,
    this.resetButtonKey,
  });

  final String message;
  final VoidCallback onReset;
  final QuranReaderPalette palette;
  final Key? resetButtonKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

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
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: QuranTheme.displayFontFamily,
              fontFamilyFallback: QuranTheme.displayFontFallback,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: const Color(0xFF059669),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              key: resetButtonKey,
              onTap: onReset,
              borderRadius: BorderRadius.circular(999),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: Center(
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: Text(
                      l10n.resetFilters,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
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
