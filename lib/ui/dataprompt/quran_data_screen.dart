import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../../data/download/quran_download_manager.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../theme/quran_theme.dart';

class QuranDataScreen extends StatefulWidget {
  const QuranDataScreen({
    super.key,
    required this.mushafType,
    required this.onBundleReady,
    required this.onOpenMushafSelector,
  });

  final MushafType mushafType;
  final VoidCallback onBundleReady;
  final VoidCallback onOpenMushafSelector;

  @override
  State<QuranDataScreen> createState() => _QuranDataScreenState();
}

class _QuranDataScreenState extends State<QuranDataScreen> {
  Future<void> _startDownload() async {
    final store = AppScope.of(context).downloadStore;
    final ok = await store.downloadMushafBundle(widget.mushafType);
    if (ok && mounted) {
      widget.onBundleReady();
    }
  }

  String _formatMb(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final downloadStore = AppScope.of(context).downloadStore;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: ListenableBuilder(
                listenable: downloadStore,
                builder: (context, _) {
                  final progress = downloadStore.state;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 56,
                            color: QuranColors.tealPrimary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.downloadMushafTitle,
                            style: theme.textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.mushafType.defaultTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.downloadMushafDescription,
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          if (progress.isBusy) ...[
                            Text(
                              progress.stageTitle.isNotEmpty
                                  ? progress.stageTitle
                                  : (progress.phase == DownloadPhase.extracting
                                      ? l10n.extracting
                                      : l10n.downloading),
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            if (progress.phase == DownloadPhase.extracting ||
                                progress.totalBytes <= 0)
                              const LinearProgressIndicator()
                            else
                              LinearProgressIndicator(
                                value: progress.progressFraction,
                              ),
                            if (progress.totalBytes > 0) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${_formatMb(progress.bytesDownloaded)} / ${_formatMb(progress.totalBytes)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ] else ...[
                            if (progress.phase == DownloadPhase.error) ...[
                              Text(
                                progress.errorMessage ?? l10n.downloadFailed,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                            ],
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _startDownload,
                                icon: const Icon(Icons.download_rounded),
                                label: Text(
                                  progress.phase == DownloadPhase.error
                                      ? l10n.retry
                                      : l10n.downloadNow,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: widget.onOpenMushafSelector,
                              child: Text(l10n.changeMushaf),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
        ),
      ),
    );
  }
}
