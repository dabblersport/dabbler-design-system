import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../controls/button.dart';
import '../tokens/dabbler_geometry.dart';

/// One button of a `DabblerEmptyState.filtered`.
@immutable
class DabblerEmptyStateAction {
  /// A button.
  const DabblerEmptyStateAction({
    required this.label,
    required this.onPressed,
    this.tone = DabblerButtonTone.primary,
  });

  /// "Clear filters".
  final String label;

  /// What it does.
  final VoidCallback onPressed;

  /// `secondary` for Clear filters, `primary` for the create button.
  final DabblerButtonTone tone;
}

/// The button row of a filtered answer (`Listings.dc.html`,
/// `Play · empty_filter`, KAN-1103): `gap:9px`, each button `flex:1`.
///
/// It lays out as that CSS does: equal widths while both labels fit in half
/// the row, else the longer one takes what it needs and the other the rest.
/// Where even that is too narrow (a large text scale) the buttons stack at
/// the row's width, so no label is ever cut. One button fills the row.
class DabblerEmptyStateActions extends StatelessWidget {
  /// The row.
  const DabblerEmptyStateActions({super.key, required this.actions})
    : assert(actions.length == 1 || actions.length == 2, 'one or two buttons');

  /// `gap:9px`.
  static const double gap = DabblerSpacing.space3;

  /// The largest text scale the labels follow. A button's label is one line,
  /// so past this the longest create labels would run out of the button.
  static const double maxTextScale = 1.6;

  /// One or two buttons, the first at the inline start.
  final List<DabblerEmptyStateAction> actions;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: maxTextScale,
    child: _ActionRow(
      direction: Directionality.of(context),
      children: <Widget>[
        for (final DabblerEmptyStateAction a in actions)
          DabblerButton(label: a.label, tone: a.tone, onPressed: a.onPressed),
      ],
    ),
  );
}

class _ActionRow extends MultiChildRenderObjectWidget {
  const _ActionRow({required this.direction, required super.children});

  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderActionRow(direction);

  @override
  void updateRenderObject(BuildContext context, _RenderActionRow object) =>
      object.direction = direction;
}

class _ActionRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderActionRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ActionRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ActionRowData> {
  _RenderActionRow(this._direction);

  static const double _gap = DabblerEmptyStateActions.gap;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ActionRowData) {
      child.parentData = _ActionRowData();
    }
  }

  /// The two widths side by side in [width], or null when they must stack.
  (double, double)? _split(double width) {
    final double first = firstChild!.getMaxIntrinsicWidth(double.infinity);
    final double second = lastChild!.getMaxIntrinsicWidth(double.infinity);
    final double free = width - _gap;
    if (first + second > free) return null;
    final double half = free / 2;
    final double a = first > half
        ? first
        : second > half
        ? free - second
        : half;
    return (a, free - a);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    double sum = 0;
    for (RenderBox? c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMaxIntrinsicWidth(height) + (c == firstChild ? 0 : _gap);
    }
    return sum;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _place(width, (RenderBox c, double w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _place(
        constraints.maxWidth,
        (RenderBox c, double w) =>
            c.getDryLayout(BoxConstraints.tightFor(width: w)).height,
      ),
    ),
  );

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final double height = _place(
      width,
      (RenderBox c, double w) {
        c.layout(BoxConstraints.tightFor(width: w), parentUsesSize: true);
        return c.size.height;
      },
      position: (RenderBox c, Offset at) =>
          (c.parentData! as _ActionRowData).offset = at,
    );
    size = constraints.constrain(Size(width, height));
  }

  /// Measures the buttons with [heightOf] and returns the block's height.
  double _place(
    double width,
    double Function(RenderBox child, double width) heightOf, {
    void Function(RenderBox child, Offset at)? position,
  }) {
    final RenderBox first = firstChild!;
    if (childCount == 1) {
      final double h = heightOf(first, width);
      position?.call(first, Offset.zero);
      return h;
    }
    final RenderBox second = lastChild!;
    final (double, double)? split = _split(width);
    if (split == null) {
      final double top = heightOf(first, width);
      final double bottom = heightOf(second, width);
      position?.call(first, Offset.zero);
      position?.call(second, Offset(0, top + _gap));
      return top + _gap + bottom;
    }
    final (double a, double b) = split;
    final double height = math.max(heightOf(first, a), heightOf(second, b));
    final bool rtl = _direction == TextDirection.rtl;
    position?.call(first, Offset(rtl ? b + _gap : 0, 0));
    position?.call(second, Offset(rtl ? 0 : a + _gap, 0));
    return height;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
