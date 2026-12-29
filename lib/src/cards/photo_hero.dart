import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_dark_provisional.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_palette.dart';
import '../tokens/dabbler_type.dart';
import '../layout/window_size.dart';

/// PhotoHero — one rounded photograph carrying a badge and a display title.
///
/// `Listings.dc.html`, `Play · empty_padel` and `Play · empty_swim`
/// (KAN-1103): `height:190px; border-radius:var(--radius-xl)`, clipped; the
/// photograph covers it; over it `linear-gradient(to top, rgba(10,10,10,.72)
/// 0%, .35 38%, 0 65%)`; at `left/right:16px; bottom:14px; gap:6px` a pill
/// (`padding:4px 10px; gap:6px`, `--surface-page` with `--ink`, 12/16 weight
/// 600, a 14 linear glyph) over the title, 30/34 in the display face, white.
///
/// 190 is a minimum: a title that needs more room (a large text scale) makes
/// the card taller instead of being cut.
///
/// 190 is the phone frame's. On a wider window the picture keeps the frame's
/// shape ([frameWidth] x [height]) at whatever width it is given, so it is
/// never cropped into a strip.
///
/// It is a picture with words, not a control: nothing in it can be tapped,
/// and it is read as one node, the badge then the title.
class DabblerPhotoHero extends StatelessWidget {
  /// A hero.
  const DabblerPhotoHero({
    super.key,
    required this.title,
    required this.ground,
    this.photo,
    this.badgeLabel,
    this.badgeIcon,
  });

  /// `height:190px`.
  static const double height = 190;

  /// The frame's picture width: 393 less its two 18 gutters.
  static const double frameWidth = 357;

  /// `left:16px; right:16px`.
  static const double inset = 16;

  /// `bottom:14px`.
  static const double bottomInset = 14;

  /// The badge glyph, `size="14"`.
  static const double badgeGlyph = 14;

  /// `padding:4px 10px`.
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(
    vertical: 4,
    horizontal: 10,
  );

  /// The frame's `object-position:center 38%`: draw [photo] with
  /// `BoxFit.cover` at this alignment.
  static const Alignment photoAlignment = Alignment(0, -0.24);

  /// The darkening from the bottom up: `.72` at 0%, `.35` at 38%, none from
  /// 65%.
  static final LinearGradient shade = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      DabblerProvisionalDark.artworkShade.withValues(alpha: 0.72),
      DabblerProvisionalDark.artworkShade.withValues(alpha: 0.35),
      DabblerProvisionalDark.artworkShade.withValues(alpha: 0),
    ],
    stops: const <double>[0, 0.38, 0.65],
  );

  /// "No padel games yet".
  final String title;

  /// The colour under the photograph while it loads
  /// (`DabblerSportGround.of`).
  final Color ground;

  /// The photograph, drawn by the caller with `BoxFit.cover` at
  /// [photoAlignment].
  final Widget? photo;

  /// "Team game". Null draws no badge.
  final String? badgeLabel;

  /// The badge's Iconsax name, drawn linear.
  final String? badgeIcon;

  @override
  Widget build(BuildContext context) => DabblerWindowSize.of(context).isPhone
      ? _hero(context, height)
      : LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) => _hero(
            context,
            box.hasBoundedWidth ? box.maxWidth * height / frameWidth : height,
          ),
        );

  Widget _hero(BuildContext context, double minHeight) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: DabblerRadius.xlAll,
        child: ColoredBox(
          color: ground,
          child: Stack(
            children: <Widget>[
              if (photo != null)
                Positioned.fill(child: ExcludeSemantics(child: photo!)),
              Positioned.fill(
                child: DecoratedBox(decoration: BoxDecoration(gradient: shade)),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      inset,
                      bottomInset,
                      inset,
                      bottomInset,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: DabblerSpacing.space2,
                      children: <Widget>[
                        if (badgeLabel != null) _badge(colors, direction),
                        Text(
                          DabblerType.toWesternDigits(title),
                          style: DabblerType.displayPhoto
                              .resolveDrawn(direction)
                              .copyWith(color: DabblerPalette.paper),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(DabblerColors colors, TextDirection direction) => DecoratedBox(
    decoration: BoxDecoration(
      color: colors.bgPrimary,
      borderRadius: DabblerRadius.pillAll,
    ),
    child: Padding(
      padding: badgePadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: DabblerSpacing.space2,
        children: <Widget>[
          if (badgeIcon != null)
            DabblerIcon(
              badgeIcon!,
              size: badgeGlyph,
              color: colors.textPrimary,
            ),
          Flexible(
            child: Text(
              badgeLabel!,
              style: DabblerType.caption1
                  .resolveDrawn(direction)
                  .copyWith(
                    color: colors.textPrimary,
                    fontWeight: DabblerType.semibold,
                  ),
            ),
          ),
        ],
      ),
    ),
  );
}
