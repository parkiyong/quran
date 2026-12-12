import 'package:material_ui/material_ui.dart';

import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';

class ReaderAppearanceSettings extends StatelessWidget {
  const ReaderAppearanceSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsStore = AppScope.of(context).settingsStore;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: settingsStore,
      builder: (context, _) {
        final s = settingsStore.settings;
        const appearances = PageAppearance.values;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.pageTheme,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < appearances.length; i += 2) ...[
              Row(
                children: [
                  Expanded(
                    child: _ThemeChip(
                      label: context.pageAppearanceLabel(appearances[i]),
                      selected: s.pageAppearance == appearances[i],
                      onSelected: () =>
                          settingsStore.setPageAppearance(appearances[i]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < appearances.length
                        ? _ThemeChip(
                            label:
                                context.pageAppearanceLabel(appearances[i + 1]),
                            selected: s.pageAppearance == appearances[i + 1],
                            onSelected: () => settingsStore
                                .setPageAppearance(appearances[i + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (s.pageAppearance == PageAppearance.night) ...[
              Text(l10n.nightTextBrightness(s.nightModeTextBrightness)),
              Slider(
                value: s.nightModeTextBrightness.toDouble(),
                min: 50,
                max: 255,
                onChanged: (v) => settingsStore.setNightModeBrightness(
                  v.round(),
                  s.nightModeBackgroundBrightness,
                ),
              ),
              Text(l10n.nightBgBrightness(s.nightModeBackgroundBrightness)),
              Slider(
                value: s.nightModeBackgroundBrightness.toDouble(),
                min: 0,
                max: 150,
                onChanged: (v) => settingsStore.setNightModeBrightness(
                  s.nightModeTextBrightness,
                  v.round(),
                ),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.dualPageMode,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l10n.dualPageModeDesc),
              value: s.isDualPageEnabled,
              onChanged: settingsStore.setDualPageEnabled,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.showPageInfoOverlay,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l10n.showPageInfoOverlayDesc),
              value: s.showPageInfoOverlay,
              onChanged: settingsStore.setShowPageInfoOverlay,
            ),
          ],
        );
      },
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      label: SizedBox(
        width: double.infinity,
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
