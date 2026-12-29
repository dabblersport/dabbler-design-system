import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../navigation/page_dots.dart';
import '../surfaces/surface.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'card.dart';
import '../controls/rail_arrows.dart';

/// One card of a [DabblerTipRail].
@immutable
class DabblerTip {
  /// A tip.
  const DabblerTip({
    required this.icon,
    required this.title,
    required this.text,
  });

  /// The Iconsax name, drawn bold.
  final String icon;

  /// "Rules in a minute".
  final String title;

  /// The tip itself. Never cut: the card grows to hold it.
  final String text;
}

/// TipRail — a swipeable row of short tips with its page dots.
///
/// `Listings.dc.html`, `Play · empty_*` (KAN-1103). The cards are 292 wide,
/// 10 apart, `align-items:stretch`: every card is as tall as the tallest one,
/// and that height comes from the text. The rail runs from edge to edge of
/// the screen (`margin:0 -18px; padding:0 18px`), so give it the full width
/// and let [gutter] place the first card. A card is `padding:16px; gap:10px`
/// on `--surface-card` with the 1px `--outline-card` hairline at
/// `--radius-xl`: a 40 tile (`--radius-md`, the brand at 10%) with a 20 bold
/// brand glyph, the title 16/22 weight 600, the text 13/19 in `--ink-soft`.
///
/// 12 below it the dots, `6 × 6` with an 18 wide current one.
///
/// A swipe settles on a card. The dots follow it; at the end of the rail,
/// where the last card cannot reach the start edge, the last dot is lit.
class DabblerTipRail extends StatefulWidget {
  /// A rail.
  const DabblerTipRail({
    super.key,
    required this.tips,
    this.gutter = DabblerSpacing.space6,
    this.dotLabelBuilder,
  });

  /// `flex:0 0 292px`.
  static const double cardWidth = 292;

  /// `gap:10px`, between the cards and inside each one.
  static const double gap = 10;

  /// `padding:16px`, inside the hairline (`box-sizing:border-box`).
  static const EdgeInsets cardPadding = EdgeInsets.all(
    DabblerCard.livePadding + DabblerSizing.borderDefault,
  );

  /// The icon tile, `40 × 40`.
  static const double tileSize = DabblerSizing.resultTile;

  /// The tile's glyph, `size="20"`.
  static const double tileGlyph = 20;

  /// The current dot, `width:18px`.
  static const double activeDotWidth = DabblerSpacing.space6;

  /// The cards.
  final List<DabblerTip> tips;

  /// The screen gutter the first card starts at and the last one ends at.
  final double gutter;

  /// Builds the dots' label, e.g. "Tip 2 of 5".
  final DabblerPageDotLabel? dotLabelBuilder;

  @override
  State<DabblerTipRail> createState() => _DabblerTipRailState();
}

class _DabblerTipRailState extends State<DabblerTipRail> {
  static const double _step = DabblerTipRail.cardWidth + DabblerTipRail.gap;

  final ScrollController _scroll = ScrollController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_follow);
  }

  @override
  void didUpdateWidget(DabblerTipRail old) {
    super.didUpdateWidget(old);
    if (_index >= widget.tips.length) _index = 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _follow() {
    final ScrollPosition p = _scroll.position;
    final int last = widget.tips.length - 1;
    final int i = p.maxScrollExtent > 0 && p.pixels >= p.maxScrollExtent - 1
        ? last
        : (p.pixels / _step).round().clamp(0, last);
    if (i != _index) setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tips.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DabblerSpacing.space4,
      children: <Widget>[
        ScrollConfiguration(
          // A mouse drags the rail too: on the web there is no other way
          // to reach the later cards.
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          child: DabblerRailArrows(
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: const _SnapPhysics(step: _step),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: widget.gutter,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DabblerTipRail.gap,
                  children: <Widget>[
                    for (final DabblerTip t in widget.tips) _TipCard(tip: t),
                  ],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: DabblerPageDots(
            count: widget.tips.length,
            index: _index,
            activeDotWidth: DabblerTipRail.activeDotWidth,
            semanticLabelBuilder: widget.dotLabelBuilder,
          ),
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip});

  final DabblerTip tip;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    return Semantics(
      container: true,
      child: DabblerCard(
        variant: DabblerCardVariant.white,
        width: DabblerTipRail.cardWidth,
        radius: DabblerRadius.xl,
        padding: DabblerTipRail.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DabblerTipRail.gap,
          children: <Widget>[
            Container(
              width: DabblerTipRail.tileSize,
              height: DabblerTipRail.tileSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DabblerSurface.tintedFillOf(colors, colors.brandPrimary),
                borderRadius: DabblerRadius.mdAll,
              ),
              child: DabblerIcon(
                tip.icon,
                weight: DabblerIconWeight.bold,
                size: DabblerTipRail.tileGlyph,
                color: colors.brandPrimary,
              ),
            ),
            Text(
              DabblerType.toWesternDigits(tip.title),
              style: DabblerType.itemTitle
                  .resolveDrawn(direction)
                  .copyWith(color: colors.textPrimary),
            ),
            Text(
              DabblerType.toWesternDigits(tip.text),
              style: DabblerType.footnoteCopy
                  .resolveDrawn(direction)
                  .copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Settles a fling on a multiple of [step].
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.step, super.parent});

  final double step;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    double page = position.pixels / step;
    if (velocity < -tolerance.velocity) page -= 0.5;
    if (velocity > tolerance.velocity) page += 0.5;
    final double target = (page.roundToDouble() * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
