import 'package:flutter/widgets.dart';

import 'focus_ring.dart';

/// Makes a pressable that has only a tap handler a Tab stop: the shared focus
/// ring, and Enter or Space to press it.
///
/// Wrap the [GestureDetector], or the painted part of it when the touch target
/// is larger than what is drawn. It lays nothing out. Where the control
/// excludes its content's semantics, put a `DabblerFocusSemantics` above the
/// exclusion.
///
/// The keyboard of a phone moves on with "next", which must reach the next
/// field and not a button between the two. So this is a stop only while a
/// keyboard with keys is in use.
class DabblerTabStop extends StatelessWidget {
  /// Creates a Tab stop.
  const DabblerTabStop({
    super.key,
    required this.onTap,
    this.borderRadius = BorderRadius.zero,
    required this.child,
  }) : _taps = false;

  /// A Tab stop that takes the tap as well, in place of the [GestureDetector].
  const DabblerTabStop.pressable({
    super.key,
    required this.onTap,
    this.borderRadius = BorderRadius.zero,
    required this.child,
  }) : _taps = true;

  final bool _taps;

  /// What Enter and Space do, and with [DabblerTabStop.pressable] a tap. Null, a disabled control, is no stop.
  final VoidCallback? onTap;

  /// The shape the focus ring follows.
  final BorderRadiusGeometry borderRadius;

  /// The pressable.
  final Widget child;

  @override
  Widget build(BuildContext context) => DabblerFocusRing(
    enabled: onTap != null,
    keyboardOnly: true,
    onActivate: onTap,
    borderRadius: borderRadius,
    child: _taps
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: child,
          )
        : child,
  );
}
