import 'package:flutter/widgets.dart';

import '../feedback/ring.dart';
import '../foundations/bidi.dart';
import '../foundations/icon.dart';
import '../interaction/focus_ring.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/press_scale.dart';
import '../surfaces/avatar.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'card.dart';

part 'sport_tracker_match.dart';
part 'sport_tracker_stats.dart';

/// The cards of the sport profile tracker, transcribed from
/// `Sport Profile v2.dc.html` (KAN-1113): the tier pill, the minutes-played
/// card, the efficiency meter, the game-stats card, the completed-matches
/// ring and the recent-match card.
///
/// Every card is the design's white card: `--surface-card`, a 1px
/// `--outline-card` hairline outside a 15 padding, `--radius-xl`. The caller
/// supplies every string and figure; nothing here invents a value.
class _TrackerCard extends StatelessWidget {
  const _TrackerCard({
    required this.child,
    this.width,
    this.onTap,
    this.padding = const EdgeInsets.all(DabblerSpacing.space5),
  });

  final Widget child;
  final double? width;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DabblerCard(
    variant: DabblerCardVariant.white,
    radius: DabblerRadius.xl,
    padding: padding,
    borderOutside: true,
    width: width,
    onTap: onTap,
    child: child,
  );
}

Text _text(
  BuildContext context,
  String text,
  DabblerTypeStyle style,
  Color color, {
  FontWeight? weight,
  TextAlign? align,
}) => Text(
  text,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  textAlign: align,
  style: style
      .resolveForDirection(Directionality.of(context))
      .copyWith(color: color, fontWeight: weight),
);

/// Frame measurements of the sport profile tracker that are not one widget's.
abstract final class DabblerSportTrackerFrame {
  /// The section tabs' track: the frame's `width:355px` strip less its 18
  /// gutters. It stops short of the page's inline end.
  static const double tabsWidth = 319;
}

/// The sport's name over the tracker: the 42 display step at the frame's
/// `letter-spacing:-0.01em`, over an optional muted 14/19 line.
class DabblerSportTitle extends StatelessWidget {
  /// Creates the title.
  const DabblerSportTitle({super.key, required this.name, this.subtitle});

  /// The sport's name.
  final String name;

  /// "Padel · overall level 1.0"; not drawn when null.
  final String? subtitle;

  /// `letter-spacing:-0.01em`.
  static const double tracking = -0.01;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextStyle style = DabblerType.displayStat.resolveForDirection(
      Directionality.of(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: DabblerSpacing.space1,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            name,
            style: style.copyWith(
              color: colors.textPrimary,
              // Arabic letters join, so they are never tracked.
              letterSpacing: Directionality.of(context) == TextDirection.rtl
                  ? null
                  : style.fontSize! * tracking,
            ),
          ),
        ),
        if (subtitle != null)
          _text(
            context,
            subtitle!,
            DabblerType.smallTight,
            colors.textTertiary,
          ),
      ],
    );
  }
}

/// The tier pill under the sport's name: the tier's number in a brand block,
/// then its name in bold 12.
class DabblerTierPill extends StatelessWidget {
  /// Creates a tier pill.
  const DabblerTierPill({super.key, required this.label, this.number});

  /// The tier's name, already cased by the caller.
  final String label;

  /// The tier's number; the block is not drawn when null.
  final String? number;

  /// `padding:5px 12px 5px 5px`.
  static const double inset = 5;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: DabblerRadius.pillAll,
        border: Border.all(
          color: colors.borderDefault,
          width: DabblerSizing.borderDefault,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          (number == null ? DabblerSpacing.space4 : inset) +
              DabblerSizing.borderDefault,
          inset + DabblerSizing.borderDefault,
          DabblerSpacing.space4 + DabblerSizing.borderDefault,
          inset + DabblerSizing.borderDefault,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DabblerSpacing.space7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DabblerSpacing.space2,
            children: <Widget>[
              if (number != null)
                Container(
                  height: DabblerSpacing.space7,
                  constraints: const BoxConstraints(
                    minWidth: DabblerSpacing.space7 + 2 * inset,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: inset),
                  decoration: BoxDecoration(
                    color: colors.brandPrimary,
                    borderRadius: DabblerRadius.smAll,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: _text(
                      context,
                      number!,
                      DabblerType.caption1,
                      colors.onBrand,
                      weight: DabblerType.bold,
                    ),
                  ),
                ),
              Flexible(
                child: _text(
                  context,
                  label,
                  DabblerType.caption1,
                  colors.textPrimary,
                  weight: DabblerType.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The minutes-played card: a 48 brand clock tile over the figure in the 56
/// display step, its label and a caption.
class DabblerMinutesPlayedCard extends StatelessWidget {
  /// Creates the card.
  const DabblerMinutesPlayedCard({
    super.key,
    required this.value,
    required this.label,
    required this.caption,
  });

  /// The formatted figure.
  final String value;

  /// "MIN PLAYED".
  final String label;

  /// "across 24 booked games".
  final String caption;

  /// The head row: as tall as the frame's three-line legend (3 × 16 and two
  /// 6 gaps), so the card keeps the frame's height without one.
  static const double headHeight = 60;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return _TrackerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: DabblerSpacing.space6,
        children: <Widget>[
          SizedBox(
            height: headHeight,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Container(
                width: DabblerSizing.tileLg,
                height: DabblerSizing.tileLg,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  borderRadius: DabblerRadius.mdAll,
                ),
                child: DabblerIcon(
                  'clock',
                  weight: DabblerIconWeight.bold,
                  size: DabblerSizing.iconMd,
                  color: colors.onBrand,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: _text(
                  context,
                  value,
                  DabblerType.displayStatHero,
                  colors.textPrimary,
                ),
              ),
              _text(
                context,
                label,
                DabblerType.caption1,
                colors.textTertiary,
                weight: DabblerType.bold,
              ),
              const SizedBox(height: DabblerSpacing.space1),
              _text(
                context,
                caption,
                DabblerType.caption1,
                colors.textTertiary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
