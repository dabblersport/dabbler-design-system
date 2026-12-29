import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/dabbler_geometry.dart';
import 'window_size.dart';

/// Rows of cards for a [DabblerPageType.cards] page (Web layout 1,
/// `WEB-LAYOUT.md` §3): one card a row on a phone, two on medium, three on
/// wide, and fewer where a card would be narrower than [minCardWidth].
abstract final class DabblerCardGrid {
  /// A card is never narrower than this beside another.
  static const double minCardWidth = 300;

  /// The cards in one row of a list [width] wide, its gutters not counted.
  static int columnsFor(
    DabblerWindowSize size,
    double width, {
    double gap = DabblerSpacing.space4,
  }) {
    final int most = switch (size) {
      DabblerWindowSize.phone => 1,
      DabblerWindowSize.medium => 2,
      DabblerWindowSize.wide => 3,
    };
    if (!width.isFinite) return most;
    return math.max(
      1,
      math.min(most, ((width + gap) / (minCardWidth + gap)).floor()),
    );
  }

  /// [cards] in rows of [columns], each row as tall as its tallest card. One
  /// column gives the cards back as they are.
  ///
  /// The rows are separate widgets, so a lazy list builds only the ones in
  /// view.
  static List<Widget> rows({
    required int columns,
    required List<Widget> cards,
    double gap = DabblerSpacing.space4,
  }) {
    if (columns <= 1) return cards;
    return <Widget>[
      for (int start = 0; start < cards.length; start += columns)
        _CardRow(
          columns: columns,
          gap: gap,
          children: cards.sublist(
            start,
            math.min(start + columns, cards.length),
          ),
        ),
    ];
  }
}

/// Builds a list of cards with the number of cards a row takes in the space
/// this widget is given.
class DabblerCardGridBuilder extends StatelessWidget {
  /// Creates the builder.
  const DabblerCardGridBuilder({
    super.key,
    required this.builder,
    this.gutter = DabblerSpacing.space6,
    this.gap = DabblerSpacing.space4,
  });

  /// Builds the list; `columns` is what [DabblerCardGrid.rows] takes.
  final Widget Function(BuildContext context, int columns) builder;

  /// The list's gutter on each side.
  final double gutter;

  /// Between two cards of a row.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final DabblerWindowSize size = DabblerWindowSize.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) => builder(
        context,
        DabblerCardGrid.columnsFor(size, box.maxWidth - gutter * 2, gap: gap),
      ),
    );
  }
}

/// One row: [columns] equal columns, every card as tall as the tallest. A short
/// row keeps its columns.
///
/// Its own layout rather than an `IntrinsicHeight` over a `Row`, because cards
/// hold parts that are laid out by their width (`LayoutBuilder`), which cannot
/// give an intrinsic height.
class _CardRow extends MultiChildRenderObjectWidget {
  const _CardRow({
    required this.columns,
    required this.gap,
    required super.children,
  });

  final int columns;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCardRow(columns, gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderCardRow renderObject) =>
      renderObject.update(columns, gap, Directionality.of(context));
}

class _CardRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderCardRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CardRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CardRowParentData> {
  _RenderCardRow(this._columns, this._gap, this._direction);

  int _columns;
  double _gap;
  TextDirection _direction;

  void update(int columns, double gap, TextDirection direction) {
    if ((columns, gap, direction) == (_columns, _gap, _direction)) return;
    _columns = columns;
    _gap = gap;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CardRowParentData) {
      child.parentData = _CardRowParentData();
    }
  }

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final double card = (width - _gap * (_columns - 1)) / _columns;
    final List<RenderBox> cards = getChildrenAsList();
    double height = 0;
    for (final RenderBox c in cards) {
      c.layout(BoxConstraints.tightFor(width: card), parentUsesSize: true);
      height = math.max(height, c.size.height);
    }
    for (final (int i, RenderBox c) in cards.indexed) {
      if (c.size.height < height) {
        c.layout(BoxConstraints.tightFor(width: card, height: height));
      }
      final double start = i * (card + _gap);
      (c.parentData! as _CardRowParentData).offset = Offset(
        _direction == TextDirection.ltr ? start : width - start - card,
        0,
      );
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
