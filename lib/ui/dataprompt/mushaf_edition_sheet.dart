import 'package:material_ui/material_ui.dart';

import '../../core/data/page_provider.dart';
import '../../core/models/quran_models.dart';
import '../app_scope.dart';
import '../l10n_ext.dart';
import '../m3e/m3e_primitives.dart';
import '../theme/quran_theme.dart';

/// Opens the Material 3 Expressive segmented Mushaf edition picker sheet.
Future<MushafType?> showMushafEditionSheet(
  BuildContext context, {
  required MushafType selectedMushaf,
  required QuranReaderPalette palette,
  required bool isDarkUi,
}) {
  return showModalBottomSheet<MushafType>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99020617),
    builder: (sheetContext) {
      final deps = AppScope.of(sheetContext);
      final l10n = sheetContext.l10n;
      final isWide = MediaQuery.sizeOf(sheetContext).width >= 640;
      final providers = PageProviderRegistry.allProviders;
      final emeraldText = isDarkUi
          ? const Color(0xFF34D399)
          : const Color(0xFF059669);

      final sheetRadius = isWide
          ? BorderRadius.circular(28)
          : const BorderRadius.vertical(top: Radius.circular(28));

      final content = Container(
        key: const ValueKey('mushaf_edition_sheet'),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: sheetRadius,
          border: Border.all(
            color: isDarkUi ? const Color(0x1AFFFFFF) : const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: isDarkUi
                  ? const Color(0x80000000)
                  : const Color(0x260F172A),
              blurRadius: 32,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isWide)
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: isDarkUi
                            ? const Color(0x26FFFFFF)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.selectMushafEdition,
                        style: TextStyle(
                          fontFamily: QuranTheme.displayFontFamily,
                          fontFamilyFallback: QuranTheme.displayFontFallback,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: isDarkUi
                          ? const Color(0x1AFFFFFF)
                          : const Color(0xFFF1F5F9),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const ValueKey('mushaf_edition_sheet_close'),
                        onTap: () => Navigator.of(sheetContext).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: isDarkUi
                                ? const Color(0xFFCBD5E1)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SegmentedListGroup(
                  gap: M3EShapes.groupGap,
                  children: [
                    for (var i = 0; i < providers.length; i++)
                      _MushafOptionRow(
                        index: i,
                        total: providers.length,
                        provider: providers[i],
                        isActive: providers[i].mushafType == selectedMushaf,
                        isDownloaded: deps.downloadStore.isMushafBundleReady(
                          providers[i].mushafType,
                        ),
                        palette: palette,
                        isDarkUi: isDarkUi,
                        emeraldText: emeraldText,
                        onTap: () => Navigator.of(
                          sheetContext,
                        ).pop(providers[i].mushafType),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      return Padding(
        padding: EdgeInsets.fromLTRB(
          isWide ? 16 : 0,
          16,
          isWide ? 16 : 0,
          isWide ? 24 : 0,
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: content,
          ),
        ),
      );
    },
  );
}

class _MushafOptionRow extends StatelessWidget {
  const _MushafOptionRow({
    required this.index,
    required this.total,
    required this.provider,
    required this.isActive,
    required this.isDownloaded,
    required this.palette,
    required this.isDarkUi,
    required this.emeraldText,
    required this.onTap,
  });

  final int index;
  final int total;
  final PageProvider provider;
  final bool isActive;
  final bool isDownloaded;
  final QuranReaderPalette palette;
  final bool isDarkUi;
  final Color emeraldText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = provider.mushafType;
    final sizeLabel = '${provider.estimatedTotalMb.toStringAsFixed(1)} MB';

    return SegmentedListItem(
      index: index,
      total: total,
      isActive: isActive,
      palette: palette,
      tapKey: ValueKey('mushaf_edition_option_${type.id}'),
      outerRadius: 20.0,
      innerRadius: 6.0,
      backgroundColor: isDarkUi
          ? const Color(0x0AFFFFFF)
          : const Color(0xFFF8FAFC),
      borderColor: Colors.transparent,
      activeBackgroundColor: const Color(0x2610B981),
      activeBorderColor: const Color(0x6610B981),
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      type.defaultTitle,
                      style: TextStyle(
                        fontFamily: QuranTheme.displayFontFamily,
                        fontFamilyFallback: QuranTheme.displayFontFallback,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (isDownloaded)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x1F10B981),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.downloaded,
                          style: TextStyle(
                            fontFamily: QuranTheme.displayFontFamily,
                            fontFamilyFallback: QuranTheme.displayFontFallback,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: emeraldText,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${type.defaultDescription} • $sizeLabel',
                  style: TextStyle(
                    fontFamily: QuranTheme.uiFontFamily,
                    fontFamilyFallback: QuranTheme.uiFontFallback,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          if (isActive) ...[
            const SizedBox(width: 12),
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: Color(0xFF10B981),
            ),
          ],
        ],
      ),
    );
  }
}
