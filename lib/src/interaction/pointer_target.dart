import 'package:flutter/widgets.dart';

import '../layout/window_size.dart';
import '../tokens/dabbler_colors.dart';
import 'focus_ring.dart';
import 'press_scale.dart';

/// A pressable that answers a mouse and a keyboard as well as a finger: the
/// click cursor, a hover flag for [builder] to paint, a Tab stop with the
/// system's focus ring, and Enter or Space to press it.
///
/// The side navigation, the create menu and the rail arrows compose it.
class DabblerPointerTarget extends StatefulWidget {
  /// Creates a pressable.
  const DabblerPointerTarget({
    super.key,
    required this.onTap,
    required this.borderRadius,
    required this.builder,
    this.focusNode,
    this.ringColor,
  });

  /// Called on a tap, a click, Enter or Space.
  final VoidCallback onTap;

  /// The shape the focus ring follows.
  final BorderRadius borderRadius;

  /// Draws the control; `hovered` while the pointer is over it.
  final Widget Function(BuildContext context, bool hovered) builder;

  /// The Tab stop, when the owner moves focus itself.
  final FocusNode? focusNode;

  /// The focus ring's colour, for a control on a coloured ground. Null draws
  /// the text ink beside the page's side navigation, where the theme's own ring
  /// is under 3:1 on some grounds, and the theme's ring on a phone.
  final Color? ringColor;

  @override
  State<DabblerPointerTarget> createState() => _DabblerPointerTargetState();
}

class _DabblerPointerTargetState extends State<DabblerPointerTarget> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    focusNode: widget.focusNode,
    mouseCursor: SystemMouseCursors.click,
    onShowFocusHighlight: (bool v) => setState(() => _focused = v),
    actions: <Type, Action<Intent>>{
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) {
          widget.onTap();
          return null;
        },
      ),
      // What Enter sends in a browser.
      ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
        onInvoke: (_) {
          widget.onTap();
          return null;
        },
      ),
    },
    // Not the detector's own hover: it reports none until a mouse has pressed
    // something.
    child: MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: DabblerFocusRing.visible(
          visible: _focused,
          color:
              widget.ringColor ??
              (DabblerWindowSize.of(context).isPhone
                  ? null
                  : DabblerColors.of(context).textPrimary),
          borderRadius: widget.borderRadius,
          child: DabblerPressScale.gesture(
            child: widget.builder(context, _hovered),
          ),
        ),
      ),
    ),
  );
}
