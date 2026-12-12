import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';

class TranslationManagerScreen extends StatefulWidget {
  const TranslationManagerScreen({super.key});

  @override
  State<TranslationManagerScreen> createState() =>
      _TranslationManagerScreenState();
}

class _TranslationManagerScreenState extends State<TranslationManagerScreen> {
  String _filter = '';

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
  Widget build(BuildContext context) {
    final store = AppScope.of(context).translationsStore;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translationManager),
        actions: [
          IconButton(
            tooltip: l10n.refreshCatalog,
            icon: const Icon(Icons.refresh),
            onPressed: store.refreshCatalog,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final query = _filter.trim().toLowerCase();
          final filtered = store.translations.where((item) {
            if (query.isEmpty) return true;
            final t = item.translation;
            return t.displayName.toLowerCase().contains(query) ||
                t.displayTranslator.toLowerCase().contains(query) ||
                (t.languageCode ?? '').toLowerCase().contains(query);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.filterTranslations,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _filter = v),
                ),
              ),
              if (store.isLoading) const LinearProgressIndicator(),
              if (store.errorMessage != null && store.translations.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(store.errorMessage!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: store.refreshCatalog,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _TranslationRowCard(
                        item: item,
                        isDownloading: store.isDownloading(item.translation.id),
                        onDownload: () =>
                            store.downloadTranslation(item.translation),
                        onDelete: () =>
                            store.deleteTranslation(item.translation),
                        onToggleActive: () =>
                            store.toggleActive(item.translation),
                        onMoveUp: () => store.moveOrder(item.translation, -1),
                        onMoveDown: () => store.moveOrder(item.translation, 1),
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

class _TranslationRowCard extends StatelessWidget {
  const _TranslationRowCard({
    required this.item,
    required this.isDownloading,
    required this.onDownload,
    required this.onDelete,
    required this.onToggleActive,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final TranslationItem item;
  final bool isDownloading;
  final VoidCallback onDownload;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = item.translation;
    return Card(
      child: ListTile(
        leading: item.isDownloaded
            ? Checkbox(
                value: item.isActive,
                onChanged: (_) => onToggleActive(),
              )
            : CircleAvatar(
                child: Text((t.languageCode ?? '??').toUpperCase()),
              ),
        title: Text(
          t.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${t.displayTranslator} • ${(t.languageCode ?? '').toUpperCase()}',
        ),
        trailing: isDownloading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : item.isDownloaded
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.isActive) ...[
                        IconButton(
                          tooltip: WidgetsLocalizations.of(context).reorderItemUp,
                          icon: const Icon(Icons.arrow_upward, size: 18),
                          onPressed: onMoveUp,
                        ),
                        IconButton(
                          tooltip: WidgetsLocalizations.of(context).reorderItemDown,
                          icon: const Icon(Icons.arrow_downward, size: 18),
                          onPressed: onMoveDown,
                        ),
                      ],
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: onDelete,
                      ),
                    ],
                  )
                : IconButton(
                    tooltip: l10n.download,
                    icon: const Icon(Icons.download_rounded),
                    onPressed: onDownload,
                  ),
      ),
    );
  }
}
