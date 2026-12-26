import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../../state/audio_controller.dart';
import '../app_scope.dart';
import '../audio/audio_bar.dart';
import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
import '../theme/quran_theme.dart';
import 'reader_widgets.dart';

class PagerScreen extends StatefulWidget {
  const PagerScreen({
    super.key,
    required this.initialPage,
    this.initialHighlightVerse,
    required this.onOpenTranslationsManager,
    required this.onOpenDataPrompt,
  });

  final int initialPage;
  final SuraAyah? initialHighlightVerse;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenDataPrompt;

  @override
  State<PagerScreen> createState() => _PagerScreenState();
}

class _PagerScreenState extends State<PagerScreen> {
  final LayerLink _appearanceLink = LayerLink();
  late PageController _pageController;
  late int _currentPage;
  bool _showChrome = true;
  bool _appearancePopoverOpen = false;
  String? _toastMessage;
  Timer? _toastTimer;
  SuraAyah? _selectedVerse;
  AudioController? _audioController;
  void Function(SuraAyah, int)? _verseCallback;
  bool _lastUseDual = false;
  int _lastTotalPages = 604;

  int _indexForPage(int page, bool useDual, int totalPages) {
    final clamped = page.clamp(1, totalPages);
    return useDual ? (clamped - 1) ~/ 2 : clamped - 1;
  }

  int _pageForIndex(int index, bool useDual, int totalPages) {
    final page = useDual ? index * 2 + 1 : index + 1;
    return page.clamp(1, totalPages);
  }

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _selectedVerse = widget.initialHighlightVerse;
    _pageController = PageController(
      initialPage: (_currentPage - 1).clamp(0, 9999),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final deps = AppScope.of(context);
      _audioController = deps.audioController;
      _recordPage(_currentPage);
      _verseCallback = (verse, page) {
        if (!mounted) return;
        final targetIdx = _indexForPage(page, _lastUseDual, _lastTotalPages);
        if (_pageController.hasClients &&
            (_pageController.page?.round() ?? -1) != targetIdx) {
          _pageController.animateToPage(
            targetIdx,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      };
      deps.audioController.onActiveVerseChanged = _verseCallback;
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _toastTimer = null;
    if (identical(_audioController?.onActiveVerseChanged, _verseCallback)) {
      _audioController?.onActiveVerseChanged = null;
    }
    _pageController.dispose();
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

  void _toggleAppearancePopover() {
    setState(() => _appearancePopoverOpen = !_appearancePopoverOpen);
  }

  void _recordPage(int page) {
    final deps = AppScope.of(context);
    deps.settingsStore.setLastPage(deps.settingsStore.settings.mushafType, page);
    deps.bookmarksStore.recordRecentPage(page);
  }

  void _cycleViewMode(ReaderViewMode current) {
    final l10n = context.l10n;
    final next = switch (current) {
      ReaderViewMode.mushafPage => ReaderViewMode.translation,
      ReaderViewMode.translation => ReaderViewMode.splitMushafAndTranslation,
      ReaderViewMode.splitMushafAndTranslation => ReaderViewMode.mushafPage,
    };
    AppScope.of(context).settingsStore.setReaderViewMode(next);
    final label = switch (next) {
      ReaderViewMode.mushafPage => l10n.viewModeMushaf,
      ReaderViewMode.translation => l10n.viewModeTranslation,
      ReaderViewMode.splitMushafAndTranslation => l10n.viewModeSplit,
    };
    _showToast(label);
  }

  void _handleSelectVerse(SuraAyah verse, QuranInfo info) {
    final deps = AppScope.of(context);
    setState(() {
      _selectedVerse = verse;
      _showChrome = true;
      _appearancePopoverOpen = false;
    });
    if (deps.audioController.state.isPlaying) {
      final bounds = info.getPageBounds(_currentPage);
      final pageEnd = SuraAyah(bounds[2], bounds[3]);
      final end = verse <= pageEnd
          ? pageEnd
          : SuraAyah(verse.sura, info.getNumberOfAyahs(verse.sura));
      deps.audioController.playFrom(verse, end: end);
    }
  }

  void _showQuickTranslationSheet(SuraAyah verse) {
    final deps = AppScope.of(context);
    final data = deps.contentService.getSingleVerseWithTranslations(
      verse.sura,
      verse.ayah,
    );
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${QuranDisplayData.getSuraName(verse.sura, wantPrefix: true, useArabicNames: useArabic)} ${verse.sura}:${verse.ayah}',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                if (data.arabicText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    data.arabicText,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: QuranTheme.arabicCalligraphyStyle(
                      fontSize: 22,
                      height: 1.85,
                      color: Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (data.translations.isEmpty) ...[
                  Text(l10n.noActiveTranslations),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      widget.onOpenTranslationsManager();
                    },
                    child: Text(l10n.openTranslationManager),
                  ),
                ] else
                  for (final entry in data.translations) ...[
                    Text(
                      entry.translatorName,
                      style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: Theme.of(ctx).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(entry.text.text),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAssignTagsDialog(SuraAyah verse) async {
    final deps = AppScope.of(context);
    final bmId = deps.bookmarksStore.addOrGetAyahBookmark(
      verse.sura,
      verse.ayah,
      _currentPage,
    );
    final existing = deps.bookmarksStore.bookmarks.firstWhere(
      (b) => b.id == bmId,
    );
    final selected = Set<int>.from(existing.tags);

    final result = await showDialog<Set<int>>(
      context: context,
      builder: (_) => _AssignTagsDialog(initialSelected: selected),
    );
    if (result != null && mounted) {
      deps.bookmarksStore.setBookmarkTags(bmId, result);
    }
  }

  void _showShareImageCardDialog(SuraAyah verse) {
    showDialog<void>(
      context: context,
      builder: (_) => _AyahImageCardDialog(verse: verse),
    );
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
        deps.audioController.currentVerseListenable,
        deps.audioController.isActiveListenable,
      ]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final info = deps.contentService.getQuranInfo(settings.mushafType);
        final pageColors = resolvePageThemeColors(
          settings.pageAppearance,
          nightTextBrightness: settings.nightModeTextBrightness,
          nightBgBrightness: settings.nightModeBackgroundBrightness,
        );
        final isDarkUi = switch (settings.uiThemeMode) {
          UiThemeMode.dark => true,
          UiThemeMode.light => false,
          UiThemeMode.system => Theme.of(context).brightness == Brightness.dark,
        };
        final readerPalette = QuranReaderPalette.forDark(isDarkUi);
        final audioVerse = deps.audioController.currentVerseListenable.value;
        final isPlaying = deps.audioController.state.isPlaying;
        final isPageBookmarked = deps.bookmarksStore.isPageBookmarked(
          _currentPage,
        );
        final mediaSize = MediaQuery.sizeOf(context);
        final mediaPadding = MediaQuery.paddingOf(context);
        final isWide = mediaSize.width >= 720;
        final isTablet = mediaSize.width >= 640;
        final useDual =
            settings.isDualPageEnabled &&
            isWide &&
            settings.readerViewMode == ReaderViewMode.mushafPage;
        final totalPages = info.numberOfPages;
        final itemCount = useDual ? (totalPages + 1) ~/ 2 : totalPages;
        if (_lastUseDual != useDual || _lastTotalPages != totalPages) {
          _lastUseDual = useDual;
          _lastTotalPages = totalPages;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !_pageController.hasClients) return;
            final targetIdx = _indexForPage(_currentPage, useDual, totalPages);
            if ((_pageController.page?.round() ?? -1) != targetIdx) {
              _pageController.jumpToPage(targetIdx);
            }
          });
        }

        final showDock = _showChrome || deps.audioController.state.isActive;
        final topClearance = _showChrome
            ? (mediaPadding.top + 64.0 + 12.0)
            : (mediaPadding.top + 12.0);
        final dockReservedHeight = isTablet ? 184.0 : 176.0;
        final selectionReservedHeight = _selectedVerse != null ? 64.0 : 0.0;
        final bottomClearance =
            (showDock
                ? (mediaPadding.bottom + dockReservedHeight)
                : (mediaPadding.bottom + 16.0)) +
            selectionReservedHeight;

        final bookmarkedAyahKeys = {
          for (final b in deps.bookmarksStore.bookmarks)
            if (b.suraAyah != null) b.suraAyah!.key,
        };

        return Scaffold(
          backgroundColor: readerPalette.canvas,
          body: Stack(
            children: [
              // Subtle top ambient emerald radial glow
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 224,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topCenter,
                        radius: 1.15,
                        colors: [
                          readerPalette.glowStart,
                          readerPalette.glowMid,
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Main reading PageView (always RTL swipe like a physical Mushaf)
              PageView.builder(
                reverse: !context.isRtl,
                controller: _pageController,
                itemCount: itemCount,
                onPageChanged: (index) {
                  final page = _pageForIndex(index, useDual, totalPages);
                  setState(() {
                    _currentPage = page;
                    _selectedVerse = null;
                    _appearancePopoverOpen = false;
                  });
                  _recordPage(page);
                },
                itemBuilder: (context, index) {
                  final page = _pageForIndex(index, useDual, totalPages);
                  return _PageContentView(
                    page: page,
                    info: info,
                    settings: settings,
                    pageColors: pageColors,
                    readerPalette: readerPalette,
                    isDarkUi: isDarkUi,
                    useDual: useDual,
                    isWide: isWide,
                    isTablet: isTablet,
                    topClearance: topClearance,
                    bottomClearance: bottomClearance,
                    selectedVerse: _selectedVerse,
                    audioVerse: audioVerse,
                    isPlaying: isPlaying,
                    bookmarkedAyahKeys: bookmarkedAyahKeys,
                    onTapPage: () {
                      setState(() {
                        if (_appearancePopoverOpen) {
                          _appearancePopoverOpen = false;
                        } else {
                          _showChrome = !_showChrome;
                        }
                      });
                    },
                    onSelectVerse: (verse) => _handleSelectVerse(verse, info),
                    onOpenTranslationsManager: widget.onOpenTranslationsManager,
                    onOpenDataPrompt: widget.onOpenDataPrompt,
                  );
                },
              ),
              // Sticky Frosted Top App Bar
              if (_showChrome)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ReaderTopBar(
                    title: QuranDisplayData.getPageHeaderTitle(
                      info,
                      _currentPage,
                      useArabicNames: useArabic,
                    ),
                    subtitle:
                        '${l10n.pageNumber(_currentPage)} • ${QuranDisplayData.getJuzDisplayString(info, _currentPage, arabic: useArabic)}',
                    viewMode: settings.readerViewMode,
                    isBookmarked: isPageBookmarked,
                    isAppearanceOpen: _appearancePopoverOpen,
                    isDarkUi: isDarkUi,
                    palette: readerPalette,
                    appearanceLink: _appearanceLink,
                    onBack: () => Navigator.of(context).maybePop(),
                    onToggleViewMode: () {
                      if (_appearancePopoverOpen) {
                        setState(() => _appearancePopoverOpen = false);
                      }
                      _cycleViewMode(settings.readerViewMode);
                    },
                    onToggleBookmark: () {
                      if (_appearancePopoverOpen) {
                        setState(() => _appearancePopoverOpen = false);
                      }
                      final added = deps.bookmarksStore.togglePageBookmark(
                        _currentPage,
                      );
                      _showToast(
                        added
                            ? l10n.pageBookmarkedToast(_currentPage)
                            : l10n.bookmarkRemovedToast,
                      );
                    },
                    onToggleAppearance: _toggleAppearancePopover,
                  ),
                ),
              // Floating bottom controls: Ayah action pill + Glassmorphic Audio Dock
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedVerse != null)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: showDock ? 8 : (mediaPadding.bottom + 12),
                        ),
                        child: GlassAyahActionBar(
                          verse: _selectedVerse!,
                          isBookmarked: deps.bookmarksStore.isAyahBookmarked(
                            _selectedVerse!.sura,
                            _selectedVerse!.ayah,
                          ),
                          palette: readerPalette,
                          onPlay: () {
                            final v = _selectedVerse!;
                            deps.audioController.playFrom(v);
                          },
                          onToggleBookmark: () {
                            final v = _selectedVerse!;
                            deps.bookmarksStore.toggleAyahBookmark(
                              v.sura,
                              v.ayah,
                              _currentPage,
                            );
                          },
                          onTag: () => _showAssignTagsDialog(_selectedVerse!),
                          onTranslation: () =>
                              _showQuickTranslationSheet(_selectedVerse!),
                          onCopy: () async {
                            final v = _selectedVerse!;
                            final data = deps.contentService
                                .getSingleVerseWithTranslations(v.sura, v.ayah);
                            await deps.shareService.copyToClipboard(
                              deps.contentService.formatShareableVerseText(
                                data,
                              ),
                            );
                            if (context.mounted) {
                              _showToast(l10n.ayahCopied);
                            }
                          },
                          onShareText: () {
                            final v = _selectedVerse!;
                            final data = deps.contentService
                                .getSingleVerseWithTranslations(v.sura, v.ayah);
                            deps.shareService.shareText(
                              deps.contentService.formatShareableVerseText(
                                data,
                              ),
                            );
                          },
                          onShareImage: () =>
                              _showShareImageCardDialog(_selectedVerse!),
                          onDismiss: () =>
                              setState(() => _selectedVerse = null),
                        ),
                      ),
                    if (showDock)
                      AudioBar(
                        currentPage: _currentPage,
                        selectedVerse: _selectedVerse,
                        isDarkUi: isDarkUi,
                        onSelectQari: () =>
                            showQariPickerSheet(context, deps.audioController),
                      ),
                  ],
                ),
              ),
              // Outside-tap barrier & inline Appearance Popover
              if (_appearancePopoverOpen && _showChrome) ...[
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => setState(() => _appearancePopoverOpen = false),
                  ),
                ),
                ReaderAppearancePopover(
                  link: _appearanceLink,
                  isDarkUi: isDarkUi,
                  palette: readerPalette,
                  activeAppearance: settings.pageAppearance,
                  arabicFontSize: settings.arabicFontSize,
                  onToggleUiTheme: () {
                    final nextDark = !isDarkUi;
                    deps.settingsStore.setUiThemeMode(
                      nextDark ? UiThemeMode.dark : UiThemeMode.light,
                    );
                    if (nextDark) {
                      deps.settingsStore.setPageAppearance(
                        PageAppearance.night,
                      );
                    } else if (settings.pageAppearance ==
                        PageAppearance.night) {
                      deps.settingsStore.setPageAppearance(
                        PageAppearance.lightCream,
                      );
                    }
                  },
                  onSelectAppearance: (appearance) {
                    deps.settingsStore.setPageAppearance(appearance);
                  },
                  onDecreaseFontSize: () {
                    deps.settingsStore.setFontSizes(
                      arabicSize: settings.arabicFontSize - 2,
                      translationSize: settings.translationFontSize,
                    );
                  },
                  onIncreaseFontSize: () {
                    deps.settingsStore.setFontSizes(
                      arabicSize: settings.arabicFontSize + 2,
                      translationSize: settings.translationFontSize,
                    );
                  },
                ),
              ],
              // Floating toast notification
              if (_toastMessage != null)
                Positioned(
                  top: mediaPadding.top + 76,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: ReaderFloatingToast(
                      message: _toastMessage!,
                      palette: readerPalette,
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

class _PageContentView extends StatelessWidget {
  const _PageContentView({
    required this.page,
    required this.info,
    required this.settings,
    required this.pageColors,
    required this.readerPalette,
    required this.isDarkUi,
    required this.useDual,
    required this.isWide,
    required this.isTablet,
    required this.topClearance,
    required this.bottomClearance,
    required this.selectedVerse,
    required this.audioVerse,
    required this.isPlaying,
    required this.bookmarkedAyahKeys,
    required this.onTapPage,
    required this.onSelectVerse,
    required this.onOpenTranslationsManager,
    required this.onOpenDataPrompt,
  });

  final int page;
  final QuranInfo info;
  final QuranAppSettings settings;
  final PageThemeColors pageColors;
  final QuranReaderPalette readerPalette;
  final bool isDarkUi;
  final bool useDual;
  final bool isWide;
  final bool isTablet;
  final double topClearance;
  final double bottomClearance;
  final SuraAyah? selectedVerse;
  final SuraAyah? audioVerse;
  final bool isPlaying;
  final Set<String> bookmarkedAyahKeys;
  final VoidCallback onTapPage;
  final void Function(SuraAyah verse) onSelectVerse;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenDataPrompt;

  @override
  Widget build(BuildContext context) {
    final hPad = isTablet ? 24.0 : 12.0;

    Widget buildMushafCard(int p) => _MushafPageSurface(
      page: p,
      info: info,
      settings: settings,
      pageColors: pageColors,
      readerPalette: readerPalette,
      selectedVerse: selectedVerse,
      audioVerse: audioVerse,
      bookmarkedAyahKeys: bookmarkedAyahKeys,
      onTapPage: onTapPage,
      onSelectVerse: onSelectVerse,
      onOpenDataPrompt: onOpenDataPrompt,
    );

    final Widget mushafBody = useDual && page + 1 <= info.numberOfPages
        ? Row(
            textDirection: TextDirection.rtl,
            children: [
              Expanded(child: buildMushafCard(page)),
              const SizedBox(width: 12),
              Expanded(child: buildMushafCard(page + 1)),
            ],
          )
        : buildMushafCard(page);

    switch (settings.readerViewMode) {
      case ReaderViewMode.mushafPage:
        return Padding(
          padding: EdgeInsets.fromLTRB(hPad, topClearance, hPad, bottomClearance),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: useDual ? 1120 : 768),
              child: mushafBody,
            ),
          ),
        );
      case ReaderViewMode.translation:
        return _TranslationPageSurface(
          page: page,
          settings: settings,
          pageColors: pageColors,
          readerPalette: readerPalette,
          isDarkUi: isDarkUi,
          topClearance: topClearance,
          bottomClearance: bottomClearance,
          hPad: hPad,
          selectedVerse: selectedVerse,
          audioVerse: audioVerse,
          isPlaying: isPlaying,
          bookmarkedAyahKeys: bookmarkedAyahKeys,
          onSelectVerse: onSelectVerse,
          onOpenTranslationsManager: onOpenTranslationsManager,
        );
      case ReaderViewMode.splitMushafAndTranslation:
        final translation = _TranslationPageSurface(
          page: page,
          settings: settings,
          pageColors: pageColors,
          readerPalette: readerPalette,
          isDarkUi: isDarkUi,
          topClearance: 4,
          bottomClearance: 12,
          hPad: 4,
          selectedVerse: selectedVerse,
          audioVerse: audioVerse,
          isPlaying: isPlaying,
          bookmarkedAyahKeys: bookmarkedAyahKeys,
          onSelectVerse: onSelectVerse,
          onOpenTranslationsManager: onOpenTranslationsManager,
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(hPad, topClearance, hPad, bottomClearance),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(child: mushafBody),
                        const SizedBox(width: 12),
                        Expanded(child: translation),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(flex: 5, child: mushafBody),
                        const SizedBox(height: 12),
                        Expanded(flex: 4, child: translation),
                      ],
                    ),
            ),
          ),
        );
    }
  }
}

class _MushafPageSurface extends StatefulWidget {
  const _MushafPageSurface({
    required this.page,
    required this.info,
    required this.settings,
    required this.pageColors,
    required this.readerPalette,
    required this.selectedVerse,
    required this.audioVerse,
    required this.bookmarkedAyahKeys,
    required this.onTapPage,
    required this.onSelectVerse,
    required this.onOpenDataPrompt,
  });

  final int page;
  final QuranInfo info;
  final QuranAppSettings settings;
  final PageThemeColors pageColors;
  final QuranReaderPalette readerPalette;
  final SuraAyah? selectedVerse;
  final SuraAyah? audioVerse;
  final Set<String> bookmarkedAyahKeys;
  final VoidCallback onTapPage;
  final void Function(SuraAyah verse) onSelectVerse;
  final VoidCallback onOpenDataPrompt;

  @override
  State<_MushafPageSurface> createState() => _MushafPageSurfaceState();
}

class _MushafPageSurfaceState extends State<_MushafPageSurface> {
  AyahCoordinates? _ayahCoords;
  Size _imageSize = const Size(1024, 1656);
  String _imagePath = '';
  bool _imageExists = false;
  bool _checkingImage = true;
  int _metadataLoadToken = 0;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMetadata();
  }

  @override
  void didUpdateWidget(covariant _MushafPageSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page ||
        oldWidget.settings.mushafType != widget.settings.mushafType) {
      _loadMetadata();
    }
  }

  @override
  void dispose() {
    _disposeImageStream();
    super.dispose();
  }

  void _disposeImageStream() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _loadMetadata() {
    final deps = AppScope.of(context);
    final coords = deps.contentService.getAyahCoordinates(
      widget.page,
      widget.settings.mushafType,
    );
    final provider = deps.contentService.getPageProvider(
      widget.settings.mushafType,
    );
    final path = deps.contentService.getPageImageFilePath(
      widget.page,
      widget.settings.mushafType,
    );
    final fallbackSize = Size(
      provider.pageWidth.toDouble(),
      provider.pageWidth * 1.617,
    );
    final pathChanged = path != _imagePath;

    _ayahCoords = coords;
    _imagePath = path;
    if (pathChanged) {
      _disposeImageStream();
      _imageSize = fallbackSize;
      _imageExists = false;
      _checkingImage = true;
      final token = ++_metadataLoadToken;
      _resolveImageMetadataAsync(path, token);
    }
  }

  Future<void> _resolveImageMetadataAsync(String path, int token) async {
    final file = File(path);
    var exists = false;
    try {
      if (await file.exists()) {
        exists = await file.length() > 0;
      }
    } catch (_) {
      exists = false;
    }
    if (!mounted || token != _metadataLoadToken) return;

    setState(() {
      _imageExists = exists;
      _checkingImage = false;
    });

    if (!exists) return;

    _disposeImageStream();
    final stream = FileImage(file).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        final actualSize = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        info.dispose();
        if (!mounted || token != _metadataLoadToken) return;
        if (actualSize.width > 0 &&
            actualSize.height > 0 &&
            actualSize != _imageSize) {
          setState(() => _imageSize = actualSize);
        }
      },
      onError: (Object _, StackTrace? _) {},
    );
    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  void _handleLongPress(Offset localPos, Size boxSize) {
    final coords = _ayahCoords;
    if (coords == null || boxSize.isEmpty) return;

    final fitted = applyBoxFit(BoxFit.contain, _imageSize, boxSize);
    final destSize = fitted.destination;
    final dx = (boxSize.width - destSize.width) / 2;
    final dy = (boxSize.height - destSize.height) / 2;
    final relX = (localPos.dx - dx) / destSize.width;
    final relY = (localPos.dy - dy) / destSize.height;
    if (relX < 0 || relX > 1 || relY < 0 || relY > 1) return;

    final imageX = relX * _imageSize.width;
    final imageY = relY * _imageSize.height;
    final hit = coords.findAyahAt(imageX, imageY);
    if (hit != null) {
      widget.onSelectVerse(hit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final pageColors = widget.pageColors;

    final colorFilter = buildMushafImageColorFilter(
      widget.settings.pageAppearance,
      nightTextBrightness: widget.settings.nightModeTextBrightness,
      nightBgBrightness: widget.settings.nightModeBackgroundBrightness,
    );

    final footerPillBg = pageColors.isNight
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);

    return DecoratedBox(
      key: ValueKey('mushaf_paper_card_${widget.page}'),
      decoration: BoxDecoration(
        color: pageColors.backgroundColor,
        borderRadius: BorderRadius.circular(M3EShapes.mushafCardRadius),
        border: Border.all(color: pageColors.borderColor),
        boxShadow: [
          BoxShadow(
            color: widget.readerPalette.cardShadow,
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(M3EShapes.mushafCardRadius),
        child: Column(
          children: [
            if (widget.settings.showPageInfoOverlay)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: pageColors.borderColor),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        QuranDisplayData.getPageHeaderTitle(
                          widget.info,
                          widget.page,
                          useArabicNames: useArabic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: pageColors.headerFooterColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        QuranDisplayData.getJuzDisplayString(
                          widget.info,
                          widget.page,
                          arabic: useArabic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: pageColors.headerFooterColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _checkingImage
                  ? const SizedBox.shrink()
                  : !_imageExists
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_download_outlined,
                              size: 48,
                              color: pageColors.secondaryTextColor,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.mushafNotDownloaded,
                              style: TextStyle(
                                color: pageColors.primaryTextColor,
                                fontFamily: QuranTheme.uiFontFamily,
                                fontFamilyFallback: QuranTheme.uiFontFallback,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: widget.readerPalette.accent,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: widget.onOpenDataPrompt,
                              child: Text(l10n.downloadMushafBundle),
                            ),
                          ],
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final boxSize = constraints.biggest;
                        Widget img = Image.file(
                          File(_imagePath),
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        );
                        if (colorFilter != null) {
                          img = ColorFiltered(
                            colorFilter: colorFilter,
                            child: img,
                          );
                        }

                        return InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 3.0,
                          child: GestureDetector(
                            onTap: widget.onTapPage,
                            onLongPressStart: (details) => _handleLongPress(
                              details.localPosition,
                              boxSize,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  img,
                                  if (_ayahCoords != null)
                                    IgnorePointer(
                                      child: CustomPaint(
                                        painter: _AyahHighlightPainter(
                                          coordinates: _ayahCoords!,
                                          imageSize: _imageSize,
                                          selectedVerseKey:
                                              widget.selectedVerse?.key,
                                          audioVerseKey: widget.audioVerse?.key,
                                          bookmarkedAyahKeys:
                                              widget.bookmarkedAyahKeys,
                                          highlightColor:
                                              pageColors.highlightColor,
                                          markerBgColor:
                                              pageColors.markerBgColor,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (widget.settings.showPageInfoOverlay)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: pageColors.borderColor),
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: footerPillBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      useArabic
                          ? QuranDisplayData.toArabicNumber(widget.page)
                          : l10n.pageNumber(widget.page),
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: pageColors.headerFooterColor,
                      ),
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

class _AyahHighlightPainter extends CustomPainter {
  const _AyahHighlightPainter({
    required this.coordinates,
    required this.imageSize,
    required this.selectedVerseKey,
    required this.audioVerseKey,
    required this.bookmarkedAyahKeys,
    required this.highlightColor,
    required this.markerBgColor,
  });

  final AyahCoordinates coordinates;
  final Size imageSize;
  final String? selectedVerseKey;
  final String? audioVerseKey;
  final Set<String> bookmarkedAyahKeys;
  final Color highlightColor;
  final Color markerBgColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fitted = applyBoxFit(BoxFit.contain, imageSize, size);
    final dest = fitted.destination;
    final dx = (size.width - dest.width) / 2;
    final dy = (size.height - dest.height) / 2;
    final scaleX = dest.width / imageSize.width;
    final scaleY = dest.height / imageSize.height;

    void drawKey(String key, Color color) {
      final boundsList = coordinates.ayahCoordinates[key];
      if (boundsList == null) return;
      final paint = Paint()..color = color;
      for (final b in boundsList) {
        final rect = Rect.fromLTRB(
          dx + b.bounds.left * scaleX,
          dy + b.bounds.top * scaleY,
          dx + b.bounds.right * scaleX,
          dy + b.bounds.bottom * scaleY,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          paint,
        );
      }
    }

    for (final key in bookmarkedAyahKeys) {
      if (coordinates.ayahCoordinates.containsKey(key)) {
        drawKey(key, markerBgColor);
      }
    }
    if (audioVerseKey != null) {
      drawKey(audioVerseKey!, highlightColor);
    }
    if (selectedVerseKey != null) {
      drawKey(selectedVerseKey!, const Color(0x3810B981));
    }
  }

  @override
  bool shouldRepaint(covariant _AyahHighlightPainter oldDelegate) =>
      oldDelegate.selectedVerseKey != selectedVerseKey ||
      oldDelegate.audioVerseKey != audioVerseKey ||
      !setEquals(oldDelegate.bookmarkedAyahKeys, bookmarkedAyahKeys) ||
      oldDelegate.coordinates != coordinates ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.markerBgColor != markerBgColor;
}

class _TranslationPageSurface extends StatefulWidget {
  const _TranslationPageSurface({
    required this.page,
    required this.settings,
    required this.pageColors,
    required this.readerPalette,
    required this.isDarkUi,
    required this.topClearance,
    required this.bottomClearance,
    required this.hPad,
    required this.selectedVerse,
    required this.audioVerse,
    required this.isPlaying,
    required this.bookmarkedAyahKeys,
    required this.onSelectVerse,
    required this.onOpenTranslationsManager,
  });

  final int page;
  final QuranAppSettings settings;
  final PageThemeColors pageColors;
  final QuranReaderPalette readerPalette;
  final bool isDarkUi;
  final double topClearance;
  final double bottomClearance;
  final double hPad;
  final SuraAyah? selectedVerse;
  final SuraAyah? audioVerse;
  final bool isPlaying;
  final Set<String> bookmarkedAyahKeys;
  final void Function(SuraAyah verse) onSelectVerse;
  final VoidCallback onOpenTranslationsManager;

  @override
  State<_TranslationPageSurface> createState() =>
      _TranslationPageSurfaceState();
}

class _TranslationPageSurfaceState extends State<_TranslationPageSurface> {
  List<VerseWithTranslations> _verses = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadVerses();
  }

  @override
  void didUpdateWidget(covariant _TranslationPageSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page ||
        oldWidget.settings.mushafType != widget.settings.mushafType ||
        !listEquals(
          oldWidget.settings.activeTranslationFileNames,
          widget.settings.activeTranslationFileNames,
        )) {
      _loadVerses();
    }
  }

  void _loadVerses() {
    final deps = AppScope.of(context);
    _verses = deps.contentService.getVersesForPage(
      widget.page,
      widget.settings.mushafType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.settings;
    final palette = widget.readerPalette;
    final hasEmptyNotice = settings.activeTranslationFileNames.isEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 768),
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(
            widget.hPad,
            widget.topClearance,
            widget.hPad,
            widget.bottomClearance + 16,
          ),
          itemCount: _verses.length + (hasEmptyNotice ? 1 : 0),
          itemBuilder: (context, index) {
            if (hasEmptyNotice && index == 0) {
              return Padding(
                padding: EdgeInsets.only(bottom: _verses.isEmpty ? 0 : 12),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(
                      M3EShapes.segmentedOuterRadius,
                    ),
                    border: Border.all(color: palette.border),
                    boxShadow: [
                      BoxShadow(
                        color: palette.cardShadow,
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.noActiveTranslations,
                        style: TextStyle(
                          fontFamily: QuranTheme.uiFontFamily,
                          fontFamilyFallback: QuranTheme.uiFontFallback,
                          fontSize: 13,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.accent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: widget.onOpenTranslationsManager,
                        child: Text(l10n.openTranslationManager),
                      ),
                    ],
                  ),
                ),
              );
            }
            final vIdx = hasEmptyNotice ? index - 1 : index;
            final verse = _verses[vIdx];
            final sa = SuraAyah(verse.sura, verse.ayah);
            final isSelected = widget.selectedVerse == sa;
            final isAudio = widget.audioVerse == sa;
            final isActive = isSelected || isAudio;
            final isBookmarked = widget.bookmarkedAyahKeys.contains(sa.key);
            final isFirstInGroup = vIdx == 0 || verse.ayah == 1;
            final isLastInGroup =
                vIdx == _verses.length - 1 || _verses[vIdx + 1].ayah == 1;
            final bottomGap = vIdx == _verses.length - 1
                ? 0.0
                : (_verses[vIdx + 1].ayah == 1 ? 12.0 : M3EShapes.groupGap);

            final card = SegmentedListItem(
              isFirst: isFirstInGroup,
              isLast: isLastInGroup,
              isActive: isActive,
              palette: palette,
              tapKey: ValueKey('translation_ayah_card_${verse.sura}_${verse.ayah}'),
              padding: const EdgeInsets.all(20),
              onTap: () => widget.onSelectVerse(sa),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? palette.accent
                              : palette.subtleSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${verse.sura}:${verse.ayah}',
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isActive
                                ? Colors.white
                                : palette.textSecondary,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isBookmarked) ...[
                            Icon(
                              Icons.bookmark_rounded,
                              size: 16,
                              color: palette.accentDark,
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (isAudio && widget.isPlaying)
                            PlayingIndicatorBadge(
                              label: l10n.playingNow,
                              color: palette.accentDark,
                              dotColor: palette.accent,
                            ),
                        ],
                      ),
                    ],
                  ),
                  if (settings.showArabicInTranslation &&
                      verse.arabicText.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${verse.arabicText} ',
                            style: QuranTheme.arabicCalligraphyStyle(
                              fontSize: settings.arabicFontSize,
                              height: 2.0,
                              color: palette.textPrimary,
                            ),
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: AyahEndBadge(
                              ayah: verse.ayah,
                              isActive: isActive,
                              activeColor: palette.accent,
                              inactiveBgColor: widget.isDarkUi
                                  ? palette.accent.withValues(alpha: 0.2)
                                  : palette.accent.withValues(alpha: 0.12),
                              inactiveTextColor: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                    ),
                  ],
                  for (final tr in verse.translations) ...[
                    const SizedBox(height: 12),
                    Text(
                      tr.translatorName,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: palette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr.text.text,
                      style: TextStyle(
                        fontFamily: QuranTheme.uiFontFamily,
                        fontFamilyFallback: QuranTheme.uiFontFallback,
                        fontSize: settings.translationFontSize,
                        height: 1.6,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            );

            final itemWidget = verse.ayah == 1
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SurahOpeningBanner(
                        sura: verse.sura,
                        arabicFontSize: settings.arabicFontSize,
                        textColor: palette.textPrimary,
                        mutedColor: palette.textMuted,
                        borderColor: palette.border,
                        accentColor: palette.accentDark,
                        backgroundColor: palette.surface,
                      ),
                      card,
                    ],
                  )
                : card;

            return Padding(
              padding: EdgeInsets.only(bottom: bottomGap),
              child: itemWidget,
            );
          },
        ),
      ),
    );
  }
}

class _AyahImageCardDialog extends StatefulWidget {
  const _AyahImageCardDialog({required this.verse});

  final SuraAyah verse;

  @override
  State<_AyahImageCardDialog> createState() => _AyahImageCardDialogState();
}

class _AyahImageCardDialogState extends State<_AyahImageCardDialog> {
  final GlobalKey _cardKey = GlobalKey();
  late VerseWithTranslations _verseData;
  String? _statusText;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _verseData = AppScope.of(context).contentService
        .getSingleVerseWithTranslations(widget.verse.sura, widget.verse.ayah);
  }

  Future<void> _captureAndShare() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final useArabic = context.isArabicLocale;
    final image = await boundary.toImage(pixelRatio: 2.5);
    final ByteData? byteData;
    try {
      byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
    if (byteData == null || !mounted) return;
    final bytes = byteData.buffer.asUint8List();
    try {
      final savedPath = await AppScope.of(context).shareService.sharePngImage(
        bytes,
        'quran_${widget.verse.sura}_${widget.verse.ayah}.png',
        caption:
            '${QuranDisplayData.getSuraName(widget.verse.sura, wantPrefix: true, useArabicNames: useArabic)} (${widget.verse.sura}:${widget.verse.ayah})',
      );
      if (mounted) {
        setState(() => _statusText = savedPath);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusText = e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final data = _verseData;

    return AlertDialog(
      title: Text(l10n.shareAyahImageCard),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: _cardKey,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: QuranColors.tealDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: QuranColors.goldAccent, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            QuranDisplayData.getSuraName(
                              widget.verse.sura,
                              wantPrefix: true,
                              useArabicNames: useArabic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: QuranColors.goldAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${QuranDisplayData.getSuraArabicTitle(widget.verse.sura)} • ${widget.verse.sura}:${widget.verse.ayah}',
                          style: const TextStyle(
                            color: QuranColors.goldAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    if (data.arabicText.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${data.arabicText} ﴿${QuranDisplayData.toArabicNumber(widget.verse.ayah)}﴾',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.8,
                        ),
                      ),
                    ],
                    if (data.translations.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        data.translations.first.text.text,
                        style: const TextStyle(
                          color: Color(0xFFE0F2F1),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '— ${data.translations.first.translatorName}',
                        style: const TextStyle(
                          color: QuranColors.goldAccent,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_statusText != null) ...[
              const SizedBox(height: 8),
              Text(_statusText!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
        FilledButton.icon(
          onPressed: _captureAndShare,
          icon: const Icon(Icons.share),
          label: Text(l10n.shareOrSavePng),
        ),
      ],
    );
  }
}

class _AssignTagsDialog extends StatefulWidget {
  const _AssignTagsDialog({required this.initialSelected});

  final Set<int> initialSelected;

  @override
  State<_AssignTagsDialog> createState() => _AssignTagsDialogState();
}

class _AssignTagsDialogState extends State<_AssignTagsDialog> {
  final TextEditingController _newTagController = TextEditingController();
  late final Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<int>.from(widget.initialSelected);
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final tags = deps.bookmarksStore.tags;

    return AlertDialog(
      title: Text(l10n.assignTags),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final tag in tags)
              CheckboxListTile(
                dense: true,
                value: _selected.contains(tag.id),
                title: Text(tag.name),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _selected.add(tag.id);
                    } else {
                      _selected.remove(tag.id);
                    }
                  });
                },
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newTagController,
                    decoration: InputDecoration(
                      hintText: l10n.newTag,
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.addTag,
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final id = deps.bookmarksStore.addTag(
                      _newTagController.text.trim(),
                    );
                    if (id > 0) {
                      _newTagController.clear();
                      setState(() => _selected.add(id));
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
