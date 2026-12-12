import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../l10n_ext.dart';
import 'reader_appearance_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenMushafSelector,
    required this.onOpenTranslationsManager,
    required this.onOpenAudioManager,
    required this.onOpenDataPrompt,
  });

  final VoidCallback onOpenMushafSelector;
  final VoidCallback onOpenTranslationsManager;
  final VoidCallback onOpenAudioManager;
  final VoidCallback onOpenDataPrompt;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListenableBuilder(
        listenable: deps.settingsStore,
        builder: (context, _) {
          final s = deps.settingsStore.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.language,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String?>(
                segments: [
                  ButtonSegment<String?>(
                    value: null,
                    label: Text(l10n.languageSystem),
                  ),
                  ButtonSegment<String?>(
                    value: 'en',
                    label: Text(l10n.languageEnglish),
                  ),
                  ButtonSegment<String?>(
                    value: 'ar',
                    label: Text(l10n.languageArabic),
                  ),
                ],
                selected: {s.appLocaleCode},
                onSelectionChanged: (selection) {
                  deps.settingsStore.setAppLocaleCode(selection.first);
                },
              ),
              const Divider(height: 32),
              Text(
                l10n.readerAppearance,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              const ReaderAppearanceSettings(),
              const Divider(height: 32),
              Text(
                l10n.translationDisplay,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.arabicFontSize(s.arabicFontSize.round())),
              Slider(
                value: s.arabicFontSize,
                min: 18,
                max: 48,
                onChanged: (v) => deps.settingsStore.setFontSizes(
                  arabicSize: v,
                  translationSize: s.translationFontSize,
                ),
              ),
              Text(l10n.translationFontSize(s.translationFontSize.round())),
              Slider(
                value: s.translationFontSize,
                min: 12,
                max: 32,
                onChanged: (v) => deps.settingsStore.setFontSizes(
                  arabicSize: s.arabicFontSize,
                  translationSize: v,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.showArabicInTranslation),
                value: s.showArabicInTranslation,
                onChanged: deps.settingsStore.setShowArabicInTranslation,
              ),
              const Divider(height: 32),
              Text(
                l10n.contentAndDownloads,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(l10n.mushafEdition),
                subtitle: Text(s.mushafType.defaultTitle),
                trailing: Icon(
                  context.isRtl ? Icons.chevron_left : Icons.chevron_right,
                ),
                onTap: onOpenMushafSelector,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.translate_outlined),
                title: Text(l10n.translationManager),
                subtitle: Text('${s.activeTranslationFileNames.length} ${l10n.active}'),
                trailing: Icon(
                  context.isRtl ? Icons.chevron_left : Icons.chevron_right,
                ),
                onTap: onOpenTranslationsManager,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.headphones_outlined),
                title: Text(l10n.audioManager),
                trailing: Icon(
                  context.isRtl ? Icons.chevron_left : Icons.chevron_right,
                ),
                onTap: onOpenAudioManager,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_for_offline_outlined),
                title: Text(l10n.manageMushafData),
                trailing: Icon(
                  context.isRtl ? Icons.chevron_left : Icons.chevron_right,
                ),
                onTap: onOpenDataPrompt,
              ),
            ],
          );
        },
      ),
    );
  }
}
