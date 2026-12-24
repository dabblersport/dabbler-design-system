import 'package:flutter/widgets.dart';

import 'icon.dart';

/// IconTwoTone — the Iconsax `bulk` look for the few glyphs a design draws
/// that way, built from the `bold` glyph of the same name.
///
/// The design's web Icon draws some names asked for at `type="linear"` with
/// Iconsax's two-tone (`bulk`) artwork: `repeat` on the Creation review's
/// Sessions row (`Creation.dc.html` class flow 7, KAN-1093) is the bold
/// arrows with the lower arrow at `opacity="0.4"`. `iconsax_flutter` ships
/// only the linear and bold faces, so this paints the bold glyph twice: the
/// primary part at full tint, the rest at [secondaryOpacity], split by a
/// per-glyph region on the 24 grid. Only names in [_primaryRegions] are
/// supported; [supports] says which.
class DabblerTwoToneIcon extends StatelessWidget {
  /// A two-tone [name] at [size] in [color].
  const DabblerTwoToneIcon(this.name, {super.key, this.size, this.color});

  /// The kebab-case Iconsax name; must be one [supports] accepts.
  final String name;

  /// The square side. Null as for [DabblerIcon].
  final double? size;

  /// The tint. Null as for [DabblerIcon].
  final Color? color;

  /// The secondary part's opacity: Iconsax bulk's `opacity="0.4"`.
  static const double secondaryOpacity = 0.4;

  /// The full-tint part of each glyph, on the 24 grid. `repeat`: the upper
  /// arrow (above y 11.5, and its right-hand stub down to y 12.5).
  static final Map<String, Path Function()> _primaryRegions =
      <String, Path Function()>{
        'repeat': () => Path()
          ..moveTo(0, 0)
          ..lineTo(24, 0)
          ..lineTo(24, 12.5)
          ..lineTo(12, 12.5)
          ..lineTo(12, 11.5)
          ..lineTo(0, 11.5)
          ..close(),
      };

  /// Whether [name] has a two-tone drawing.
  static bool supports(String name) => _primaryRegions.containsKey(name);

  @override
  Widget build(BuildContext context) {
    final Path Function()? region = _primaryRegions[name];
    final Widget bold = DabblerIcon(
      name,
      size: size,
      color: color,
      weight: DabblerIconWeight.bold,
    );
    if (region == null) return DabblerIcon(name, size: size, color: color);
    return ExcludeSemantics(
      child: Stack(
        children: <Widget>[
          ClipPath(
            clipper: _GlyphRegion(region, invert: true),
            child: Opacity(opacity: secondaryOpacity, child: bold),
          ),
          ClipPath(clipper: _GlyphRegion(region), child: bold),
        ],
      ),
    );
  }
}

class _GlyphRegion extends CustomClipper<Path> {
  const _GlyphRegion(this.region, {this.invert = false});

  final Path Function() region;
  final bool invert;

  @override
  Path getClip(Size size) {
    final Path scaled = region().transform(
      Matrix4.diagonal3Values(size.width / 24, size.height / 24, 1).storage,
    );
    if (!invert) return scaled;
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      scaled,
    );
  }

  @override
  bool shouldReclip(_GlyphRegion oldClipper) =>
      oldClipper.region != region || oldClipper.invert != invert;
}
