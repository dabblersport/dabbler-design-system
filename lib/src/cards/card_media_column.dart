import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A card's media over its body: a column, except that a card made taller than
/// its content (a row of cards takes the height of the tallest) gives the rest
/// to the body, which can then keep its last part at the bottom.
class DabblerCardMediaColumn extends MultiChildRenderObjectWidget {
  /// Stacks [media] over [body].
  DabblerCardMediaColumn({
    super.key,
    required Widget media,
    required Widget body,
  }) : super(children: <Widget>[media, body]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCardMediaColumn();
}

class _ColumnParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderCardMediaColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnParentData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnParentData) {
      child.parentData = _ColumnParentData();
    }
  }

  RenderBox get _media => firstChild!;
  RenderBox get _body => lastChild!;

  static BoxConstraints _width(BoxConstraints c) => c.hasBoundedWidth
      ? BoxConstraints.tightFor(width: c.maxWidth)
      : const BoxConstraints();

  Size _lay(BoxConstraints c, ChildLayouter lay) {
    final BoxConstraints width = _width(c);
    final Size media = lay(_media, width);
    final Size body = lay(
      _body,
      width.copyWith(minHeight: math.max(0, c.minHeight - media.height)),
    );
    return c.constrain(
      Size(math.max(media.width, body.width), media.height + body.height),
    );
  }

  @override
  void performLayout() {
    size = _lay(constraints, ChildLayoutHelper.layoutChild);
    (_media.parentData! as _ColumnParentData).offset = Offset.zero;
    (_body.parentData! as _ColumnParentData).offset = Offset(
      0,
      _media.size.height,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, ChildLayoutHelper.dryLayoutChild);

  double _sum(double Function(RenderBox) of) => of(_media) + of(_body);
  double _most(double Function(RenderBox) of) =>
      math.max(of(_media), of(_body));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sum((RenderBox c) => c.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _sum((RenderBox c) => c.getMaxIntrinsicHeight(width));

  @override
  double computeMinIntrinsicWidth(double height) =>
      _most((RenderBox c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _most((RenderBox c) => c.getMaxIntrinsicWidth(double.infinity));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
