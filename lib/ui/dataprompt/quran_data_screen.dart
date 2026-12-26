import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../../data/download/quran_download_manager.dart';
import '../app_scope.dart';
import '../home/home_widgets.dart';
import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
import '../theme/quran_theme.dart';
import 'mushaf_edition_sheet.dart';

enum _PackageStepStatus { idle, queued, active, done }

class QuranDataScreen extends StatefulWidget {
  const QuranDataScreen({
    super.key,
    required this.mushafType,
    required this.onBundleReady,
    this.onOpenMushafSelector,
  });

  final MushafType mushafType;
  final VoidCallback onBundleReady;
  final VoidCallback? onOpenMushafSelector;

  @override
  State<QuranDataScreen> createState() => _QuranDataScreenState();
}

class _QuranDataScreenState extends State<QuranDataScreen> {
  static const Color _emerald = Color(0xFF10B981);
  static const Color _emeraldHoverTextDark = Color(0xFF34D399);
  static const Color _emeraldTextLight = Color(0xFF059669);
  static const Color _ctaForeground = Color(0xFF020617);

  late MushafType _selectedMushaf;

  @override
  void initState() {
    super.initState();
    _selectedMushaf = widget.mushafType;
  }

  @override
  void didUpdateWidget(covariant QuranDataScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mushafType != widget.mushafType &&
        widget.mushafType != _selectedMushaf) {
      _selectedMushaf = widget.mushafType;
    }
  }

  Future<void> _startDownload() async {
    final store = AppScope.of(context).downloadStore;
    await store.downloadMushafBundle(_selectedMushaf);
  }

  Future<void> _openMushafEditionSheet(
    QuranReaderPalette palette,
    bool isDarkUi,
  ) async {
    final deps = AppScope.of(context);
    final selected = await showMushafEditionSheet(
      context,
      selectedMushaf: _selectedMushaf,
      palette: palette,
      isDarkUi: isDarkUi,
    );
    if (selected == null || !mounted) return;
    if (!deps.downloadStore.state.isBusy && selected != _selectedMushaf) {
      deps.downloadStore.reset();
    }
    setState(() => _selectedMushaf = selected);
    deps.settingsStore.setMushafType(selected);
    if (deps.downloadStore.isMushafBundleReady(selected)) {
      widget.onBundleReady();
    }
  }

  String _formatMb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  _PackageStepStatus _stepStatus(
    MushafBundleStep step, {
    required DownloadProgressState progress,
    required bool isBusy,
    required bool isDone,
  }) {
    if (isDone) return _PackageStepStatus.done;
    if (!isBusy) return _PackageStepStatus.idle;
    if (progress.completedSteps.contains(step)) {
      return _PackageStepStatus.done;
    }
    if (progress.activeStep == step) {
      return _PackageStepStatus.active;
    }
    return _PackageStepStatus.queued;
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final downloadStore = deps.downloadStore;
    final settingsStore = deps.settingsStore;
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return ListenableBuilder(
      listenable: Listenable.merge([downloadStore, settingsStore]),
      builder: (context, _) {
        final isDarkUi = switch (settingsStore.settings.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system => Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);
        final progress = downloadStore.state;
        final isBusy = progress.isBusy;
        final isPaused = progress.phase == DownloadPhase.paused;
        final displayMushaf = isBusy && progress.mushafType != null
            ? progress.mushafType!
            : _selectedMushaf;
        final stateForSelected =
            progress.mushafType == null ||
            progress.mushafType == displayMushaf;
        final isDone =
            progress.phase == DownloadPhase.completed && stateForSelected;
        final isError =
            progress.phase == DownloadPhase.error && stateForSelected;

        final provider = PageProviderRegistry.getProvider(displayMushaf);
        final totalMbLabel = provider.estimatedTotalMb.toStringAsFixed(1);
        final emeraldText = isDarkUi
            ? _emeraldHoverTextDark
            : _emeraldTextLight;
        final cardBorderColor = isDarkUi
            ? const Color(0x14FFFFFF)
            : const Color(0xFFE2E8F0);
        final rowIdleBg = isDarkUi
            ? const Color(0x0AFFFFFF)
            : const Color(0xFFF8FAFC);

        final stageLabel = isPaused
            ? l10n.downloadPaused
            : (progress.stageTitle.isNotEmpty
                  ? progress.stageTitle
                  : (progress.phase == DownloadPhase.extracting
                        ? l10n.extracting
                        : l10n.downloading));

        final percentValue = progress.totalBytes > 0
            ? (progress.progressFraction * 100).round()
            : 0;
        final bytesLabel =
            progress.phase == DownloadPhase.verifying && progress.totalBytes > 0
            ? '${progress.stepIndex} / ${progress.totalSteps}'
            : (progress.totalBytes > 0
                  ? '${_formatMb(progress.bytesDownloaded)} / ${_formatMb(progress.totalBytes)}'
                  : '0.0 MB / $totalMbLabel MB');

        final packages = [
          (
            step: MushafBundleStep.images,
            title: l10n.packagePageImages,
            detail:
                '${l10n.mushafPagesCount(provider.dataSource.numberOfPages)} • ${provider.estimatedImagesMb.toStringAsFixed(1)} MB',
          ),
          (
            step: MushafBundleStep.ayahInfo,
            title: l10n.packageAyahCoordinates,
            detail:
                '${l10n.packageAyahCoordinatesDetail} • ${provider.estimatedAyahInfoMb.toStringAsFixed(1)} MB',
          ),
          (
            step: MushafBundleStep.arabicDb,
            title: l10n.packageArabicDatabase,
            detail:
                '${l10n.packageArabicDatabaseDetail} • ${provider.estimatedArabicDbMb.toStringAsFixed(1)} MB',
          ),
        ];

        return Scaffold(
          backgroundColor: palette.canvas,
          body: Stack(
            children: [
              // Ambient centered emerald radial glow
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          isDarkUi
                              ? const Color(0x1F10B981)
                              : const Color(0x1A10B981),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 32).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            key: const ValueKey('download_mushaf_card'),
                            width: double.infinity,
                            padding: EdgeInsets.all(isWide ? 28 : 24),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(color: cardBorderColor),
                              boxShadow: [
                                BoxShadow(
                                  color: isDarkUi
                                      ? const Color(0x99000000)
                                      : const Color(0x1A0F172A),
                                  blurRadius: 36,
                                  offset: const Offset(0, 16),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Scalloped emblem, headline, and edition pill
                                Column(
                                  children: [
                                    _ScallopedDownloadEmblem(
                                      key: const ValueKey('download_emblem'),
                                      isRotating: isBusy && !isPaused && !isDone,
                                      isDone: isDone,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      isDone
                                          ? l10n.mushafReadyTitle
                                          : l10n.downloadMushafTitle,
                                      style: TextStyle(
                                        fontFamily:
                                            QuranTheme.displayFontFamily,
                                        fontFamilyFallback:
                                            QuranTheme.displayFontFallback,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: context.isArabicLocale
                                            ? 0
                                            : -0.4,
                                        color: palette.textPrimary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 10),
                                    _EditionPill(
                                      key: const ValueKey(
                                        'download_edition_pill',
                                      ),
                                      label: displayMushaf.defaultTitle,
                                      showChevron: !isBusy && !isDone,
                                      enabled: !isBusy,
                                      textColor: emeraldText,
                                      onTap: () => _openMushafEditionSheet(
                                        palette,
                                        isDarkUi,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),

                                // 3-item segmented package checklist
                                SegmentedListGroup(
                                  gap: M3EShapes.groupGap,
                                  children: [
                                    for (var i = 0; i < packages.length; i++)
                                      _PackageChecklistRow(
                                        key: ValueKey(
                                          'download_step_${packages[i].step.name}',
                                        ),
                                        index: i,
                                        total: packages.length,
                                        title: packages[i].title,
                                        detail: packages[i].detail,
                                        status: _stepStatus(
                                          packages[i].step,
                                          progress: progress,
                                          isBusy: isBusy,
                                          isDone: isDone,
                                        ),
                                        palette: palette,
                                        idleBg: rowIdleBg,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // State 1: Ready / Error
                                if (!isBusy && !isDone) ...[
                                  if (isError) ...[
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        progress.errorMessage ??
                                            l10n.downloadFailed,
                                        style: TextStyle(
                                          fontFamily: QuranTheme.uiFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.uiFontFallback,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: FilledButton.icon(
                                      key: const ValueKey(
                                        'download_primary_cta',
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _emerald,
                                        foregroundColor: _ctaForeground,
                                        shape: const StadiumBorder(),
                                        elevation: 0,
                                        textStyle: TextStyle(
                                          fontFamily:
                                              QuranTheme.displayFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.displayFontFallback,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onPressed: _startDownload,
                                      icon: const Icon(
                                        Icons.download_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        '${isError ? l10n.retry : l10n.downloadNow} • $totalMbLabel MB',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 42,
                                    child: TextButton(
                                      key: const ValueKey(
                                        'download_change_mushaf_button',
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: emeraldText,
                                        shape: const StadiumBorder(),
                                        textStyle: TextStyle(
                                          fontFamily:
                                              QuranTheme.displayFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.displayFontFallback,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      onPressed: () => _openMushafEditionSheet(
                                        palette,
                                        isDarkUi,
                                      ),
                                      child: Text(l10n.changeMushaf),
                                    ),
                                  ),
                                ] else if (isBusy) ...[
                                  // State 2: Downloading / Paused / Extracting / Verifying
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          stageLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: QuranTheme.uiFontFamily,
                                            fontFamilyFallback:
                                                QuranTheme.uiFontFallback,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$percentValue%',
                                        key: const ValueKey(
                                          'download_percent_text',
                                        ),
                                        style: TextStyle(
                                          fontFamily:
                                              QuranTheme.displayFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.displayFontFallback,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: _emerald,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  WavyProgressIndicator(
                                    key: const ValueKey(
                                      'download_wavy_progress',
                                    ),
                                    progress: progress.totalBytes > 0
                                        ? progress.progressFraction
                                        : 0.0,
                                    isPlaying:
                                        progress.phase ==
                                            DownloadPhase.downloading ||
                                        progress.phase ==
                                            DownloadPhase.extracting ||
                                        progress.phase ==
                                            DownloadPhase.verifying,
                                    isLoading:
                                        progress.phase ==
                                            DownloadPhase.extracting ||
                                        (progress.phase ==
                                                DownloadPhase.downloading &&
                                            progress.totalBytes <= 0),
                                    activeColor: _emerald,
                                    trackColor: isDarkUi
                                        ? const Color(0x1AFFFFFF)
                                        : const Color(0xFFE2E8F0),
                                    height: 14.0,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          bytesLabel,
                                          key: const ValueKey(
                                            'download_bytes_text',
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: QuranTheme.uiFontFamily,
                                            fontFamilyFallback:
                                                QuranTheme.uiFontFallback,
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w500,
                                            color: palette.textMuted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          l10n.offlinePackageLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.end,
                                          style: TextStyle(
                                            fontFamily: QuranTheme.uiFontFamily,
                                            fontFamilyFallback:
                                                QuranTheme.uiFontFallback,
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w500,
                                            color: palette.textMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  ConnectedButtonGroup(
                                    expand: true,
                                    gap: M3EShapes.groupGap,
                                    palette: palette,
                                    variant: ConnectedButtonVariant.tonal,
                                    pillRadius: 24.0,
                                    innerRadius: 6.0,
                                    items: [
                                      ConnectedButtonItem(
                                        key: const ValueKey(
                                          'download_pause_resume_button',
                                        ),
                                        label: isPaused
                                            ? l10n.resume
                                            : l10n.pause,
                                        enabled:
                                            progress.phase ==
                                                DownloadPhase.downloading ||
                                            progress.phase ==
                                                DownloadPhase.paused,
                                        minHeight: 44,
                                        fontSize: 12.5,
                                        inactiveBackgroundColor: const Color(
                                          0x2610B981,
                                        ),
                                        inactiveForegroundColor: isDarkUi
                                            ? const Color(0xFF6EE7B7)
                                            : const Color(0xFF059669),
                                        onTap:
                                            downloadStore.togglePauseDownload,
                                      ),
                                      ConnectedButtonItem(
                                        key: const ValueKey(
                                          'download_cancel_button',
                                        ),
                                        label: l10n.cancel,
                                        enabled:
                                            progress.phase !=
                                            DownloadPhase.verifying,
                                        minHeight: 44,
                                        fontSize: 12.5,
                                        inactiveBackgroundColor: isDarkUi
                                            ? const Color(0x12FFFFFF)
                                            : const Color(0xFFF1F5F9),
                                        inactiveForegroundColor: isDarkUi
                                            ? const Color(0xFFCBD5E1)
                                            : const Color(0xFF475569),
                                        onTap: downloadStore.cancelDownload,
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  // State 3: Completed
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: FilledButton(
                                      key: const ValueKey(
                                        'download_start_reading_cta',
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _emerald,
                                        foregroundColor: _ctaForeground,
                                        shape: const StadiumBorder(),
                                        elevation: 0,
                                        textStyle: TextStyle(
                                          fontFamily:
                                              QuranTheme.displayFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.displayFontFallback,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onPressed: widget.onBundleReady,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(l10n.startReading),
                                          const SizedBox(width: 6),
                                          Icon(
                                            context.isRtl
                                                ? Icons.arrow_back_rounded
                                                : Icons.arrow_forward_rounded,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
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
      },
    );
  }
}

class _ScallopedDownloadEmblem extends StatefulWidget {
  const _ScallopedDownloadEmblem({
    super.key,
    required this.isRotating,
    required this.isDone,
  });

  final bool isRotating;
  final bool isDone;

  @override
  State<_ScallopedDownloadEmblem> createState() =>
      _ScallopedDownloadEmblemState();
}

class _ScallopedDownloadEmblemState extends State<_ScallopedDownloadEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
  }

  void _syncRotation() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (widget.isRotating && !disableAnimations) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else {
      _spinController.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncRotation();
  }

  @override
  void didUpdateWidget(covariant _ScallopedDownloadEmblem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRotating != widget.isRotating) {
      _syncRotation();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorDuration = M3EMotion.durationFor(
      context,
      M3EMotion.fastDuration,
    );
    final morphDuration = M3EMotion.durationFor(
      context,
      M3EMotion.morphDuration,
    );

    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: _spinController,
            child: AnimatedScale(
              scale: widget.isDone ? 1.06 : 1.0,
              duration: morphDuration,
              curve: M3EMotion.springCurve,
              child: AnimatedContainer(
                duration: colorDuration,
                curve: Curves.easeOutCubic,
                width: 64,
                height: 64,
                decoration: ShapeDecoration(
                  color: widget.isDone
                      ? const Color(0xFF10B981)
                      : const Color(0x2610B981),
                  shape: MaterialShapeBorder(shape: M3EShapes.cookie8Polygon),
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: colorDuration,
            switchInCurve: M3EMotion.springCurve,
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: widget.isDone
                ? const Icon(
                    Icons.check_rounded,
                    key: ValueKey('emblem_check_icon'),
                    size: 30,
                    color: Colors.white,
                  )
                : const BookOpenIcon(
                    key: ValueKey('emblem_book_icon'),
                    size: 26,
                    color: Color(0xFF10B981),
                    strokeWidth: 2.0,
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditionPill extends StatelessWidget {
  const _EditionPill({
    super.key,
    required this.label,
    required this.showChevron,
    required this.enabled,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final bool showChevron;
  final bool enabled;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.72,
      child: Material(
        color: const Color(0x1F10B981),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          hoverColor: const Color(0x3310B981),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                if (showChevron) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: textColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PackageChecklistRow extends StatelessWidget {
  const _PackageChecklistRow({
    super.key,
    required this.index,
    required this.total,
    required this.title,
    required this.detail,
    required this.status,
    required this.palette,
    required this.idleBg,
  });

  final int index;
  final int total;
  final String title;
  final String detail;
  final _PackageStepStatus status;
  final QuranReaderPalette palette;
  final Color idleBg;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isActive = status == _PackageStepStatus.active;

    return SegmentedListItem(
      index: index,
      total: total,
      isActive: isActive,
      palette: palette,
      outerRadius: 20.0,
      innerRadius: 6.0,
      backgroundColor: idleBg,
      borderColor: Colors.transparent,
      activeBackgroundColor: const Color(0x1F10B981),
      activeBorderColor: const Color(0x5910B981),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: palette.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (status == _PackageStepStatus.done) ...[
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ] else if (status == _PackageStepStatus.active) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0x3310B981),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.active,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF10B981),
                ),
              ),
            ),
          ] else if (status == _PackageStepStatus.queued) ...[
            const SizedBox(width: 12),
            Text(
              l10n.queuedLabel,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: palette.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
