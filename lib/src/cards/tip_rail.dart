import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../layout/window_size.dart';
import '../navigation/page_dots.dart';
import '../surfaces/surface.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_motion.dart';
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
///
/// On a medium or wide window the cards share the column between the gutters,
/// so every card in view is whole, with an arrow on each side of the dots.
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
  final ScrollController _scroll = ScrollController();

  /// Keeps the row's place when the window crosses the phone's width.
  final GlobalKey _row = GlobalKey();
  double _card = DabblerTipRail.cardWidth;
  int _index = 0;

  double get _step => _card + DabblerTipRail.gap;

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

  /// Takes [width] as the cards' own, with the card in view still in view.
  void _fit(double width) {
    if ((width - _card).abs() < 0.01) return;
    final int at = _index;
    _card = width;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final ScrollPosition p = _scroll.position;
      p.jumpTo((at * _step).clamp(p.minScrollExtent, p.maxScrollExtent));
    });
  }

  /// Moves by [cards] whole cards.
  void _go(int cards) {
    final ScrollPosition p = _scroll.position;
    final double to = (((p.pixels / _step).round() + cards) * _step).clamp(
      p.minScrollExtent,
      p.maxScrollExtent,
    );
    if (DabblerMotion.reduceMotion(context)) {
      p.jumpTo(to);
    } else {
      p.animateTo(
        to,
        duration: DabblerMotion.contentSwap,
        curve: DabblerMotion.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tips.isEmpty) return const SizedBox.shrink();
    if (DabblerWindowSize.of(context).isPhone) {
      _fit(DabblerTipRail.cardWidth);
      return _column(row: _cards(widget.gutter), foot: _dots());
    }
    // A mouse gets whole cards: the row ends at the gutters, and as many cards
    // as fit share its width. The arrows stand beside the dots, clear of the
    // text.
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: widget.gutter),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final int shown =
              ((box.maxWidth + DabblerTipRail.gap) /
                      (DabblerTipRail.cardWidth + DabblerTipRail.gap))
                  .floor()
                  .clamp(1, widget.tips.length);
          _fit((box.maxWidth - DabblerTipRail.gap * (shown - 1)) / shown);
          return _column(
            row: _cards(0),
            foot: widget.tips.length > shown ? _controls(shown) : _dots(),
          );
        },
      ),
    );
  }

  Widget _column({required Widget row, required Widget foot}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: DabblerSpacing.space4,
    children: <Widget>[
      row,
      Center(child: foot),
    ],
  );

  Widget _cards(double gutter) => ScrollConfiguration(
    // A mouse drags the rail too.
    behavior: ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      dragDevices: PointerDeviceKind.values.toSet(),
    ),
    child: SingleChildScrollView(
      key: _row,
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: _SnapPhysics(step: () => _step),
      padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DabblerTipRail.gap,
          children: <Widget>[
            for (final DabblerTip t in widget.tips)
              _TipCard(tip: t, width: _card),
          ],
        ),
      ),
    ),
  );

  Widget _dots() => DabblerPageDots(
    count: widget.tips.length,
    index: _index,
    activeDotWidth: DabblerTipRail.activeDotWidth,
    semanticLabelBuilder: widget.dotLabelBuilder,
  );

  /// The dots between the arrows. An arrow with nowhere to go keeps its place,
  /// so the dots do not move.
  Widget _controls(int shown) {
    final MaterialLocalizations? names =
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
    Widget arrow(Key key, String icon, String label, int by, bool on) =>
        Visibility(
          visible: on,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: DabblerRailArrow(
            key: on ? key : null,
            icon: icon,
            label: label,
            onPressed: () => _go(by),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DabblerSpacing.space4,
      children: <Widget>[
        arrow(
          DabblerRailArrows.backKey,
          'arrow-left-2',
          names?.previousPageTooltip ?? 'Previous',
          -shown,
          _index > 0,
        ),
        _dots(),
        arrow(
          DabblerRailArrows.forwardKey,
          'arrow-right-3',
          names?.nextPageTooltip ?? 'Next',
          shown,
          _index < widget.tips.length - 1,
        ),
      ],
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip, required this.width});

  final DabblerTip tip;
  final double width;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    return Semantics(
      container: true,
      child: DabblerCard(
        variant: DabblerCardVariant.white,
        width: width,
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

/// Settles a fling on a multiple of [step], read when it settles: a scroll
/// position keeps the physics it was made with.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.step, super.parent});

  final double Function() step;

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
    final double step = this.step();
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
