import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';

/// IconStack — a short row of overlapping circles, one small picture in each.
///
/// `Listings.dc.html`, `Play · empty_all` (KAN-1103): five 40 circles in
/// `--surface-card` inside a 1px `--outline-card` outline, each one
/// `margin-inline-start:-8px` over the one before it, holding a 24 sport
/// illustration.
///
/// The first is at the inline start, so the row mirrors in right-to-left
/// text; the pictures do not. It is decoration: silent to assistive
/// technology unless [semanticLabel] names it.
class DabblerIconStack extends StatelessWidget {
  /// A stack of [children].
  const DabblerIconStack({
    super.key,
    required this.children,
    this.semanticLabel,
  });

  /// The circle's `width:40px; height:40px`, inside its outline: the frame
  /// draws the 1px outline outside the 40, so a circle is 42 across.
  static const double circleSize = DabblerSizing.resultTile;

  /// The outline's `1px`.
  static const double outline = DabblerSizing.borderDefault;

  /// A circle with its outline.
  static const double outerSize = circleSize + 2 * outline;

  /// `margin-inline-start:-8px`, outline over outline.
  static const double overlap = 8;

  /// The picture's `24 × 24`.
  static const double pictureSize = DabblerSizing.iconMd;

  /// The pictures, first to last. Each is laid out at [pictureSize].
  final List<Widget> children;

  /// The accessible name, when the row says something the text does not.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    const double step = outerSize - overlap;
    final Widget row = SizedBox(
      width: children.isEmpty ? 0 : step * (children.length - 1) + outerSize,
      height: outerSize,
      child: Stack(
        children: <Widget>[
          for (int i = 0; i < children.length; i++)
            PositionedDirectional(
              start: step * i,
              child: Container(
                width: outerSize,
                height: outerSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.borderDefault,
                    width: outline,
                  ),
                ),
                child: SizedBox.square(
                  dimension: pictureSize,
                  child: children[i],
                ),
              ),
            ),
        ],
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: row)
        : Semantics(
            container: true,
            image: true,
            label: semanticLabel,
            child: ExcludeSemantics(child: row),
          );
  }
}
