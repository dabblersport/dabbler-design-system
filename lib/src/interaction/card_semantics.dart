import 'package:flutter/widgets.dart';

import '../layout/window_size.dart';

/// Makes a pressable card one button to assistive technology and the browser,
/// with whatever can be pressed inside it still reached on its own.
///
/// A card has a [Semantics] with the name, a focus node and a tap recogniser.
/// The two last ones speak for themselves, and the recogniser's tap can't join
/// the [Semantics]' own, so the card used to be two things: a named button that
/// never took the keyboard, and what the keyboard was on, with no role and
/// named by the actions in it ("Like, 0 Comment, 0") (KAN-1138). This says it
/// all in one place, and [builder] keeps the other two silent when `whole`.
///
/// With a [label] the card's texts stay apart from its name. Without one they
/// are its name.
///
/// A phone keeps its semantics as they are.
class DabblerCardSemantics extends StatefulWidget {
  /// Creates it.
  const DabblerCardSemantics({
    super.key,
    required this.label,
    required this.onTap,
    this.onLongPress,
    required this.builder,
  });

  /// The card's name: its title.
  final String? label;

  /// What pressing the card does.
  final VoidCallback? onTap;

  /// What holding the card does.
  final VoidCallback? onLongPress;

  /// Draws the card. Its focus node is `node`. When `whole` is true neither
  /// that node nor the tap recogniser may add semantics of its own.
  final Widget Function(BuildContext context, FocusNode node, bool whole)
  builder;

  @override
  State<DabblerCardSemantics> createState() => _DabblerCardSemanticsState();
}

class _DabblerCardSemanticsState extends State<DabblerCardSemantics> {
  final FocusNode _node = FocusNode(debugLabel: 'card');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  // The card itself: an action inside it that is focused says so on its own.
  void _onFocus() {
    if (_focused != _node.hasPrimaryFocus) {
      setState(() => _focused = _node.hasPrimaryFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool whole = !DabblerWindowSize.of(context).isPhone;
    return Semantics(
      container: whole,
      explicitChildNodes: whole && widget.label != null,
      button: true,
      label: widget.label,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      focusable: whole ? true : null,
      focused: whole ? _focused : null,
      onFocus: whole ? _node.requestFocus : null,
      child: widget.builder(context, _node, whole),
    );
  }
}
