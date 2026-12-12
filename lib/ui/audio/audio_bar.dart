import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';
import '../../state/audio_controller.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';

class AudioBar extends StatelessWidget {
  const AudioBar({
    super.key,
    required this.currentPage,
    required this.onSelectQari,
  });

  final int currentPage;
  final VoidCallback onSelectQari;

  String _repeatLabel(BuildContext context, int count) {
    final l10n = context.l10n;
    return switch (count) {
      0 => l10n.repeatOff,
      -1 => l10n.repeatInfinite,
      _ => '${count}x',
    };
  }

  @override
  Widget build(BuildContext context) {
    final audio = AppScope.of(context).audioController;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final state = audio.state;
        final verse = state.currentVerse;

        return Material(
          elevation: 6,
          color: theme.colorScheme.surfaceContainerHigh,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: onSelectQari,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.selectedQari.name,
                                  style: theme.textTheme.labelLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  state.statusMessage ??
                                      (verse != null
                                          ? '${QuranDisplayData.getSuraName(verse.sura, useArabicNames: context.isArabicLocale)} ${verse.sura}:${verse.ayah}'
                                          : l10n.pageNumber(currentPage)),
                                  style: theme.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else ...[
                        IconButton(
                          tooltip: l10n.previousAyah,
                          icon: const Icon(Icons.skip_previous),
                          onPressed:
                              state.isActive ? audio.previousAyah : null,
                        ),
                        IconButton.filled(
                          tooltip: state.isPlaying ? l10n.pause : l10n.play,
                          icon: Icon(
                            state.isPlaying ? Icons.pause : Icons.play_arrow,
                          ),
                          onPressed: () {
                            if (state.isActive) {
                              audio.togglePlayPause();
                            } else {
                              audio.playPage(currentPage);
                            }
                          },
                        ),
                        IconButton(
                          tooltip: l10n.nextAyah,
                          icon: const Icon(Icons.skip_next),
                          onPressed: state.isActive ? audio.nextAyah : null,
                        ),
                        if (state.isActive)
                          IconButton(
                            tooltip: l10n.stop,
                            icon: const Icon(Icons.stop),
                            onPressed: audio.stop,
                          ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${l10n.playbackSpeed}: ${state.playbackSpeed.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')}x',
                          ),
                          onPressed: audio.cyclePlaybackSpeed,
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${l10n.repeatVerse}: ${_repeatLabel(context, state.verseRepeatCount)}',
                          ),
                          onPressed: audio.cycleVerseRepeat,
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${l10n.repeatRange}: ${_repeatLabel(context, state.rangeRepeatCount)}',
                          ),
                          onPressed: audio.cycleRangeRepeat,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void showQariPickerSheet(BuildContext context, AudioController audio) {
  final l10n = context.l10n;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final selectedId = audio.state.selectedQari.id;
      final qaris = audio.availableQaris;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.selectQari,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: qaris.length,
              itemBuilder: (context, index) {
                final qari = qaris[index];
                return ListTile(
                  title: Text(qari.name),
                  subtitle: Text(qari.isGapless ? l10n.gapless : l10n.gapped),
                  trailing: qari.id == selectedId
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    audio.selectQari(qari);
                    Navigator.of(ctx).pop();
                  },
                );
              },
            ),
          ),
        ],
      );
    },
  );
}

class AudioManagerScreen extends StatefulWidget {
  const AudioManagerScreen({super.key});

  @override
  State<AudioManagerScreen> createState() => _AudioManagerScreenState();
}

class _AudioManagerScreenState extends State<AudioManagerScreen> {
  final Map<(int, int), double> _progressBySura = {};

  Future<void> _downloadSura(Qari qari, int sura) async {
    final audio = AppScope.of(context).audioController;
    final key = (qari.id, sura);
    setState(() => _progressBySura[key] = 0);
    await audio.downloadSuraAudio(
      qari,
      sura,
      onProgress: (p) {
        if (mounted) setState(() => _progressBySura[key] = p);
      },
    );
    if (mounted) {
      setState(() => _progressBySura.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = AppScope.of(context).audioController;
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.audioManager)),
      body: ValueListenableBuilder<Qari>(
        valueListenable: audio.selectedQariListenable,
        builder: (context, qari, _) {
          return Column(
            children: [
              ListTile(
                leading: const Icon(Icons.record_voice_over_outlined),
                title: Text(qari.name),
                subtitle: Text(qari.isGapless ? l10n.gapless : l10n.gapped),
                trailing: OutlinedButton(
                  onPressed: () => showQariPickerSheet(context, audio),
                  child: Text(l10n.selectQari),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: QuranConstants.numberOfSuras,
                  itemBuilder: (context, index) {
                    final sura = index + 1;
                    final downloaded = audio.isSuraDownloaded(qari, sura);
                    final progress = _progressBySura[(qari.id, sura)];

                    return ListTile(
                      leading: CircleAvatar(
                        radius: 16,
                        child: Text(
                          useArabic
                              ? QuranDisplayData.toArabicNumber(sura)
                              : '$sura',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      title: Text(
                        QuranDisplayData.getSuraName(
                          sura,
                          useArabicNames: useArabic,
                        ),
                      ),
                      subtitle: Text(QuranDisplayData.getSuraArabicTitle(sura)),
                      trailing: progress != null
                          ? SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(
                                value: progress > 0 ? progress : null,
                                strokeWidth: 2.5,
                              ),
                            )
                          : downloaded
                              ? IconButton(
                                  tooltip: l10n.delete,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
                                    audio.deleteSuraAudio(qari, sura);
                                    setState(() {});
                                  },
                                )
                              : IconButton(
                                  tooltip: l10n.download,
                                  icon: const Icon(Icons.download_rounded),
                                  onPressed: () => _downloadSura(qari, sura),
                                ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
