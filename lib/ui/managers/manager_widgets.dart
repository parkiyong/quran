import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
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
                        _ManagerTopBarActions(
                          palette: palette,
                          isDarkUi: isDarkUi,
                          onRefresh: onRefresh,
                          isRefreshing: isRefreshing,
                          refreshButtonKey: refreshButtonKey,
                          themeToggleKey: themeToggleKey,
                          onToggleUiTheme: onToggleUiTheme,
                          refreshTooltip: l10n.refreshCatalog,
                          themeTooltip: l10n.toggleUiThemeTooltip,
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

class _ManagerTopBarActions extends StatefulWidget {
  const _ManagerTopBarActions({
    required this.palette,
    required this.isDarkUi,
    required this.onToggleUiTheme,
    required this.refreshTooltip,
    required this.themeTooltip,
    this.onRefresh,
    this.isRefreshing = false,
    this.refreshButtonKey,
    this.themeToggleKey,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final Key? refreshButtonKey;
  final Key? themeToggleKey;
  final VoidCallback onToggleUiTheme;
  final String refreshTooltip;
  final String themeTooltip;

  @override
  State<_ManagerTopBarActions> createState() => _ManagerTopBarActionsState();
}

class _ManagerTopBarActionsState extends State<_ManagerTopBarActions> {
  double _turns = 0;

  @override
  void didUpdateWidget(covariant _ManagerTopBarActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !oldWidget.isRefreshing) {
      _turns += 1;
    }
  }

  void _handleRefresh() {
    setState(() => _turns += 1);
    widget.onRefresh?.call();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = widget.isDarkUi
        ? const Color(0xFFFCD34D)
        : widget.palette.textSecondary;
    final themeIcon = widget.isDarkUi
        ? Icons.light_mode_rounded
        : Icons.dark_mode_rounded;

    if (widget.onRefresh == null) {
      return Tooltip(
        message: widget.themeTooltip,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.palette.connectedTonalBg,
            shape: BoxShape.circle,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              key: widget.themeToggleKey,
              onTap: widget.onToggleUiTheme,
              customBorder: const CircleBorder(),
              hoverColor: widget.palette.subtleSurface,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(themeIcon, size: 18, color: themeColor),
              ),
            ),
          ),
        ),
      );
    }

    return ConnectedButtonGroup(
      variant: ConnectedButtonVariant.tonal,
      palette: widget.palette,
      items: [
        ConnectedButtonItem(
          key: widget.refreshButtonKey,
          tooltip: widget.refreshTooltip,
          width: 40,
          minHeight: 40,
          onTap: _handleRefresh,
          child: AnimatedRotation(
            turns: _turns,
            duration: M3EMotion.durationFor(
              context,
              const Duration(milliseconds: 500),
            ),
            curve: Curves.easeOutCubic,
            child: Icon(
              Icons.refresh_rounded,
              size: 18,
              color: widget.palette.textSecondary,
            ),
          ),
        ),
        ConnectedButtonItem(
          key: widget.themeToggleKey,
          tooltip: widget.themeTooltip,
          icon: themeIcon,
          iconSize: 18,
          width: 40,
          minHeight: 40,
          inactiveForegroundColor: themeColor,
          onTap: widget.onToggleUiTheme,
        ),
      ],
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
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: palette.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: palette.accent, width: 1.5),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: palette.border),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        ConnectedButtonGroup(
          scrollable: true,
          variant: ConnectedButtonVariant.surface,
          palette: palette,
          items: [
            for (final filter in filters)
              ConnectedButtonItem(
                key: ValueKey('${chipKeyPrefix}_${filter.id}'),
                label: filter.label,
                active: selectedFilterId == filter.id,
                minHeight: 40,
                onTap: () => onFilterSelected(filter.id),
              ),
          ],
        ),
      ],
    );
  }
}

/// Shared reusable list-item card used by both Audio Manager and Translation Manager.
class ManagerListCard extends StatelessWidget {
  const ManagerListCard({
    super.key,
    this.index = 0,
    this.total = 1,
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

  final int index;
  final int total;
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

    return SegmentedListItem(
      index: index,
      total: total,
      isActive: isDownloaded,
      palette: palette,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left scalloped Cookie-8 badge
              M3ShapeBadge(
                key: badgeKey,
                label: badge,
                active: isDownloaded,
                isDarkUi: isDarkUi,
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
            const SizedBox(height: 10),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Builds a lazily virtualized unified single-column segmented card sliver
/// separated by uniform `2dp` gaps across both mobile and tablet viewports.
Widget buildManagerResponsiveCardSliver({
  required BuildContext context,
  required int itemCount,
  required IndexedWidgetBuilder itemBuilder,
}) {
  return SliverList.builder(
    itemCount: itemCount,
    itemBuilder: (context, index) => Padding(
      padding: EdgeInsets.only(
        bottom: index == itemCount - 1 ? 0 : M3EShapes.groupGap,
      ),
      child: itemBuilder(context, index),
    ),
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
