part of 'sport_tracker.dart';

/// The efficiency card: a percentage over a 12-step meter that fills from the
/// bottom, over its label. 96 wide; stretch it to its neighbour's height.
class DabblerEfficiencyCard extends StatelessWidget {
  /// Creates the card.
  const DabblerEfficiencyCard({
    super.key,
    required this.fraction,
    required this.value,
    required this.label,
  });

  /// 0–1, clamped.
  final double fraction;

  /// The formatted percentage.
  final String value;

  /// "efficiency".
  final String label;

  /// How many steps the meter has.
  static const int steps = 12;

  /// `width:96px`.
  static const double width = DabblerSpacing.space11 * 2;

  /// The filled steps for [fraction] — `Math.round(eff / 100 * 12)`.
  static int filled(double fraction) =>
      (fraction.isNaN ? 0 : fraction.clamp(0.0, 1.0) * steps).round();

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final int on = filled(fraction);
    return _TrackerCard(
      width: width,
      padding: const EdgeInsets.symmetric(
        vertical: DabblerSpacing.space5,
        horizontal: DabblerSpacing.space3,
      ),
      child: Column(
        spacing: DabblerSpacing.space4,
        children: <Widget>[
          _text(
            context,
            value,
            DabblerType.footnote,
            colors.textPrimary,
            weight: DabblerType.bold,
          ),
          Expanded(
            child: SizedBox(
              width: DabblerSpacing.space6,
              child: Column(
                spacing: DabblerSpacing.space1,
                children: <Widget>[
                  for (int i = steps - 1; i >= 0; i--)
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: i < on
                              ? colors.brandPrimary
                              : colors.bgTertiary,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(DabblerSpacing.space1),
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _text(
            context,
            label,
            DabblerType.caption1,
            colors.textTertiary,
            weight: DabblerType.medium,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The "Complete game stats" card: the player's points in a sunken well and a
/// 42 button that opens the rest.
class DabblerGameStatsCard extends StatelessWidget {
  /// Creates the card.
  const DabblerGameStatsCard({
    super.key,
    required this.title,
    required this.points,
    required this.pointsLabel,
    required this.openLabel,
    required this.onOpen,
  });

  /// The card's title.
  final String title;

  /// The formatted points.
  final String points;

  /// "Player points".
  final String pointsLabel;

  /// The button's accessible name.
  final String openLabel;

  /// The button's action.
  final VoidCallback onOpen;

  /// `width:42px;height:42px`.
  static const double buttonSide = DabblerSpacing.space7 * 2;

  /// The button's glyph, `size="19"`.
  static const double buttonGlyph = 19;

  /// `gap:5px` between the star and the figure.
  static const double starGap = 5;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final BoxDecoration well = BoxDecoration(
      color: colors.bgPrimary,
      borderRadius: DabblerRadius.mdAll,
      border: Border.all(
        color: colors.bgTertiary,
        width: DabblerSizing.borderDefault,
      ),
    );
    return _TrackerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DabblerSpacing.space4,
        children: <Widget>[
          _text(
            context,
            title,
            DabblerType.smallTight,
            colors.textPrimary,
            weight: DabblerType.semibold,
          ),
          Row(
            spacing: DabblerSpacing.space2,
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: well,
                  padding: const EdgeInsets.symmetric(
                    vertical: DabblerSpacing.space3,
                    horizontal: DabblerSpacing.space4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: DabblerSpacing.space1,
                    children: <Widget>[
                      Row(
                        spacing: starGap,
                        children: <Widget>[
                          DabblerIcon(
                            // The design set's `star`; Iconsax for Flutter
                            // ships that drawing as `star-1`.
                            'star-1',
                            weight: DabblerIconWeight.bold,
                            size: DabblerSizing.iconInline,
                            color: colors.brandPrimary,
                          ),
                          Flexible(
                            child: _text(
                              context,
                              points,
                              DabblerType.body,
                              colors.textPrimary,
                              weight: DabblerType.bold,
                            ),
                          ),
                        ],
                      ),
                      _text(
                        context,
                        pointsLabel,
                        DabblerType.caption1,
                        colors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
              Semantics(
                container: true,
                button: true,
                label: openLabel,
                onTap: onOpen,
                child: DabblerFocusSemantics(
                  child: ExcludeSemantics(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onOpen,
                      child: DabblerFocusRing(
                        onActivate: onOpen,
                        borderRadius: DabblerRadius.mdAll,
                        child: DabblerPressScale.gesture(
                          child: Container(
                            width: buttonSide,
                            height: buttonSide,
                            alignment: Alignment.center,
                            decoration: well,
                            child: DabblerIcon(
                              'arrow-circle-right',
                              mirrorInRtl: true,
                              size: buttonGlyph,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The "Completed matches" card: the count in the 34 display step beside a
/// completion ring.
class DabblerCompletedMatchesCard extends StatelessWidget {
  /// Creates the card.
  const DabblerCompletedMatchesCard({
    super.key,
    required this.title,
    required this.count,
    required this.fraction,
    required this.percent,
  });

  /// The card's title.
  final String title;

  /// The formatted count.
  final String count;

  /// The ring's fill, 0–1.
  final double fraction;

  /// The formatted percentage inside the ring.
  final String percent;

  /// `width:150px`.
  static const double width = DabblerSpacing.space9 * 5;

  /// `r="20"` with a 5 stroke: 45 across, inside a 48 box.
  static const double ringDiameter = 45;

  /// `stroke-width="5"`.
  static const double ringStroke = 5;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return _TrackerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DabblerSpacing.space4,
        children: <Widget>[
          _text(
            context,
            title,
            DabblerType.smallTight,
            colors.textPrimary,
            weight: DabblerType.semibold,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DabblerSpacing.space3,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _text(
                    context,
                    count,
                    DabblerType.displayStatMid,
                    colors.textPrimary,
                  ),
                ),
              ),
              SizedBox.square(
                dimension: DabblerSpacing.space11,
                child: Center(
                  child: DabblerRing.arc(
                    fraction: fraction,
                    diameter: ringDiameter,
                    strokeWidth: ringStroke,
                    semanticLabel: title,
                    semanticValue: percent,
                    child: ExcludeSemantics(
                      child: _text(
                        context,
                        percent,
                        DabblerType.caption1,
                        colors.textPrimary,
                        weight: DabblerType.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
