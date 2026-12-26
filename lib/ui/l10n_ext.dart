import 'package:material_ui/material_ui.dart';

import '../core/models/quran_models.dart';
import '../l10n/generated/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  bool get isArabicLocale => Localizations.localeOf(this).languageCode == 'ar';

  String pageAppearanceLabel(PageAppearance appearance) {
    return switch (appearance) {
      PageAppearance.lightCream => l10n.themeCream,
      PageAppearance.white => l10n.themeWhite,
      PageAppearance.sepia => l10n.themeSepia,
      PageAppearance.green => l10n.themeGreen,
      PageAppearance.night => l10n.themeNight,
    };
  }

  String pageAppearanceShortLabel(PageAppearance appearance) {
    return switch (appearance) {
      PageAppearance.lightCream => l10n.themeSwatchCream,
      PageAppearance.white => l10n.themeSwatchWhite,
      PageAppearance.sepia => l10n.themeSwatchSepia,
      PageAppearance.green => l10n.themeSwatchMint,
      PageAppearance.night => l10n.themeSwatchNight,
    };
  }
}
