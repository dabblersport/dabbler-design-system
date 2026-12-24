import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_palette.dart';

/// MapPlaceholder — the striped well a place card shows where a map would be:
/// the place card in frame 2A of `classes-and-courses.dc.html`.
///
/// The frame's recipe: `height:110px`,
/// `background: repeating-linear-gradient(35deg, #EDE7DA 0 18px, #E6DFCF 18px
/// 20px), var(--surface-sunken)` — an 18px [stripeBase] band and a 2px
/// [stripeLine] band repeating at 35°, with a bold `location` glyph at 34 in
/// `--color-brand-primary` centred at `left:50%; top:44%`.
///
/// The two stripe colours are literal hex in the frame (no token), in both
/// light and dark; they are transcribed here as [stripeBase] and [stripeLine].
///
/// ```dart
/// DabblerMapPlaceholder()                  // 110 tall, location pin
/// DabblerMapPlaceholder(height: 140, icon: null)
/// ```
///
/// The well clips to its parent; put it inside the card that rounds it.
/// Decorative: it adds no semantics.
class DabblerMapPlaceholder extends StatelessWidget {
  /// A striped map well.
  const DabblerMapPlaceholder({
    super.key,
    this.height = defaultHeight,
    this.icon = defaultIcon,
    this.iconSize = defaultIconSize,
  });

  /// The well's height. Default [defaultHeight] (110).
  final double height;

  /// The glyph in the well; null draws stripes only. Default `location`.
  final String? icon;

  /// The glyph's size. Default [defaultIconSize] (34).
  final double iconSize;

  /// `height:110px`.
  static const double defaultHeight = 110;

  /// `name="location"`.
  static const String defaultIcon = 'location';

  /// `size="34"`.
  static const double defaultIconSize = 34;

  /// `#EDE7DA 0 18px` — the wide band.
  static const Color stripeBase = DabblerPalette.mapStripeBase;

  /// `#E6DFCF 18px 20px` — the narrow line.
  static const Color stripeLine = DabblerPalette.mapStripeLine;

  /// The wide band's width along the gradient line — `18px`.
  static const double stripeBaseWidth = 18;

  /// The narrow line's width along the gradient line — `2px`.
  static const double stripeLineWidth = 2;

  /// The gradient angle in CSS degrees — `35deg`.
  static const double angleDegrees = 35;

  /// The glyph's vertical centre as a share of the height — `top:44%`.
  static const double iconTop = 0.44;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: DabblerStripePainter(fill: colors.surfaceSunken),
            ),
            if (icon != null)
              Align(
                // `top:44%` with `translate(-50%,-50%)` — the centre at 44%.
                alignment: const Alignment(0, iconTop * 2 - 1),
                child: ExcludeSemantics(
                  child: DabblerIcon(
                    icon!,
                    weight: DabblerIconWeight.bold,
                    size: iconSize,
                    color: colors.brandPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Paints the [DabblerMapPlaceholder] stripes: CSS
/// `repeating-linear-gradient(35deg, base 0 18px, line 18px 20px)` over
/// [fill]. Public so a test or another well can reuse it.
class DabblerStripePainter extends CustomPainter {
  /// A stripe painter.
  const DabblerStripePainter({required this.fill});

  /// The colour under the stripes — `var(--surface-sunken)`. The stripes are
  /// opaque, so it shows only if a band colour is ever made translucent.
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = fill);
    // CSS angle 35deg: the gradient line points 35° clockwise from "up". The
    // bands are perpendicular to it. Direction vector in screen coordinates:
    final double a = DabblerMapPlaceholder.angleDegrees * math.pi / 180;
    final Offset dir = Offset(math.sin(a), -math.cos(a));
    // CSS gradient line length for the box, centred on the box centre.
    final double len =
        (size.width * math.sin(a)).abs() + (size.height * math.cos(a)).abs();
    final Offset center = rect.center;
    final Offset start = center - dir * (len / 2);
    const double period =
        DabblerMapPlaceholder.stripeBaseWidth +
        DabblerMapPlaceholder.stripeLineWidth;
    final Offset perp = Offset(-dir.dy, dir.dx);
    final double reach = size.longestSide * 2;
    final Paint base = Paint()..color = DabblerMapPlaceholder.stripeBase;
    final Paint line = Paint()..color = DabblerMapPlaceholder.stripeLine;
    canvas.save();
    canvas.clipRect(rect);
    for (double t = 0; t < len; t += period) {
      _band(
        canvas,
        start + dir * t,
        dir,
        perp,
        reach,
        DabblerMapPlaceholder.stripeBaseWidth,
        base,
      );
      _band(
        canvas,
        start + dir * (t + DabblerMapPlaceholder.stripeBaseWidth),
        dir,
        perp,
        reach,
        DabblerMapPlaceholder.stripeLineWidth,
        line,
      );
    }
    canvas.restore();
  }

  void _band(
    Canvas canvas,
    Offset origin,
    Offset dir,
    Offset perp,
    double reach,
    double width,
    Paint paint,
  ) {
    final Path p = Path()
      ..moveTo((origin - perp * reach).dx, (origin - perp * reach).dy)
      ..lineTo((origin + perp * reach).dx, (origin + perp * reach).dy)
      ..lineTo(
        (origin + perp * reach + dir * width).dx,
        (origin + perp * reach + dir * width).dy,
      )
      ..lineTo(
        (origin - perp * reach + dir * width).dx,
        (origin - perp * reach + dir * width).dy,
      )
      ..close();
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(DabblerStripePainter oldDelegate) =>
      oldDelegate.fill != fill;
}
