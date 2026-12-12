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
import '../settings/reader_appearance_settings.dart';
import '../theme/quran_theme.dart';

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
  late PageController _pageController;
  late int _currentPage;
  bool _showChrome = true;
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
    _pageController = PageController(initialPage: (_currentPage - 1).clamp(0, 9999));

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
    if (identical(_audioController?.onActiveVerseChanged, _verseCallback)) {
      _audioController?.onActiveVerseChanged = null;
    }
    _pageController.dispose();
    super.dispose();
  }

  void _recordPage(int page) {
    final deps = AppScope.of(context);
    deps.settingsStore.setLastPage(deps.settingsStore.settings.mushafType, page);
    deps.bookmarksStore.recordRecentPage(page);
  }

  void _cycleViewMode(ReaderViewMode current) {
    final next = switch (current) {
      ReaderViewMode.mushafPage => ReaderViewMode.translation,
      ReaderViewMode.translation => ReaderViewMode.splitMushafAndTranslation,
      ReaderViewMode.splitMushafAndTranslation => ReaderViewMode.mushafPage,
    };
    AppScope.of(context).settingsStore.setReaderViewMode(next);
  }

  void _showThemeSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: SingleChildScrollView(child: ReaderAppearanceSettings()),
        ),
      ),
    );
  }

  void _showQuickTranslationSheet(SuraAyah verse) {
    final deps = AppScope.of(context);
    final data =
        deps.contentService.getSingleVerseWithTranslations(verse.sura, verse.ayah);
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
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(height: 1.8),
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
    final bmId = deps.bookmarksStore
        .addOrGetAyahBookmark(verse.sura, verse.ayah, _currentPage);
    final existing =
        deps.bookmarksStore.bookmarks.firstWhere((b) => b.id == bmId);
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
        final audioVerse = deps.audioController.currentVerseListenable.value;
        final isPageBookmarked = deps.bookmarksStore.isPageBookmarked(_currentPage);
        final isWide = MediaQuery.sizeOf(context).width >= 720;
        final useDual = settings.isDualPageEnabled &&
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

        return Scaffold(
          backgroundColor: pageColors.backgroundColor,
          appBar: _showChrome
              ? AppBar(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QuranDisplayData.getPageHeaderTitle(
                          info,
                          _currentPage,
                          useArabicNames: useArabic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${l10n.pageNumber(_currentPage)} • ${QuranDisplayData.getJuzDisplayString(info, _currentPage, arabic: useArabic)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      key: const ValueKey('reader_view_mode_button'),
                      tooltip: switch (settings.readerViewMode) {
                        ReaderViewMode.mushafPage => l10n.viewModeMushaf,
                        ReaderViewMode.translation => l10n.viewModeTranslation,
                        ReaderViewMode.splitMushafAndTranslation =>
                          l10n.viewModeSplit,
                      },
                      icon: Icon(switch (settings.readerViewMode) {
                        ReaderViewMode.mushafPage => Icons.menu_book_outlined,
                        ReaderViewMode.translation => Icons.translate,
                        ReaderViewMode.splitMushafAndTranslation =>
                          Icons.vertical_split,
                      }),
                      onPressed: () => _cycleViewMode(settings.readerViewMode),
                    ),
                    IconButton(
                      key: const ValueKey('reader_bookmark_button'),
                      tooltip: l10n.bookmarks,
                      icon: Icon(
                        isPageBookmarked
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                      ),
                      onPressed: () =>
                          deps.bookmarksStore.togglePageBookmark(_currentPage),
                    ),
                    IconButton(
                      key: const ValueKey('reader_theme_button'),
                      tooltip: l10n.pageTheme,
                      icon: const Icon(Icons.palette_outlined),
                      onPressed: _showThemeSheet,
                    ),
                  ],
                )
              : null,
          body: Stack(
            children: [
              PageView.builder(
                reverse: !context.isRtl,
                controller: _pageController,
                itemCount: itemCount,
                onPageChanged: (index) {
                  final page = _pageForIndex(index, useDual, totalPages);
                  setState(() {
                    _currentPage = page;
                    _selectedVerse = null;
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
                    useDual: useDual,
                    isWide: isWide,
                    selectedVerse: _selectedVerse,
                    audioVerse: audioVerse,
                    bookmarkedAyahKeys: {
                      for (final b in deps.bookmarksStore.bookmarks)
                        if (b.suraAyah != null) b.suraAyah!.key,
                    },
                    onTapPage: () =>
                        setState(() => _showChrome = !_showChrome),
                    onSelectVerse: (verse) => setState(() {
                      _selectedVerse = verse;
                      _showChrome = true;
                    }),
                    onOpenTranslationsManager:
                        widget.onOpenTranslationsManager,
                    onOpenDataPrompt: widget.onOpenDataPrompt,
                  );
                },
              ),
              if (_selectedVerse != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: _AyahSelectionActionBar(
                    verse: _selectedVerse!,
                    isBookmarked: deps.bookmarksStore.isAyahBookmarked(
                      _selectedVerse!.sura,
                      _selectedVerse!.ayah,
                    ),
                    onPlay: () {
                      final v = _selectedVerse!;
                      deps.audioController.playFrom(v);
                    },
                    onToggleBookmark: () {
                      final v = _selectedVerse!;
                      deps.bookmarksStore
                          .toggleAyahBookmark(v.sura, v.ayah, _currentPage);
                    },
                    onTag: () => _showAssignTagsDialog(_selectedVerse!),
                    onTranslation: () =>
                        _showQuickTranslationSheet(_selectedVerse!),
                    onCopy: () async {
                      final v = _selectedVerse!;
                      final data = deps.contentService
                          .getSingleVerseWithTranslations(v.sura, v.ayah);
                      await deps.shareService.copyToClipboard(
                        deps.contentService.formatShareableVerseText(data),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.ayahCopied)),
                        );
                      }
                    },
                    onShareText: () {
                      final v = _selectedVerse!;
                      final data = deps.contentService
                          .getSingleVerseWithTranslations(v.sura, v.ayah);
                      deps.shareService.shareText(
                        deps.contentService.formatShareableVerseText(data),
                      );
                    },
                    onShareImage: () =>
                        _showShareImageCardDialog(_selectedVerse!),
                    onDismiss: () => setState(() => _selectedVerse = null),
                  ),
                ),
            ],
          ),
          bottomNavigationBar:
              (_showChrome || deps.audioController.state.isActive) &&
                      _selectedVerse == null
                  ? AudioBar(
                      currentPage: _currentPage,
                      onSelectQari: () =>
                          showQariPickerSheet(context, deps.audioController),
                    )
                  : null,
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
    required this.useDual,
    required this.isWide,
    required this.selectedVerse,
    required this.audioVerse,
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
  final bool useDual;
  final bool isWide;
  final SuraAyah? selectedVerse;
  final SuraAyah? audioVerse;
  final Set<String> bookmarkedAyahKeys;
  final VoidCallback onTapPage;
  final void Function(SuraAyah verse) onSelectVerse;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenDataPrompt;

  @override
  Widget build(BuildContext context) {
    final mushaf = useDual && page + 1 <= info.numberOfPages
        ? Row(
            textDirection: TextDirection.rtl,
            children: [
              Expanded(
                child: _MushafPageSurface(
                  page: page,
                  info: info,
                  settings: settings,
                  pageColors: pageColors,
                  selectedVerse: selectedVerse,
                  audioVerse: audioVerse,
                  bookmarkedAyahKeys: bookmarkedAyahKeys,
                  onTapPage: onTapPage,
                  onSelectVerse: onSelectVerse,
                  onOpenDataPrompt: onOpenDataPrompt,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _MushafPageSurface(
                  page: page + 1,
                  info: info,
                  settings: settings,
                  pageColors: pageColors,
                  selectedVerse: selectedVerse,
                  audioVerse: audioVerse,
                  bookmarkedAyahKeys: bookmarkedAyahKeys,
                  onTapPage: onTapPage,
                  onSelectVerse: onSelectVerse,
                  onOpenDataPrompt: onOpenDataPrompt,
                ),
              ),
            ],
          )
        : _MushafPageSurface(
            page: page,
            info: info,
            settings: settings,
            pageColors: pageColors,
            selectedVerse: selectedVerse,
            audioVerse: audioVerse,
            bookmarkedAyahKeys: bookmarkedAyahKeys,
            onTapPage: onTapPage,
            onSelectVerse: onSelectVerse,
            onOpenDataPrompt: onOpenDataPrompt,
          );

    switch (settings.readerViewMode) {
      case ReaderViewMode.mushafPage:
        return mushaf;
      case ReaderViewMode.translation:
        return _TranslationPageSurface(
          page: page,
          settings: settings,
          pageColors: pageColors,
          selectedVerse: selectedVerse,
          audioVerse: audioVerse,
          onSelectVerse: onSelectVerse,
          onOpenTranslationsManager: onOpenTranslationsManager,
        );
      case ReaderViewMode.splitMushafAndTranslation:
        final translation = _TranslationPageSurface(
          page: page,
          settings: settings,
          pageColors: pageColors,
          selectedVerse: selectedVerse,
          audioVerse: audioVerse,
          onSelectVerse: onSelectVerse,
          onOpenTranslationsManager: onOpenTranslationsManager,
        );
        return isWide
            ? Row(
                children: [
                  Expanded(child: mushaf),
                  const VerticalDivider(width: 1),
                  Expanded(child: translation),
                ],
              )
            : Column(
                children: [
                  Expanded(flex: 5, child: mushaf),
                  const Divider(height: 1),
                  Expanded(flex: 4, child: translation),
                ],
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

  void _loadMetadata() {
    final deps = AppScope.of(context);
    final coords = deps.contentService
        .getAyahCoordinates(widget.page, widget.settings.mushafType);
    final provider = deps.contentService.getPageProvider(widget.settings.mushafType);
    final path = deps.contentService
        .getPageImageFilePath(widget.page, widget.settings.mushafType);
    final file = File(path);
    _ayahCoords = coords;
    _imagePath = path;
    _imageExists = file.existsSync() && file.lengthSync() > 0;
    _imageSize = Size(
      provider.pageWidth.toDouble(),
      provider.pageWidth * 1.617,
    );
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

    if (!_imageExists) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_download_outlined,
                size: 48,
                color: widget.pageColors.secondaryTextColor,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.mushafNotDownloaded,
                style: TextStyle(color: widget.pageColors.primaryTextColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: widget.onOpenDataPrompt,
                child: Text(l10n.downloadMushafBundle),
              ),
            ],
          ),
        ),
      );
    }

    final colorFilter = buildMushafImageColorFilter(
      widget.settings.pageAppearance,
      nightTextBrightness: widget.settings.nightModeTextBrightness,
      nightBgBrightness: widget.settings.nightModeBackgroundBrightness,
    );

    return Container(
      color: widget.pageColors.backgroundColor,
      child: Column(
        children: [
          if (widget.settings.showPageInfoOverlay)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: widget.pageColors.headerFooterColor,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    QuranDisplayData.getJuzDisplayString(
                      widget.info,
                      widget.page,
                      arabic: useArabic,
                    ),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: widget.pageColors.headerFooterColor,
                        ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final boxSize = constraints.biggest;
                Widget img = Image.file(
                  File(_imagePath),
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                );
                if (colorFilter != null) {
                  img = ColorFiltered(colorFilter: colorFilter, child: img);
                }

                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: GestureDetector(
                    onTap: widget.onTapPage,
                    onLongPressStart: (details) =>
                        _handleLongPress(details.localPosition, boxSize),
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
                                selectedVerseKey: widget.selectedVerse?.key,
                                audioVerseKey: widget.audioVerse?.key,
                                bookmarkedAyahKeys: widget.bookmarkedAyahKeys,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.settings.showPageInfoOverlay)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                useArabic
                    ? QuranDisplayData.toArabicNumber(widget.page)
                    : '${widget.page}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: widget.pageColors.headerFooterColor,
                    ),
              ),
            ),
        ],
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
  });

  final AyahCoordinates coordinates;
  final Size imageSize;
  final String? selectedVerseKey;
  final String? audioVerseKey;
  final Set<String> bookmarkedAyahKeys;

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
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          paint,
        );
      }
    }

    for (final key in bookmarkedAyahKeys) {
      if (coordinates.ayahCoordinates.containsKey(key)) {
        drawKey(key, QuranColors.ayahBookmarkHighlight);
      }
    }
    if (audioVerseKey != null) {
      drawKey(audioVerseKey!, QuranColors.ayahAudioHighlight);
    }
    if (selectedVerseKey != null) {
      drawKey(selectedVerseKey!, QuranColors.ayahSelectionHighlight);
    }
  }

  @override
  bool shouldRepaint(covariant _AyahHighlightPainter oldDelegate) =>
      oldDelegate.selectedVerseKey != selectedVerseKey ||
      oldDelegate.audioVerseKey != audioVerseKey ||
      !setEquals(oldDelegate.bookmarkedAyahKeys, bookmarkedAyahKeys) ||
      oldDelegate.coordinates != coordinates;
}

class _TranslationPageSurface extends StatefulWidget {
  const _TranslationPageSurface({
    required this.page,
    required this.settings,
    required this.pageColors,
    required this.selectedVerse,
    required this.audioVerse,
    required this.onSelectVerse,
    required this.onOpenTranslationsManager,
  });

  final int page;
  final QuranAppSettings settings;
  final PageThemeColors pageColors;
  final SuraAyah? selectedVerse;
  final SuraAyah? audioVerse;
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
    _verses = deps.contentService
        .getVersesForPage(widget.page, widget.settings.mushafType);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.settings;
    final pageColors = widget.pageColors;

    return Container(
      color: pageColors.backgroundColor,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        itemCount:
            _verses.length + (settings.activeTranslationFileNames.isEmpty ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (settings.activeTranslationFileNames.isEmpty && index == 0) {
            return Card(
              color: pageColors.cardSurfaceColor,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.noActiveTranslations,
                      style: TextStyle(color: pageColors.primaryTextColor),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: widget.onOpenTranslationsManager,
                      child: Text(l10n.openTranslationManager),
                    ),
                  ],
                ),
              ),
            );
          }
          final vIdx = settings.activeTranslationFileNames.isEmpty
              ? index - 1
              : index;
          final verse = _verses[vIdx];
          final sa = SuraAyah(verse.sura, verse.ayah);
          final isSelected = widget.selectedVerse == sa;
          final isAudio = widget.audioVerse == sa;

          return Card(
            color: isSelected
                ? QuranColors.ayahSelectionHighlight
                : (isAudio
                    ? QuranColors.ayahAudioHighlight
                    : pageColors.cardSurfaceColor),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => widget.onSelectVerse(sa),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${verse.sura}:${verse.ayah}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: pageColors.headerFooterColor,
                          ),
                    ),
                    if (settings.showArabicInTranslation &&
                        verse.arabicText.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${verse.arabicText} ﴿${QuranDisplayData.toArabicNumber(verse.ayah)}﴾',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: settings.arabicFontSize,
                          height: 1.8,
                          color: pageColors.primaryTextColor,
                        ),
                      ),
                    ],
                    for (final tr in verse.translations) ...[
                      const SizedBox(height: 8),
                      Text(
                        tr.translatorName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: pageColors.headerFooterColor,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr.text.text,
                        style: TextStyle(
                          fontSize: settings.translationFontSize,
                          height: 1.5,
                          color: pageColors.secondaryTextColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AyahSelectionActionBar extends StatelessWidget {
  const _AyahSelectionActionBar({
    required this.verse,
    required this.isBookmarked,
    required this.onPlay,
    required this.onToggleBookmark,
    required this.onTag,
    required this.onTranslation,
    required this.onCopy,
    required this.onShareText,
    required this.onShareImage,
    required this.onDismiss,
  });

  final SuraAyah verse;
  final bool isBookmarked;
  final VoidCallback onPlay;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTag;
  final VoidCallback onTranslation;
  final VoidCallback onCopy;
  final VoidCallback onShareText;
  final VoidCallback onShareImage;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.playFromHere,
                      icon: const Icon(Icons.play_arrow),
                      onPressed: onPlay,
                    ),
                    IconButton(
                      key: const ValueKey('ayah_bookmark_button'),
                      tooltip: l10n.bookmarks,
                      icon: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      onPressed: onToggleBookmark,
                    ),
                    IconButton(
                      tooltip: l10n.tagAyah,
                      icon: const Icon(Icons.label_outline),
                      onPressed: onTag,
                    ),
                    IconButton(
                      tooltip: l10n.quickTranslation,
                      icon: const Icon(Icons.translate),
                      onPressed: onTranslation,
                    ),
                    IconButton(
                      tooltip: l10n.copyAyah,
                      icon: const Icon(Icons.copy),
                      onPressed: onCopy,
                    ),
                    IconButton(
                      tooltip: l10n.shareText,
                      icon: const Icon(Icons.share),
                      onPressed: onShareText,
                    ),
                    IconButton(
                      tooltip: l10n.shareImage,
                      icon: const Icon(Icons.image_outlined),
                      onPressed: onShareImage,
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.close,
              icon: const Icon(Icons.close),
              onPressed: onDismiss,
            ),
          ],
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
    _verseData = AppScope.of(context).contentService.getSingleVerseWithTranslations(
          widget.verse.sura,
          widget.verse.ayah,
        );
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
              Text(
                _statusText!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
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
                    final id = deps.bookmarksStore
                        .addTag(_newTagController.text.trim());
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
