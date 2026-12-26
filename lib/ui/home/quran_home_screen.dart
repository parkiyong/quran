import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../reader/reader_widgets.dart';
import '../settings/reader_appearance_settings.dart';
import '../theme/quran_theme.dart';
import 'home_widgets.dart';

class QuranHomeScreen extends StatefulWidget {
  const QuranHomeScreen({
    super.key,
    required this.onOpenPage,
    required this.onOpenSearch,
    required this.onOpenMushafSelector,
    required this.onOpenTranslationsManager,
    required this.onOpenAudioManager,
    required this.onOpenSettings,
  });

  final void Function(int page, SuraAyah? verse) onOpenPage;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenMushafSelector;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenAudioManager;
  final VoidCallback onOpenSettings;

  @override
  State<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends State<QuranHomeScreen> {
  static const double _maxContentWidth = 820.0;
  static const List<int> _defaultRecentPages = [2, 77, 49, 50, 51];

  int _activeTab = 0; // 0 = Surahs, 1 = Juz', 2 = Saved
  SurahRevelationFilter _revFilter = SurahRevelationFilter.all;
  bool _searchOpen = false;
  String _searchQuery = '';
  bool _jumpOpen = false;
  String? _jumpError;
  int? _selectedHeroPage;
  int? _lastSyncedStorePage;
  bool _quickAudioPlaying = false;
  int? _quickAudioSura;
  int? _selectedTagId;
  final Set<int> _expandedJuz = <int>{};

  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final TextEditingController _jumpController;
  late final FocusNode _jumpFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _jumpController = TextEditingController();
    _jumpFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _jumpController.dispose();
    _jumpFocusNode.dispose();
    super.dispose();
  }

  void _showPillFeedback(String message, QuranReaderPalette palette) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          duration: const Duration(milliseconds: 2200),
          content: Center(
            child: ReaderFloatingToast(message: message, palette: palette),
          ),
        ),
      );
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      _jumpOpen = false;
      _jumpError = null;
      if (!_searchOpen) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
    if (_searchOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _searchOpen) {
          _searchFocusNode.requestFocus();
        }
      });
    }
  }

  void _toggleJump() {
    setState(() {
      _jumpOpen = !_jumpOpen;
      _jumpError = null;
      if (_jumpOpen) {
        _searchOpen = false;
      }
    });
    if (_jumpOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _jumpOpen) {
          _jumpFocusNode.requestFocus();
        }
      });
    }
  }

  void _submitJump(QuranInfo info, QuranReaderPalette palette) {
    final l10n = context.l10n;
    final raw = SurahSearchHelper.normalizeDigits(_jumpController.text.trim());
    final page = int.tryParse(raw);
    if (page == null || !info.isValidPage(page)) {
      setState(() {
        _jumpError = l10n.invalidPageRange(info.firstPage, info.numberOfPages);
      });
      return;
    }
    setState(() {
      _selectedHeroPage = page;
      _jumpOpen = false;
      _jumpError = null;
      _jumpController.clear();
    });
    _showPillFeedback(l10n.jumpedToPageToast(page), palette);
    widget.onOpenPage(page, null);
  }

  void _toggleThemeMode(AppDependencies deps, bool currentlyDark) {
    deps.settingsStore.setUiThemeMode(
      currentlyDark ? UiThemeMode.light : UiThemeMode.dark,
    );
  }

  String _shortQariName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? fullName : parts.last;
  }

  void _toggleQuickAudio({
    required AppDependencies deps,
    required QuranReaderPalette palette,
    required int sura,
    required String surahName,
    required String qariName,
  }) {
    final l10n = context.l10n;
    final audio = deps.audioController;
    final wasPlaying = _quickAudioPlaying || audio.state.isPlaying;
    final nextPlaying = !wasPlaying || (_quickAudioSura != null && _quickAudioSura != sura);

    setState(() {
      _quickAudioPlaying = nextPlaying;
      _quickAudioSura = sura;
    });

    if (nextPlaying) {
      _showPillFeedback(
        l10n.playingRecitationToast(surahName, _shortQariName(qariName)),
        palette,
      );
      unawaited(
        audio.playFrom(SuraAyah(sura, 1)).catchError((Object _) {}),
      );
    } else {
      _showPillFeedback(l10n.audioPausedToast, palette);
      if (audio.state.isPlaying) {
        unawaited(audio.togglePlayPause().catchError((Object _) {}));
      }
    }
  }

  void _startSurahRecitation({
    required AppDependencies deps,
    required QuranReaderPalette palette,
    required int sura,
    required String surahName,
  }) {
    final l10n = context.l10n;
    setState(() {
      _quickAudioPlaying = true;
      _quickAudioSura = sura;
    });
    _showPillFeedback(l10n.recitingSurahToast(surahName), palette);
    unawaited(
      deps.audioController.playFrom(SuraAyah(sura, 1)).catchError((Object _) {}),
    );
  }

  void _toggleSurahBookmark({
    required AppDependencies deps,
    required QuranReaderPalette palette,
    required int sura,
    required int page,
  }) {
    final l10n = context.l10n;
    final existing = deps.bookmarksStore.bookmarks
        .where((b) => b.sura == sura)
        .firstOrNull;
    if (existing != null) {
      deps.bookmarksStore.removeBookmark(existing.id);
      _showPillFeedback(l10n.removedFromBookmarksToast, palette);
    } else {
      deps.bookmarksStore.toggleAyahBookmark(sura, 1, page);
      _showPillFeedback(l10n.savedToBookmarksToast, palette);
    }
  }

  void _openSurahPreview({
    required AppDependencies deps,
    required QuranReaderPalette palette,
    required bool isDarkUi,
    required QuranInfo info,
    required int sura,
    required int page,
  }) {
    setState(() => _selectedHeroPage = page);

    VerseWithTranslations? dbVerse;
    try {
      dbVerse = deps.contentService.getSingleVerseWithTranslations(sura, 1);
    } catch (_) {
      dbVerse = null;
    }

    final preview = SurahPreviewData.resolve(sura, dbVerse: dbVerse);
    final useArabic = context.isArabicLocale;
    final surahName = QuranDisplayData.getSuraName(
      sura,
      useArabicNames: useArabic,
    );

    showSurahReaderPreviewSheet(
      context: context,
      palette: palette,
      isDarkUi: isDarkUi,
      info: info,
      bookmarksStore: deps.bookmarksStore,
      sura: sura,
      page: page,
      preview: preview,
      onToggleBookmark: () => _toggleSurahBookmark(
        deps: deps,
        palette: palette,
        sura: sura,
        page: page,
      ),
      onListen: () => _startSurahRecitation(
        deps: deps,
        palette: palette,
        sura: sura,
        surahName: surahName,
      ),
      onOpenFullReader: () => widget.onOpenPage(page, null),
    );
  }

  void _showAppearanceSheet(QuranReaderPalette palette) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: palette.border),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                Text(
                  l10n.readerAppearance,
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                const ReaderAppearanceSettings(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showTagDialog({Tag? existing}) async {
    final result = await showDialog<({String? name, bool deleted})>(
      context: context,
      builder: (_) => _TagEditDialog(existing: existing),
    );
    if (result == null || !mounted) return;
    final store = AppScope.of(context).bookmarksStore;
    if (result.deleted && existing != null) {
      store.deleteTag(existing.id);
      if (_selectedTagId == existing.id) {
        setState(() => _selectedTagId = null);
      }
      return;
    }
    final name = result.name?.trim() ?? '';
    if (name.isEmpty) return;
    if (existing == null) {
      store.addTag(name);
    } else {
      store.renameTag(existing.id, name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return ListenableBuilder(
      listenable: Listenable.merge([
        deps.settingsStore,
        deps.bookmarksStore,
        deps.audioController,
      ]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final isDarkUi = switch (settings.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system =>
            Theme.of(context).brightness == Brightness.dark,
        };
        final palette = QuranReaderPalette.forDark(isDarkUi);
        final info = deps.contentService.getQuranInfo(settings.mushafType);
        final storeLastPage = deps.settingsStore.getLastPage(settings.mushafType);
        if (_lastSyncedStorePage != storeLastPage) {
          _lastSyncedStorePage = storeLastPage;
          _selectedHeroPage = null;
        }
        final activePage = _selectedHeroPage ?? storeLastPage;
        final safeHeroPage = info.isValidPage(activePage)
            ? activePage
            : info.firstPage;
        final heroSura = info.getSuraOnPage(safeHeroPage);

        final recentPagesList = deps.bookmarksStore.recentPages.isNotEmpty
            ? [
                for (final r in deps.bookmarksStore.recentPages)
                  if (info.isValidPage(r.page)) r.page,
              ]
            : [
                for (final p in _defaultRecentPages)
                  if (info.isValidPage(p)) p,
              ];

        final bookmarks = deps.bookmarksStore.bookmarks;
        final bookmarkedSuras = {
          for (final b in bookmarks)
            if (b.sura != null) b.sura!,
        };
        final tags = deps.bookmarksStore.tags;
        final filteredSurahs = SurahSearchHelper.filterSurahs(
          info,
          _searchQuery,
          revelationFilter: _revFilter,
        );
        final filteredBookmarks = _selectedTagId == null
            ? bookmarks
            : bookmarks.where((b) => b.tags.contains(_selectedTagId)).toList();

        final activeQari = DefaultQariCatalog.byId(settings.selectedQariId);
        final isAudioPlaying =
            _quickAudioPlaying || deps.audioController.state.isPlaying;
        final audioDisplaySura = _quickAudioSura ?? heroSura;
        final audioSurahName = QuranDisplayData.getSuraName(
          audioDisplaySura,
          useArabicNames: useArabic,
        );
        final hasExpandablePanel = _searchOpen || _jumpOpen;

        return Scaffold(
          backgroundColor: palette.canvas,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isWide = width >= 600;
              final hPad = math.max(
                isWide ? 24.0 : 16.0,
                (width - _maxContentWidth) / 2.0,
              );
              final barHPad = hPad;

              return Stack(
                children: [
                  // Subtle ambient top emerald radial aura
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 288,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment.topCenter,
                            radius: 1.2,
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
                  CustomScrollView(
                    slivers: [
                      // Pinned frosted top app bar
                      SliverAppBar(
                        pinned: true,
                        automaticallyImplyLeading: false,
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        scrolledUnderElevation: 0,
                        toolbarHeight: 64,
                        titleSpacing: 0,
                        flexibleSpace: ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                            child: Container(
                              decoration: BoxDecoration(
                                color: palette.headerBackdrop,
                                border: hasExpandablePanel
                                    ? null
                                    : Border(
                                        bottom: BorderSide(
                                          color: palette.headerBorder,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        title: Padding(
                          padding: EdgeInsets.symmetric(horizontal: barHPad),
                          child: SizedBox(
                            height: 64,
                            child: Row(
                              children: [
                                    // Brand squircle + Outfit title
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF10B981),
                                            Color(0xFF0D9488),
                                          ],
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x3310B981),
                                            blurRadius: 10,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const BookOpenIcon(
                                        size: 16,
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        l10n.appTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: useArabic
                                              ? QuranTheme.arabicUiFontFamily
                                              : QuranTheme.displayFontFamily,
                                          fontFamilyFallback: useArabic
                                              ? const [
                                                  QuranTheme.arabicFontFamily,
                                                ]
                                              : QuranTheme.displayFontFallback,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: useArabic ? 0 : -0.4,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Pill-shaped action cluster
                                    Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: palette.surface,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: palette.border,
                                        ),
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
                                          _HeaderPillIconButton(
                                            key: const ValueKey(
                                              'home_search_button',
                                            ),
                                            tooltip: l10n.search,
                                            palette: palette,
                                            active: _searchOpen,
                                            icon: _searchOpen
                                                ? Icons.close_rounded
                                                : Icons.search_rounded,
                                            onTap: _toggleSearch,
                                          ),
                                          const SizedBox(width: 2),
                                          _HeaderPillIconButton(
                                            key: const ValueKey(
                                              'home_jump_button',
                                            ),
                                            tooltip: l10n.jumpToPageOrVerse,
                                            palette: palette,
                                            active: _jumpOpen,
                                            icon: Icons.explore_outlined,
                                            onTap: _toggleJump,
                                          ),
                                          Container(
                                            width: 1,
                                            height: 16,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 3,
                                            ),
                                            color: palette.border,
                                          ),
                                          _HeaderPillIconButton(
                                            key: const ValueKey(
                                              'home_theme_toggle_button',
                                            ),
                                            tooltip: l10n.toggleUiThemeTooltip,
                                            palette: palette,
                                            active: false,
                                            icon: isDarkUi
                                                ? Icons.light_mode_rounded
                                                : Icons.dark_mode_rounded,
                                            iconColorOverride: isDarkUi
                                                ? const Color(0xFFFCD34D)
                                                : null,
                                            onTap: () => _toggleThemeMode(
                                              deps,
                                              isDarkUi,
                                            ),
                                          ),
                                          _HomeOverflowMenuButton(
                                            palette: palette,
                                            isDarkUi: isDarkUi,
                                            mushafTitle:
                                                settings.mushafType.defaultTitle,
                                            bookmarksCount: bookmarks.length,
                                            appearanceLabel:
                                                context.pageAppearanceLabel(
                                                  settings.pageAppearance,
                                                ),
                                            onSelected: (value) {
                                              switch (value) {
                                                case 'mushaf':
                                                  widget.onOpenMushafSelector();
                                                case 'bookmarks':
                                                  setState(
                                                    () => _activeTab = 2,
                                                  );
                                                case 'appearance':
                                                  _showAppearanceSheet(palette);
                                                case 'full_search':
                                                  widget.onOpenSearch();
                                                case 'translations':
                                                  widget
                                                      .onOpenTranslationsManager();
                                                case 'audio':
                                                  widget.onOpenAudioManager();
                                                case 'settings':
                                                  widget.onOpenSettings();
                                              }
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
                      // Expandable inline Search & Jump panel
                      PinnedHeaderSliver(
                        child: ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                            child: Container(
                              decoration: BoxDecoration(
                                color: hasExpandablePanel
                                    ? palette.headerBackdrop
                                    : Colors.transparent,
                                border: hasExpandablePanel
                                    ? Border(
                                        bottom: BorderSide(
                                          color: palette.headerBorder,
                                        ),
                                      )
                                    : null,
                              ),
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: hasExpandablePanel
                                    ? Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          barHPad,
                                          4,
                                          barHPad,
                                          14,
                                        ),
                                        child: _searchOpen
                                            ? _InlineSearchBar(
                                                palette: palette,
                                                controller: _searchController,
                                                focusNode: _searchFocusNode,
                                                query: _searchQuery,
                                                onChanged: (value) {
                                                  setState(() {
                                                    _searchQuery = value;
                                                    if (_activeTab != 0) {
                                                      _activeTab = 0;
                                                    }
                                                  });
                                                },
                                                onClear: () {
                                                  setState(() {
                                                    _searchQuery = '';
                                                    _searchController.clear();
                                                  });
                                                },
                                              )
                                            : _InlineJumpBar(
                                                palette: palette,
                                                controller: _jumpController,
                                                focusNode: _jumpFocusNode,
                                                maxPage: info.numberOfPages,
                                                errorText: _jumpError,
                                                onChanged: (_) {
                                                  if (_jumpError != null) {
                                                    setState(
                                                      () => _jumpError = null,
                                                    );
                                                  }
                                                },
                                                onSubmit: () => _submitJump(
                                                  info,
                                                  palette,
                                                ),
                                              ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Bento Hero + Tabs + Filter Pills
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          hPad,
                          isWide ? 20 : 16,
                          hPad,
                          16,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              HomeBentoHeroSection(
                                palette: palette,
                                isDarkUi: isDarkUi,
                                isWide: isWide,
                                info: info,
                                activePage: safeHeroPage,
                                recentPages: recentPagesList,
                                isPlaying: isAudioPlaying,
                                audioSurahName: audioSurahName,
                                qariShortName: _shortQariName(activeQari.name),
                                onResume: () => _openSurahPreview(
                                  deps: deps,
                                  palette: palette,
                                  isDarkUi: isDarkUi,
                                  info: info,
                                  sura: heroSura,
                                  page: safeHeroPage,
                                ),
                                onSelectRecentPage: (page) {
                                  setState(() => _selectedHeroPage = page);
                                },
                                onToggleAudio: () => _toggleQuickAudio(
                                  deps: deps,
                                  palette: palette,
                                  sura: audioDisplaySura,
                                  surahName: audioSurahName,
                                  qariName: activeQari.name,
                                ),
                              ),
                              const SizedBox(height: 22),
                              if (isWide)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: HomeSegmentedTabs(
                                        palette: palette,
                                        isDarkUi: isDarkUi,
                                        expand: false,
                                        labels: [
                                          l10n.surahs,
                                          l10n.juz,
                                          l10n.savedTabCount(bookmarks.length),
                                        ],
                                        selectedIndex: _activeTab,
                                        onSelected: (idx) =>
                                            setState(() => _activeTab = idx),
                                      ),
                                    ),
                                    if (_activeTab == 0) ...[
                                      const SizedBox(width: 12),
                                      RevelationFilterPills(
                                        selected: _revFilter,
                                        onSelected: (f) =>
                                            setState(() => _revFilter = f),
                                        palette: palette,
                                        isDarkUi: isDarkUi,
                                      ),
                                    ],
                                  ],
                                )
                              else
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    HomeSegmentedTabs(
                                      palette: palette,
                                      isDarkUi: isDarkUi,
                                      expand: true,
                                      labels: [
                                        l10n.surahs,
                                        l10n.juz,
                                        l10n.savedTabCount(bookmarks.length),
                                      ],
                                      selectedIndex: _activeTab,
                                      onSelected: (idx) =>
                                          setState(() => _activeTab = idx),
                                    ),
                                    if (_activeTab == 0) ...[
                                      const SizedBox(height: 12),
                                      RevelationFilterPills(
                                        selected: _revFilter,
                                        onSelected: (f) =>
                                            setState(() => _revFilter = f),
                                        palette: palette,
                                        isDarkUi: isDarkUi,
                                      ),
                                    ],
                                  ],
                                ),
                              if (_activeTab == 2) ...[
                                const SizedBox(height: 12),
                                _BookmarkTagFilterStrip(
                                  palette: palette,
                                  isDarkUi: isDarkUi,
                                  tags: tags,
                                  selectedTagId: _selectedTagId,
                                  onSelectTag: (id) =>
                                      setState(() => _selectedTagId = id),
                                  onAddTag: () => _showTagDialog(),
                                  onEditTag: (t) =>
                                      _showTagDialog(existing: t),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      // Active tab content sliver
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 48),
                        sliver: _buildActiveContentSliver(
                          context: context,
                          deps: deps,
                          palette: palette,
                          isDarkUi: isDarkUi,
                          info: info,
                          activeHeroSura: heroSura,
                          filteredSurahs: filteredSurahs,
                          bookmarkedSuras: bookmarkedSuras,
                          filteredBookmarks: filteredBookmarks,
                          isWide: isWide,
                          useArabic: useArabic,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildActiveContentSliver({
    required BuildContext context,
    required AppDependencies deps,
    required QuranReaderPalette palette,
    required bool isDarkUi,
    required QuranInfo info,
    required int activeHeroSura,
    required List<int> filteredSurahs,
    required Set<int> bookmarkedSuras,
    required List<Bookmark> filteredBookmarks,
    required bool isWide,
    required bool useArabic,
  }) {
    final l10n = context.l10n;

    if (_activeTab == 0) {
      if (filteredSurahs.isEmpty) {
        return SliverToBoxAdapter(
          child: HomeEmptyStateCard(
            palette: palette,
            icon: Icons.search_off_rounded,
            title: l10n.noSurahsFoundTitle,
            subtitle: l10n.noSurahsFoundSubtitle,
            primaryLabel: l10n.resetFilters,
            onPrimary: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
                _revFilter = SurahRevelationFilter.all;
              });
            },
            secondaryLabel: l10n.searchQuran,
            onSecondary: widget.onOpenSearch,
          ),
        );
      }

      if (isWide) {
        return SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 88,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final sura = filteredSurahs[index];
              final page = info.getPageNumberForSura(sura);
              return SurahBentoCard(
                palette: palette,
                isDarkUi: isDarkUi,
                info: info,
                sura: sura,
                isCurrent: sura == activeHeroSura,
                isBookmarked: bookmarkedSuras.contains(sura),
                useArabic: useArabic,
                onTap: () => _openSurahPreview(
                  deps: deps,
                  palette: palette,
                  isDarkUi: isDarkUi,
                  info: info,
                  sura: sura,
                  page: page,
                ),
                onToggleBookmark: () => _toggleSurahBookmark(
                  deps: deps,
                  palette: palette,
                  sura: sura,
                  page: page,
                ),
              );
            },
            childCount: filteredSurahs.length,
          ),
        );
      }

      return SliverList.builder(
        itemCount: filteredSurahs.length,
        itemBuilder: (context, index) {
          final sura = filteredSurahs[index];
          final page = info.getPageNumberForSura(sura);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SurahBentoCard(
              palette: palette,
              isDarkUi: isDarkUi,
              info: info,
              sura: sura,
              isCurrent: sura == activeHeroSura,
              isBookmarked: bookmarkedSuras.contains(sura),
              useArabic: useArabic,
              onTap: () => _openSurahPreview(
                deps: deps,
                palette: palette,
                isDarkUi: isDarkUi,
                info: info,
                sura: sura,
                page: page,
              ),
              onToggleBookmark: () => _toggleSurahBookmark(
                deps: deps,
                palette: palette,
                sura: sura,
                page: page,
              ),
            ),
          );
        },
      );
    }

    if (_activeTab == 1) {
      Widget buildJuzCard(int juz) {
        return _JuzBentoCard(
          palette: palette,
          isDarkUi: isDarkUi,
          info: info,
          juz: juz,
          isExpanded: _expandedJuz.contains(juz),
          useArabic: useArabic,
          onToggleExpand: () {
            setState(() {
              if (!_expandedJuz.add(juz)) {
                _expandedJuz.remove(juz);
              }
            });
          },
          onOpenPage: (page, verse) {
            setState(() => _selectedHeroPage = page);
            _showPillFeedback(l10n.loadedJuzToast(juz, page), palette);
            widget.onOpenPage(page, verse);
          },
        );
      }

      if (isWide) {
        final rowCount = (QuranConstants.juzCount + 1) ~/ 2;
        return SliverList.builder(
          itemCount: rowCount,
          itemBuilder: (context, rowIndex) {
            final firstJuz = rowIndex * 2 + 1;
            final secondJuz = firstJuz + 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: buildJuzCard(firstJuz)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: secondJuz <= QuranConstants.juzCount
                        ? buildJuzCard(secondJuz)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          },
        );
      }

      return SliverList.builder(
        itemCount: QuranConstants.juzCount,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: buildJuzCard(index + 1),
        ),
      );
    }

    if (filteredBookmarks.isEmpty) {
      return SliverToBoxAdapter(
        child: HomeEmptyStateCard(
          palette: palette,
          icon: Icons.bookmark_border_rounded,
          title: l10n.noSavedSurahsYet,
          subtitle: l10n.noSavedSurahsSubtitle,
        ),
      );
    }

    Widget buildBookmarkCard(Bookmark b) {
      return _BookmarkBentoCard(
        palette: palette,
        isDarkUi: isDarkUi,
        info: info,
        bookmark: b,
        useArabic: useArabic,
        onTap: () {
          setState(() => _selectedHeroPage = b.page);
          widget.onOpenPage(b.page, b.suraAyah);
        },
        onDelete: () {
          deps.bookmarksStore.removeBookmark(b.id);
          _showPillFeedback(l10n.removedFromBookmarksToast, palette);
        },
      );
    }

    if (isWide) {
      final rowCount = (filteredBookmarks.length + 1) ~/ 2;
      return SliverList.builder(
        itemCount: rowCount,
        itemBuilder: (context, rowIndex) {
          final firstIdx = rowIndex * 2;
          final secondIdx = firstIdx + 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: buildBookmarkCard(filteredBookmarks[firstIdx])),
                const SizedBox(width: 10),
                Expanded(
                  child: secondIdx < filteredBookmarks.length
                      ? buildBookmarkCard(filteredBookmarks[secondIdx])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        },
      );
    }

    return SliverList.builder(
      itemCount: filteredBookmarks.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: buildBookmarkCard(filteredBookmarks[index]),
      ),
    );
  }
}

class _HeaderPillIconButton extends StatelessWidget {
  const _HeaderPillIconButton({
    super.key,
    required this.tooltip,
    required this.palette,
    required this.active,
    required this.icon,
    required this.onTap,
    this.iconColorOverride,
  });

  final String tooltip;
  final QuranReaderPalette palette;
  final bool active;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColorOverride;

  @override
  Widget build(BuildContext context) {
    final fg = active
        ? Colors.white
        : (iconColorOverride ?? palette.textSecondary);

    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? const Color(0xFF10B981) : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 17, color: fg),
          ),
        ),
      ),
    );
  }
}

class _HomeOverflowMenuButton extends StatelessWidget {
  const _HomeOverflowMenuButton({
    required this.palette,
    required this.isDarkUi,
    required this.mushafTitle,
    required this.bookmarksCount,
    required this.appearanceLabel,
    required this.onSelected,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final String mushafTitle;
  final int bookmarksCount;
  final String appearanceLabel;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = isDarkUi
        ? const Color(0xFF34D399)
        : const Color(0xFF059669);
    final textStyle = TextStyle(
      fontFamily: QuranTheme.uiFontFamily,
      fontFamilyFallback: QuranTheme.uiFontFallback,
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      color: palette.textPrimary,
    );

    return PopupMenuButton<String>(
      key: const ValueKey('home_menu_button'),
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.border),
      ),
      constraints: const BoxConstraints(minWidth: 230),
      offset: const Offset(0, 44),
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'mushaf',
          height: 42,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  mushafTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.check_rounded, size: 16, color: accent),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'bookmarks',
          height: 42,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.savedBookmarks,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.subtleSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$bookmarksCount',
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'appearance',
          height: 42,
          child: Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 16, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.appearanceWithTheme(appearanceLabel),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
            ],
          ),
        ),
        PopupMenuDivider(height: 8),
        PopupMenuItem<String>(
          value: 'full_search',
          height: 40,
          child: Row(
            children: [
              Icon(
                Icons.manage_search_rounded,
                size: 17,
                color: palette.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.searchQuran, style: textStyle)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'translations',
          height: 40,
          child: Row(
            children: [
              Icon(Icons.translate_rounded, size: 17, color: palette.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.translations, style: textStyle)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'audio',
          height: 40,
          child: Row(
            children: [
              Icon(
                Icons.headphones_rounded,
                size: 17,
                color: palette.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.audioManager, style: textStyle)),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'settings',
          height: 40,
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 17, color: palette.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.settings, style: textStyle)),
            ],
          ),
        ),
      ],
      child: SizedBox(
        width: 32,
        height: 34,
        child: Icon(
          Icons.more_vert_rounded,
          size: 17,
          color: palette.textSecondary,
        ),
      ),
    );
  }
}

class _InlineSearchBar extends StatelessWidget {
  const _InlineSearchBar({
    required this.palette,
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final QuranReaderPalette palette;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      key: const ValueKey('home_inline_search_input'),
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: TextStyle(
        fontFamily: QuranTheme.uiFontFamily,
        fontFamilyFallback: QuranTheme.uiFontFallback,
        fontSize: 14,
        color: palette.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: palette.surface,
        hintText: l10n.filterSurahsHint,
        hintStyle: TextStyle(
          fontFamily: QuranTheme.uiFontFamily,
          fontFamilyFallback: QuranTheme.uiFontFallback,
          fontSize: 13.5,
          color: palette.textMuted,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 18,
          color: palette.textMuted,
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                tooltip: l10n.close,
                icon: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: palette.textMuted,
                ),
                onPressed: onClear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
        ),
      ),
    );
  }
}

class _InlineJumpBar extends StatelessWidget {
  const _InlineJumpBar({
    required this.palette,
    required this.controller,
    required this.focusNode,
    required this.maxPage,
    required this.errorText,
    required this.onChanged,
    required this.onSubmit,
  });

  final QuranReaderPalette palette;
  final TextEditingController controller;
  final FocusNode focusNode;
  final int maxPage;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('home_inline_jump_input'),
                controller: controller,
                focusNode: focusNode,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.go,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: onChanged,
                onSubmitted: (_) => onSubmit(),
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: palette.surface,
                  hintText: l10n.jumpToMushafPageHint(maxPage),
                  hintStyle: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 13.5,
                    color: palette.textMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.explore_outlined,
                    size: 18,
                    color: palette.textMuted,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: errorText != null
                          ? Theme.of(context).colorScheme.error
                          : palette.border,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: errorText != null
                          ? Theme.of(context).colorScheme.error
                          : const Color(0xFF10B981),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey('home_inline_jump_go'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: onSubmit,
              child: Text(
                l10n.go,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text(
              errorText!,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 12,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BookmarkTagFilterStrip extends StatelessWidget {
  const _BookmarkTagFilterStrip({
    required this.palette,
    required this.isDarkUi,
    required this.tags,
    required this.selectedTagId,
    required this.onSelectTag,
    required this.onAddTag,
    required this.onEditTag,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final List<Tag> tags;
  final int? selectedTagId;
  final ValueChanged<int?> onSelectTag;
  final VoidCallback onAddTag;
  final ValueChanged<Tag> onEditTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _TagPill(
            palette: palette,
            isDarkUi: isDarkUi,
            label: l10n.allBookmarks,
            selected: selectedTagId == null,
            onTap: () => onSelectTag(null),
          ),
          for (final tag in tags) ...[
            const SizedBox(width: 8),
            _TagPill(
              palette: palette,
              isDarkUi: isDarkUi,
              label: tag.name,
              selected: selectedTagId == tag.id,
              onTap: () => onSelectTag(selectedTagId == tag.id ? null : tag.id),
              onEdit: () => onEditTag(tag),
              editTooltip: l10n.editTag,
            ),
          ],
          const SizedBox(width: 8),
          _TagPill(
            palette: palette,
            isDarkUi: isDarkUi,
            label: l10n.addTag,
            selected: false,
            leadingIcon: Icons.add_rounded,
            onTap: onAddTag,
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.palette,
    required this.isDarkUi,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leadingIcon,
    this.onEdit,
    this.editTooltip,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final VoidCallback? onEdit;
  final String? editTooltip;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (isDarkUi ? const Color(0x3310B981) : const Color(0x2610B981))
        : palette.surface;
    final fg = selected
        ? (isDarkUi ? const Color(0xFF6EE7B7) : const Color(0xFF047857))
        : palette.textSecondary;
    final borderColor = selected ? const Color(0x4D10B981) : palette.border;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 12,
                  end: onEdit != null ? 4 : 12,
                  top: 6,
                  bottom: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leadingIcon != null) ...[
                      Icon(leadingIcon, size: 15, color: fg),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onEdit != null)
              Tooltip(
                message: editTooltip ?? '',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 2,
                      end: 8,
                      top: 6,
                      bottom: 6,
                    ),
                    child: Icon(Icons.edit_outlined, size: 13, color: fg),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _JuzBentoCard extends StatelessWidget {
  const _JuzBentoCard({
    required this.palette,
    required this.isDarkUi,
    required this.info,
    required this.juz,
    required this.isExpanded,
    required this.useArabic,
    required this.onToggleExpand,
    required this.onOpenPage,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final QuranInfo info;
  final int juz;
  final bool isExpanded;
  final bool useArabic;
  final VoidCallback onToggleExpand;
  final void Function(int page, SuraAyah? verse) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final startPage = info.getStartingPageForJuz(juz);
    final (startVerse, endVerse) = JuzMetadata.getVerseRange(info, juz);
    final firstQuarter = (juz - 1) * 8;
    final badgeText = useArabic
        ? QuranDisplayData.toArabicNumber(juz)
        : juz.toString().padLeft(2, '0');
    final title = useArabic
        ? l10n.juzNumber(juz)
        : '${l10n.juzNumber(juz)} — ${JuzMetadata.getTransliteratedName(juz)}';
    final startName = QuranDisplayData.getSuraName(
      startVerse.sura,
      useArabicNames: useArabic,
    );
    final endName = QuranDisplayData.getSuraName(
      endVerse.sura,
      useArabicNames: useArabic,
    );
    final rangeSubtitle =
        '$startName ${startVerse.ayah} – $endName ${endVerse.ayah}';

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded ? palette.activeCardBorder : palette.border,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: ValueKey('juz_card_$juz'),
                onTap: () => onOpenPage(startPage, startVerse),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? const Color(0xFF10B981)
                              : (isDarkUi
                                    ? const Color(0x0FFFFFFF)
                                    : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isExpanded
                                ? Colors.white
                                : (isDarkUi
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFF334155)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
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
                                fontFamily: useArabic
                                    ? QuranTheme.arabicUiFontFamily
                                    : QuranTheme.displayFontFamily,
                                fontFamilyFallback: useArabic
                                    ? const [QuranTheme.arabicFontFamily]
                                    : QuranTheme.displayFontFallback,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rangeSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: palette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            JuzMetadata.getArabicName(juz),
                            textDirection: TextDirection.rtl,
                            maxLines: 1,
                            style: QuranTheme.arabicUiStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.pageNumber(startPage),
                                style: TextStyle(
                                  fontFamily: QuranTheme.uiFontFamily,
                                  fontFamilyFallback: QuranTheme.uiFontFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: palette.textMuted,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Tooltip(
                                message: l10n.quartersLabel,
                                child: InkWell(
                                  key: ValueKey('juz_expand_$juz'),
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: onToggleExpand,
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      isExpanded
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isExpanded)
              Container(
                decoration: BoxDecoration(
                  color: palette.subtleSurface,
                  border: Border(top: BorderSide(color: palette.subtleDivider)),
                ),
                child: Column(
                  children: [
                    for (
                      var q = 0;
                      q < 8 && (firstQuarter + q) < info.quarters.length;
                      q++
                    ) ...[
                      if (q > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 14,
                          endIndent: 14,
                          color: palette.subtleDivider,
                        ),
                      _QuarterSubRow(
                        palette: palette,
                        info: info,
                        qIdx: firstQuarter + q,
                        useArabic: useArabic,
                        onOpenPage: onOpenPage,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuarterSubRow extends StatelessWidget {
  const _QuarterSubRow({
    required this.palette,
    required this.info,
    required this.qIdx,
    required this.useArabic,
    required this.onOpenPage,
  });

  final QuranReaderPalette palette;
  final QuranInfo info;
  final int qIdx;
  final bool useArabic;
  final void Function(int page, SuraAyah? verse) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final verse = info.quarters[qIdx];
    final page = info.getPageFromSuraAyah(verse.sura, verse.ayah);
    final hizb = (qIdx ~/ 4) + 1;
    final quarterInHizb = (qIdx % 4) + 1;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => onOpenPage(page, verse),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      QuranDisplayData.getQuarterPrefix(qIdx),
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QuranTheme.arabicUiStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      '${l10n.hizbQuarter(hizb, quarterInHizb)} • ${QuranDisplayData.getSuraName(verse.sura, useArabicNames: useArabic)} ${verse.sura}:${verse.ayah}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 11,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.pageNumber(page),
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
        ),
      ),
    );
  }
}

class _BookmarkBentoCard extends StatelessWidget {
  const _BookmarkBentoCard({
    required this.palette,
    required this.isDarkUi,
    required this.info,
    required this.bookmark,
    required this.useArabic,
    required this.onTap,
    required this.onDelete,
  });

  final QuranReaderPalette palette;
  final bool isDarkUi;
  final QuranInfo info;
  final Bookmark bookmark;
  final bool useArabic;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final safePage = info.isValidPage(bookmark.page)
        ? bookmark.page
        : info.firstPage;
    final suraNum = bookmark.sura ?? info.getSuraOnPage(safePage);
    final title = QuranDisplayData.getSuraName(
      suraNum,
      useArabicNames: useArabic,
    );
    final ayahs = info.getNumberOfAyahs(suraNum);
    final badgeText = useArabic
        ? QuranDisplayData.toArabicNumber(suraNum)
        : suraNum.toString().padLeft(2, '0');
    final subtitle = bookmark.isPageBookmark
        ? '${l10n.pageNumber(bookmark.page)} • ${l10n.ayahCount(ayahs)}'
        : '${l10n.pageNumber(bookmark.page)} • ${l10n.singleAyahLabel(bookmark.ayah!)}';
    final accentFg = isDarkUi
        ? const Color(0xFF6EE7B7)
        : const Color(0xFF047857);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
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
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x2610B981),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontFamily: QuranTheme.displayFontFamily,
                      fontFamilyFallback: QuranTheme.displayFontFallback,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: accentFg,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                          fontFamily: useArabic
                              ? QuranTheme.arabicUiFontFamily
                              : QuranTheme.displayFontFamily,
                          fontFamilyFallback: useArabic
                              ? const [QuranTheme.arabicFontFamily]
                              : QuranTheme.displayFontFallback,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: l10n.delete,
                  child: Material(
                    color: const Color(0x1A10B981),
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: ValueKey('bookmark_delete_${bookmark.id}'),
                      customBorder: const CircleBorder(),
                      onTap: onDelete,
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(
                          Icons.bookmark_rounded,
                          size: 17,
                          color: isDarkUi
                              ? const Color(0xFF34D399)
                              : const Color(0xFF059669),
                        ),
                      ),
                    ),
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

class _TagEditDialog extends StatefulWidget {
  const _TagEditDialog({this.existing});

  final Tag? existing;

  @override
  State<_TagEditDialog> createState() => _TagEditDialogState();
}

class _TagEditDialogState extends State<_TagEditDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.newTag : l10n.editTag),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.tagName),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop((name: null, deleted: true)),
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop((name: _controller.text, deleted: false)),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
