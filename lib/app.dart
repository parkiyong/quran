import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/models/quran_models.dart';
import 'l10n/generated/app_localizations.dart';
import 'ui/app_scope.dart';
import 'ui/audio/audio_bar.dart';
import 'ui/dataprompt/quran_data_screen.dart';
import 'ui/home/quran_home_screen.dart';
import 'ui/pageselect/page_select_screen.dart';
import 'ui/reader/pager_screen.dart';
import 'ui/search/search_screen.dart';
import 'ui/settings/settings_screen.dart';
import 'ui/theme/quran_theme.dart';
import 'ui/translations/translation_manager_screen.dart';

class QuranApp extends StatefulWidget {
  const QuranApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final bool _initialReady;

  @override
  void initState() {
    super.initState();
    final initialMushaf = widget.deps.settingsStore.settings.mushafType;
    _initialReady = widget.deps.downloadStore.isMushafBundleReady(
      initialMushaf,
    );
  }

  NavigatorState get _nav => _navKey.currentState!;

  void _openHomeReplacingAll() {
    _nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => _buildHome()),
      (_) => false,
    );
  }

  void _openDataPrompt({bool replaceCurrent = false}) {
    final mushaf = widget.deps.settingsStore.settings.mushafType;
    final route = MaterialPageRoute<void>(
      builder: (_) => QuranDataScreen(
        mushafType: mushaf,
        onBundleReady: _openHomeReplacingAll,
        onOpenMushafSelector: () => _openMushafSelector(fromDataPrompt: true),
      ),
    );
    if (replaceCurrent) {
      _nav.pushReplacement<void, void>(route);
    } else {
      _nav.push<void>(route);
    }
  }

  void _openPager(int page, SuraAyah? verse) {
    final mushaf = widget.deps.settingsStore.settings.mushafType;
    if (!widget.deps.downloadStore.isMushafBundleReady(mushaf)) {
      _openDataPrompt();
      return;
    }
    _nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PagerScreen(
          initialPage: page,
          initialHighlightVerse: verse,
          onOpenTranslationsManager: _openTranslationsManager,
          onOpenDataPrompt: _openDataPrompt,
        ),
      ),
    );
  }

  void _openMushafSelector({bool fromDataPrompt = false}) {
    _nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PageSelectScreen(
          onMushafSelected: (selected) {
            if (!widget.deps.downloadStore.isMushafBundleReady(selected)) {
              _openDataPrompt(replaceCurrent: true);
            } else if (fromDataPrompt) {
              _openHomeReplacingAll();
            } else {
              _nav.pop();
            }
          },
        ),
      ),
    );
  }

  void _openTranslationsManager() {
    _nav.push<void>(
      MaterialPageRoute<void>(builder: (_) => const TranslationManagerScreen()),
    );
  }

  void _openAudioManager() {
    _nav.push<void>(
      MaterialPageRoute<void>(builder: (_) => const AudioManagerScreen()),
    );
  }

  void _openSearch() {
    _nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          onResultClick: (page, verse) => _openPager(page, verse),
        ),
      ),
    );
  }

  void _openSettings() {
    _nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          onOpenMushafSelector: _openMushafSelector,
          onOpenTranslationsManager: _openTranslationsManager,
          onOpenAudioManager: _openAudioManager,
          onOpenDataPrompt: _openDataPrompt,
        ),
      ),
    );
  }

  Widget _buildHome() {
    return QuranHomeScreen(
      onOpenPage: _openPager,
      onOpenSearch: _openSearch,
      onOpenMushafSelector: _openMushafSelector,
      onOpenTranslationsManager: _openTranslationsManager,
      onOpenAudioManager: _openAudioManager,
      onOpenSettings: _openSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsStore = widget.deps.settingsStore;

    return AppScope(
      deps: widget.deps,
      child: ListenableBuilder(
        listenable: settingsStore,
        builder: (context, _) {
          final localeCode = settingsStore.settings.appLocaleCode;
          final initialMushaf = settingsStore.settings.mushafType;

          final themeMode = switch (settingsStore.settings.uiThemeMode) {
            UiThemeMode.system => ThemeMode.system,
            UiThemeMode.light => ThemeMode.light,
            UiThemeMode.dark => ThemeMode.dark,
          };

          final platformBrightness = MediaQuery.platformBrightnessOf(context);
          final isDarkUi = switch (settingsStore.settings.uiThemeMode) {
            UiThemeMode.dark => true,
            UiThemeMode.light => false,
            UiThemeMode.system => platformBrightness == Brightness.dark,
          };
          final overlayStyle = QuranTheme.systemOverlayStyleFor(
            isDarkUi: isDarkUi,
          );

          return MaterialApp(
            navigatorKey: _navKey,
            onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
            debugShowCheckedModeBanner: false,
            theme: QuranTheme.light,
            darkTheme: QuranTheme.dark,
            themeMode: themeMode,
            locale: localeCode != null ? Locale(localeCode) : null,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlayStyle,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: _initialReady
                ? _buildHome()
                : QuranDataScreen(
                    mushafType: initialMushaf,
                    onBundleReady: _openHomeReplacingAll,
                    onOpenMushafSelector: () =>
                        _openMushafSelector(fromDataPrompt: true),
                  ),
          );
        },
      ),
    );
  }
}
