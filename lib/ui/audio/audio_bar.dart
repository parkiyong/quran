import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';
import '../../state/audio_controller.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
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
        final innerHPad = isWide ? 20.0 : 12.0;
        final dockRadius = BorderRadius.circular(M3EShapes.floatingDockRadius);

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
                    borderRadius: dockRadius,
                    boxShadow: [
                      BoxShadow(
                        color: palette.dockShadow,
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: dockRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            color: palette.surfaceGlass,
                            borderRadius: dockRadius,
                            border: Border.all(color: palette.dockBorder),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  0,
                                ),
                                child: WavyProgressIndicator(
                                  key: const ValueKey('audio_wavy_progress'),
                                  progress: state.ayahProgress,
                                  isPlaying: state.isPlaying,
                                  isLoading: state.isLoading,
                                  activeColor: palette.accent,
                                  trackColor: dark
                                      ? const Color(0x1AFFFFFF)
                                      : const Color(0xB3E2E8F0),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  innerHPad,
                                  10,
                                  innerHPad,
                                  12,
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
                                                  EdgeInsets.symmetric(
                                                    horizontal: isWide ? 4 : 2,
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
                                                                : 13,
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
                                        ConnectedButtonGroup(
                                          variant: ConnectedButtonVariant.tonal,
                                          palette: palette,
                                          items: [
                                            ConnectedButtonItem(
                                              key: const ValueKey(
                                                'audio_prev_button',
                                              ),
                                              tooltip: l10n.previousAyah,
                                              icon: Icons.skip_previous_rounded,
                                              iconSize: 20,
                                              width: 40,
                                              minHeight: 40,
                                              enabled: state.isActive,
                                              inactiveForegroundColor:
                                                  palette.textSecondary,
                                              onTap: state.isActive
                                                  ? audio.previousAyah
                                                  : null,
                                            ),
                                            ConnectedButtonItem(
                                              key: const ValueKey(
                                                'audio_play_pause_button',
                                              ),
                                              tooltip: state.isPlaying
                                                  ? l10n.pause
                                                  : l10n.play,
                                              active: state.isPlaying,
                                              width: isWide ? 52 : 46,
                                              minHeight: 40,
                                              activeBackgroundColor:
                                                  palette.accent,
                                              inactiveBackgroundColor:
                                                  palette.accent,
                                              activeForegroundColor:
                                                  Colors.white,
                                              inactiveForegroundColor:
                                                  Colors.white,
                                              child: state.isLoading
                                                  ? const SizedBox(
                                                      width: 18,
                                                      height: 18,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2.2,
                                                            color: Colors.white,
                                                          ),
                                                    )
                                                  : Icon(
                                                      state.isPlaying
                                                          ? Icons.pause_rounded
                                                          : Icons
                                                                .play_arrow_rounded,
                                                      size: 24,
                                                      color: Colors.white,
                                                    ),
                                              onTap: () {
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
                                            ConnectedButtonItem(
                                              key: const ValueKey(
                                                'audio_next_button',
                                              ),
                                              tooltip: l10n.nextAyah,
                                              icon: Icons.skip_next_rounded,
                                              iconSize: 20,
                                              width: 40,
                                              minHeight: 40,
                                              enabled: state.isActive,
                                              inactiveForegroundColor:
                                                  palette.textSecondary,
                                              onTap: state.isActive
                                                  ? audio.nextAyah
                                                  : null,
                                            ),
                                            ConnectedButtonItem(
                                              key: const ValueKey(
                                                'audio_stop_button',
                                              ),
                                              tooltip: l10n.stop,
                                              icon: Icons.stop_rounded,
                                              iconSize: 18,
                                              width: 40,
                                              minHeight: 40,
                                              enabled: state.isActive,
                                              inactiveForegroundColor:
                                                  palette.textMuted,
                                              onTap: state.isActive
                                                  ? audio.stop
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ConnectedButtonGroup(
                                      variant: ConnectedButtonVariant.tonal,
                                      expand: true,
                                      palette: palette,
                                      items: [
                                        ConnectedButtonItem(
                                          key: const ValueKey(
                                            'audio_speed_pill',
                                          ),
                                          label:
                                              '${l10n.playbackSpeed}: ${_formatSpeed(state.playbackSpeed)}',
                                          active: speedActive,
                                          minHeight: 40,
                                          fontSize: 11.5,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          onTap: audio.cyclePlaybackSpeed,
                                        ),
                                        ConnectedButtonItem(
                                          key: const ValueKey(
                                            'audio_verse_repeat_pill',
                                          ),
                                          label:
                                              '${l10n.repeatVerse}: ${_repeatLabel(context, state.verseRepeatCount)}',
                                          active: verseRepeatActive,
                                          minHeight: 40,
                                          fontSize: 11.5,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          onTap: audio.cycleVerseRepeat,
                                        ),
                                        ConnectedButtonItem(
                                          key: const ValueKey(
                                            'audio_range_repeat_pill',
                                          ),
                                          label:
                                              '${l10n.repeatRange}: ${_repeatLabel(context, state.rangeRepeatCount)}',
                                          active: rangeRepeatActive,
                                          minHeight: 40,
                                          fontSize: 11.5,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          onTap: audio.cycleRangeRepeat,
                                        ),
                                      ],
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
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: qaris.length,
                    itemBuilder: (context, index) {
                      final qari = qaris[index];
                      final active = qari.id == selectedId;
                      final isLast = index == qaris.length - 1;

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: isLast ? 0 : M3EShapes.groupGap,
                        ),
                        child: SegmentedListItem(
                          index: index,
                          total: qaris.length,
                          isActive: active,
                          palette: palette,
                          tapKey: ValueKey('qari_option_${qari.id}'),
                          padding: const EdgeInsets.all(14),
                          onTap: () => onSelected(qari),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
