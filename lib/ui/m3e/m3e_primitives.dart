import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/quran_theme.dart';

/// Material 3 Expressive motion constants and accessibility-aware helpers.
abstract final class M3EMotion {
  static const Duration morphDuration = Duration(milliseconds: 340);
  static const Duration fastDuration = Duration(milliseconds: 220);
  static const Duration badgeRotateDuration = Duration(milliseconds: 450);
  static const Cubic springCurve = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Returns [Duration.zero] when platform/user animations are disabled.
  static Duration durationFor(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }
}

/// Shared Material 3 Expressive shape geometry constants and polygons.
abstract final class M3EShapes {
  /// Exact full pill radius for 40–48dp buttons so overshoot springs stay bounded.
  static const double pillRadius = 24.0;

  /// Exact circle radius for the 56dp FAB when expanded.
  static const double fabCircleRadius = 28.0;

  /// Resting squircle radius for the 56dp FAB.
  static const double fabIdleRadius = 20.0;

  /// Tight inner corner radius between adjacent connected/segmented items.
  static const double innerRadius = 6.0;

  /// Outer corner radius for segmented list groups and active morphed list cards.
  static const double segmentedOuterRadius = 22.0;

  /// Outer corner radius for focused Mushaf paper cards.
  static const double mushafCardRadius = 26.0;

  /// Outer corner radius for the floating audio toolbar dock.
  static const double floatingDockRadius = 28.0;

  /// Standard gap between connected buttons and segmented list items.
  static const double groupGap = 2.0;

  /// Official Material 3 Expressive scalloped Cookie-8 rounded polygon.
  static final RoundedPolygon cookie8Polygon = RoundedPolygon.star(
    numVerticesPerRadius: 8,
    innerRadius: 0.82,
    rounding: const CornerRounding(radius: 0.42),
  ).normalized();
}

/// Pure helpers returning directional and vertical M3E border radii.
abstract final class M3EGeometry {
  static BorderRadiusDirectional connectedBorderRadius(
    int index,
    int total, {
    required bool active,
    double pillRadius = M3EShapes.pillRadius,
    double innerRadius = M3EShapes.innerRadius,
  }) {
    if (active || total <= 1) {
      return BorderRadiusDirectional.all(Radius.circular(pillRadius));
    }
    if (index == 0) {
      return BorderRadiusDirectional.only(
        topStart: Radius.circular(pillRadius),
        bottomStart: Radius.circular(pillRadius),
        topEnd: Radius.circular(innerRadius),
        bottomEnd: Radius.circular(innerRadius),
      );
    }
    if (index == total - 1) {
      return BorderRadiusDirectional.only(
        topStart: Radius.circular(innerRadius),
        bottomStart: Radius.circular(innerRadius),
        topEnd: Radius.circular(pillRadius),
        bottomEnd: Radius.circular(pillRadius),
      );
    }
    return BorderRadiusDirectional.all(Radius.circular(innerRadius));
  }

  static BorderRadius segmentedBorderRadius(
    int index,
    int total, {
    required bool active,
    double outerRadius = M3EShapes.segmentedOuterRadius,
    double innerRadius = M3EShapes.innerRadius,
  }) {
    return segmentedBorderRadiusForFlags(
      isFirst: index == 0,
      isLast: index == total - 1,
      active: active,
      outerRadius: outerRadius,
      innerRadius: innerRadius,
    );
  }

  static BorderRadius segmentedBorderRadiusForFlags({
    required bool isFirst,
    required bool isLast,
    required bool active,
    double outerRadius = M3EShapes.segmentedOuterRadius,
    double innerRadius = M3EShapes.innerRadius,
  }) {
    if (active || (isFirst && isLast)) {
      return BorderRadius.all(Radius.circular(outerRadius));
    }
    if (isFirst) {
      return BorderRadius.only(
        topLeft: Radius.circular(outerRadius),
        topRight: Radius.circular(outerRadius),
        bottomLeft: Radius.circular(innerRadius),
        bottomRight: Radius.circular(innerRadius),
      );
    }
    if (isLast) {
      return BorderRadius.only(
        topLeft: Radius.circular(innerRadius),
        topRight: Radius.circular(innerRadius),
        bottomLeft: Radius.circular(outerRadius),
        bottomRight: Radius.circular(outerRadius),
      );
    }
    return BorderRadius.all(Radius.circular(innerRadius));
  }
}

/// Tween that prevents overshoot spring curves (`t > 1` or `t < 0`) from
/// producing negative corner radii while keeping the spring bounce intact.
class _ClampedBorderRadiusTween extends Tween<BorderRadius> {
  _ClampedBorderRadiusTween({required BorderRadius super.begin, required BorderRadius super.end});

  static Radius _clampRadius(Radius r) =>
      Radius.elliptical(math.max(0.0, r.x), math.max(0.0, r.y));

  @override
  BorderRadius lerp(double t) {
    final raw = BorderRadius.lerp(begin, end, t) ?? end ?? BorderRadius.zero;
    return BorderRadius.only(
      topLeft: _clampRadius(raw.topLeft),
      topRight: _clampRadius(raw.topRight),
      bottomLeft: _clampRadius(raw.bottomLeft),
      bottomRight: _clampRadius(raw.bottomRight),
    );
  }
}

/// Reusable spring-morphing container that animates its border radius safely
/// under an overshoot spring curve without causing layout shifts.
class M3EMorphingSurface extends StatefulWidget {
  const M3EMorphingSurface({
    super.key,
    required this.borderRadius,
    required this.builder,
    this.duration = M3EMotion.morphDuration,
    this.curve = M3EMotion.springCurve,
  });

  final BorderRadius borderRadius;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, BorderRadius animatedRadius) builder;

  @override
  State<M3EMorphingSurface> createState() => _M3EMorphingSurfaceState();
}

class _M3EMorphingSurfaceState extends State<M3EMorphingSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _animation;
  late _ClampedBorderRadiusTween _tween;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _tween = _ClampedBorderRadiusTween(
      begin: widget.borderRadius,
      end: widget.borderRadius,
    );
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant M3EMorphingSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.curve != widget.curve) {
      _animation.dispose();
      _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
    if (oldWidget.borderRadius != widget.borderRadius) {
      final effectiveDuration = M3EMotion.durationFor(context, widget.duration);
      final current = _tween.evaluate(_animation);
      _tween = _ClampedBorderRadiusTween(
        begin: current,
        end: widget.borderRadius,
      );
      if (effectiveDuration == Duration.zero) {
        _controller.value = 1.0;
      } else {
        _controller.duration = effectiveDuration;
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = M3EMotion.durationFor(context, widget.duration);
    if (effectiveDuration == Duration.zero) {
      return widget.builder(context, widget.borderRadius);
    }
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) =>
          widget.builder(context, _tween.evaluate(_animation)),
    );
  }
}

/// Visual surface style for [ConnectedButtonGroup].
enum ConnectedButtonVariant { surface, tonal }

/// Configuration for a single button inside a [ConnectedButtonGroup].
class ConnectedButtonItem {
  const ConnectedButtonItem({
    this.key,
    this.label,
    this.icon,
    this.child,
    this.active = false,
    this.enabled = true,
    this.tooltip,
    this.onTap,
    this.width,
    this.minHeight = 40.0,
    this.padding,
    this.isArabicLabel = false,
    this.showActiveCheck = false,
    this.activeBackgroundColor,
    this.activeForegroundColor,
    this.inactiveBackgroundColor,
    this.inactiveForegroundColor,
    this.iconSize = 18.0,
    this.fontSize = 12.5,
  });

  final Key? key;
  final String? label;
  final IconData? icon;
  final Widget? child;
  final bool active;
  final bool enabled;
  final String? tooltip;
  final VoidCallback? onTap;
  final double? width;
  final double minHeight;
  final EdgeInsetsGeometry? padding;
  final bool isArabicLabel;
  final bool showActiveCheck;
  final Color? activeBackgroundColor;
  final Color? activeForegroundColor;
  final Color? inactiveBackgroundColor;
  final Color? inactiveForegroundColor;
  final double iconSize;
  final double fontSize;
}

/// Material 3 Expressive connected button group with `2dp` gaps, outer pill
/// ends, `6dp` inner corners, and spring morphing to full pill on select/press.
class ConnectedButtonGroup extends StatelessWidget {
  const ConnectedButtonGroup({
    super.key,
    required this.items,
    required this.palette,
    this.variant = ConnectedButtonVariant.surface,
    this.expand = false,
    this.scrollable = false,
    this.gap = M3EShapes.groupGap,
    this.pillRadius = M3EShapes.pillRadius,
    this.innerRadius = M3EShapes.innerRadius,
  });

  final List<ConnectedButtonItem> items;
  final QuranReaderPalette palette;
  final ConnectedButtonVariant variant;
  final bool expand;
  final bool scrollable;
  final double gap;
  final double pillRadius;
  final double innerRadius;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(SizedBox(width: gap));
      }
      final tile = _ConnectedButtonTile(
        item: items[i],
        index: i,
        total: items.length,
        palette: palette,
        variant: variant,
        textDirection: textDirection,
        pillRadius: pillRadius,
        innerRadius: innerRadius,
      );
      children.add(expand && !scrollable ? Expanded(child: tile) : tile);
    }

    final row = Row(
      mainAxisSize: expand && !scrollable ? MainAxisSize.max : MainAxisSize.min,
      children: children,
    );

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: row,
      );
    }
    return row;
  }
}

class _ConnectedButtonTile extends StatefulWidget {
  const _ConnectedButtonTile({
    required this.item,
    required this.index,
    required this.total,
    required this.palette,
    required this.variant,
    required this.textDirection,
    required this.pillRadius,
    required this.innerRadius,
  });

  final ConnectedButtonItem item;
  final int index;
  final int total;
  final QuranReaderPalette palette;
  final ConnectedButtonVariant variant;
  final TextDirection textDirection;
  final double pillRadius;
  final double innerRadius;

  @override
  State<_ConnectedButtonTile> createState() => _ConnectedButtonTileState();
}

class _ConnectedButtonTileState extends State<_ConnectedButtonTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final palette = widget.palette;
    final isInteractive = item.enabled && item.onTap != null;
    final isMorphedFullPill = item.active || (_pressed && isInteractive);

    final resolvedRadius = M3EGeometry.connectedBorderRadius(
      widget.index,
      widget.total,
      active: isMorphedFullPill,
      pillRadius: widget.pillRadius,
      innerRadius: widget.innerRadius,
    ).resolve(widget.textDirection);

    final Color bg;
    if (item.active) {
      bg = item.activeBackgroundColor ?? palette.accent;
    } else if (item.inactiveBackgroundColor != null) {
      bg = item.inactiveBackgroundColor!;
    } else {
      bg = widget.variant == ConnectedButtonVariant.surface
          ? palette.surface
          : palette.connectedTonalBg;
    }

    final Color fg;
    if (item.active) {
      fg = item.activeForegroundColor ?? Colors.white;
    } else if (item.inactiveForegroundColor != null) {
      fg = item.inactiveForegroundColor!;
    } else {
      fg = widget.variant == ConnectedButtonVariant.surface
          ? palette.textSecondary
          : palette.textPrimary;
    }

    final effectiveFg = item.enabled ? fg : fg.withValues(alpha: 0.38);
    final showBorder =
        !item.active &&
        widget.variant == ConnectedButtonVariant.surface &&
        item.inactiveBackgroundColor == null;

    Widget content;
    if (item.child != null) {
      content = item.child!;
    } else if (item.label != null) {
      final textStyle = item.isArabicLabel
          ? QuranTheme.arabicUiStyle(
              fontSize: item.fontSize + 1.5,
              fontWeight: FontWeight.w600,
              color: effectiveFg,
              height: 1.2,
            )
          : TextStyle(
              fontFamily: QuranTheme.displayFontFamily,
              fontFamilyFallback: QuranTheme.displayFontFallback,
              fontSize: item.fontSize,
              fontWeight: FontWeight.w700,
              color: effectiveFg,
              height: 1.15,
            );
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (item.showActiveCheck && item.active) ...[
            Icon(Icons.check_rounded, size: 15, color: effectiveFg),
            const SizedBox(width: 4),
          ] else if (item.icon != null) ...[
            Icon(item.icon, size: item.iconSize, color: effectiveFg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label!,
                maxLines: 1,
                softWrap: false,
                textDirection: item.isArabicLabel ? TextDirection.rtl : null,
                style: textStyle,
              ),
            ),
          ),
        ],
      );
    } else {
      content = Icon(item.icon, size: item.iconSize, color: effectiveFg);
    }

    final effectivePadding =
        item.padding ??
        (item.label != null
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8)
            : EdgeInsets.zero);

    final colorDuration = M3EMotion.durationFor(
      context,
      const Duration(milliseconds: 200),
    );

    final hasBorder = widget.variant == ConnectedButtonVariant.surface;
    Widget tile = M3EMorphingSurface(
      borderRadius: resolvedRadius,
      builder: (context, animatedRadius) {
        return AnimatedContainer(
          duration: colorDuration,
          curve: Curves.easeOutCubic,
          width: item.width,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: animatedRadius,
            border: hasBorder
                ? Border.all(
                    color: showBorder ? palette.border : Colors.transparent,
                  )
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: animatedRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: item.key,
              borderRadius: animatedRadius,
              onTap: isInteractive ? item.onTap : null,
              onHighlightChanged: isInteractive
                  ? (highlighted) {
                      if (_pressed != highlighted) {
                        setState(() => _pressed = highlighted);
                      }
                    }
                  : null,
              hoverColor: item.active
                  ? Colors.white.withValues(alpha: 0.12)
                  : (palette.subtleSurface.a < 1.0
                        ? palette.subtleSurface
                        : palette.subtleSurface.withValues(alpha: 0.65)),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: item.width != null
                      ? math.max(0.0, item.width! - (hasBorder ? 2.0 : 0.0))
                      : 40.0,
                  minHeight: item.minHeight,
                ),
                child: Padding(
                  padding: effectivePadding,
                  child: Center(
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (item.tooltip != null && item.tooltip!.isNotEmpty) {
      tile = Tooltip(message: item.tooltip!, child: tile);
    }

    return Semantics(
      button: isInteractive,
      selected: item.active,
      enabled: item.enabled,
      label: item.tooltip ?? item.label,
      child: tile,
    );
  }
}

/// Stacks [SegmentedListItem] rows vertically separated by a `2dp` gap.
class SegmentedListGroup extends StatelessWidget {
  const SegmentedListGroup({
    super.key,
    required this.children,
    this.gap = M3EShapes.groupGap,
  });

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          children[i],
        ],
      ],
    );
  }
}

/// Single segmented card row with `22dp` outer / `6dp` inner corners that
/// spring-morph all 4 corners to `22dp` when active or pressed.
class SegmentedListItem extends StatefulWidget {
  const SegmentedListItem({
    super.key,
    this.index,
    this.total,
    this.isFirst,
    this.isLast,
    this.isActive = false,
    required this.palette,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.tapKey,
    this.padding,
    this.backgroundColor,
    this.activeBackgroundColor,
    this.borderColor,
    this.activeBorderColor,
    this.outerRadius = M3EShapes.segmentedOuterRadius,
    this.innerRadius = M3EShapes.innerRadius,
  }) : assert(
         (index != null && total != null) || (isFirst != null && isLast != null),
         'Provide either (index, total) or (isFirst, isLast).',
       );

  final int? index;
  final int? total;
  final bool? isFirst;
  final bool? isLast;
  final bool isActive;
  final QuranReaderPalette palette;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Key? tapKey;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? activeBackgroundColor;
  final Color? borderColor;
  final Color? activeBorderColor;
  final double outerRadius;
  final double innerRadius;

  @override
  State<SegmentedListItem> createState() => _SegmentedListItemState();
}

class _SegmentedListItemState extends State<SegmentedListItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final first = widget.isFirst ?? (widget.index == 0);
    final last = widget.isLast ?? (widget.index == widget.total! - 1);
    final interactive = widget.onTap != null || widget.onLongPress != null;
    final morphed = widget.isActive || (_pressed && interactive);

    final targetRadius = M3EGeometry.segmentedBorderRadiusForFlags(
      isFirst: first,
      isLast: last,
      active: morphed,
      outerRadius: widget.outerRadius,
      innerRadius: widget.innerRadius,
    );

    final bg = widget.isActive
        ? (widget.activeBackgroundColor ?? palette.segmentedActiveBg)
        : (widget.backgroundColor ?? palette.surface);
    final border = widget.isActive
        ? (widget.activeBorderColor ?? palette.segmentedActiveRing)
        : (widget.borderColor ?? palette.border);

    final colorDuration = M3EMotion.durationFor(
      context,
      const Duration(milliseconds: 200),
    );

    return M3EMorphingSurface(
      borderRadius: targetRadius,
      builder: (context, animatedRadius) {
        final inner = widget.padding != null
            ? Padding(padding: widget.padding!, child: widget.child)
            : widget.child;

        return AnimatedContainer(
          duration: colorDuration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: animatedRadius,
            border: Border.all(color: border, width: 1.0),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: animatedRadius,
            clipBehavior: Clip.antiAlias,
            child: interactive
                ? InkWell(
                    key: widget.tapKey,
                    borderRadius: animatedRadius,
                    onTap: widget.onTap,
                    onLongPress: widget.onLongPress,
                    onHighlightChanged: (highlighted) {
                      if (_pressed != highlighted) {
                        setState(() => _pressed = highlighted);
                      }
                    },
                    hoverColor: widget.isActive
                        ? palette.accent.withValues(alpha: 0.08)
                        : palette.surfaceHover,
                    child: inner,
                  )
                : inner,
          ),
        );
      },
    );
  }
}

/// Scalloped Cookie-8 Material 3 Expressive polygon badge that rotates and
/// fills solid emerald when active/downloaded while keeping its label upright.
class M3ShapeBadge extends StatelessWidget {
  const M3ShapeBadge({
    super.key,
    required this.label,
    required this.active,
    this.isDarkUi = false,
    this.size = 44.0,
    this.fontSize = 12.5,
  });

  final String label;
  final bool active;
  final bool isDarkUi;
  final double size;
  final double fontSize;

  Color get effectiveFillColor => active
      ? const Color(0xFF10B981)
      : (isDarkUi ? const Color(0x3310B981) : const Color(0x1F10B981));

  Color get effectiveTextColor => active
      ? Colors.white
      : (isDarkUi ? const Color(0xFF6EE7B7) : const Color(0xFF047857));

  @override
  Widget build(BuildContext context) {
    final rotateDuration = M3EMotion.durationFor(
      context,
      M3EMotion.badgeRotateDuration,
    );
    final scaleDuration = M3EMotion.durationFor(
      context,
      M3EMotion.morphDuration,
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedRotation(
            turns: active ? 0.125 : 0.0,
            duration: rotateDuration,
            curve: M3EMotion.springCurve,
            child: AnimatedScale(
              scale: active ? 1.05 : 1.0,
              duration: scaleDuration,
              curve: M3EMotion.springCurve,
              child: AnimatedContainer(
                duration: M3EMotion.durationFor(
                  context,
                  const Duration(milliseconds: 220),
                ),
                width: size,
                height: size,
                decoration: ShapeDecoration(
                  color: effectiveFillColor,
                  shape: MaterialShapeBorder(shape: M3EShapes.cookie8Polygon),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: effectiveTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Option rendered in the segmented dropdown menu of a [SplitButton].
class SplitMenuOption {
  const SplitMenuOption({
    this.key,
    required this.label,
    this.trailing,
    this.selected = false,
    required this.onSelected,
  });

  final Key? key;
  final String label;
  final String? trailing;
  final bool selected;
  final VoidCallback onSelected;
}

/// Material 3 Expressive split button pairing a leading primary CTA with a
/// trailing dropdown trigger that morphs to a full pill when open.
class SplitButton extends StatefulWidget {
  const SplitButton({
    super.key,
    required this.primaryLabel,
    this.primaryIcon,
    required this.onPrimaryTap,
    required this.options,
    required this.palette,
    this.primaryKey,
    this.triggerKey,
    this.menuKey,
    this.dropdownTooltip,
    this.primaryBackgroundColor = Colors.white,
    this.primaryForegroundColor = const Color(0xFF064E3B),
    this.triggerBackgroundColor = const Color(0xE6FFFFFF),
    this.triggerForegroundColor = const Color(0xFF064E3B),
    this.menuWidth = 224.0,
    this.height = 42.0,
  });

  final String primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback onPrimaryTap;
  final List<SplitMenuOption> options;
  final QuranReaderPalette palette;
  final Key? primaryKey;
  final Key? triggerKey;
  final Key? menuKey;
  final String? dropdownTooltip;
  final Color primaryBackgroundColor;
  final Color primaryForegroundColor;
  final Color triggerBackgroundColor;
  final Color triggerForegroundColor;
  final double menuWidth;
  final double height;

  @override
  State<SplitButton> createState() => _SplitButtonState();
}

class _SplitButtonState extends State<SplitButton> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  bool _open = false;
  bool _primaryPressed = false;
  bool _alignMenuRight = true;

  void _toggleMenu() {
    setState(() {
      _open = !_open;
      if (_open) {
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final box = context.findRenderObject() as RenderBox?;
        final screenWidth = MediaQuery.sizeOf(context).width;
        if (box != null && box.hasSize) {
          final topLeft = box.localToGlobal(Offset.zero);
          final buttonLeft = topLeft.dx;
          final buttonRight = buttonLeft + box.size.width;
          if (!isRtl) {
            _alignMenuRight = buttonRight - widget.menuWidth >= 12.0;
          } else {
            _alignMenuRight = buttonLeft + widget.menuWidth > screenWidth - 12.0;
          }
        } else {
          _alignMenuRight = !isRtl;
        }
        _overlayController.show();
      } else {
        _overlayController.hide();
      }
    });
  }

  void _closeMenu() {
    if (!_open) return;
    setState(() {
      _open = false;
      _overlayController.hide();
    });
  }

  @override
  void dispose() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final palette = widget.palette;

    final primaryRadius = M3EGeometry.connectedBorderRadius(
      0,
      2,
      active: _primaryPressed,
    ).resolve(textDirection);
    final triggerRadius = M3EGeometry.connectedBorderRadius(
      1,
      2,
      active: _open,
    ).resolve(textDirection);

    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeMenu,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: _alignMenuRight
                  ? Alignment.bottomRight
                  : Alignment.bottomLeft,
              followerAnchor: _alignMenuRight
                  ? Alignment.topRight
                  : Alignment.topLeft,
              offset: const Offset(0, 8),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  key: widget.menuKey,
                  width: widget.menuWidth,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: palette.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: SegmentedListGroup(
                    children: [
                      for (var i = 0; i < widget.options.length; i++)
                        _buildOptionRow(i, widget.options[i], palette),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: CompositedTransformTarget(
        link: _layerLink,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            M3EMorphingSurface(
              borderRadius: primaryRadius,
              builder: (context, animatedRadius) {
                return Material(
                  color: widget.primaryBackgroundColor,
                  borderRadius: animatedRadius,
                  elevation: 2,
                  shadowColor: const Color(0x33000000),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: widget.primaryKey,
                    borderRadius: animatedRadius,
                    onTap: () {
                      _closeMenu();
                      widget.onPrimaryTap();
                    },
                    onHighlightChanged: (h) {
                      if (_primaryPressed != h) {
                        setState(() => _primaryPressed = h);
                      }
                    },
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: widget.height),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.primaryIcon != null) ...[
                              Icon(
                                widget.primaryIcon,
                                size: 17,
                                color: widget.primaryForegroundColor,
                              ),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              widget.primaryLabel,
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: QuranTheme.displayFontFamily,
                                fontFamilyFallback:
                                    QuranTheme.displayFontFallback,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: widget.primaryForegroundColor,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: M3EShapes.groupGap),
            Tooltip(
              message: widget.dropdownTooltip ?? '',
              child: M3EMorphingSurface(
                borderRadius: triggerRadius,
                builder: (context, animatedRadius) {
                  return Material(
                    color: widget.triggerBackgroundColor,
                    borderRadius: animatedRadius,
                    elevation: 2,
                    shadowColor: const Color(0x33000000),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: widget.triggerKey,
                      borderRadius: animatedRadius,
                      onTap: widget.options.isEmpty ? null : _toggleMenu,
                      child: SizedBox(
                        width: 40,
                        height: widget.height,
                        child: AnimatedRotation(
                          turns: _open ? 0.5 : 0.0,
                          duration: M3EMotion.durationFor(
                            context,
                            M3EMotion.fastDuration,
                          ),
                          curve: M3EMotion.springCurve,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: widget.triggerForegroundColor,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow(
    int index,
    SplitMenuOption option,
    QuranReaderPalette palette,
  ) {
    final fg = option.selected ? Colors.white : palette.textPrimary;
    final subFg = option.selected
        ? Colors.white.withValues(alpha: 0.9)
        : palette.textSecondary;

    return SegmentedListItem(
      index: index,
      total: widget.options.length,
      isActive: option.selected,
      palette: palette,
      tapKey: option.key,
      outerRadius: 16.0,
      innerRadius: 6.0,
      backgroundColor: palette.subtleSurface,
      borderColor: Colors.transparent,
      activeBackgroundColor: palette.accent,
      activeBorderColor: palette.accent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () {
        _closeMenu();
        option.onSelected();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 22),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: QuranTheme.displayFontFamily,
                  fontFamilyFallback: QuranTheme.displayFontFallback,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
            if (option.trailing != null) ...[
              const SizedBox(width: 8),
              Text(
                option.trailing!,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: QuranTheme.uiFontFamily,
                  fontFamilyFallback: QuranTheme.uiFontFallback,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: subFg,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Animated sinusoidal progress bar that smoothly flattens when paused.
class WavyProgressIndicator extends StatefulWidget {
  const WavyProgressIndicator({
    super.key,
    required this.progress,
    required this.isPlaying,
    this.isLoading = false,
    this.activeColor = const Color(0xFF10B981),
    this.trackColor,
    this.height = 12.0,
  });

  final double progress;
  final bool isPlaying;
  final bool isLoading;
  final Color activeColor;
  final Color? trackColor;
  final double height;

  @override
  State<WavyProgressIndicator> createState() => _WavyProgressIndicatorState();
}

class _WavyProgressIndicatorState extends State<WavyProgressIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _phaseController;
  late final AnimationController _amplitudeController;

  bool get _shouldAnimate => widget.isPlaying || widget.isLoading;

  @override
  void initState() {
    super.initState();
    _phaseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _amplitudeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: _shouldAnimate ? 1.0 : 0.0,
    );
  }

  void _syncAnimations() {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (_shouldAnimate && !disableAnimations) {
      if (!_phaseController.isAnimating) {
        _phaseController.repeat();
      }
      _amplitudeController.animateTo(1.0, curve: Curves.easeInOut);
    } else {
      _phaseController.stop();
      if (disableAnimations) {
        _amplitudeController.value = 0.0;
      } else {
        _amplitudeController.animateTo(0.0, curve: Curves.easeInOut);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant WavyProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying ||
        oldWidget.isLoading != widget.isLoading) {
      _syncAnimations();
    }
  }

  @override
  void dispose() {
    _phaseController.dispose();
    _amplitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedTrackColor =
        widget.trackColor ??
        (isDark ? const Color(0x1AFFFFFF) : const Color(0xB3E2E8F0));
    final textDirection = Directionality.of(context);

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: Listenable.merge([_phaseController, _amplitudeController]),
        builder: (context, _) {
          return CustomPaint(
            painter: _WavyProgressPainter(
              progress: widget.progress.clamp(0.0, 1.0),
              phase: _phaseController.value * 2 * math.pi,
              amplitudeFactor: _amplitudeController.value,
              indeterminatePosition: _phaseController.value,
              isLoading: widget.isLoading,
              activeColor: widget.activeColor,
              trackColor: resolvedTrackColor,
              isRtl: textDirection == TextDirection.rtl,
            ),
          );
        },
      ),
    );
  }
}

class _WavyProgressPainter extends CustomPainter {
  const _WavyProgressPainter({
    required this.progress,
    required this.phase,
    required this.amplitudeFactor,
    required this.indeterminatePosition,
    required this.isLoading,
    required this.activeColor,
    required this.trackColor,
    required this.isRtl,
  });

  final double progress;
  final double phase;
  final double amplitudeFactor;
  final double indeterminatePosition;
  final bool isLoading;
  final Color activeColor;
  final Color trackColor;
  final bool isRtl;

  static const double _wavelength = 24.0;
  static const double _maxAmplitude = 3.0;
  static const double _strokeWidth = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final centerY = size.height / 2;

    // Rounded background track.
    final trackRRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(trackRRect, trackPaint);

    final double startX;
    final double endX;
    if (isLoading) {
      final segWidth = size.width * 0.35;
      final travel = size.width + segWidth;
      final lead = (indeterminatePosition * travel) - segWidth;
      final rawStart = lead.clamp(0.0, size.width);
      final rawEnd = (lead + segWidth).clamp(0.0, size.width);
      if (isRtl) {
        startX = size.width - rawEnd;
        endX = size.width - rawStart;
      } else {
        startX = rawStart;
        endX = rawEnd;
      }
    } else {
      if (progress <= 0.001) return;
      final filled = size.width * progress;
      if (isRtl) {
        startX = size.width - filled;
        endX = size.width;
      } else {
        startX = 0.0;
        endX = filled;
      }
    }

    if (endX <= startX + 0.5) return;

    canvas.save();
    canvas.clipRRect(trackRRect);
    canvas.clipRect(Rect.fromLTRB(startX, 0, endX, size.height));

    final amplitude = math.min(_maxAmplitude, (size.height - _strokeWidth) / 2) *
        amplitudeFactor;
    final path = Path();
    const step = 2.0;
    final beginX = math.max(0.0, startX - step);
    final finishX = math.min(size.width, endX + step);
    for (var x = beginX; x <= finishX; x += step) {
      final y = centerY +
          math.sin((x / _wavelength) * 2 * math.pi + phase) * amplitude;
      if (x == beginX) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final wavePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, wavePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WavyProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.phase != phase ||
      oldDelegate.amplitudeFactor != amplitudeFactor ||
      oldDelegate.indeterminatePosition != indeterminatePosition ||
      oldDelegate.isLoading != isLoading ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.isRtl != isRtl;
}

/// Quick-action item revealed by [ExpandableFabMenu].
class FabMenuAction {
  const FabMenuAction({
    this.key,
    required this.label,
    this.icon,
    required this.onTap,
  });

  final Key? key;
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
}

/// Expandable Material 3 Expressive FAB (`20dp` squircle -> `28dp` circle)
/// revealing quick-action pills above the button.
class ExpandableFabMenu extends StatefulWidget {
  const ExpandableFabMenu({
    super.key,
    required this.actions,
    required this.isDarkUi,
    this.fabKey,
    this.tooltip,
  });

  final List<FabMenuAction> actions;
  final bool isDarkUi;
  final Key? fabKey;
  final String? tooltip;

  @override
  State<ExpandableFabMenu> createState() => _ExpandableFabMenuState();
}

class _ExpandableFabMenuState extends State<ExpandableFabMenu> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  void _close() {
    if (_open) {
      setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pillBg = widget.isDarkUi
        ? const Color(0xFF10B981)
        : const Color(0xFF064E3B);
    final pillFg = widget.isDarkUi ? const Color(0xFF022C22) : Colors.white;
    final radius = _open ? M3EShapes.fabCircleRadius : M3EShapes.fabIdleRadius;

    return Stack(
      children: [
        if (_open)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
              child: ColoredBox(
                color: Colors.black.withValues(
                  alpha: widget.isDarkUi ? 0.35 : 0.16,
                ),
              ),
            ),
          ),
        PositionedDirectional(
          end: 20,
          bottom: 20,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_open) ...[
                  for (var i = 0; i < widget.actions.length; i++) ...[
                    _FabActionPill(
                      action: widget.actions[i],
                      backgroundColor: pillBg,
                      foregroundColor: pillFg,
                      onPressed: () {
                        _close();
                        widget.actions[i].onTap();
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                Tooltip(
                  message: widget.tooltip ?? '',
                  child: M3EMorphingSurface(
                    borderRadius: BorderRadius.circular(radius),
                    builder: (context, animatedRadius) {
                      return Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: animatedRadius,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x5910B981),
                              blurRadius: 18,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: animatedRadius,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: widget.fabKey,
                            borderRadius: animatedRadius,
                            onTap: _toggle,
                            child: Center(
                              child: AnimatedRotation(
                                turns: _open ? 0.125 : 0.0,
                                duration: M3EMotion.durationFor(
                                  context,
                                  M3EMotion.fastDuration,
                                ),
                                curve: M3EMotion.springCurve,
                                child: const Icon(
                                  Icons.add_rounded,
                                  size: 28,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FabActionPill extends StatelessWidget {
  const _FabActionPill({
    required this.action,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final FabMenuAction action;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(22),
      elevation: 4,
      shadowColor: const Color(0x40000000),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: action.key,
        onTap: onPressed,
        borderRadius: BorderRadius.circular(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (action.icon != null) ...[
                  Icon(action.icon, size: 17, color: foregroundColor),
                  const SizedBox(width: 8),
                ],
                Text(
                  action.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: QuranTheme.displayFontFamily,
                    fontFamilyFallback: QuranTheme.displayFontFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: foregroundColor,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CircularBackButton extends StatelessWidget {
  const CircularBackButton({
    super.key,
    required this.tooltip,
    required this.palette,
    required this.onPressed,
    this.hoverColor,
  });

  final String tooltip;
  final QuranReaderPalette palette;
  final VoidCallback onPressed;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            hoverColor: hoverColor,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

mixin FloatingToastMixin<T extends StatefulWidget> on State<T> {
  String? _toastMessage;
  Timer? _toastTimer;

  String? get toastMessage => _toastMessage;

  void showToast(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(duration, () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}

