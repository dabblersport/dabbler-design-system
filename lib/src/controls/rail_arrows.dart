import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/pointer_target.dart';
import '../layout/window_size.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_motion.dart';
import 'edge_fade.dart';

/// Arrows over a row that scrolls sideways (Web layout 1, `WEB-LAYOUT.md`
/// §5.4): a mouse cannot swipe, so on a medium or wide window the row gets an
/// arrow at each end that has more to show. A phone draws the row alone.
///
/// The row fades out before it reaches an arrow, so the arrow never stands on
/// text. Wrap the scroller itself; it needs no controller. The arrows follow the
/// reading direction.
class DabblerRailArrows extends StatefulWidget {
  /// Puts arrows over [child], a horizontal scroller.
  const DabblerRailArrows({super.key, required this.child});

  /// The row.
  final Widget child;

  /// The arrow's disc.
  static const double size = DabblerSizing.iconXl;

  /// How much of the visible row one press moves.
  static const double step = 0.8;

  /// From the row's edge to the arrow, and from the arrow to where the row
  /// starts to show.
  static const double inset = DabblerSpacing.space1;

  /// The width over which the row fades in beside an arrow.
  static const double fade = DabblerSpacing.space6;

  /// The arrow back, for tests.
  static const Key backKey = ValueKey<String>('dabbler-rail-arrow-back');

  /// The arrow forward, for tests.
  static const Key forwardKey = ValueKey<String>('dabbler-rail-arrow-forward');

  @override
  State<DabblerRailArrows> createState() => _DabblerRailArrowsState();
}

class _DabblerRailArrowsState extends State<DabblerRailArrows> {
  ScrollPosition? _position;
  bool _back = false;
  bool _forward = false;

  bool _onMetrics(BuildContext? inner, ScrollMetrics m) {
    if (m.axis != Axis.horizontal || inner == null) return false;
    _position = Scrollable.maybeOf(inner)?.position ?? _position;
    // A pixel of slack, so rounding never leaves an arrow with nowhere to go.
    final bool back = m.pixels > m.minScrollExtent + 1;
    final bool forward = m.pixels < m.maxScrollExtent - 1;
    if (mounted && (back != _back || forward != _forward)) {
      setState(() {
        _back = back;
        _forward = forward;
      });
    }
    return false;
  }

  void _go(int direction) {
    final ScrollPosition? p = _position;
    if (p == null || !p.hasContentDimensions) return;
    final double to =
        (p.pixels + direction * p.viewportDimension * DabblerRailArrows.step)
            .clamp(p.minScrollExtent, p.maxScrollExtent);
    if (DabblerMotion.reduceMotion(context)) {
      p.jumpTo(to);
    } else {
      p.animateTo(
        to,
        duration: DabblerMotion.contentSwap,
        curve: DabblerMotion.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool phone = DabblerWindowSize.of(context).isPhone;
    final MaterialLocalizations? names =
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
    return Stack(
      // The row is laid out exactly as it is without the arrows.
      fit: StackFit.passthrough,
      children: <Widget>[
        DabblerEdgeFade(
          start: !phone && _back,
          end: !phone && _forward,
          clear: DabblerRailArrows.size + DabblerRailArrows.inset * 2,
          fade: DabblerRailArrows.fade,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (ScrollMetricsNotification n) =>
                n.depth == 0 && _onMetrics(n.context, n.metrics),
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification n) =>
                  n.depth == 0 && _onMetrics(n.context, n.metrics),
              child: widget.child,
            ),
          ),
        ),
        if (!phone && _back)
          PositionedDirectional(
            start: DabblerRailArrows.inset,
            top: 0,
            bottom: 0,
            child: _arrow(
              DabblerRailArrows.backKey,
              'arrow-left-2',
              names?.previousPageTooltip ?? 'Previous',
              -1,
            ),
          ),
        if (!phone && _forward)
          PositionedDirectional(
            end: DabblerRailArrows.inset,
            top: 0,
            bottom: 0,
            child: _arrow(
              DabblerRailArrows.forwardKey,
              'arrow-right-3',
              names?.nextPageTooltip ?? 'Next',
              1,
            ),
          ),
      ],
    );
  }

  Widget _arrow(Key key, String icon, String name, int direction) => Center(
    key: key,
    // A row lower than the arrow (a tab strip) shrinks it to its height.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: DabblerRailArrow(
        icon: icon,
        label: name,
        onPressed: () => _go(direction),
      ),
    ),
  );
}

/// One arrow of a row that scrolls sideways.
class DabblerRailArrow extends StatelessWidget {
  /// Creates the arrow.
  const DabblerRailArrow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// The glyph, which turns round in Arabic.
  final String icon;

  /// The accessible name.
  final String label;

  /// Called on a press.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onPressed,
      child: DabblerFocusSemantics(
        child: ExcludeSemantics(
          child: DabblerPointerTarget(
            onTap: onPressed,
            borderRadius: DabblerRadius.pillAll,
            builder: (BuildContext context, bool hovered) => Container(
              width: DabblerRailArrows.size,
              height: DabblerRailArrows.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hovered ? colors.surfaceSunken : colors.surfaceCard,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.borderDefault,
                  width: DabblerSizing.borderDefault,
                ),
              ),
              child: DabblerIcon(
                icon,
                size: DabblerSizing.iconSm,
                color: colors.textPrimary,
                mirrorInRtl: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
