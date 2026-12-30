import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'window_size.dart';

/// Lets the mouse wheel scroll the page from anywhere over [child]: its
/// margins, its header, the space beside a column (Web layout 1).
///
/// A list under the pointer keeps scrolling itself. Everywhere else the wheel
/// goes to the page's main list, the largest one on show, unless the pointer is
/// over another pane with something of its own to scroll. The frame and the
/// page layout hold one each; a screen adds none.
class DabblerWheelArea extends StatefulWidget {
  /// Creates the area.
  const DabblerWheelArea({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  State<DabblerWheelArea> createState() => _DabblerWheelAreaState();
}

class _DabblerWheelAreaState extends State<DabblerWheelArea> {
  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _delta(event) == 0) return;
    final ScrollableState? main = _target(event.position);
    if (main == null || !_canScroll(main, _delta(event))) return;
    // A list under the pointer has registered first, and then this is dropped.
    GestureBinding.instance.pointerSignalResolver.register(event, (
      PointerSignalEvent e,
    ) {
      final double delta = _delta(e as PointerScrollEvent);
      if (!main.mounted || !_canScroll(main, delta)) return;
      main.position.pointerScroll(_along(main, delta));
      e.respond(allowPlatformDefault: false);
    });
  }

  /// The vertical part, as [Scrollable] reads it: Shift turns a mouse wheel
  /// sideways.
  static double _delta(PointerScrollEvent e) =>
      e.kind == PointerDeviceKind.mouse &&
          HardwareKeyboard.instance.isShiftPressed
      ? 0
      : e.scrollDelta.dy;

  /// [delta] in the list's own direction: a chat runs from the bottom up.
  static double _along(ScrollableState list, double delta) =>
      axisDirectionIsReversed(list.axisDirection) ? -delta : delta;

  static bool _canScroll(ScrollableState list, double delta) {
    final ScrollPosition p = list.position;
    return p.physics.shouldAcceptUserOffset(p) &&
        (p.pixels + _along(list, delta)).clamp(
              p.minScrollExtent,
              p.maxScrollExtent,
            ) !=
            p.pixels;
  }

  /// The list a wheel at [pointer] scrolls, or null where it is not this
  /// area's to scroll.
  ScrollableState? _target(Offset pointer) {
    final Rect? page = _rectOf(context);
    if (page == null) return null;
    ScrollableState? main;
    double most = 0;
    bool taken = false;

    void visit(Element e, {bool aside = false}) {
      final Widget w = e.widget;
      if (w is DabblerWheelAside) aside = true;
      // A hidden tab or a covered page.
      if ((w is Offstage && w.offstage) || (w is TickerMode && !w.enabled)) {
        return;
      }
      if (e is StatefulElement && e.state is ScrollableState) {
        final ScrollableState list = e.state as ScrollableState;
        if (axisDirectionToAxis(list.axisDirection) == Axis.vertical) {
          // A page under a sheet or a dialog stays where it is.
          if (!(ModalRoute.isCurrentOf(e) ?? true)) return;
          final Rect? r = _rectOf(e)?.intersect(page);
          if (r == null || r.width <= 0 || r.height <= 0) return;
          final ScrollPosition p = list.position;
          if (!p.hasContentDimensions) return;
          if (r.contains(pointer) && p.maxScrollExtent > p.minScrollExtent) {
            taken = true;
          }
          if (!aside && r.width * r.height > most) {
            most = r.width * r.height;
            main = list;
          }
          // What is inside a list scrolls with it.
          return;
        }
      }
      e.visitChildren((Element c) => visit(c, aside: aside));
    }

    context.visitChildElements(visit);
    return taken ? null : main;
  }

  static Rect? _rectOf(BuildContext c) {
    final RenderObject? box = c.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    // The space around the content answers too. A phone keeps its own rule:
    // the list under the pointer.
    behavior: HitTestBehavior.translucent,
    onPointerSignal: DabblerWindowSize.of(context).isPhone ? null : _onSignal,
    child: widget.child,
  );
}

/// Marks what stands beside the page inside a [DabblerWheelArea]: the side
/// navigation. It scrolls itself where it has more than fits, and otherwise the
/// wheel over it goes to the page, never the other way round.
class DabblerWheelAside extends StatelessWidget {
  /// Creates it.
  const DabblerWheelAside({super.key, required this.child});

  /// The navigation.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
