/// The two small parts the Home Feed rows (`DabblerPostRow`,
/// `DabblerNewsCard`, `DabblerActivityRow`) share: a tappable wrapper and an
/// icon-with-count action.
///
/// Both are public because the three rows live in separate libraries; they are
/// also usable on their own wherever a feed-shaped surface needs them.
///
/// Source: Claude Design file `Home Feed.dc.html` (DesignSync, truncated at
/// 256 KiB — the markup is complete, see the row dartdocs).
library;

import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/card_semantics.dart';
import '../interaction/expanded_hit_area.dart';
import '../interaction/focus_ring.dart';
import '../interaction/focus_semantics.dart';
import '../layout/window_size.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_home_frame.dart';
import '../tokens/dabbler_type.dart';

/// Wraps [child] so the whole of it is one focusable, tappable region.
///
/// With [onTap] null it is inert and adds nothing: no semantics, no focus.
/// With [onTap] it is a button: `Semantics(button, label)`, the shared focus
/// ring on keyboard focus, Enter/Space activation, and a pointer cursor.
class DabblerFeedTappable extends StatefulWidget {
  /// Makes [child] tappable when [onTap] is set.
  const DabblerFeedTappable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.borderRadius = BorderRadius.zero,
    this.excludeChildSemantics = false,
  });

  /// The tappable content.
  final Widget child;

  /// Invoked on tap or keyboard activation. Null leaves [child] inert.
  final VoidCallback? onTap;

  /// Called on a long press — the reaction picker's seam. Null leaves the
  /// gesture unclaimed.
  final VoidCallback? onLongPress;

  /// The accessible name. Null lets the descendants' text compose the name.
  final String? semanticLabel;

  /// The focus ring's corner radius.
  final BorderRadius borderRadius;

  /// Whether descendants are hidden from assistive technology, so that only
  /// [semanticLabel] is announced. Use it for a leaf action; leave it false for
  /// a row that contains its own nested actions.
  final bool excludeChildSemantics;

  @override
  State<DabblerFeedTappable> createState() => _DabblerFeedTappableState();
}

class _DabblerFeedTappableState extends State<DabblerFeedTappable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onTap = widget.onTap;
    if (onTap == null) return widget.child;
    Widget body({
      FocusNode? node,
      bool whole = false,
    }) => FocusableActionDetector(
      focusNode: node,
      includeFocusSemantics: !whole,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (bool v) => setState(() => _focused = v),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (ActivateIntent intent) {
            onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: whole,
        onTap: onTap,
        onLongPress: widget.onLongPress,
        child: Builder(
          builder: (BuildContext context) => DabblerFocusRing.visible(
            // One ring at a time: a row has none while the keyboard is on an
            // action inside it. A phone keeps its ring as it is.
            visible:
                _focused &&
                (DabblerWindowSize.of(context).isPhone ||
                    Focus.of(context).hasPrimaryFocus),
            borderRadius: widget.borderRadius,
            child: widget.child,
          ),
        ),
      ),
    );
    if (!widget.excludeChildSemantics) {
      return DabblerCardSemantics(
        label: widget.semanticLabel,
        onTap: onTap,
        onLongPress: widget.onLongPress,
        builder: (BuildContext context, FocusNode node, bool whole) =>
            body(node: node, whole: whole),
      );
    }
    return Semantics(
      button: true,
      container: true,
      label: widget.semanticLabel,
      onTap: onTap,
      onLongPress: widget.onLongPress,
      child: DabblerFocusSemantics(child: ExcludeSemantics(child: body())),
    );
  }
}

/// One icon, optionally followed by a count — the post row's like / reply /
/// share / more actions and the news card's like / comment / view figures.
///
/// With [onTap] it is a button with a [DabblerSizing.touchTargetMin] (45)
/// minimum hit box on both axes; the painted icon and count keep the design's
/// size. Without it, it is a plain figure (the news card's view count).
///
/// The count is a number, drawn with Western digits in either direction.
class DabblerFeedAction extends StatelessWidget {
  /// An action drawing the Iconsax [icon] and an optional [count].
  const DabblerFeedAction({
    super.key,
    required this.icon,
    this.count,
    this.iconSize = 20,
    this.weight = DabblerIconWeight.linear,
    this.color,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.metrics = DabblerFeedMetrics.touch,
    this.countWeight,
  });

  /// The count's weight; null keeps the caption's own. The game card draws it
  /// at `600` (`Listings.dc.html`, KAN-1117).
  final FontWeight? countWeight;

  /// [DabblerFeedMetrics.drawn] lays the action out at its drawing — the glyph
  /// and count only, 20 high in the post row — and keeps the 45px target as a
  /// hit-test-only area around it. The default keeps the 45 box in layout.
  final DabblerFeedMetrics metrics;

  /// The kebab-case Iconsax name.
  final String icon;

  /// The figure beside the icon; null draws the icon alone.
  final int? count;

  /// The glyph's square side: 20 in the post row, 18 in the news card.
  final double iconSize;

  /// Linear, or bold for an active state (a liked heart).
  final DabblerIconWeight weight;

  /// The ink of icon and count. Null is `textSecondary`.
  final Color? color;

  /// Makes the action a button. Null leaves it a plain figure.
  final VoidCallback? onTap;

  /// Called on a long press (the reaction picker). Only a button has one: with
  /// [onTap] null it is ignored.
  final VoidCallback? onLongPress;

  /// The accessible name; the count is appended when there is one.
  final String? semanticLabel;

  /// Icon-to-count gap — the design's 6px (`gap:6px`), `space2`.
  static const double gap = DabblerSpacing.space2;

  /// The accessible name composed from [semanticLabel] and [count].
  String? get composedLabel => semanticLabel == null
      ? null
      : (count == null ? semanticLabel : '$semanticLabel, $count');

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection dir = Directionality.of(context);
    final Color ink = color ?? colors.textSecondary;
    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: DabblerIcon(icon, size: iconSize, weight: weight, color: ink),
        ),
        if (count != null) ...<Widget>[
          const SizedBox(width: gap),
          Text(
            DabblerType.toWesternDigits('$count'),
            maxLines: 1,
            style: DabblerType.caption1
                .resolveForDirection(dir)
                .copyWith(color: ink, fontWeight: countWeight),
          ),
        ],
      ],
    );
    if (onTap == null) {
      return Semantics(
        label: composedLabel,
        container: composedLabel != null,
        excludeSemantics: composedLabel != null,
        child: content,
      );
    }
    final Widget tappable = DabblerFeedTappable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: composedLabel,
      excludeChildSemantics: true,
      borderRadius: DabblerRadius.pillAll,
      child: metrics == DabblerFeedMetrics.drawn
          ? content
          : ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: DabblerSizing.touchTargetMin,
                minHeight: DabblerSizing.touchTargetMin,
              ),
              child: Center(widthFactor: 1, heightFactor: 1, child: content),
            ),
    );
    // Drawn: the action lays out at its drawing and the 45 target is a
    // hit-test-only area *around* the gesture (inside it, the gesture's own
    // bounds would still be the drawing's).
    return metrics == DabblerFeedMetrics.drawn
        ? DabblerExpandedHitArea(
            minimum: const Size.square(DabblerSizing.touchTargetMin),
            child: tappable,
          )
        : tappable;
  }
}
