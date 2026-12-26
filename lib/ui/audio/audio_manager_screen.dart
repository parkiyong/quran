import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../../state/audio_controller.dart';
import '../app_scope.dart';
import '../home/home_widgets.dart';
import '../l10n_ext.dart';
import '../managers/manager_widgets.dart';
import '../theme/quran_theme.dart';
import 'audio_bar.dart';

/// Redesigned Audio Manager screen using the shared manager list architecture.
class AudioManagerScreen extends StatefulWidget {
  const AudioManagerScreen({super.key});

  @override
  State<AudioManagerScreen> createState() => _AudioManagerScreenState();
}

class _AudioManagerScreenState extends State<AudioManagerScreen> {
  static const String _filterAll = 'all';
  static const String _filterDownloaded = 'downloaded';
  static const String _filterPending = 'pending';

  final TextEditingController _searchController = TextEditingController();
  final Map<(int, int), double?> _progressBySura = {};

  String _query = '';
  String _statusFilter = _filterAll;
  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    _toastTimer = null;
    _searchController.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  Future<void> _downloadSura(
    AudioController audio,
    Qari qari,
    int sura,
    String suraName,
  ) async {
    final key = (qari.id, sura);
    if (_progressBySura.containsKey(key)) return;
    setState(() => _progressBySura[key] = null);
    var ok = false;
    try {
      ok = await audio.downloadSuraAudio(
        qari,
        sura,
        onProgress: (p) {
          if (mounted) {
            setState(() => _progressBySura[key] = p);
          }
        },
      );
    } catch (_) {
      ok = false;
    } finally {
      if (mounted) {
        setState(() => _progressBySura.remove(key));
      }
    }
    if (!mounted) return;
    final l10n = context.l10n;
    _showToast(
      ok ? l10n.downloadedItemToast(suraName) : l10n.downloadFailed,
    );
  }

  bool _matchesQuery(int sura, String rawQuery) {
    final raw = rawQuery.trim();
    if (raw.isEmpty) return true;

    final qLower = raw.toLowerCase();
    final qDigits = SurahSearchHelper.normalizeDigits(raw);
    final qLatinNorm = SurahSearchHelper.normalizeLatin(raw);
    final qArabicNorm = QuranDisplayData.normalizeArabicForSearch(raw);

    final name = QuranDisplayData.getSuraName(sura);
    final arabicName = QuranDisplayData.getSuraArabicName(sura);

    final latinMatch =
        name.toLowerCase().contains(qLower) ||
        (qLatinNorm.isNotEmpty &&
            SurahSearchHelper.normalizeLatin(name).contains(qLatinNorm));
    final arabicMatch =
        qArabicNorm.isNotEmpty &&
        QuranDisplayData.normalizeArabicForSearch(arabicName)
            .contains(qArabicNorm);
    final parsedDigits = int.tryParse(qDigits);
    final numberMatch =
        '$sura' == qDigits ||
        sura.toString().padLeft(2, '0') == qDigits ||
        (parsedDigits != null && parsedDigits == sura);

    return latinMatch || arabicMatch || numberMatch;
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final audio = deps.audioController;
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return ListenableBuilder(
      listenable: Listenable.merge([audio, deps.settingsStore]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final isDarkUi = switch (settings.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system =>
            Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);
        final qari = audio.state.selectedQari;
        final quranInfo = QuranInfo(
          PageProviderRegistry.getProvider(settings.mushafType).dataSource,
        );

        final downloadedSuras = <int>{
          for (var s = 1; s <= QuranConstants.numberOfSuras; s++)
            if (audio.isSuraDownloaded(qari, s)) s,
        };

        final filteredSuras = <int>[
          for (var s = 1; s <= QuranConstants.numberOfSuras; s++)
            if ((_statusFilter == _filterAll ||
                    (_statusFilter == _filterDownloaded &&
                        downloadedSuras.contains(s)) ||
                    (_statusFilter == _filterPending &&
                        !downloadedSuras.contains(s))) &&
                _matchesQuery(s, _query))
              s,
        ];

        final filters = [
          ManagerFilterOption(id: _filterAll, label: l10n.filterAll),
          ManagerFilterOption(id: _filterDownloaded, label: l10n.downloaded),
          ManagerFilterOption(id: _filterPending, label: l10n.filterPending),
        ];

        return ManagerScaffold(
          palette: palette,
          isDarkUi: isDarkUi,
          title: l10n.audioManager,
          backButtonKey: const ValueKey('audio_manager_back'),
          themeToggleKey: const ValueKey('audio_manager_theme_toggle'),
          onBack: () => Navigator.of(context).maybePop(),
          onToggleUiTheme: () => deps.settingsStore.setUiThemeMode(
            isDarkUi ? UiThemeMode.light : UiThemeMode.dark,
          ),
          toastMessage: _toastMessage,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: ManagerAuroraSummaryCard(
                  key: const ValueKey('audio_summary_card'),
                  icon: Icons.headphones_rounded,
                  eyebrow: l10n.activeReciterLabel,
                  title: qari.name,
                  subtitle: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x26FFFFFF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          (qari.isGapless ? l10n.gapless : l10n.gapped)
                              .toUpperCase(),
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ),
                      Text(
                        '• ${l10n.surahsSavedSummary(downloadedSuras.length, QuranConstants.numberOfSuras)}',
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xD9D1FAE5),
                        ),
                      ),
                    ],
                  ),
                  ctaLabel: l10n.selectQari,
                  ctaKey: const ValueKey('audio_select_reciter_cta'),
                  onCtaTap: () => showQariPickerSheet(
                    context,
                    audio,
                    onSelected: (picked) =>
                        _showToast(l10n.switchedReciterToast(picked.name)),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ManagerSearchFilterStrip(
                  searchFieldKey: const ValueKey('audio_search_field'),
                  clearButtonKey: const ValueKey('audio_search_clear'),
                  controller: _searchController,
                  hintText: l10n.filterAudioSurahsHint,
                  filters: filters,
                  selectedFilterId: _statusFilter,
                  chipKeyPrefix: 'audio_filter',
                  palette: palette,
                  isDarkUi: isDarkUi,
                  onQueryChanged: (v) => setState(() => _query = v),
                  onClearQuery: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  onFilterSelected: (id) => setState(() => _statusFilter = id),
                ),
              ),
            ),
            if (filteredSuras.isEmpty)
              SliverToBoxAdapter(
                child: ManagerEmptyStateCard(
                  message: l10n.noMatchingSurahs,
                  resetButtonKey: const ValueKey('audio_reset_filters'),
                  palette: palette,
                  onReset: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _statusFilter = _filterAll;
                    });
                  },
                ),
              )
            else
              buildManagerResponsiveCardSliver(
                context: context,
                itemCount: filteredSuras.length,
                itemBuilder: (context, index) {
                  final sura = filteredSuras[index];
                  final key = (qari.id, sura);
                  final isDownloading = _progressBySura.containsKey(key);
                  final isDownloaded = downloadedSuras.contains(sura);
                  final status = isDownloading
                      ? ManagerItemStatus.downloading
                      : (isDownloaded
                            ? ManagerItemStatus.downloaded
                            : ManagerItemStatus.notDownloaded);

                  final badge = useArabic
                      ? QuranDisplayData.toArabicNumber(sura).padLeft(2, '٠')
                      : sura.toString().padLeft(2, '0');
                  final suraName = QuranDisplayData.getSuraName(
                    sura,
                    useArabicNames: useArabic,
                  );

                  return ManagerListCard(
                    key: ValueKey('audio_surah_card_$sura'),
                    index: index,
                    total: filteredSuras.length,
                    badge: badge,
                    badgeKey: ValueKey('audio_badge_$sura'),
                    title: suraName,
                    subtitle: QuranDisplayData.getSuraArabicTitle(sura),
                    isArabicSubtitle: true,
                    metaChip: l10n.ayahCount(quranInfo.getNumberOfAyahs(sura)),
                    status: status,
                    progress: _progressBySura[key],
                    showActiveToggle: false,
                    palette: palette,
                    isDarkUi: isDarkUi,
                    downloadButtonKey: ValueKey('audio_download_$sura'),
                    deleteButtonKey: ValueKey('audio_delete_$sura'),
                    progressKey: ValueKey('audio_progress_$sura'),
                    savedPillKey: ValueKey('audio_saved_$sura'),
                    onDownload: () => _downloadSura(audio, qari, sura, suraName),
                    onDelete: () {
                      audio.deleteSuraAudio(qari, sura);
                      _showToast(l10n.removedAudioToast(suraName));
                    },
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
