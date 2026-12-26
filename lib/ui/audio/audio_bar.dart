import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';
import '../../state/audio_controller.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

export 'audio_manager_screen.dart';

class AudioBar extends StatelessWidget {
  const AudioBar({
    super.key,
    required this.currentPage,
    required this.onSelectQari,
    this.selectedVerse,
    this.isDarkUi,
  });

  final int currentPage;
  final VoidCallback onSelectQari;
  final SuraAyah? selectedVerse;
  final bool? isDarkUi;

  String _repeatLabel(BuildContext context, int count) {
    final l10n = context.l10n;
    return switch (count) {
      0 => l10n.repeatOff,
      -1 => '∞',
      _ => '$count×',
    };
  }

  String _formatSpeed(double speed) {
    final trimmed = speed
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
    return '$trimmed×';
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final audio = deps.audioController;
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final dark = isDarkUi ?? (Theme.of(context).brightness == Brightness.dark);
    final palette = QuranReaderPalette.forDark(dark);
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final state = audio.state;
        final activeVerse = state.currentVerse ?? selectedVerse;
        final referenceLabel =
            state.statusMessage ??
            (activeVerse != null
                ? '${QuranDisplayData.getSuraName(activeVerse.sura, useArabicNames: useArabic)} ${activeVerse.sura}:${activeVerse.ayah}'
                : l10n.pageNumber(currentPage));
        final speedActive = (state.playbackSpeed - 1.0).abs() >= 0.01;
        final verseRepeatActive = state.verseRepeatCount != 0;
        final rangeRepeatActive = state.rangeRepeatCount != 0;
        final hPad = isWide ? 24.0 : 12.0;
        final bPad = isWide ? 20.0 : 12.0;
        final innerHPad = isWide ? 20.0 : 16.0;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, bPad),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 768),
                child: DecoratedBox(
                  key: const ValueKey('floating_audio_dock'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: palette.dockShadow,
                        blurRadius: 28,
                        offset: const Offset(0, 12),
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
                          decoration: BoxDecoration(
                            color: palette.surfaceGlass,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: palette.dockBorder),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _DockProgressBar(
                                progress: state.ayahProgress,
                                isLoading: state.isLoading,
                                palette: palette,
                                isDark: dark,
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  innerHPad,
                                  10,
                                  innerHPad,
                                  10,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: InkWell(
                                            onTap: onSelectQari,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 4,
                                                  ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      _PulsingStatusDot(
                                                        isPlaying:
                                                            state.isPlaying,
                                                        isDark: dark,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          state
                                                              .selectedQari
                                                              .name,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontFamily: QuranTheme
                                                                .displayFontFamily,
                                                            fontFamilyFallback:
                                                                QuranTheme
                                                                    .displayFontFallback,
                                                            fontSize: isWide
                                                                ? 15
                                                                : 14,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: palette
                                                                .textPrimary,
                                                            height: 1.2,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsetsDirectional.only(
                                                          start: 16,
                                                        ),
                                                    child: Text(
                                                      referenceLabel,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontFamily: QuranTheme
                                                            .uiFontFamily,
                                                        fontFamilyFallback:
                                                            QuranTheme
                                                                .uiFontFallback,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color:
                                                            palette.textMuted,
                                                        height: 1.25,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _DockIconButton(
                                              key: const ValueKey(
                                                'audio_prev_button',
                                              ),
                                              tooltip: l10n.previousAyah,
                                              icon: Icons.skip_previous_rounded,
                                              iconSize: 20,
                                              color: palette.textSecondary,
                                              disabledColor: palette.textMuted
                                                  .withValues(alpha: 0.35),
                                              hoverColor: palette.subtleSurface,
                                              onPressed: state.isActive
                                                  ? audio.previousAyah
                                                  : null,
                                            ),
                                            const SizedBox(width: 2),
                                            _PlayPauseGradientButton(
                                              key: const ValueKey(
                                                'audio_play_pause_button',
                                              ),
                                              tooltip: state.isPlaying
                                                  ? l10n.pause
                                                  : l10n.play,
                                              isPlaying: state.isPlaying,
                                              isLoading: state.isLoading,
                                              palette: palette,
                                              onPressed: () {
                                                if (state.isActive) {
                                                  audio.togglePlayPause();
                                                } else if (selectedVerse !=
                                                    null) {
                                                  final info = deps
                                                      .contentService
                                                      .getQuranInfo(
                                                        deps
                                                            .settingsStore
                                                            .settings
                                                            .mushafType,
                                                      );
                                                  final bounds = info
                                                      .getPageBounds(
                                                        currentPage,
                                                      );
                                                  final pageEnd = SuraAyah(
                                                    bounds[2],
                                                    bounds[3],
                                                  );
                                                  final end =
                                                      selectedVerse! <= pageEnd
                                                      ? pageEnd
                                                      : SuraAyah(
                                                          selectedVerse!.sura,
                                                          info.getNumberOfAyahs(
                                                            selectedVerse!.sura,
                                                          ),
                                                        );
                                                  audio.playFrom(
                                                    selectedVerse!,
                                                    end: end,
                                                  );
                                                } else {
                                                  audio.playPage(currentPage);
                                                }
                                              },
                                            ),
                                            const SizedBox(width: 2),
                                            _DockIconButton(
                                              key: const ValueKey(
                                                'audio_next_button',
                                              ),
                                              tooltip: l10n.nextAyah,
                                              icon: Icons.skip_next_rounded,
                                              iconSize: 20,
                                              color: palette.textSecondary,
                                              disabledColor: palette.textMuted
                                                  .withValues(alpha: 0.35),
                                              hoverColor: palette.subtleSurface,
                                              onPressed: state.isActive
                                                  ? audio.nextAyah
                                                  : null,
                                            ),
                                            const SizedBox(width: 2),
                                            _DockIconButton(
                                              key: const ValueKey(
                                                'audio_stop_button',
                                              ),
                                              tooltip: l10n.stop,
                                              icon: Icons.stop_rounded,
                                              iconSize: 18,
                                              color: palette.textMuted,
                                              disabledColor: palette.textMuted
                                                  .withValues(alpha: 0.35),
                                              hoverColor: palette.subtleSurface,
                                              onPressed: state.isActive
                                                  ? audio.stop
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: palette.subtleDivider,
                                    ),
                                    const SizedBox(height: 4),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        return SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minWidth: constraints.maxWidth,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                _QuickControlPill(
                                                  key: const ValueKey(
                                                    'audio_speed_pill',
                                                  ),
                                                  label:
                                                      '${l10n.playbackSpeed}: ${_formatSpeed(state.playbackSpeed)}',
                                                  active: speedActive,
                                                  palette: palette,
                                                  onTap:
                                                      audio.cyclePlaybackSpeed,
                                                ),
                                                const SizedBox(width: 8),
                                                _QuickControlPill(
                                                  key: const ValueKey(
                                                    'audio_verse_repeat_pill',
                                                  ),
                                                  label:
                                                      '${l10n.repeatVerse}: ${_repeatLabel(context, state.verseRepeatCount)}',
                                                  active: verseRepeatActive,
                                                  palette: palette,
                                                  onTap: audio.cycleVerseRepeat,
                                                ),
                                                const SizedBox(width: 8),
                                                _QuickControlPill(
                                                  key: const ValueKey(
                                                    'audio_range_repeat_pill',
                                                  ),
                                                  label:
                                                      '${l10n.repeatRange}: ${_repeatLabel(context, state.rangeRepeatCount)}',
                                                  active: rangeRepeatActive,
                                                  palette: palette,
                                                  onTap: audio.cycleRangeRepeat,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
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
          ),
        );
      },
    );
  }
}

class _DockProgressBar extends StatelessWidget {
  const _DockProgressBar({
    required this.progress,
    required this.isLoading,
    required this.palette,
    required this.isDark,
  });

  final double progress;
  final bool isLoading;
  final QuranReaderPalette palette;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : palette.subtleSurface;

    return SizedBox(
      height: 4,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(color: trackColor),
        child: isLoading
            ? LinearProgressIndicator(
                minHeight: 4,
                color: palette.accent,
                backgroundColor: Colors.transparent,
              )
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  widthFactor: progress.clamp(0.0, 1.0),
                  heightFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [palette.accent, palette.accentTealLight],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _PulsingStatusDot extends StatefulWidget {
  const _PulsingStatusDot({required this.isPlaying, required this.isDark});

  final bool isPlaying;
  final bool isDark;

  @override
  State<_PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<_PulsingStatusDot>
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
    );
    if (widget.isPlaying) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingStatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isPlaying
        ? const Color(0xFF10B981)
        : (widget.isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1));

    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _DockIconButton extends StatelessWidget {
  const _DockIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.iconSize,
    required this.color,
    required this.disabledColor,
    required this.hoverColor,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final double iconSize;
  final Color color;
  final Color disabledColor;
  final Color hoverColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        hoverColor: hoverColor,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: iconSize,
            color: enabled ? color : disabledColor,
          ),
        ),
      ),
    );
  }
}

class _PlayPauseGradientButton extends StatelessWidget {
  const _PlayPauseGradientButton({
    super.key,
    required this.tooltip,
    required this.isPlaying,
    required this.isLoading,
    required this.palette,
    required this.onPressed,
  });

  final String tooltip;
  final bool isPlaying;
  final bool isLoading;
  final QuranReaderPalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accent, palette.accentTeal],
          ),
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 4),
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
              width: 44,
              height: 44,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 24,
                        color: Colors.white,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickControlPill extends StatelessWidget {
  const _QuickControlPill({
    super.key,
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool active;
  final QuranReaderPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Center(
          heightFactor: 1.0,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? palette.accentTint : palette.subtleSurface,
              borderRadius: BorderRadius.circular(999),
              border: active ? Border.all(color: palette.accentRing) : null,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? palette.accentDeep : palette.textSecondary,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void showQariPickerSheet(
  BuildContext context,
  AudioController audio, {
  ValueChanged<Qari>? onSelected,
}) {
  final settingsStore = AppScope.of(context).settingsStore;
  final isDarkUi = switch (settingsStore.settings.uiThemeMode) {
    UiThemeMode.dark => true,
    UiThemeMode.light => false,
    UiThemeMode.system => Theme.of(context).brightness == Brightness.dark,
  };
  final palette = QuranReaderPalette.forDark(isDarkUi);
  final media = MediaQuery.sizeOf(context);
  final isWide = media.width >= 640;

  if (isWide) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x80020617),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 448,
            maxHeight: media.height * 0.78,
          ),
          child: _QariPickerContent(
            audio: audio,
            palette: palette,
            isDarkUi: isDarkUi,
            isDialog: true,
            onClose: () => Navigator.of(ctx).pop(),
            onSelected: (qari) {
              audio.selectQari(qari);
              Navigator.of(ctx).pop();
              onSelected?.call(qari);
            },
          ),
        ),
      ),
    );
  } else {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x80020617),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.height * 0.78),
        child: _QariPickerContent(
          audio: audio,
          palette: palette,
          isDarkUi: isDarkUi,
          isDialog: false,
          onClose: () => Navigator.of(ctx).pop(),
          onSelected: (qari) {
            audio.selectQari(qari);
            Navigator.of(ctx).pop();
            onSelected?.call(qari);
          },
        ),
      ),
    );
  }
}

class _QariPickerContent extends StatelessWidget {
  const _QariPickerContent({
    required this.audio,
    required this.palette,
    required this.isDarkUi,
    required this.isDialog,
    required this.onClose,
    required this.onSelected,
  });

  final AudioController audio;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final bool isDialog;
  final VoidCallback onClose;
  final ValueChanged<Qari> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedId = audio.state.selectedQari.id;
    final qaris = audio.availableQaris;
    final radius = isDialog
        ? BorderRadius.circular(24)
        : const BorderRadius.vertical(top: Radius.circular(24));

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: radius,
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.dockShadow,
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          bottom: !isDialog,
          child: Padding(
            padding: EdgeInsets.all(isDialog ? 24 : 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.selectQari,
                        style: TextStyle(
                          fontFamily: QuranTheme.displayFontFamily,
                          fontFamilyFallback: QuranTheme.displayFontFallback,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: l10n.close,
                      child: Material(
                        color: isDarkUi
                            ? const Color(0x1AFFFFFF)
                            : const Color(0xFFF1F5F9),
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const ValueKey('qari_picker_close'),
                          onTap: onClose,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: qaris.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final qari = qaris[index];
                      final active = qari.id == selectedId;
                      final bgColor = active
                          ? (isDarkUi
                                ? const Color(0x1A10B981)
                                : const Color(0xB3ECFDF5))
                          : Colors.transparent;
                      final borderColor = active
                          ? palette.accent
                          : palette.border;

                      return Material(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          key: ValueKey('qari_option_${qari.id}'),
                          onTap: () => onSelected(qari),
                          borderRadius: BorderRadius.circular(16),
                          hoverColor: palette.subtleSurface,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        qari.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily:
                                              QuranTheme.displayFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.displayFontFallback,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        qari.isGapless
                                            ? l10n.gapless
                                            : l10n.gapped,
                                        style: TextStyle(
                                          fontFamily: QuranTheme.uiFontFamily,
                                          fontFamilyFallback:
                                              QuranTheme.uiFontFallback,
                                          fontSize: 12,
                                          color: palette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (active) ...[
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: palette.accentDark,
                                  ),
                                ],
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
          ),
        ),
      ),
    );
  }
}
