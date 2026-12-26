import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../../state/translations_store.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../managers/manager_widgets.dart';
import '../theme/quran_theme.dart';

/// Redesigned Translation Manager screen using the shared manager list architecture.
class TranslationManagerScreen extends StatefulWidget {
  const TranslationManagerScreen({super.key});

  @override
  State<TranslationManagerScreen> createState() =>
      _TranslationManagerScreenState();
}

class _TranslationManagerScreenState extends State<TranslationManagerScreen> {
  static const String _filterAll = 'all';
  static const String _filterDownloaded = 'downloaded';

  static const Map<String, String> _languageNames = {
    'AR': 'Arabic',
    'AM': 'Amharic',
    'EN': 'English',
    'UR': 'Urdu',
    'FR': 'French',
    'ID': 'Indonesian',
    'TR': 'Turkish',
    'DE': 'German',
    'ES': 'Spanish',
    'RU': 'Russian',
    'BN': 'Bengali',
    'MS': 'Malay',
    'FA': 'Persian',
    'ZH': 'Chinese',
  };

  final TextEditingController _searchController = TextEditingController();

  TranslationsStore? _store;
  String _query = '';
  String _selectedFilter = _filterAll;
  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final store = AppScope.of(context).translationsStore;
      if (store.translations.isEmpty && !store.isLoading) {
        store.refreshCatalog();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextStore = AppScope.of(context).translationsStore;
    if (_store != nextStore) {
      _store?.removeListener(_reconcileSelectedFilter);
      _store = nextStore;
      _store!.addListener(_reconcileSelectedFilter);
    }
  }

  @override
  void dispose() {
    _store?.removeListener(_reconcileSelectedFilter);
    _toastTimer?.cancel();
    _toastTimer = null;
    _searchController.dispose();
    super.dispose();
  }

  void _reconcileSelectedFilter() {
    final store = _store;
    if (!mounted || store == null) return;
    if (_selectedFilter == _filterAll || _selectedFilter == _filterDownloaded) {
      return;
    }
    final stillExists = store.translations.any(
      (item) =>
          (item.translation.languageCode ?? '').trim().toUpperCase() ==
          _selectedFilter,
    );
    if (!stillExists) {
      setState(() => _selectedFilter = _filterAll);
    }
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

  String _languageChipLabel(String code) {
    final name = _languageNames[code];
    return name != null ? '$name ($code)' : code;
  }

  String? _formatMetaChip(Translation t) {
    final bytes = t.fileSizeBytes;
    if (bytes == null || bytes <= 0) return null;
    const oneMb = 1024 * 1024;
    if (bytes >= oneMb) {
      return '${(bytes / oneMb).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).round()} KB';
    }
    return '$bytes B';
  }

  Future<void> _handleRefresh() async {
    final store = AppScope.of(context).translationsStore;
    await store.refreshCatalog();
    if (!mounted) return;
    if (store.errorMessage == null) {
      _showToast(context.l10n.catalogUpToDateToast);
    }
  }

  Future<void> _handleDownload(Translation t) async {
    final store = AppScope.of(context).translationsStore;
    final ok = await store.downloadTranslation(t);
    if (!mounted) return;
    final l10n = context.l10n;
    _showToast(
      ok ? l10n.downloadedItemToast(t.displayName) : l10n.downloadFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final store = deps.translationsStore;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([store, deps.settingsStore]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final isDarkUi = switch (settings.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system =>
            Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);

        final langCodes = <String>{
          for (final item in store.translations)
            if ((item.translation.languageCode ?? '').trim().isNotEmpty)
              item.translation.languageCode!.trim().toUpperCase(),
        }.toList()
          ..sort();

        final filters = <ManagerFilterOption>[
          ManagerFilterOption(id: _filterAll, label: l10n.filterAll),
          ManagerFilterOption(id: _filterDownloaded, label: l10n.downloaded),
          for (final code in langCodes)
            ManagerFilterOption(id: code, label: _languageChipLabel(code)),
        ];

        final effectiveFilter = filters.any((f) => f.id == _selectedFilter)
            ? _selectedFilter
            : _filterAll;

        final queryLower = _query.trim().toLowerCase();
        final filtered = store.translations.where((item) {
          final code = (item.translation.languageCode ?? '')
              .trim()
              .toUpperCase();
          if (effectiveFilter == _filterDownloaded && !item.isDownloaded) {
            return false;
          }
          if (effectiveFilter != _filterAll &&
              effectiveFilter != _filterDownloaded &&
              code != effectiveFilter) {
            return false;
          }
          if (queryLower.isEmpty) return true;
          final t = item.translation;
          return t.displayName.toLowerCase().contains(queryLower) ||
              t.displayTranslator.toLowerCase().contains(queryLower) ||
              code.toLowerCase().contains(queryLower) ||
              _languageChipLabel(code).toLowerCase().contains(queryLower);
        }).toList();

        final activeCount = store.translations.where((e) => e.isActive).length;
        final downloadedCount = store.translations
            .where((e) => e.isDownloaded)
            .length;
        final showingSaved = effectiveFilter == _filterDownloaded;

        return ManagerScaffold(
          palette: palette,
          isDarkUi: isDarkUi,
          title: l10n.translationManager,
          backButtonKey: const ValueKey('translation_manager_back'),
          refreshButtonKey: const ValueKey('translation_manager_refresh'),
          themeToggleKey: const ValueKey('translation_manager_theme_toggle'),
          isRefreshing: store.isLoading,
          onRefresh: _handleRefresh,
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
                  key: const ValueKey('translation_summary_card'),
                  icon: Icons.translate_rounded,
                  eyebrow: l10n.translationsAndTafseerLabel,
                  title: l10n.activeTranslationsCount(activeCount),
                  subtitle: Text(
                    l10n.downloadedForOfflineSummary(downloadedCount),
                    style: TextStyle(
                      fontFamily: QuranTheme.uiFontFamily,
                      fontFamilyFallback: QuranTheme.uiFontFallback,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xD9D1FAE5),
                    ),
                  ),
                  ctaLabel: showingSaved ? l10n.showingSaved : l10n.viewSaved,
                  ctaHighlighted: showingSaved,
                  ctaKey: const ValueKey('translation_view_saved_cta'),
                  onCtaTap: () => setState(() {
                    _selectedFilter = showingSaved
                        ? _filterAll
                        : _filterDownloaded;
                  }),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ManagerSearchFilterStrip(
                  searchFieldKey: const ValueKey('translation_search_field'),
                  clearButtonKey: const ValueKey('translation_search_clear'),
                  controller: _searchController,
                  hintText: l10n.filterTranslations,
                  filters: filters,
                  selectedFilterId: effectiveFilter,
                  chipKeyPrefix: 'translation_filter',
                  palette: palette,
                  isDarkUi: isDarkUi,
                  onQueryChanged: (v) => setState(() => _query = v),
                  onClearQuery: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  onFilterSelected: (id) =>
                      setState(() => _selectedFilter = id),
                ),
              ),
            ),
            if (store.isLoading)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 4,
                      child: LinearProgressIndicator(
                        backgroundColor: const Color(0x2610B981),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (store.errorMessage != null && store.translations.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(24),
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
                        store.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Material(
                        color: const Color(0xFF059669),
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: store.refreshCatalog,
                          borderRadius: BorderRadius.circular(999),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 40),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Center(
                                widthFactor: 1.0,
                                heightFactor: 1.0,
                                child: Text(
                                  l10n.retry,
                                  style: TextStyle(
                                    fontFamily: QuranTheme.displayFontFamily,
                                    fontFamilyFallback:
                                        QuranTheme.displayFontFallback,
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
                ),
              )
            else if (filtered.isEmpty && !store.isLoading)
              SliverToBoxAdapter(
                child: ManagerEmptyStateCard(
                  message: l10n.noMatchingTranslations,
                  resetButtonKey: const ValueKey('translation_reset_filters'),
                  palette: palette,
                  onReset: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _selectedFilter = _filterAll;
                    });
                  },
                ),
              )
            else
              buildManagerResponsiveCardSliver(
                context: context,
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final t = item.translation;
                  final code = (t.languageCode ?? '').trim().toUpperCase();
                  final isDownloading = store.isDownloading(t.id);
                  final status = isDownloading
                      ? ManagerItemStatus.downloading
                      : (item.isDownloaded
                            ? ManagerItemStatus.downloaded
                            : ManagerItemStatus.notDownloaded);

                  final subtitle = code.isNotEmpty
                      ? '${t.displayTranslator} • $code'
                      : t.displayTranslator;

                  Widget? reorderFooter;
                  if (item.isActive && activeCount > 1) {
                    final canMoveUp = item.displayOrder > 0;
                    final canMoveDown = item.displayOrder < activeCount - 1;
                    final wl = WidgetsLocalizations.of(context);
                    reorderFooter = Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x1F10B981),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '#${item.displayOrder + 1}',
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
                        ),
                        const Spacer(),
                        IconButton(
                          key: ValueKey('translation_move_up_${t.id}'),
                          tooltip: wl.reorderItemUp,
                          iconSize: 18,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                          color: palette.textSecondary,
                          icon: const Icon(Icons.arrow_upward_rounded),
                          onPressed: canMoveUp
                              ? () => store.moveOrder(t, -1)
                              : null,
                        ),
                        IconButton(
                          key: ValueKey('translation_move_down_${t.id}'),
                          tooltip: wl.reorderItemDown,
                          iconSize: 18,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                          color: palette.textSecondary,
                          icon: const Icon(Icons.arrow_downward_rounded),
                          onPressed: canMoveDown
                              ? () => store.moveOrder(t, 1)
                              : null,
                        ),
                      ],
                    );
                  }

                  return ManagerListCard(
                    key: ValueKey('translation_card_${t.id}'),
                    index: index,
                    total: filtered.length,
                    badge: code.isNotEmpty ? code : '??',
                    badgeKey: ValueKey('translation_badge_${t.id}'),
                    title: t.displayName,
                    subtitle: subtitle,
                    isArabicSubtitle: false,
                    metaChip: _formatMetaChip(t),
                    status: status,
                    progress: store.downloadProgress(t.id),
                    showActiveToggle: true,
                    isActive: item.isActive,
                    palette: palette,
                    isDarkUi: isDarkUi,
                    downloadButtonKey: ValueKey('translation_download_${t.id}'),
                    deleteButtonKey: ValueKey('translation_delete_${t.id}'),
                    activeToggleKey: ValueKey('translation_toggle_${t.id}'),
                    progressKey: ValueKey('translation_progress_${t.id}'),
                    onDownload: () => _handleDownload(t),
                    onToggleActive: () {
                      final wasActive = item.isActive;
                      store.toggleActive(t);
                      _showToast(
                        wasActive
                            ? l10n.disabledItemToast(t.displayName)
                            : l10n.enabledItemToast(t.displayName),
                      );
                    },
                    onDelete: () {
                      store.deleteTranslation(t);
                      _showToast(l10n.deletedItemToast(t.displayName));
                    },
                    footer: reorderFooter,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
