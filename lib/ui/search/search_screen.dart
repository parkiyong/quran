import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_display_data.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.onResultClick,
  });

  final void Function(int page, SuraAyah verse) onResultClick;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<SearchResultItem> _results = const [];
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _runSearch(query);
    });
  }

  void _runSearch(String query) {
    final trimmed = query.trim();
    setState(() {
      _query = trimmed;
      if (trimmed.length < 2) {
        _results = const [];
      } else {
        _results = AppScope.of(context).contentService.searchAcrossDatabases(trimmed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final useArabic = context.isArabicLocale;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const ValueKey('search_input'),
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l10n.close,
              icon: const Icon(Icons.clear),
              onPressed: () {
                _debounce?.cancel();
                _controller.clear();
                _runSearch('');
              },
            ),
        ],
      ),
      body: Column(
        children: [
          if (_query.length >= 2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.searchResultsCount(_results.length),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
          Expanded(
            child: _query.length < 2
                ? Center(child: Text(l10n.searchMinChars))
                : _results.isEmpty
                    ? Center(child: Text(l10n.noSearchResults))
                    : ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _results[index];
                          final suraName = QuranDisplayData.getSuraName(
                            item.sura,
                            wantPrefix: true,
                            useArabicNames: useArabic,
                          );
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => widget.onResultClick(
                                item.page,
                                SuraAyah(item.sura, item.ayah),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '$suraName ${item.sura}:${item.ayah}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          l10n.pageNumber(item.page),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.text,
                                      textDirection: item.isArabic
                                          ? TextDirection.rtl
                                          : null,
                                      textAlign: item.isArabic
                                          ? TextAlign.right
                                          : TextAlign.start,
                                      style: item.isArabic
                                          ? Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(height: 1.8)
                                          : Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.sourceTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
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
    );
  }
}
