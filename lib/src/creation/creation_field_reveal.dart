import 'dart:math' as math;
import 'dart:ui' show clampDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_motion.dart';

/// Keeps a creation field's whole box in view while it is focused: when it
/// takes the focus, when its text changes (a description growing line by
/// line) and when the keyboard changes size.
///
/// [EditableText] scrolls its caret into view, not the box drawn around it. A
/// box taller than the room above the keyboard is left to that. Private to
/// the package.
class CreationFieldReveal extends StatefulWidget {
  /// Reveals [child] while [focusNode] has the focus.
  const CreationFieldReveal({
    super.key,
    required this.focusNode,
    required this.controller,
    required this.child,
  });

  /// The field's focus.
  final FocusNode focusNode;

  /// The field's text.
  final TextEditingController controller;

  /// The field's box.
  final Widget child;

  @override
  State<CreationFieldReveal> createState() => _CreationFieldRevealState();
}

class _CreationFieldRevealState extends State<CreationFieldReveal>
    with WidgetsBindingObserver {
  bool _scheduled = false;
  String _text = '';

  @override
  void initState() {
    super.initState();
    _text = widget.controller.text;
    WidgetsBinding.instance.addObserver(this);
    widget.focusNode.addListener(_schedule);
    widget.controller.addListener(_edited);
  }

  @override
  void didUpdateWidget(CreationFieldReveal old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_schedule);
      widget.focusNode.addListener(_schedule);
    }
    if (old.controller != widget.controller) {
      old.controller.removeListener(_edited);
      widget.controller.addListener(_edited);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.focusNode.removeListener(_schedule);
    widget.controller.removeListener(_edited);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _schedule();

  // Text only: a selection change must not scroll a page the user is reading.
  void _edited() {
    if (_text == widget.controller.text) return;
    _text = widget.controller.text;
    _schedule();
  }

  void _schedule() {
    if (_scheduled || !widget.focusNode.hasFocus) return;
    _scheduled = true;
    // Two frames: the first lays the page out over the new keyboard and lets
    // the caret's own scroll start; this one then replaces it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scheduled = false;
        if (mounted && widget.focusNode.hasFocus) _reveal();
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  void _reveal() {
    final ScrollPosition? position = Scrollable.maybeOf(context)?.position;
    final RenderObject? box = context.findRenderObject();
    if (position == null || box is! RenderBox || !box.hasSize) return;
    final double room = position.viewportDimension - box.size.height;
    if (room < 0) return;
    final double margin = math.min(DabblerSpacing.space3, room / 2);
    final RenderAbstractViewport viewport = RenderAbstractViewport.of(box);
    final double highest = viewport.getOffsetToReveal(box, 0).offset - margin;
    final double lowest = viewport.getOffsetToReveal(box, 1).offset + margin;
    final double inView = clampDouble(
      position.pixels,
      lowest,
      math.max(lowest, highest),
    );
    final double target = clampDouble(
      inView,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return;
    if (DabblerMotion.reduceMotion(context)) {
      position.jumpTo(target);
    } else {
      position.animateTo(
        target,
        duration: DabblerMotion.fast,
        curve: DabblerMotion.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
