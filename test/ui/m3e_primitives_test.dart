import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/ui/m3e/m3e_primitives.dart';
import 'package:quran/ui/theme/quran_theme.dart';

Widget _wrap({
  required Widget child,
  TextDirection direction = TextDirection.ltr,
  bool isDark = false,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    theme: QuranTheme.light,
    darkTheme: QuranTheme.dark,
    themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  group('M3EGeometry', () {
    test('connectedBorderRadius handles single, outer, inner, and active', () {
      expect(
        M3EGeometry.connectedBorderRadius(0, 1, active: false),
        const BorderRadiusDirectional.all(
          Radius.circular(M3EShapes.pillRadius),
        ),
      );
      expect(
        M3EGeometry.connectedBorderRadius(0, 3, active: false),
        const BorderRadiusDirectional.only(
          topStart: Radius.circular(M3EShapes.pillRadius),
          bottomStart: Radius.circular(M3EShapes.pillRadius),
          topEnd: Radius.circular(M3EShapes.innerRadius),
          bottomEnd: Radius.circular(M3EShapes.innerRadius),
        ),
      );
      expect(
        M3EGeometry.connectedBorderRadius(1, 3, active: false),
        const BorderRadiusDirectional.all(
          Radius.circular(M3EShapes.innerRadius),
        ),
      );
      expect(
        M3EGeometry.connectedBorderRadius(2, 3, active: false),
        const BorderRadiusDirectional.only(
          topStart: Radius.circular(M3EShapes.innerRadius),
          bottomStart: Radius.circular(M3EShapes.innerRadius),
          topEnd: Radius.circular(M3EShapes.pillRadius),
          bottomEnd: Radius.circular(M3EShapes.pillRadius),
        ),
      );
      expect(
        M3EGeometry.connectedBorderRadius(1, 3, active: true),
        const BorderRadiusDirectional.all(
          Radius.circular(M3EShapes.pillRadius),
        ),
      );
    });

    test('connectedBorderRadius mirrors cleanly in RTL', () {
      final firstLtr = M3EGeometry.connectedBorderRadius(
        0,
        3,
        active: false,
      ).resolve(TextDirection.ltr);
      final firstRtl = M3EGeometry.connectedBorderRadius(
        0,
        3,
        active: false,
      ).resolve(TextDirection.rtl);

      expect(firstLtr.topLeft.x, M3EShapes.pillRadius);
      expect(firstLtr.topRight.x, M3EShapes.innerRadius);
      expect(firstRtl.topRight.x, M3EShapes.pillRadius);
      expect(firstRtl.topLeft.x, M3EShapes.innerRadius);
    });

    test('segmentedBorderRadius handles single, first, middle, last, active', () {
      expect(
        M3EGeometry.segmentedBorderRadius(0, 1, active: false),
        const BorderRadius.all(Radius.circular(22)),
      );
      expect(
        M3EGeometry.segmentedBorderRadius(0, 3, active: false),
        const BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(6),
          bottomRight: Radius.circular(6),
        ),
      );
      expect(
        M3EGeometry.segmentedBorderRadius(1, 3, active: false),
        const BorderRadius.all(Radius.circular(6)),
      );
      expect(
        M3EGeometry.segmentedBorderRadius(2, 3, active: false),
        const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(6),
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      );
      expect(
        M3EGeometry.segmentedBorderRadius(1, 3, active: true),
        const BorderRadius.all(Radius.circular(22)),
      );
    });
  });

  testWidgets(
    'ConnectedButtonGroup has 2dp gaps, >=40dp targets, pill morph, and RTL mirroring',
    (tester) async {
      var selected = 0;
      final palette = QuranReaderPalette.light;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _wrap(
            child: ConnectedButtonGroup(
              palette: palette,
              items: [
                ConnectedButtonItem(
                  key: const ValueKey('btn_0'),
                  label: 'All',
                  active: selected == 0,
                  onTap: () => setState(() => selected = 0),
                ),
                ConnectedButtonItem(
                  key: const ValueKey('btn_1'),
                  label: 'Makki',
                  active: selected == 1,
                  onTap: () => setState(() => selected = 1),
                ),
                ConnectedButtonItem(
                  key: const ValueKey('btn_2'),
                  label: 'Madani',
                  active: selected == 2,
                  onTap: () => setState(() => selected = 2),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final r0 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('btn_0')),
          matching: find.byType(M3EMorphingSurface),
        ).first,
      );
      final r1 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('btn_1')),
          matching: find.byType(M3EMorphingSurface),
        ).first,
      );
      final r2 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('btn_2')),
          matching: find.byType(M3EMorphingSurface),
        ).first,
      );
      expect(r1.left - r0.right, closeTo(2.0, 0.5));
      expect(r2.left - r1.right, closeTo(2.0, 0.5));
      expect(r0.height, greaterThanOrEqualTo(40));
      expect(r1.height, greaterThanOrEqualTo(40));

      // Tap middle button and pump mid-spring to verify overshoot clamping.
      await tester.tap(find.byKey(const ValueKey('btn_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 170));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(selected, 1);

      final btn1Mat = tester.widget<Material>(
        find.ancestor(
          of: find.byKey(const ValueKey('btn_1')),
          matching: find.byType(Material),
        ).first,
      );
      expect(
        btn1Mat.borderRadius,
        const BorderRadius.all(Radius.circular(M3EShapes.pillRadius)),
      );

      // Verify RTL layout reverses order cleanly.
      await tester.pumpWidget(
        _wrap(
          direction: TextDirection.rtl,
          child: ConnectedButtonGroup(
            palette: palette,
            items: [
              ConnectedButtonItem(
                key: const ValueKey('rtl_0'),
                label: 'الأول',
                active: false,
                onTap: () {},
              ),
              ConnectedButtonItem(
                key: const ValueKey('rtl_1'),
                label: 'الثاني',
                active: false,
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rtl0 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('rtl_0')),
          matching: find.byType(M3EMorphingSurface),
        ).first,
      );
      final rtl1 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('rtl_1')),
          matching: find.byType(M3EMorphingSurface),
        ).first,
      );
      expect(rtl0.left - rtl1.right, closeTo(2.0, 0.5));
    },
  );

  testWidgets(
    'SegmentedListGroup uses 2dp gaps and active items morph safely mid-spring',
    (tester) async {
      var activeIdx = -1;
      final palette = QuranReaderPalette.light;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _wrap(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedListGroup(
                children: [
                  for (var i = 0; i < 3; i++)
                    SegmentedListItem(
                      index: i,
                      total: 3,
                      isActive: activeIdx == i,
                      palette: palette,
                      tapKey: ValueKey('seg_$i'),
                      padding: const EdgeInsets.all(12),
                      onTap: () => setState(() => activeIdx = i),
                      child: Text('Item $i'),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final s0 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('seg_0')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      final s1 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('seg_1')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      final s2 = tester.getRect(
        find.ancestor(
          of: find.byKey(const ValueKey('seg_2')),
          matching: find.byType(SegmentedListItem),
        ),
      );
      expect(s1.top - s0.bottom, closeTo(2.0, 0.5));
      expect(s2.top - s1.bottom, closeTo(2.0, 0.5));

      await tester.tap(find.byKey(const ValueKey('seg_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 170));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();

      final activeBox = tester.widget<AnimatedContainer>(
        find.ancestor(
          of: find.byKey(const ValueKey('seg_1')),
          matching: find.byType(AnimatedContainer),
        ).first,
      );
      expect(
        (activeBox.decoration as BoxDecoration).borderRadius,
        const BorderRadius.all(Radius.circular(22)),
      );
    },
  );

  testWidgets('M3ShapeBadge updates fill, rotation, and upright label', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        child: const M3ShapeBadge(label: '01', active: false, isDarkUi: false),
      ),
    );
    await tester.pumpAndSettle();

    var badge = tester.widget<M3ShapeBadge>(find.byType(M3ShapeBadge));
    expect(badge.effectiveFillColor, isNot(const Color(0xFF10B981)));
    var rot = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
    expect(rot.turns, 0.0);

    await tester.pumpWidget(
      _wrap(
        child: const M3ShapeBadge(label: '01', active: true, isDarkUi: false),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 170));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    badge = tester.widget<M3ShapeBadge>(find.byType(M3ShapeBadge));
    expect(badge.effectiveFillColor, const Color(0xFF10B981));
    expect(badge.effectiveTextColor, Colors.white);
    rot = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
    expect(rot.turns, 0.125);
  });

  testWidgets('SplitButton fires primary CTA and opens/selects menu option', (
    tester,
  ) async {
    var primaryTaps = 0;
    int? picked;
    await tester.pumpWidget(
      _wrap(
        child: SplitButton(
          primaryKey: const ValueKey('split_primary'),
          triggerKey: const ValueKey('split_trigger'),
          menuKey: const ValueKey('split_menu'),
          primaryLabel: 'Resume',
          primaryIcon: Icons.play_arrow_rounded,
          onPrimaryTap: () => primaryTaps++,
          palette: QuranReaderPalette.light,
          options: [
            SplitMenuOption(
              key: const ValueKey('opt_2'),
              label: 'Page 2',
              trailing: 'Al-Baqarah',
              selected: true,
              onSelected: () => picked = 2,
            ),
            SplitMenuOption(
              key: const ValueKey('opt_77'),
              label: 'Page 77',
              trailing: 'An-Nisa',
              onSelected: () => picked = 77,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('split_primary')));
    await tester.pumpAndSettle();
    expect(primaryTaps, 1);

    await tester.tap(find.byKey(const ValueKey('split_trigger')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('split_menu')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('opt_77')));
    await tester.pumpAndSettle();
    expect(picked, 77);
    expect(find.byKey(const ValueKey('split_menu')), findsNothing);
  });

  testWidgets(
    'SplitButton dropdown unselected trailing text keeps >=4.5:1 contrast in dark and light palettes',
    (tester) async {
      double contrastRatio(Color fg, Color bg) {
        final l1 = fg.computeLuminance();
        final l2 = bg.computeLuminance();
        final lighter = l1 > l2 ? l1 : l2;
        final darker = l1 > l2 ? l2 : l1;
        return (lighter + 0.05) / (darker + 0.05);
      }

      for (final (isDark, palette) in [
        (true, QuranReaderPalette.dark),
        (false, QuranReaderPalette.light),
      ]) {
        await tester.pumpWidget(
          _wrap(
            isDark: isDark,
            child: SplitButton(
              key: ValueKey('split_button_$isDark'),
              primaryKey: const ValueKey('split_primary'),
              triggerKey: const ValueKey('split_trigger'),
              menuKey: const ValueKey('split_menu'),
              primaryLabel: 'Resume',
              primaryIcon: Icons.play_arrow_rounded,
              onPrimaryTap: () {},
              palette: palette,
              options: [
                SplitMenuOption(
                  key: const ValueKey('opt_selected'),
                  label: 'An-Nisāʾ',
                  trailing: 'Page 105',
                  selected: true,
                  onSelected: () {},
                ),
                SplitMenuOption(
                  key: const ValueKey('opt_unselected'),
                  label: 'Āli-ʿImrān',
                  trailing: 'Page 50',
                  selected: false,
                  onSelected: () {},
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('split_trigger')));
        await tester.pumpAndSettle();

        final unselectedItem = tester.widget<SegmentedListItem>(
          find.ancestor(
            of: find.byKey(const ValueKey('opt_unselected')),
            matching: find.byType(SegmentedListItem),
          ),
        );
        expect(unselectedItem.backgroundColor, palette.subtleSurface);
        if (isDark) {
          expect(unselectedItem.backgroundColor!.a, lessThan(0.2));
        }

        final trailingText = tester.widget<Text>(find.text('Page 50'));
        expect(trailingText.style?.color, palette.textSecondary);

        final compositedBg = Color.alphaBlend(
          unselectedItem.backgroundColor!,
          palette.surface,
        );
        final ratio = contrastRatio(trailingText.style!.color!, compositedBg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              'Expected >=4.5:1 contrast for trailing text in ${isDark ? "dark" : "light"} mode, got $ratio',
        );
      }
    },
  );

  testWidgets(
    'WavyProgressIndicator settles when paused and animates without error while playing',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 240,
            child: WavyProgressIndicator(
              progress: 0.5,
              isPlaying: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 240,
            child: WavyProgressIndicator(
              progress: 0.5,
              isPlaying: true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      // Pause again and confirm pumpAndSettle completes cleanly.
      await tester.pumpWidget(
        _wrap(
          child: const SizedBox(
            width: 240,
            child: WavyProgressIndicator(
              progress: 0.5,
              isPlaying: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // With disableAnimations=true even isPlaying=true settles immediately.
      await tester.pumpWidget(
        _wrap(
          disableAnimations: true,
          child: const SizedBox(
            width: 240,
            child: WavyProgressIndicator(
              progress: 0.5,
              isPlaying: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ExpandableFabMenu toggles quick-action pills and fires actions', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: QuranTheme.light,
        home: Scaffold(
          body: Stack(
            children: [
              const SizedBox.expand(),
              ExpandableFabMenu(
                fabKey: const ValueKey('test_fab'),
                isDarkUi: false,
                actions: [
                  FabMenuAction(
                    key: const ValueKey('test_fab_action'),
                    label: 'Settings',
                    icon: Icons.settings_rounded,
                    onTap: () => tapped++,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('test_fab_action')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('test_fab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('test_fab_action')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('test_fab_action')));
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(find.byKey(const ValueKey('test_fab_action')), findsNothing);
  });
}
