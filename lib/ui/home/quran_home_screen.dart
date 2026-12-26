import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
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
  static const double _maxContentWidth = 672.0;

  int _activeTab = 0; // 0 = Surahs, 1 = Juz', 2 = Bookmarks
  bool _searchOpen = false;
  String _searchQuery = '';
  bool _jumpOpen = false;
  String? _jumpError;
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

  void _submitJump(QuranInfo info) {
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
      _jumpOpen = false;
      _jumpError = null;
      _jumpController.clear();
    });
    widget.onOpenPage(page, null);
  }

  void _showAppearanceSheet() {
    final palette = QuranHomePalette.of(context);
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
                    width: 36,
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
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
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
    final palette = QuranHomePalette.of(context);
    final useArabic = context.isArabicLocale;

    return ListenableBuilder(
      listenable: Listenable.merge([deps.settingsStore, deps.bookmarksStore]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final info = deps.contentService.getQuranInfo(settings.mushafType);
        final lastPage = deps.settingsStore.getLastPage(settings.mushafType);
        final recentPages = deps.bookmarksStore.recentPages;
        final bookmarks = deps.bookmarksStore.bookmarks;
        final tags = deps.bookmarksStore.tags;
        final filteredSurahs = SurahSearchHelper.filterSurahs(
          info,
          _searchQuery,
        );
        final filteredBookmarks = _selectedTagId == null
            ? bookmarks
            : bookmarks.where((b) => b.tags.contains(_selectedTagId)).toList();

        return Scaffold(
          backgroundColor: palette.canvas,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isWide = width >= 640;
              final hPad = math.max(
                isWide ? 24.0 : 16.0,
                (width - _maxContentWidth) / 2.0,
              );

              return Column(
                children: [
                  _StickyFrostedHeader(
                    palette: palette,
                    hPad: hPad,
                    searchOpen: _searchOpen,
                    searchController: _searchController,
                    searchFocusNode: _searchFocusNode,
                    searchQuery: _searchQuery,
                    jumpOpen: _jumpOpen,
                    jumpController: _jumpController,
                    jumpFocusNode: _jumpFocusNode,
                    jumpError: _jumpError,
                    maxPage: info.numberOfPages,
                    mushafTitle: settings.mushafType.defaultTitle,
                    bookmarksCount: bookmarks.length,
                    appearanceLabel: context.pageAppearanceLabel(
                      settings.pageAppearance,
                    ),
                    onToggleSearch: _toggleSearch,
                    onSearchChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        if (_activeTab != 0) _activeTab = 0;
                      });
                    },
                    onClearSearch: () {
                      setState(() {
                        _searchQuery = '';
                        _searchController.clear();
                      });
                    },
                    onToggleJump: _toggleJump,
                    onJumpChanged: (_) {
                      if (_jumpError != null) {
                        setState(() => _jumpError = null);
                      }
                    },
                    onSubmitJump: () => _submitJump(info),
                    onMenuAction: (value) {
                      switch (value) {
                        case 'mushaf':
                          widget.onOpenMushafSelector();
                        case 'bookmarks':
                          setState(() => _activeTab = 2);
                        case 'appearance':
                          _showAppearanceSheet();
                        case 'full_search':
                          widget.onOpenSearch();
                        case 'translations':
                          widget.onOpenTranslationsManager();
                        case 'audio':
                          widget.onOpenAudioManager();
                        case 'settings':
                          widget.onOpenSettings();
                      }
                    },
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            hPad,
                            isWide ? 24 : 16,
                            hPad,
                            0,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                HomeSegmentedTabs(
                                  labels: [
                                    l10n.surahs,
                                    l10n.juz,
                                    l10n.bookmarks,
                                  ],
                                  selectedIndex: _activeTab,
                                  onSelected: (idx) =>
                                      setState(() => _activeTab = idx),
                                ),
                                const SizedBox(height: 20),
                                ContinueReadingHeroCard(
                                  info: info,
                                  lastPage: lastPage,
                                  recentPages: recentPages,
                                  isWide: isWide,
                                  onResume: () =>
                                      widget.onOpenPage(lastPage, null),
                                  onSelectRecentPage: (p) =>
                                      widget.onOpenPage(p, null),
                                ),
                                const SizedBox(height: 24),
                                if (_activeTab == 2) ...[
                                  _BookmarkTagFilterStrip(
                                    palette: palette,
                                    tags: tags,
                                    selectedTagId: _selectedTagId,
                                    onSelectTag: (id) =>
                                        setState(() => _selectedTagId = id),
                                    onAddTag: () => _showTagDialog(),
                                    onEditTag: (t) =>
                                        _showTagDialog(existing: t),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                _SectionHeaderRow(
                                  palette: palette,
                                  useArabic: useArabic,
                                  leftLabel: switch (_activeTab) {
                                    0 =>
                                      _searchQuery.trim().isNotEmpty
                                          ? l10n.resultsWithCount(
                                              filteredSurahs.length,
                                            )
                                          : l10n.allSurahs,
                                    1 => l10n.juzIndex,
                                    _ => l10n.savedBookmarks,
                                  },
                                  rightLabel: switch (_activeTab) {
                                    0 => l10n.showingRange(
                                      filteredSurahs.length,
                                    ),
                                    1 => l10n.juzCountLabel(
                                      QuranConstants.juzCount,
                                    ),
                                    _ => l10n.savedCount(
                                      filteredBookmarks.length,
                                    ),
                                  },
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 40),
                          sliver: _buildActiveListCard(
                            context: context,
                            palette: palette,
                            info: info,
                            lastPage: lastPage,
                            filteredSurahs: filteredSurahs,
                            filteredBookmarks: filteredBookmarks,
                            isWide: isWide,
                            showBookmarkArabic: width >= 520,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildActiveListCard({
    required BuildContext context,
    required QuranHomePalette palette,
    required QuranInfo info,
    required int lastPage,
    required List<int> filteredSurahs,
    required List<Bookmark> filteredBookmarks,
    required bool isWide,
    required bool showBookmarkArabic,
  }) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final deps = AppScope.of(context);
    final activeSura = info.getSuraOnPage(
      info.isValidPage(lastPage) ? lastPage : info.firstPage,
    );

    Widget wrapCard(Widget childSliver) {
      return DecoratedSliver(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.cardShadow,
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        sliver: SliverPadding(
          padding: const EdgeInsets.all(1),
          sliver: childSliver,
        ),
      );
    }

    if (_activeTab == 0) {
      if (filteredSurahs.isEmpty) {
        return wrapCard(
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.noSurahsMatched(_searchQuery.trim()),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: QuranTheme.uiFontFamily,
                      fontFamilyFallback: QuranTheme.uiFontFallback,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                        child: Text(
                          l10n.resetFilter,
                          style: TextStyle(
                            fontFamily: QuranTheme.uiFontFamily,
                            fontFamilyFallback: QuranTheme.uiFontFallback,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onOpenSearch,
                        child: Text(
                          l10n.searchQuran,
                          style: TextStyle(
                            fontFamily: QuranTheme.uiFontFamily,
                            fontFamilyFallback: QuranTheme.uiFontFallback,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return wrapCard(
        SliverList.separated(
          itemCount: filteredSurahs.length,
          separatorBuilder: (_, _) =>
              Divider(height: 1, thickness: 1, color: palette.divider),
          itemBuilder: (context, index) {
            final sura = filteredSurahs[index];
            final isFirst = index == 0;
            final isLast = index == filteredSurahs.length - 1;
            return _SurahRow(
              palette: palette,
              info: info,
              sura: sura,
              isCurrent: sura == activeSura,
              isFirst: isFirst,
              isLast: isLast,
              isWide: isWide,
              useArabic: useArabic,
              onTap: () =>
                  widget.onOpenPage(info.getPageNumberForSura(sura), null),
            );
          },
        ),
      );
    }

    if (_activeTab == 1) {
      return wrapCard(
        SliverList.separated(
          itemCount: QuranConstants.juzCount,
          separatorBuilder: (_, _) =>
              Divider(height: 1, thickness: 1, color: palette.divider),
          itemBuilder: (context, index) {
            final juz = index + 1;
            return _JuzRow(
              palette: palette,
              info: info,
              juz: juz,
              isExpanded: _expandedJuz.contains(juz),
              isFirst: index == 0,
              isLast: index == QuranConstants.juzCount - 1,
              isWide: isWide,
              useArabic: useArabic,
              onToggleExpand: () {
                setState(() {
                  if (!_expandedJuz.add(juz)) {
                    _expandedJuz.remove(juz);
                  }
                });
              },
              onOpenPage: widget.onOpenPage,
            );
          },
        ),
      );
    }

    if (filteredBookmarks.isEmpty) {
      return wrapCard(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  size: 26,
                  color: palette.textSecondary.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.noBookmarksYet,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.noBookmarksSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return wrapCard(
      SliverList.separated(
        itemCount: filteredBookmarks.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, thickness: 1, color: palette.divider),
        itemBuilder: (context, index) {
          final b = filteredBookmarks[index];
          return _BookmarkRow(
            palette: palette,
            info: info,
            bookmark: b,
            isFirst: index == 0,
            isLast: index == filteredBookmarks.length - 1,
            isWide: isWide,
            showArabicName: showBookmarkArabic,
            useArabic: useArabic,
            onTap: () => widget.onOpenPage(b.page, b.suraAyah),
            onDelete: () => deps.bookmarksStore.removeBookmark(b.id),
          );
        },
      ),
    );
  }
}

class _StickyFrostedHeader extends StatelessWidget {
  const _StickyFrostedHeader({
    required this.palette,
    required this.hPad,
    required this.searchOpen,
    required this.searchController,
    required this.searchFocusNode,
    required this.searchQuery,
    required this.jumpOpen,
    required this.jumpController,
    required this.jumpFocusNode,
    required this.jumpError,
    required this.maxPage,
    required this.mushafTitle,
    required this.bookmarksCount,
    required this.appearanceLabel,
    required this.onToggleSearch,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onToggleJump,
    required this.onJumpChanged,
    required this.onSubmitJump,
    required this.onMenuAction,
  });

  final QuranHomePalette palette;
  final double hPad;
  final bool searchOpen;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final String searchQuery;
  final bool jumpOpen;
  final TextEditingController jumpController;
  final FocusNode jumpFocusNode;
  final String? jumpError;
  final int maxPage;
  final String mushafTitle;
  final int bookmarksCount;
  final String appearanceLabel;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onToggleJump;
  final ValueChanged<String> onJumpChanged;
  final VoidCallback onSubmitJump;
  final ValueChanged<String> onMenuAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRtl = context.isRtl;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: palette.canvas.withValues(alpha: 0.85),
            border: Border(
              bottom: BorderSide(color: palette.border.withValues(alpha: 0.8)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: QuranColors.emeraldPrimary,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const BookOpenIcon(
                            size: 16,
                            color: QuranColors.warmPaper,
                            strokeWidth: 2,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.appTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: context.isArabicLocale ? 0 : -0.4,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HeaderIconButton(
                          key: const ValueKey('home_search_button'),
                          tooltip: l10n.search,
                          palette: palette,
                          active: searchOpen,
                          icon: searchOpen
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          onTap: onToggleSearch,
                        ),
                        const SizedBox(width: 4),
                        _HeaderIconButton(
                          key: const ValueKey('home_jump_button'),
                          tooltip: l10n.jumpToPageOrVerse,
                          palette: palette,
                          active: jumpOpen,
                          icon: Icons.shortcut_rounded,
                          flipXInRtl: isRtl,
                          onTap: onToggleJump,
                        ),
                        const SizedBox(width: 4),
                        _HomeOverflowMenuButton(
                          palette: palette,
                          mushafTitle: mushafTitle,
                          bookmarksCount: bookmarksCount,
                          appearanceLabel: appearanceLabel,
                          onSelected: onMenuAction,
                        ),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: searchOpen
                        ? Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 14),
                            child: _InlineSearchBar(
                              palette: palette,
                              controller: searchController,
                              focusNode: searchFocusNode,
                              query: searchQuery,
                              onChanged: onSearchChanged,
                              onClear: onClearSearch,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: jumpOpen
                        ? Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 14),
                            child: _InlineJumpBar(
                              palette: palette,
                              controller: jumpController,
                              focusNode: jumpFocusNode,
                              maxPage: maxPage,
                              errorText: jumpError,
                              onChanged: onJumpChanged,
                              onSubmit: onSubmitJump,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.tooltip,
    required this.palette,
    required this.active,
    required this.icon,
    required this.onTap,
    this.flipXInRtl = false,
  });

  final String tooltip;
  final QuranHomePalette palette;
  final bool active;
  final IconData icon;
  final VoidCallback onTap;
  final bool flipXInRtl;

  @override
  Widget build(BuildContext context) {
    final iconColor = active
        ? Colors.white
        : palette.textPrimary.withValues(alpha: 0.8);
    Widget iconWidget = Icon(icon, size: 19, color: iconColor);
    if (flipXInRtl) {
      iconWidget = Transform.flip(flipX: true, child: iconWidget);
    }

    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          hoverColor: palette.border.withValues(alpha: 0.6),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? QuranColors.emeraldPrimary : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: iconWidget,
          ),
        ),
      ),
    );
  }
}

class _HomeOverflowMenuButton extends StatelessWidget {
  const _HomeOverflowMenuButton({
    required this.palette,
    required this.mushafTitle,
    required this.bookmarksCount,
    required this.appearanceLabel,
    required this.onSelected,
  });

  final QuranHomePalette palette;
  final String mushafTitle;
  final int bookmarksCount;
  final String appearanceLabel;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
      elevation: 8,
      shadowColor: QuranColors.textPrimary.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.border),
      ),
      constraints: const BoxConstraints(minWidth: 224),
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
              Icon(
                Icons.check_rounded,
                size: 16,
                color: Theme.of(context).brightness == Brightness.dark
                    ? palette.goldLight
                    : palette.primary,
              ),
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
                  color: palette.tabTrack,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$bookmarksCount',
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
              Icon(Icons.auto_awesome_outlined, size: 15, color: palette.gold),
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
        const PopupMenuDivider(height: 8),
        PopupMenuItem<String>(
          value: 'full_search',
          height: 40,
          child: Row(
            children: [
              Icon(
                Icons.manage_search_rounded,
                size: 17,
                color: palette.textSecondary,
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
              Icon(
                Icons.translate_rounded,
                size: 17,
                color: palette.textSecondary,
              ),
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
                color: palette.textSecondary,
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
              Icon(
                Icons.settings_outlined,
                size: 17,
                color: palette.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.settings, style: textStyle)),
            ],
          ),
        ),
      ],
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Icon(
          Icons.more_vert_rounded,
          size: 19,
          color: palette.textPrimary.withValues(alpha: 0.8),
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

  final QuranHomePalette palette;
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
          fontSize: 14,
          color: palette.textSecondary.withValues(alpha: 0.75),
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 18,
          color: palette.textSecondary,
        ),
        suffixIcon: query.isNotEmpty
            ? IconButton(
                tooltip: l10n.close,
                icon: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: palette.textSecondary,
                ),
                onPressed: onClear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: QuranColors.emeraldPrimary.withValues(alpha: 0.45),
            width: 1.4,
          ),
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

  final QuranHomePalette palette;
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
                    fontSize: 14,
                    color: palette.textSecondary.withValues(alpha: 0.75),
                  ),
                  prefixIcon: Icon(
                    Icons.explore_outlined,
                    size: 18,
                    color: palette.textSecondary,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: errorText != null
                          ? Theme.of(context).colorScheme.error
                          : palette.border,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: errorText != null
                          ? Theme.of(context).colorScheme.error
                          : QuranColors.emeraldPrimary.withValues(alpha: 0.45),
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey('home_inline_jump_go'),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.pressed)) {
                    return QuranColors.emeraldHover;
                  }
                  return QuranColors.emeraldPrimary;
                }),
                foregroundColor: const WidgetStatePropertyAll(Colors.white),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                elevation: const WidgetStatePropertyAll(0),
              ),
              onPressed: onSubmit,
              child: Text(
                l10n.go,
                style: const TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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

class _SectionHeaderRow extends StatelessWidget {
  const _SectionHeaderRow({
    required this.palette,
    required this.useArabic,
    required this.leftLabel,
    required this.rightLabel,
  });

  final QuranHomePalette palette;
  final bool useArabic;
  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              useArabic ? leftLabel : leftLabel.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: QuranTheme.uiFontFamily,
                fontFamilyFallback: QuranTheme.uiFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: useArabic ? 0 : 1.2,
                color: palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rightLabel,
            maxLines: 1,
            style: TextStyle(
              fontFamily: QuranTheme.uiFontFamily,
              fontFamilyFallback: QuranTheme.uiFontFallback,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkTagFilterStrip extends StatelessWidget {
  const _BookmarkTagFilterStrip({
    required this.palette,
    required this.tags,
    required this.selectedTagId,
    required this.onSelectTag,
    required this.onAddTag,
    required this.onEditTag,
  });

  final QuranHomePalette palette;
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
            label: l10n.allBookmarks,
            selected: selectedTagId == null,
            onTap: () => onSelectTag(null),
          ),
          for (final tag in tags) ...[
            const SizedBox(width: 8),
            _TagPill(
              palette: palette,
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
    required this.label,
    required this.selected,
    required this.onTap,
    this.leadingIcon,
    this.onEdit,
    this.editTooltip,
  });

  final QuranHomePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final VoidCallback? onEdit;
  final String? editTooltip;

  @override
  Widget build(BuildContext context) {
    final fgColor = selected ? Colors.white : palette.textPrimary;
    return Container(
      decoration: BoxDecoration(
        color: selected ? QuranColors.emeraldPrimary : palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected ? QuranColors.emeraldPrimary : palette.border,
        ),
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
                  top: 7,
                  bottom: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leadingIcon != null) ...[
                      Icon(leadingIcon, size: 15, color: palette.textSecondary),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: fgColor,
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
                    child: Icon(
                      Icons.edit_outlined,
                      size: 13,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.85)
                          : palette.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({
    required this.palette,
    required this.info,
    required this.sura,
    required this.isCurrent,
    required this.isFirst,
    required this.isLast,
    required this.isWide,
    required this.useArabic,
    required this.onTap,
  });

  final QuranHomePalette palette;
  final QuranInfo info;
  final int sura;
  final bool isCurrent;
  final bool isFirst;
  final bool isLast;
  final bool isWide;
  final bool useArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = info.getPageNumberForSura(sura);
    final ayahs = info.getNumberOfAyahs(sura);
    final typeLabel = info.isMakki(sura) ? l10n.makki : l10n.madani;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlightColor = isDark ? palette.goldLight : palette.primary;
    final badgeText = useArabic
        ? QuranDisplayData.toArabicNumber(sura)
        : '$sura';
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(15) : Radius.zero,
      bottom: isLast ? const Radius.circular(15) : Radius.zero,
    );

    return Material(
      color: isCurrent ? palette.activeRowTint : Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        hoverColor: palette.rowHover,
        highlightColor: palette.rowPressed.withValues(alpha: 0.65),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 20 : 14,
            vertical: 16,
          ),
          child: Row(
            children: [
              OctagramBadge(label: badgeText),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            QuranDisplayData.getSuraName(
                              sura,
                              useArabicNames: useArabic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: useArabic
                                  ? QuranTheme.arabicFontFamily
                                  : QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: isWide ? 16 : 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: useArabic ? 0 : -0.2,
                              color: isCurrent
                                  ? highlightColor
                                  : palette.textPrimary,
                            ),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: palette.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$typeLabel • ${l10n.ayahCount(ayahs)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: isWide ? 13 : 12,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    QuranDisplayData.getSuraArabicName(sura),
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    style: QuranTheme.arabicCalligraphyStyle(
                      fontSize: isWide ? 26 : 24,
                      height: 1.55,
                      color: isCurrent ? highlightColor : palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.pageNumber(page),
                    style: TextStyle(
                      fontFamily: QuranTheme.uiFontFamily,
                      fontFamilyFallback: QuranTheme.uiFontFallback,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JuzRow extends StatelessWidget {
  const _JuzRow({
    required this.palette,
    required this.info,
    required this.juz,
    required this.isExpanded,
    required this.isFirst,
    required this.isLast,
    required this.isWide,
    required this.useArabic,
    required this.onToggleExpand,
    required this.onOpenPage,
  });

  final QuranHomePalette palette;
  final QuranInfo info;
  final int juz;
  final bool isExpanded;
  final bool isFirst;
  final bool isLast;
  final bool isWide;
  final bool useArabic;
  final VoidCallback onToggleExpand;
  final void Function(int page, SuraAyah? verse) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final startPage = info.getStartingPageForJuz(juz);
    final (startVerse, endVerse) = JuzMetadata.getVerseRange(info, juz);
    final firstQuarter = (juz - 1) * 8;
    final badgeText = useArabic ? QuranDisplayData.toArabicNumber(juz) : '$juz';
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

    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(15) : Radius.zero,
      bottom: isLast && !isExpanded ? const Radius.circular(15) : Radius.zero,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            borderRadius: borderRadius,
            hoverColor: palette.rowHover,
            highlightColor: palette.rowPressed.withValues(alpha: 0.65),
            onTap: () => onOpenPage(startPage, startVerse),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 20 : 14,
                vertical: 16,
              ),
              child: Row(
                children: [
                  OctagramBadge(label: badgeText),
                  const SizedBox(width: 14),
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
                            fontFamily: QuranTheme.uiFontFamily,
                            fontFamilyFallback: QuranTheme.uiFontFallback,
                            fontSize: isWide ? 16 : 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: useArabic ? 0 : -0.2,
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
                            fontSize: isWide ? 13 : 12,
                            fontWeight: FontWeight.w500,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        JuzMetadata.getArabicName(juz),
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        style: QuranTheme.arabicCalligraphyStyle(
                          fontSize: isWide ? 24 : 22,
                          height: 1.55,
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
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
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
                                  color: palette.textSecondary,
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
          ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: isLast ? const Radius.circular(15) : Radius.zero,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: palette.canvas.withValues(alpha: 0.55),
                border: Border(top: BorderSide(color: palette.divider)),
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
                        indent: isWide ? 78 : 72,
                        color: palette.divider,
                      ),
                    _QuarterSubRow(
                      palette: palette,
                      info: info,
                      qIdx: firstQuarter + q,
                      isWide: isWide,
                      useArabic: useArabic,
                      onOpenPage: onOpenPage,
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QuarterSubRow extends StatelessWidget {
  const _QuarterSubRow({
    required this.palette,
    required this.info,
    required this.qIdx,
    required this.isWide,
    required this.useArabic,
    required this.onOpenPage,
  });

  final QuranHomePalette palette;
  final QuranInfo info;
  final int qIdx;
  final bool isWide;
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
        hoverColor: palette.rowHover,
        onTap: () => onOpenPage(page, verse),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            isWide ? 78 : 72,
            10,
            isWide ? 20 : 14,
            10,
          ),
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
                      style: QuranTheme.arabicCalligraphyStyle(
                        fontSize: 17,
                        height: 1.5,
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
                        fontSize: 11.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.pageNumber(page),
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkRow extends StatelessWidget {
  const _BookmarkRow({
    required this.palette,
    required this.info,
    required this.bookmark,
    required this.isFirst,
    required this.isLast,
    required this.isWide,
    required this.showArabicName,
    required this.useArabic,
    required this.onTap,
    required this.onDelete,
  });

  final QuranHomePalette palette;
  final QuranInfo info;
  final Bookmark bookmark;
  final bool isFirst;
  final bool isLast;
  final bool isWide;
  final bool showArabicName;
  final bool useArabic;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String _formatSavedSubtitle(BuildContext context) {
    final l10n = context.l10n;
    final pageText = l10n.pageNumber(bookmark.page);
    if (bookmark.timestamp <= 0) {
      return '$pageText • ${QuranDisplayData.getJuzDisplayString(info, bookmark.page, arabic: useArabic)}';
    }
    final savedAt = DateTime.fromMillisecondsSinceEpoch(
      bookmark.timestamp * 1000,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final savedDay = DateTime(savedAt.year, savedAt.month, savedAt.day);
    final diffDays = today.difference(savedDay).inDays;
    final relative = diffDays <= 0
        ? l10n.savedToday
        : diffDays == 1
        ? l10n.savedYesterday
        : l10n.savedDaysAgo(diffDays);
    return '$pageText • $relative';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? palette.goldLight : palette.primary;
    final safePage = info.isValidPage(bookmark.page)
        ? bookmark.page
        : info.firstPage;
    final suraNum = bookmark.sura ?? info.getSuraOnPage(safePage);
    final title = QuranDisplayData.getSuraName(
      suraNum,
      useArabicNames: useArabic,
    );
    final pillLabel = bookmark.isPageBookmark
        ? l10n.pageBookmark(bookmark.page)
        : l10n.singleAyahLabel(bookmark.ayah!);
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(15) : Radius.zero,
      bottom: isLast ? const Radius.circular(15) : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        hoverColor: palette.rowHover,
        highlightColor: palette.rowPressed.withValues(alpha: 0.65),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 20 : 14,
            vertical: 16,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.bookmarkTileFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  bookmark.isPageBookmark
                      ? Icons.bookmark_outline_rounded
                      : Icons.bookmark_rounded,
                  size: 18,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: useArabic
                                  ? QuranTheme.arabicFontFamily
                                  : QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.tabTrack,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            pillLabel,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: QuranTheme.uiFontFamily,
                              fontFamilyFallback: QuranTheme.uiFontFallback,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatSavedSubtitle(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (showArabicName) ...[
                const SizedBox(width: 12),
                Text(
                  QuranDisplayData.getSuraArabicName(suraNum),
                  textDirection: TextDirection.rtl,
                  style: QuranTheme.arabicCalligraphyStyle(
                    fontSize: 20,
                    height: 1.5,
                    color: palette.textPrimary,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Tooltip(
                message: l10n.delete,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: ValueKey('bookmark_delete_${bookmark.id}'),
                    borderRadius: BorderRadius.circular(8),
                    hoverColor: palette.tabTrack,
                    onTap: onDelete,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
          onPressed: () =>
              Navigator.of(context)
                  .pop((name: _controller.text, deleted: false)),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
