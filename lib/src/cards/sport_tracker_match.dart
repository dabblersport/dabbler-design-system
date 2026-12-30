part of 'sport_tracker.dart';

/// "Recent matches" with its "See all", over the rail of match cards.
///
/// The header is 44 tall so the link can be tapped: the frame's 15 gap above
/// it, its own 20 line and the 9 gap below are all inside it. Place it
/// directly between its neighbours, with no gap of your own.
class DabblerSportRailHeader extends StatelessWidget {
  /// Creates the header.
  const DabblerSportRailHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  /// "Recent matches".
  final String title;

  /// "See all".
  final String actionLabel;

  /// Opens the whole list.
  final VoidCallback onAction;

  static const EdgeInsets _inset = EdgeInsets.only(
    top: DabblerSpacing.space5,
    bottom: DabblerSpacing.space3,
  );

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    return Row(
      spacing: DabblerSpacing.space3,
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: _inset,
            child: Semantics(
              header: true,
              child: _text(
                context,
                title,
                DabblerType.subheadline,
                colors.textPrimary,
                weight: DabblerType.semibold,
              ),
            ),
          ),
        ),
        Semantics(
          container: true,
          link: true,
          label: actionLabel,
          onTap: onAction,
          child: DabblerFocusSemantics(
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onAction,
                child: DabblerFocusRing(
                  onActivate: onAction,
                  borderRadius: DabblerRadius.smAll,
                  child: Padding(
                    padding: _inset,
                    child: SizedBox(
                      height: DabblerType.subheadline.latinLeading,
                      child: Align(
                        widthFactor: 1,
                        child: _text(
                          context,
                          actionLabel,
                          DabblerType.footnote,
                          colors.brandPrimary,
                          weight: DabblerType.semibold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The outcome pill of a [DabblerMatchCard].
enum DabblerMatchOutcome {
  /// `--color-status-success-*`.
  won,

  /// `--color-status-error-*`.
  lost,

  /// The design draws no draw; the neutral sunken ground.
  draw,
}

/// One side of a [DabblerMatchCard].
@immutable
class DabblerMatchSide {
  /// Creates a side.
  const DabblerMatchSide({
    required this.names,
    this.seeds = const <String>[],
    this.imageUrls,
    this.overflow = 0,
    this.score,
  });

  /// The players' names on one line, "Moataz / Rami".
  final String names;

  /// The portraits' seeds, in order.
  final List<String> seeds;

  /// Photo URLs, index-aligned with [seeds].
  final List<String?>? imageUrls;

  /// How many more players there are than portraits.
  final int overflow;

  /// The score read from this side, "6–3". Not drawn when null.
  final String? score;
}

/// One recent match: both sides' portraits around "VS", their names and
/// scores, then the place and time with the outcome.
///
/// [away] is null when the sides are not known: the home group then carries
/// every player and no "VS" is drawn, rather than guessing who played whom.
class DabblerMatchCard extends StatelessWidget {
  /// Creates a match card.
  const DabblerMatchCard({
    super.key,
    required this.home,
    this.away,
    required this.versusLabel,
    required this.meta,
    this.outcome,
    this.outcomeLabel,
    this.onTap,
  });

  /// The profile's own side, or every player when [away] is null.
  final DabblerMatchSide home;

  /// The other side.
  final DabblerMatchSide? away;

  /// "VS".
  final String versusLabel;

  /// "Reform Padel · Tue 7:00 PM".
  final String meta;

  /// The outcome's tone; the pill needs [outcomeLabel] too.
  final DabblerMatchOutcome? outcome;

  /// "Won".
  final String? outcomeLabel;

  /// Opens the match.
  final VoidCallback? onTap;

  /// `width:216px`.
  static const double width = DabblerSpacing.space10 * 6;

  /// The outcome pill's `padding:4px 9px`.
  static const double outcomePaddingBlock = 4;

  Widget _group(DabblerMatchSide side) => DabblerAvatarGroup(
    people: side.seeds,
    imageUrls: side.imageUrls,
    overflow: side.overflow,
  );

  Widget _line(BuildContext context, DabblerMatchSide side, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: DabblerSpacing.space3,
    children: <Widget>[
      Expanded(
        // The name sits at the row's own start, away from the score, whatever
        // script it is in.
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: DabblerContentDirection(
            text: side.names,
            align: false,
            child: _text(
              context,
              side.names,
              DabblerType.footnote,
              color,
              weight: DabblerType.semibold,
            ),
          ),
        ),
      ),
      if (side.score != null)
        Directionality(
          // A score reads "6–3" in both directions.
          textDirection: TextDirection.ltr,
          child: _text(
            context,
            side.score!,
            DabblerType.subheadline,
            color,
            weight: DabblerType.bold,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final DabblerMatchSide? other = away;
    final (Color fill, Color ink) = switch (outcome) {
      DabblerMatchOutcome.won => (
        colors.success.surface,
        colors.success.strong,
      ),
      DabblerMatchOutcome.lost => (colors.error.surface, colors.error.strong),
      _ => (colors.surfaceSunken, colors.textSecondary),
    };
    return _TrackerCard(
      width: width,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // In a rail of equal heights the footer stays at the bottom.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: DabblerSpacing.space4,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _group(home),
              if (other != null) ...<Widget>[
                _text(
                  context,
                  versusLabel,
                  DabblerType.caption1,
                  colors.textTertiary,
                  weight: DabblerType.bold,
                ),
                _group(other),
              ],
            ],
          ),
          Column(
            spacing: DabblerSpacing.space1,
            children: <Widget>[
              _line(context, home, colors.textPrimary),
              if (other != null) _line(context, other, colors.textTertiary),
            ],
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colors.bgTertiary,
                  width: DabblerSizing.borderDefault,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                top: DabblerSpacing.space3 + DabblerSizing.borderDefault,
              ),
              child: Row(
                spacing: DabblerSpacing.space3,
                children: <Widget>[
                  Expanded(
                    child: _text(
                      context,
                      meta,
                      DabblerType.caption1,
                      colors.textTertiary,
                    ),
                  ),
                  if (outcome != null && outcomeLabel != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: DabblerRadius.pillAll,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: outcomePaddingBlock,
                          horizontal: DabblerSpacing.space3,
                        ),
                        child: _text(
                          context,
                          outcomeLabel!,
                          DabblerType.tag,
                          ink,
                          weight: DabblerType.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
