import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_style.dart';

/// Where an artwork image sits inside a creation card.
///
/// The frames place each artwork by hand: `position:absolute; left:-31px;
/// top:-6px; width:396px; height:auto` for the Type card's single class, and
/// so on per card and per direction (the Arabic Type frame moves the course
/// artwork from `left:-46px` to `left:20px`). [offset] is that **physical**
/// placement; the caller passes the frame's numbers for its direction.
/// [cover] is `inset:0; object-fit:cover; object-position:center Y%`.
@immutable
class DabblerArtworkPlacement {
  /// `left:[left]px; top:[top]px; width:[width]px; height:auto`.
  const DabblerArtworkPlacement.offset({
    required double this.left,
    required double this.top,
    required double this.width,
  }) : alignment = null;

  /// `inset:0; object-fit:cover; object-position:[alignment]`.
  const DabblerArtworkPlacement.cover({this.alignment = Alignment.center})
    : left = null,
      top = null,
      width = null;

  /// The physical left edge, or null for [cover].
  final double? left;

  /// The top edge, or null for [cover].
  final double? top;

  /// The drawn width, or null for [cover].
  final double? width;

  /// The cover alignment, or null for [offset].
  final Alignment? alignment;

  /// [artwork] placed in a [Stack]. An offset artwork overflows the card,
  /// which clips it.
  Widget place(Widget artwork) {
    if (alignment != null) return Positioned.fill(child: artwork);
    return Positioned(left: left, top: top, width: width, child: artwork);
  }
}

/// The layers every artwork card shares: a ground colour, the artwork, the
/// bottom gradient, an optional veil, then [children] on top, clipped to
/// [radius].
class _ArtworkStack extends StatelessWidget {
  const _ArtworkStack({
    required this.height,
    required this.radius,
    required this.background,
    required this.artwork,
    required this.placement,
    required this.gradient,
    required this.veil,
    required this.children,
  });

  final double height;
  final BorderRadius radius;
  final Color background;
  final Widget? artwork;
  final DabblerArtworkPlacement placement;
  final Gradient gradient;
  final Color? veil;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: background,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: <Widget>[
              if (artwork != null) placement.place(artwork!),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: gradient),
                ),
              ),
              if (veil != null)
                Positioned.fill(child: ColoredBox(color: veil!)),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// The two sizes of [DabblerImageChoiceCard].
enum DabblerImageChoiceSize {
  /// The Type step (`Creation.dc.html` class flow 2): 252 tall,
  /// `--radius-xxl`, a 46/55 title over a 14/19 line, a 40 tick disc,
  /// 3px outline at offset 3, 25% veil when not chosen.
  large,

  /// The Place step (class flow 3): 138 tall, `--radius-xl`, a 23/28 title
  /// over a 12/17 line, a 28 tick disc, 3px outline at offset 2, 35% veil
  /// when not chosen. Two sit in a row, `gap:12px`, each `flex:1`.
  compact,
}

/// ImageChoiceCard — a radio card of artwork with a display title, for the
/// creation flow's Type and Place steps (`Creation.dc.html`, KAN-1093).
///
/// Layers, bottom up: [background], the [artwork] at [placement], the
/// gradient `rgba(10,10,10,.72 → .42 → 0)` (0%, 40%, 75% from the bottom),
/// and — when not [selected] — a veil of the page ink (25% large, 35%
/// compact). The text sits at the bottom (large: 20 sides, 16 bottom, gap 2;
/// compact: 14 sides, 12 bottom, gap 1), in white.
///
/// Chosen, it gains a 3px `--active-p-600` outline outside the card (offset 3
/// large, 2 compact) and a paper disc at the top end holding a bold
/// `tick-circle` in the primary (large: 40 disc, 26 glyph, 16 in; compact: 28
/// disc, 20 glyph, 10 in). [pinIcon] draws the "Drop a pin" card's centred
/// primary disc (36, glyph 20, 22 from the top) in place of artwork.
class DabblerImageChoiceCard extends StatelessWidget {
  /// A choice card.
  const DabblerImageChoiceCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    this.onTap,
    this.size = DabblerImageChoiceSize.large,
    required this.background,
    this.artwork,
    this.placement = const DabblerArtworkPlacement.cover(),
    this.pinIcon,
    this.semanticLabel,
  });

  /// `height:252px`.
  static const double largeHeight = 252;

  /// `height:138px`.
  static const double compactHeight = 138;

  /// `outline:3px solid`.
  static const double outlineWidth = 3;

  /// The chosen large card's tick disc, `40px`, glyph `26`.
  static const double largeDisc = 40;

  /// The chosen compact card's tick disc, `28px`, glyph `20`.
  static const double compactDisc = 28;

  /// The "Drop a pin" disc, `36px`, `top:22px`.
  static const double pinDisc = 36;

  /// The title ("Single class", "Venue").
  final String title;

  /// The line under it.
  final String? subtitle;

  /// Whether this is the chosen card.
  final bool selected;

  /// Chooses it.
  final VoidCallback? onTap;

  /// Large (Type) or compact (Place).
  final DabblerImageChoiceSize size;

  /// The ground under the artwork (`--social-p-700`, `--active-p-600`, the
  /// sport's colour).
  final Color background;

  /// The artwork image. App asset; see the report for its path.
  final Widget? artwork;

  /// Where [artwork] sits.
  final DabblerArtworkPlacement placement;

  /// A glyph drawn in a centred primary disc ("Drop a pin": `location`).
  final String? pinIcon;

  /// Overrides the accessible label (default: title and subtitle).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final bool large = size == DabblerImageChoiceSize.large;
    final BorderRadius radius = large
        ? DabblerRadius.xxlAll
        : DabblerRadius.xlAll;
    final double radiusPx = large ? DabblerRadius.xxl : DabblerRadius.xl;
    final double offset = large ? 3 : 2;
    final double disc = large ? largeDisc : compactDisc;
    final double inset = large ? 16 : 10;
    final double side = large ? 20 : 14;

    final Widget card = _ArtworkStack(
      height: large ? largeHeight : compactHeight,
      radius: radius,
      background: background,
      artwork: artwork,
      placement: placement,
      gradient: style.artworkGradient,
      veil: selected ? null : (large ? style.veilChoice : style.veilPlace),
      children: <Widget>[
        if (pinIcon != null)
          Positioned(
            top: 22,
            left: 0,
            right: 0,
            child: Center(
              child: _Disc(
                size: pinDisc,
                color: style.primary,
                icon: pinIcon!,
                glyph: 20,
                iconColor: style.onPrimary,
              ),
            ),
          ),
        PositionedDirectional(
          start: side,
          end: side,
          bottom: large ? 16 : 12,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              DabblerCreationText(
                title,
                style: large
                    ? DabblerType.displayChoice
                    : DabblerType.displayChoiceSmall,
                color: style.ink,
              ),
              if (subtitle != null) ...<Widget>[
                SizedBox(height: large ? 2 : 1),
                DabblerCreationText(
                  subtitle!,
                  style: large
                      ? DabblerType.smallTight
                      : DabblerType.captionNotif,
                  color: style.ink,
                ),
              ],
            ],
          ),
        ),
        if (selected)
          PositionedDirectional(
            top: inset,
            end: inset,
            child: _Disc(
              size: disc,
              color: style.onPrimary,
              icon: 'tick-circle',
              glyph: large ? 26 : 20,
              iconColor: style.primary,
            ),
          ),
      ],
    );

    final double ring = offset + outlineWidth;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: semanticLabel ?? (subtitle == null ? title : '$title, $subtitle'),
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            onActivate: onTap,
            enabled: onTap != null,
            borderRadius: radius,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  card,
                  if (selected)
                    Positioned(
                      left: -ring,
                      top: -ring,
                      right: -ring,
                      bottom: -ring,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          key: const ValueKey<String>('choice-outline'),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              radiusPx + ring,
                            ),
                            border: Border.all(
                              color: style.primary,
                              width: outlineWidth,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({
    required this.size,
    required this.color,
    required this.icon,
    required this.glyph,
    required this.iconColor,
  });

  final double size;
  final Color color;
  final String icon;
  final double glyph;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: DabblerIcon(
        icon,
        size: glyph,
        weight: DabblerIconWeight.bold,
        color: iconColor,
      ),
    );
  }
}

/// ArtworkHeroCard — the creation flow's summary card: artwork under a
/// gradient with white text at the bottom (`Creation.dc.html`, KAN-1093).
///
/// | step | height | content |
/// |---|---|---|
/// | 4 Schedule, class | 176 | [title] 25/30 ([DabblerType.displaySummary]) over a 13/18 line |
/// | 4 Schedule, course | 160 | the same |
/// | 5 Spots and price | 240 class, 232 course | [child]: the price entry |
/// | 6 Name | 226 | [child]: the name field |
/// | 7 Review | 206 | [title] 26/31 ([DabblerType.displayHeroTitle], one line) over the description |
///
/// `--radius-xxl`; the content sits 20 from the sides and 16 from the bottom,
/// `gap:2px`. The card never takes a veil.
class DabblerArtworkHeroCard extends StatelessWidget {
  /// A hero card.
  const DabblerArtworkHeroCard({
    super.key,
    required this.height,
    required this.background,
    this.artwork,
    this.placement = const DabblerArtworkPlacement.cover(),
    this.title,
    this.subtitle,
    this.titleStyle = DabblerType.displaySummary,
    this.singleLineTitle = false,
    this.child,
  });

  /// Schedule, class: `height:176px`.
  static const double scheduleClassHeight = 176;

  /// Schedule, course: `height:160px`.
  static const double scheduleCourseHeight = 160;

  /// Price, class: `height:240px`.
  static const double priceClassHeight = 240;

  /// Price, course: `height:232px`.
  static const double priceCourseHeight = 232;

  /// Name: `height:226px`.
  static const double nameHeight = 226;

  /// Review: `height:206px`.
  static const double reviewHeight = 206;

  /// The card's height.
  final double height;

  /// The ground under the artwork.
  final Color background;

  /// The artwork image.
  final Widget? artwork;

  /// Where [artwork] sits.
  final DabblerArtworkPlacement placement;

  /// The display line.
  final String? title;

  /// The 13/18 line under [title].
  final String? subtitle;

  /// [title]'s step. [DabblerType.displayHeroTitle] on the review step.
  final DabblerTypeStyle titleStyle;

  /// Whether [title] stays on one line (`white-space:nowrap`, review). A
  /// longer title is not ellipsized: it runs on and the card clips it.
  final bool singleLineTitle;

  /// Content in place of the title block (price entry, name field).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return _ArtworkStack(
      height: height,
      radius: DabblerRadius.xxlAll,
      background: background,
      artwork: artwork,
      placement: placement,
      gradient: style.artworkGradient,
      veil: null,
      children: <Widget>[
        PositionedDirectional(
          start: 20,
          end: 20,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ?child,
              if (title != null)
                DabblerCreationText(
                  title!,
                  style: titleStyle,
                  color: style.ink,
                  maxLines: singleLineTitle ? 1 : null,
                  softWrap: !singleLineTitle,
                  // `white-space:nowrap` with no `text-overflow`: the line
                  // runs on and the card's `overflow:hidden` clips it.
                  overflow: singleLineTitle ? TextOverflow.visible : null,
                ),
              if (title != null && subtitle != null) const SizedBox(height: 2),
              if (subtitle != null)
                DabblerCreationText(
                  subtitle!,
                  style: DabblerType.footnote,
                  color: style.ink,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
