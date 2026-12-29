import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/dabbler_geometry.dart';

/// Remembers where the last press was, so a menu opened by it can stand beside
/// its button (Web layout 3, `WEB-LAYOUT.md` §4) without every button passing
/// its own place along.
///
/// Mount one above the router. A press with the mouse or a finger is the touch
/// target around that point; Enter or Space is the focused control's own box.
class DabblerPressTracker extends StatefulWidget {
  /// Creates the tracker.
  const DabblerPressTracker({super.key, required this.child});

  /// The app.
  final Widget child;

  /// The last press in global coordinates; null before the first, and with no
  /// tracker mounted.
  static Rect? get last => _last;
  static Rect? _last;

  /// Puts [rect] back once the press being handled is over: what a press inside
  /// a menu opens next stands beside the menu's own button.
  static void keep(Rect rect) => scheduleMicrotask(() => _last = rect);

  @override
  State<DabblerPressTracker> createState() => _DabblerPressTrackerState();
}

class _DabblerPressTrackerState extends State<DabblerPressTracker> {
  static final Set<LogicalKeyboardKey> _activators = <LogicalKeyboardKey>{
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    DabblerPressTracker._last = null;
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final FocusNode? node = FocusManager.instance.primaryFocus;
    if (event is KeyDownEvent &&
        _activators.contains(event.logicalKey) &&
        node != null &&
        node is! FocusScopeNode &&
        node.context != null) {
      DabblerPressTracker._last = node.rect;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (PointerDownEvent event) =>
        DabblerPressTracker._last = Rect.fromCenter(
          center: event.position,
          width: DabblerSizing.touchTargetMin,
          height: DabblerSizing.touchTargetMin,
        ),
    child: widget.child,
  );
}
