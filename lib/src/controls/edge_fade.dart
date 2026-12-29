import 'package:flutter/material.dart' show Colors;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Fades [child] out at its inline ends, over [clear] of nothing and [fade] of
/// falling off, on whatever ground it stands. With neither end on, the child
/// paints exactly as it does alone, and the tree is the same either way, so a
/// scroller inside keeps its place.
class DabblerEdgeFade extends SingleChildRenderObjectWidget {
  /// Creates the fade.
  const DabblerEdgeFade({
    super.key,
    required this.start,
    required this.end,
    required this.clear,
    required this.fade,
    super.child,
  });

  /// Whether the inline start fades.
  final bool start;

  /// Whether the inline end fades.
  final bool end;

  /// The width at the edge where nothing shows.
  final double clear;

  /// The width beside it where the child falls off.
  final double fade;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeFade()..update(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEdgeFade).update(
        this,
        Directionality.of(context),
      );
}

class _RenderEdgeFade extends RenderProxyBox {
  bool _left = false;
  bool _right = false;
  double _clear = 0;
  double _fade = 0;

  void update(DabblerEdgeFade w, TextDirection direction) {
    final bool ltr = direction == TextDirection.ltr;
    final bool left = ltr ? w.start : w.end;
    final bool right = ltr ? w.end : w.start;
    if ((left, right, w.clear, w.fade) == (_left, _right, _clear, _fade)) {
      return;
    }
    if ((left || right) != (_left || _right)) markNeedsCompositingBitsUpdate();
    _left = left;
    _right = right;
    _clear = w.clear;
    _fade = w.fade;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && (_left || _right);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || size.isEmpty || !(_left || _right)) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    // Never past the middle, however narrow the row.
    final double clear = (_clear / size.width).clamp(0, 0.5);
    final double shown = ((_clear + _fade) / size.width).clamp(0, 0.5);
    // Only the alpha counts: the row is kept where the mask is opaque.
    const Color keep = Colors.black;
    const Color drop = Colors.transparent;
    final Shader mask = LinearGradient(
      colors: <Color>[
        _left ? drop : keep,
        _left ? drop : keep,
        keep,
        keep,
        _right ? drop : keep,
        _right ? drop : keep,
      ],
      stops: <double>[0, clear, shown, 1 - shown, 1 - clear, 1],
    ).createShader(Offset.zero & size);
    final ShaderMaskLayer l = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    layer = l
      ..shader = mask
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(l, super.paint, offset);
  }
}
