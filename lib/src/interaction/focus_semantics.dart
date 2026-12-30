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
    this.ownFocusOnly = false,
    required this.child,
  });

  /// Whether the control can take focus. Off for a disabled one.
  final bool enabled;

  /// Whether [child] also holds controls that say their own focus: a chip with
  /// a remove button. Then this reports only its first focus node, the control
  /// itself.
  final bool ownFocusOnly;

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

  /// The control's node, listened to while the focus is in [child].
  FocusNode? _own;

  void _onFocusChange(bool inside) {
    _own?.removeListener(_sync);
    _own = inside && widget.ownFocusOnly ? _target : null;
    _own?.addListener(_sync);
    setState(() => _focused = _own?.hasPrimaryFocus ?? inside);
  }

  void _sync() {
    final bool focused = _own?.hasPrimaryFocus ?? false;
    if (mounted && focused != _focused) setState(() => _focused = focused);
  }

  @override
  void dispose() {
    _own?.removeListener(_sync);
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
      onFocusChange: _onFocusChange,
      child: Semantics(
        focusable: on ? true : null,
        focused: on ? _focused : null,
        onFocus: on ? () => _target?.requestFocus() : null,
        child: widget.child,
      ),
    );
  }
}
