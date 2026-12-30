import 'package:flutter/widgets.dart';

import '../layout/window_size.dart';

/// Tells assistive technology, and the browser, where the keyboard is.
///
/// A control that draws its own label puts `ExcludeSemantics` over its
/// content, which also drops what its focus node says. In a browser the focused
/// element then stays on the last thing that did say it, while the ring moves
/// on. Put this between the control's own [Semantics] and the
/// `ExcludeSemantics`: it reports the focus of what is inside [child], and
/// passes focus asked for by a screen reader on to it.
///
/// A phone keeps its semantics as they are.
class DabblerFocusSemantics extends StatefulWidget {
  /// Creates it.
  const DabblerFocusSemantics({
    super.key,
    this.enabled = true,
    required this.child,
  });

  /// Whether the control can take focus. Off for a disabled one.
  final bool enabled;

  /// The excluded content, with one focusable node in it.
  final Widget child;

  @override
  State<DabblerFocusSemantics> createState() => _DabblerFocusSemanticsState();
}

class _DabblerFocusSemanticsState extends State<DabblerFocusSemantics> {
  final FocusNode _node = FocusNode(
    debugLabel: 'focus semantics',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _focused = false;

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  FocusNode? get _target => _node.descendants
      .where((FocusNode n) => n.canRequestFocus && n is! FocusScopeNode)
      .firstOrNull;

  @override
  Widget build(BuildContext context) {
    final bool on = widget.enabled && !DabblerWindowSize.of(context).isPhone;
    return Focus(
      focusNode: _node,
      includeSemantics: false,
      onFocusChange: (bool v) => setState(() => _focused = v),
      child: Semantics(
        focusable: on ? true : null,
        focused: on ? _focused : null,
        onFocus: on ? () => _target?.requestFocus() : null,
        child: widget.child,
      ),
    );
  }
}
