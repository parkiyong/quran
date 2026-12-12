import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/data/quran_info.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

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
  int? _selectedTagId;

  Future<void> _showJumpDialog(QuranInfo info) async {
    final result = await showDialog<(int, SuraAyah?)>(
      context: context,
      builder: (_) => _JumpToPageOrVerseDialog(quranInfo: info),
    );
    if (result != null) {
      widget.onOpenPage(result.$1, result.$2);
    }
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

    return ListenableBuilder(
      listenable: Listenable.merge([deps.settingsStore, deps.bookmarksStore]),
      builder: (context, _) {
        final settings = deps.settingsStore.settings;
        final info = deps.contentService.getQuranInfo(settings.mushafType);
        final lastPage = deps.settingsStore.getLastPage(settings.mushafType);

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.appTitle),
              actions: [
                IconButton(
                  key: const ValueKey('home_search_button'),
                  tooltip: l10n.search,
                  icon: const Icon(Icons.search),
                  onPressed: widget.onOpenSearch,
                ),
                IconButton(
                  key: const ValueKey('home_jump_button'),
                  tooltip: l10n.jumpToPageOrVerse,
                  icon: const Icon(Icons.shortcut_rounded),
                  onPressed: () => _showJumpDialog(info),
                ),
                PopupMenuButton<String>(
                  key: const ValueKey('home_menu_button'),
                  onSelected: (value) {
                    switch (value) {
                      case 'mushaf':
                        widget.onOpenMushafSelector();
                      case 'translations':
                        widget.onOpenTranslationsManager();
                      case 'audio':
                        widget.onOpenAudioManager();
                      case 'settings':
                        widget.onOpenSettings();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'mushaf',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.menu_book_outlined),
                        title: Text(l10n.mushafEdition),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'translations',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.translate_outlined),
                        title: Text(l10n.translations),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'audio',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.headphones_outlined),
                        title: Text(l10n.audioManager),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'settings',
                      child: ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.settings_outlined),
                        title: Text(l10n.settings),
                      ),
                    ),
                  ],
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: l10n.surahs),
                  Tab(text: l10n.juz),
                  Tab(text: l10n.bookmarks),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _SurahsTab(
                  info: info,
                  lastPage: lastPage,
                  recentPages: deps.bookmarksStore.recentPages,
                  onOpenPage: (p) => widget.onOpenPage(p, null),
                ),
                _JuzTab(
                  info: info,
                  onOpenPage: widget.onOpenPage,
                ),
                _BookmarksTab(
                  info: info,
                  bookmarks: deps.bookmarksStore.bookmarks,
                  tags: deps.bookmarksStore.tags,
                  selectedTagId: _selectedTagId,
                  onSelectTag: (id) => setState(() => _selectedTagId = id),
                  onAddTag: () => _showTagDialog(),
                  onEditTag: (t) => _showTagDialog(existing: t),
                  onOpenBookmark: (b) => widget.onOpenPage(b.page, b.suraAyah),
                  onDeleteBookmark: deps.bookmarksStore.removeBookmark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SurahsTab extends StatelessWidget {
  const _SurahsTab({
    required this.info,
    required this.lastPage,
    required this.recentPages,
    required this.onOpenPage,
  });

  final QuranInfo info;
  final int lastPage;
  final List<RecentPage> recentPages;
  final void Function(int page) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: QuranConstants.numberOfSuras + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(
                      Icons.auto_stories,
                      color: QuranColors.tealDark,
                    ),
                    title: Text(
                      l10n.continueReading,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${QuranDisplayData.getPageHeaderTitle(info, lastPage, useArabicNames: useArabic)} • ${l10n.pageNumber(lastPage)}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => onOpenPage(lastPage),
                  ),
                ),
                if (recentPages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final rp in recentPages) ...[
                          ActionChip(
                            label: Text(l10n.pageNumber(rp.page)),
                            onPressed: () => onOpenPage(rp.page),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        final sura = index;
        final page = info.getPageNumberForSura(sura);
        final ayahs = info.getNumberOfAyahs(sura);
        final typeLabel = info.isMakki(sura) ? l10n.makki : l10n.madani;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              useArabic ? QuranDisplayData.toArabicNumber(sura) : '$sura',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
          ),
          title: Text(
            QuranDisplayData.getSuraName(sura, useArabicNames: useArabic),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text('$typeLabel • ${l10n.ayahCount(ayahs)}'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                QuranDisplayData.getSuraArabicName(sura),
                style: Theme.of(context).textTheme.titleMedium,
                textDirection: TextDirection.rtl,
              ),
              Text(
                l10n.pageNumber(page),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          onTap: () => onOpenPage(page),
        );
      },
    );
  }
}

class _JuzTab extends StatelessWidget {
  const _JuzTab({
    required this.info,
    required this.onOpenPage,
  });

  final QuranInfo info;
  final void Function(int page, SuraAyah? verse) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: QuranConstants.juzCount,
      itemBuilder: (context, juzIdx) {
        final juz = juzIdx + 1;
        final startPage = info.getStartingPageForJuz(juz);
        final firstQuarter = juzIdx * 8;

        return ExpansionTile(
          title: Text(
            l10n.juzNumber(juz),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(l10n.pageNumber(startPage)),
          children: [
            for (var q = 0; q < 8 && (firstQuarter + q) < info.quarters.length; q++)
              Builder(
                builder: (context) {
                  final qIdx = firstQuarter + q;
                  final verse = info.quarters[qIdx];
                  final page = info.getPageFromSuraAyah(verse.sura, verse.ayah);
                  final hizb = (qIdx ~/ 4) + 1;
                  final quarterInHizb = (qIdx % 4) + 1;

                  return ListTile(
                    dense: true,
                    title: Text(
                      QuranDisplayData.getQuarterPrefix(qIdx),
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${l10n.hizbQuarter(hizb, quarterInHizb)} • ${QuranDisplayData.getSuraName(verse.sura, useArabicNames: useArabic)} ${verse.sura}:${verse.ayah}',
                    ),
                    trailing: Text(l10n.pageNumber(page)),
                    onTap: () => onOpenPage(page, verse),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({
    required this.info,
    required this.bookmarks,
    required this.tags,
    required this.selectedTagId,
    required this.onSelectTag,
    required this.onAddTag,
    required this.onEditTag,
    required this.onOpenBookmark,
    required this.onDeleteBookmark,
  });

  final QuranInfo info;
  final List<Bookmark> bookmarks;
  final List<Tag> tags;
  final int? selectedTagId;
  final void Function(int? tagId) onSelectTag;
  final VoidCallback onAddTag;
  final void Function(Tag tag) onEditTag;
  final void Function(Bookmark bookmark) onOpenBookmark;
  final void Function(int bookmarkId) onDeleteBookmark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;
    final filtered = selectedTagId == null
        ? bookmarks
        : bookmarks.where((b) => b.tags.contains(selectedTagId)).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                selected: selectedTagId == null,
                label: Text(l10n.allBookmarks),
                onSelected: (_) => onSelectTag(null),
              ),
              const SizedBox(width: 8),
              for (final tag in tags) ...[
                InputChip(
                  selected: selectedTagId == tag.id,
                  label: Text(tag.name),
                  onSelected: (_) =>
                      onSelectTag(selectedTagId == tag.id ? null : tag.id),
                  deleteIcon: const Icon(Icons.edit, size: 16),
                  deleteButtonTooltipMessage: l10n.editTag,
                  onDeleted: () => onEditTag(tag),
                ),
                const SizedBox(width: 8),
              ],
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text(l10n.addTag),
                onPressed: onAddTag,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bookmark_border, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noBookmarksYet,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.noBookmarksSubtitle,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final b = filtered[index];
                    final title = b.isPageBookmark
                        ? l10n.pageBookmark(b.page)
                        : '${QuranDisplayData.getSuraName(b.sura!, wantPrefix: true, useArabicNames: useArabic)} ${b.sura}:${b.ayah}';
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          b.isPageBookmark
                              ? Icons.bookmark
                              : Icons.bookmark_added,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(title),
                        subtitle: Text(
                          '${l10n.pageNumber(b.page)} • ${QuranDisplayData.getJuzDisplayString(info, b.page, arabic: useArabic)}',
                        ),
                        trailing: IconButton(
                          tooltip: l10n.delete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => onDeleteBookmark(b.id),
                        ),
                        onTap: () => onOpenBookmark(b),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _JumpToPageOrVerseDialog extends StatefulWidget {
  const _JumpToPageOrVerseDialog({required this.quranInfo});

  final QuranInfo quranInfo;

  @override
  State<_JumpToPageOrVerseDialog> createState() =>
      _JumpToPageOrVerseDialogState();
}

class _JumpToPageOrVerseDialogState extends State<_JumpToPageOrVerseDialog> {
  int _tab = 0;
  final TextEditingController _pageController = TextEditingController();
  int _selectedSura = 1;
  final TextEditingController _ayahController = TextEditingController(text: '1');

  @override
  void dispose() {
    _pageController.dispose();
    _ayahController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_tab == 0) {
      final page = int.tryParse(_pageController.text.trim());
      if (page != null && widget.quranInfo.isValidPage(page)) {
        Navigator.of(context).pop((page, null));
      }
    } else {
      final maxAyah = widget.quranInfo.getNumberOfAyahs(_selectedSura);
      final ayah = (int.tryParse(_ayahController.text.trim()) ?? 1)
          .clamp(1, maxAyah);
      final page = widget.quranInfo.getPageFromSuraAyah(_selectedSura, ayah);
      if (page > 0) {
        Navigator.of(context).pop((page, SuraAyah(_selectedSura, ayah)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return AlertDialog(
      title: Text(l10n.jumpToPageOrVerse),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(l10n.pageTab)),
              ButtonSegment(value: 1, label: Text(l10n.surahAyahTab)),
            ],
            selected: {_tab},
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
          const SizedBox(height: 16),
          if (_tab == 0)
            TextField(
              controller: _pageController,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.enterPageRange(widget.quranInfo.numberOfPages),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(),
            )
          else ...[
            DropdownButtonFormField<int>(
              initialValue: _selectedSura,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.surahLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (var s = 1; s <= QuranConstants.numberOfSuras; s++)
                  DropdownMenuItem(
                    value: s,
                    child: Text(
                      '$s. ${QuranDisplayData.getSuraName(s, useArabicNames: useArabic)}',
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _selectedSura = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ayahController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText:
                    '${l10n.ayahLabel} (1 - ${widget.quranInfo.getNumberOfAyahs(_selectedSura)})',
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.go)),
      ],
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
          onPressed: () => Navigator.of(context).pop((
            name: _controller.text,
            deleted: false,
          )),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
