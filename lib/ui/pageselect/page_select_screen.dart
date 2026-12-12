import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';

class PageSelectScreen extends StatelessWidget {
  const PageSelectScreen({
    super.key,
    required this.onMushafSelected,
  });

  final void Function(MushafType selected) onMushafSelected;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.selectMushafEdition)),
      body: ListenableBuilder(
        listenable: deps.settingsStore,
        builder: (context, _) {
          final activeType = deps.settingsStore.settings.mushafType;
          final providers = PageProviderRegistry.allProviders;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: providers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final provider = providers[index];
              final type = provider.mushafType;
              final isSelected = type == activeType;
              final isReady = deps.contentService.isMushafBundleReady(type);

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isSelected
                      ? BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        )
                      : BorderSide.none,
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    type.defaultTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(type.defaultDescription),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                isReady ? l10n.downloaded : l10n.notDownloaded,
                              ),
                            ),
                            if (isSelected)
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(l10n.active),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : Icon(
                          context.isRtl ? Icons.chevron_left : Icons.chevron_right,
                        ),
                  onTap: () {
                    deps.settingsStore.setMushafType(type);
                    onMushafSelected(type);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
