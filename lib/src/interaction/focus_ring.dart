import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import 'activation.dart';
import 'keyboard_focus.dart';

/// Focus ring — the one visible focus indicator in the system.
///
/// Transcribed from the design source's `.dbl-focus` rule
/// (`tokens/spacing.css:65-74`), which is also what
/// `components/foundations/overlay.jsx:154-157` exports as `focusRingStyle`
/// and what `components/controls/Button.jsx:73` applies:
///
/// ```css
/// --focus-ring-width: 2px;
/// --focus-ring-offset: 2px;
/// .dbl-focus:focus-visible {
///   outline: var(--focus-ring-width) solid var(--color-focus-ring);
///   outline-offset: var(--focus-ring-offset);
/// }
/// ```
///
/// The colour is [DabblerColors.focusRing] — per theme and per brightness, and
/// never a literal. `guidelines/measurements.html:113` is explicit that the
/// ring is drawn with `outline` and **never** `box-shadow`, so the flat
/// no-shadow rule holds in computed styles; the Flutter equivalent is a
/// stroked border painted outside the child's bounds, which is what
/// [_FocusRingPainter] does. It is painted, not laid out, so **turning the
/// ring on never moves anything** — no reflow, no size change, no jump.
///
/// Required by `cpo` §5.2 Principle 3 (a visible focus indicator), and this is
/// the only implementation of it: no control in the cut draws its own.
///
/// ## It wraps an arbitrary child and assumes no control
///
/// There is no tap handler, no colour fill, no shape of its own and no
/// assumption about what is inside. Give it the [borderRadius] the child is
/// actually drawn with so the ring traces it; the default is a square corner.
///
/// Two ways to drive it:
///
/// * **[DabblerFocusRing.new]** — the primitive owns the focus tracking. It
///   inserts a [Focus] node (or adopts the [focusNode] you pass) and shows the
///   ring only when focus arrived **and the user is navigating by keyboard**
///   ([DabblerKeyboardFocus]), the equivalent of CSS `:focus-visible` — a mouse
///   press on a button must not raise a ring.
/// * **[DabblerFocusRing.visible]** — you own the state; the primitive only
///   paints. For a control that already has a [FocusNode], a
///   [WidgetStatesController], or focus handled by a parent. A mouse hides this
///   ring too, except round a text field and round a [DabblerFocusRing.color]
///   that marks a selection ([DabblerFocusRing.focus] off).
///
/// ## Reduced motion
///
/// The ring does not animate in either direction, in the source or here. It is
/// an accessibility affordance: it appears at once and disappears at once, so
/// there is nothing for reduced motion to switch off.
class DabblerFocusRing extends StatefulWidget {
  /// Tracks focus itself and shows the ring on keyboard focus only.
  const DabblerFocusRing({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.onFocusChange,
    this.onActivate,
    this.keyboardOnly = false,
    this.includeSemantics = true,
    this.width = ringWidth,
    this.offset = ringOffset,
    this.verticalOffset,
  }) : assert(!keyboardOnly || focusNode == null),
       _selfDriven = true,
       color = null,
       ownFocusOnly = false,
       focus = true,
       visible = false;

  /// Paints the ring when [visible]; tracks nothing.
  const DabblerFocusRing.visible({
    super.key,
    required this.child,
    required this.visible,
    this.ownFocusOnly = false,
    this.focus = true,
    this.borderRadius = BorderRadius.zero,
    this.enabled = true,
    this.width = ringWidth,
    this.offset = ringOffset,
    this.verticalOffset,
    this.color,
  }) : _selfDriven = false,
       focusNode = null,
       autofocus = false,
       canRequestFocus = true,
       onFocusChange = null,
       onActivate = null,
       keyboardOnly = false,
       includeSemantics = true;

  /// `--focus-ring-width: 2px` (`tokens/spacing.css:65`).
  static const double ringWidth = 2;

  /// `--focus-ring-offset: 2px` (`tokens/spacing.css:66`) — the gap between
  /// the child's edge and the ring.
  static const double ringOffset = 2;

  /// The focusable thing. Any widget.
  final Widget child;

  /// Whether the ring is shown. Ignored by [DabblerFocusRing.new], which
  /// derives it from focus.
  final bool visible;

  /// Whether the ring goes while something inside the control that owns the
  /// nearest focus node is focused instead: a row or a card with actions in it.
  /// Only for [DabblerFocusRing.visible].
  final bool ownFocusOnly;

  /// Whether the ring marks the focus. Off for one that marks something else, a
  /// selected stat tile: that one stays when a mouse is used. Only for
  /// [DabblerFocusRing.visible].
  final bool focus;

  /// The radius the [child] is drawn with, so the ring traces its shape. The
  /// ring's own corners are this radius grown by [offset] + [width] / 2, which
  /// keeps the gap even the whole way round.
  final BorderRadiusGeometry borderRadius;

  /// Whether a ring may be shown at all. `false` on a disabled control, which
  /// the source renders inert (`components/controls/Button.jsx:73`).
  final bool enabled;

  /// An existing node to adopt instead of creating one. Only for
  /// [DabblerFocusRing.new].
  final FocusNode? focusNode;

  /// Whether to take focus on first build. Only for [DabblerFocusRing.new].
  final bool autofocus;

  /// Whether the inserted node may take focus. Only for
  /// [DabblerFocusRing.new].
  final bool canRequestFocus;

  /// Called when the inserted node gains or loses focus, so a control can keep
  /// its own state in step. Only for [DabblerFocusRing.new].
  final ValueChanged<bool>? onFocusChange;

  /// What Enter and Space do while the inserted node has the focus, on every
  /// platform. Null leaves the keys to whatever is around the control. Only for
  /// [DabblerFocusRing.new].
  final VoidCallback? onActivate;

  /// Whether the node is a Tab stop only while a keyboard with keys is in use,
  /// see `DabblerTabStop`. Only for [DabblerFocusRing.new], without a
  /// [focusNode].
  final bool keyboardOnly;

  /// Whether the inserted node tells assistive technology about its focus. Off
  /// where the control says it itself. Only for [DabblerFocusRing.new].
  final bool includeSemantics;

  /// Ring thickness. Defaults to the token; leave it alone.
  final double width;

  /// Ring gap. Defaults to the token; leave it alone.
  final double offset;

  /// The gap above and below, when it can't be [offset]. Negative draws the
  /// ring inside the child there: a row that fills the height of a card which
  /// clips would otherwise lose its top and bottom (KAN-1137). Null, the
  /// default, is [offset].
  final double? verticalOffset;

  /// The ring's colour when it marks something other than focus (a selected
  /// stat tile's `--ink`). Null, the default, is [DabblerColors.focusRing].
  final Color? color;

  final bool _selfDriven;

  @override
  State<DabblerFocusRing> createState() => _DabblerFocusRingState();
}

class _DabblerFocusRingState extends State<DabblerFocusRing> {
  FocusHighlightMode _highlightMode = FocusManager.instance.highlightMode;

  /// Set at once, not on the next build: the Tab that shows there is a keyboard
  /// already has to find the stop.
  late final FocusNode? _ownNode = widget.keyboardOnly
      ? FocusNode(skipTraversal: _highlightMode == FocusHighlightMode.touch)
      : null;

  @override
  void initState() {
    super.initState();
    DabblerKeyboardFocus.inUse.addListener(_handleKeyboard);
    if (widget._selfDriven) {
      FocusManager.instance.addHighlightModeListener(_handleHighlightMode);
    }
  }

  @override
  void dispose() {
    DabblerKeyboardFocus.inUse.removeListener(_handleKeyboard);
    if (widget._selfDriven) {
      FocusManager.instance.removeHighlightModeListener(_handleHighlightMode);
    }
    _ownNode?.dispose();
    super.dispose();
  }

  void _handleHighlightMode(FocusHighlightMode mode) {
    if (!mounted || _highlightMode == mode) {
      return;
    }
    _ownNode?.skipTraversal = mode == FocusHighlightMode.touch;
    setState(() => _highlightMode = mode);
  }

  void _handleKeyboard() {
    if (mounted && (widget._selfDriven || widget.visible)) setState(() {});
  }

  /// The `:focus-visible` equivalent: focused *and* the last interaction was a
  /// keyboard one. A pointer press must not raise a ring, but a text field shows
  /// where the typing goes.
  bool _showRing(bool focused) =>
      widget.enabled &&
      focused &&
      (!widget.focus ||
          DabblerKeyboardFocus.inUse.value ||
          DabblerActivation.typing) &&
      (!widget._selfDriven ||
          FocusManager.instance.highlightMode ==
              FocusHighlightMode.traditional);

  Widget _paint(BuildContext context, {required bool focused}) {
    return CustomPaint(
      // A foreground painter, so the ring sits above the child's own paint;
      // it draws outside the child's bounds and is never clipped to them.
      foregroundPainter: _showRing(focused)
          ? _FocusRingPainter(
              color: widget.color ?? DabblerColors.of(context).focusRing,
              borderRadius: widget.borderRadius.resolve(
                Directionality.maybeOf(context),
              ),
              width: widget.width,
              offset: widget.offset,
              verticalOffset: widget.verticalOffset ?? widget.offset,
            )
          : null,
      child: widget.child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget._selfDriven) {
      return _paint(
        context,
        focused:
            widget.visible &&
            (!widget.ownFocusOnly || Focus.of(context).hasPrimaryFocus),
      );
    }

    final VoidCallback? onActivate = widget.onActivate;
    return Actions(
      actions: onActivate == null || !widget.enabled
          ? const <Type, Action<Intent>>{}
          : dabblerActivateActions(onActivate),
      child: Focus(
        focusNode: widget.focusNode ?? _ownNode,
        autofocus: widget.autofocus,
        canRequestFocus: widget.enabled && widget.canRequestFocus,
        // Reported for the composing control's benefit. The ring itself reads
        // the node below rather than this callback's state: `Focus.of` makes the
        // paint a dependency of the focus node, so it is repainted whenever
        // focus moves, including when it moves to a sibling.
        onFocusChange: widget.onFocusChange,
        includeSemantics: widget.includeSemantics,
        child: Builder(
          // The control itself: something focused inside it, an action in a
          // card, shows its own ring and not this one as well (KAN-1140).
          builder: (BuildContext context) =>
              _paint(context, focused: Focus.of(context).hasPrimaryFocus),
        ),
      ),
    );
  }
}

/// Paints the ring as a stroked rounded rectangle [offset] outside the child.
///
/// The stroke is centred on its path, so the path is inflated by
/// `offset + width / 2` for the visible inner edge to land exactly [offset]
/// away from the child.
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.color,
    required this.borderRadius,
    required this.width,
    required this.offset,
    required this.verticalOffset,
  });

  final Color color;
  final BorderRadius borderRadius;
  final double width;
  final double offset;
  final double verticalOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final double grow = offset + width / 2;
    final double growY = verticalOffset + width / 2;
    final Rect box = Offset.zero & size;
    final RRect rrect = grow == growY
        ? borderRadius.toRRect(box).inflate(grow)
        : borderRadius.toRRect(
            Rect.fromLTRB(
              box.left - grow,
              box.top - growY,
              box.right + grow,
              box.bottom + growY,
            ),
          );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.width != width ||
      oldDelegate.offset != offset ||
      oldDelegate.verticalOffset != verticalOffset;
}
