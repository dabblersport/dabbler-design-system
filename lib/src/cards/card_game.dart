import 'package:flutter/widgets.dart';

import '../foundations/bidi.dart';
import '../foundations/icon.dart';
import '../foundations/sport_accent.dart';
import '../foundations/text.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_home_frame.dart';
import '../tokens/dabbler_type.dart';
import 'card.dart';
import 'card_event_listing.dart';
import 'meta_line.dart';

/// CardGame — a game in a listing: title with a verified mark and a tag row
/// on the start side, the day and time on the end side, a place line, the
/// player progress beside the price, and the join action.
///
/// Drawn from the Listings screen's game card, `Listings.dc.html:207-262`
/// (Alpha fidelity rebuild, KAN-426). Unlike the event cards it carries no
/// cover: a game is a time, a skill and slots.
///
/// ```dart
/// DabblerCardGame(
///   title: 'Tuesday 5-a-side',
///   verified: true,
///   tags: <Widget>[DabblerListingTag(label: 'Football'), DabblerListingTag(label: 'Futsal 5s', tone: DabblerListingTagTone.brandTint)],
///   dayLabel: 'Today',
///   timeLabel: '7:30 PM',
///   meta: <String>['Dubai Sports City', '2.1 km', '90 min'],
///   progress: DabblerCardEventPlayers(label: '9 of 10 players in', joined: 9, capacity: 10),
///   price: DabblerCardEventPrice(price: 'AED 40', note: 'per player'),
///   action: DabblerCardEventListing.joinButton(label: 'Join game', onPressed: join),
///   onTap: open,
/// )
/// ```
///
/// ## Anatomy
///
/// | Part | Source | Here |
/// |---|---|---|
/// | title 17/22 600, verified tick 16 in success | `:212-218` | `.t-headline`, `tick-circle` bold in `success` |
/// | tag row, gap 6, wraps | `:220-224` | the [tags] slot, a [Wrap] |
/// | day (12, brand) over time (20/26 bold), at the end | `:227-230` | [dayLabel] (`.t-caption-1` semibold) and [timeLabel] ([DabblerType.figureLarge]) |
/// | place line: pin, venue, dot-separated distance and duration | `:234-243` | [meta] on a [DabblerMetaLine] |
/// | progress, price, join | `:245-262` | [DabblerCardEventListing.compose] |
/// | social counts at the end of the action row | `:263-275` | the [trailing] slot |
///
/// The shell — surface, border, press, focus — is [DabblerCard]'s, on the
/// white variant at the listing corner and padding
/// ([DabblerCardEventListing.cardRadius], 18, and
/// [DabblerCardEventListing.cardPadding]). Tags are [DabblerListingTag]s.
///
/// ## The action row
///
/// `:256-266`: the Join button is `flex: 1` (basis 0) and the social counts
/// `flex-grow: 1` at their own width, so the button takes half of what the
/// counts leave. With no [trailing] the button fills the row.
///
/// ## RTL
///
/// Everything is directional: the day and time move to the inline end's
/// mirror (the left under Arabic), the title and tags start at the right.
///
/// ## Accessibility
///
/// With [onTap] the whole card is one button named [semanticLabel] or the
/// title and time joined. [action] and [trailing] keep their own semantics.
class DabblerCardGame extends StatelessWidget {
  /// A game card for [title].
  const DabblerCardGame({
    super.key,
    required this.title,
    this.verified = false,
    this.verifiedLabel,
    this.tags = const <Widget>[],
    this.dayLabel,
    this.timeLabel,
    this.meta = const <String>[],
    this.progress,
    this.price,
    this.action,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.semanticLabel,
    this.accent,
    this.metrics = DabblerFeedMetrics.touch,
  });

  /// [DabblerFeedMetrics.drawn] parts the title from its tags by the frame's
  /// 7 and the day from the time by its 1 (Games history, KAN-1119).
  final DabblerFeedMetrics metrics;

  bool get _drawn => metrics == DabblerFeedMetrics.drawn;

  /// The game's title. Two lines, then an ellipsis.
  final String title;

  /// Draws the verified-host tick after the title.
  final bool verified;

  /// The tick's accessible name — `Verified host`.
  final String? verifiedLabel;

  /// Tag chips under the title — sport, format, skill. Wraps.
  final List<Widget> tags;

  /// The day — `Today`, at the end, in the brand ink.
  final String? dayLabel;

  /// The start time — `7:30 PM`, large and bold, under [dayLabel].
  final String? timeLabel;

  /// The place line's entries — venue, distance, duration — joined by dots.
  final List<String> meta;

  /// The player-progress block ([DabblerCardEventPlayers]).
  final Widget? progress;

  /// The price block ([DabblerCardEventPrice]).
  final Widget? price;

  /// The join action ([DabblerCardEventListing.joinButton]).
  final Widget? action;

  /// What sits beside [action] at the end — social counts. Null leaves the
  /// action full width; with no [action] the counts stand at the start.
  final Widget? trailing;

  /// Makes the whole card tappable.
  final VoidCallback? onTap;

  /// Whether a tappable card currently accepts input.
  final bool enabled;

  /// Tints the card by sport: the card fill takes [DabblerSportAccent.base]
  /// at [DabblerSportAccent.surfaceAlpha] over the card's own fill — the recipe
  /// the persona and sport cards use (`Auth and Onboarding.dc.html:1999-2016`).
  /// A derivation, not a frame: no Listings frame tints a card by sport.
  /// Null keeps the plain card. Additive.
  final DabblerSportAccent? accent;

  /// The accessible label of a tappable card.
  final String? semanticLabel;

  /// The place line's pin size — `size="14"` (`Listings.dc.html:234`).
  static const double pinSize = 14;

  /// The title's line cap.
  static const int titleMaxLines = 2;

  Widget _titleRow(BuildContext context, DabblerColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing:
          DabblerSpacing.space2 + (_drawn ? DabblerSizing.borderDefault : 0),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: DabblerSpacing.space2,
          children: <Widget>[
            Flexible(
              // KAN-1102: the title reads in its own direction.
              child: DabblerContentDirection(
                text: title,
                align: false,
                child: DabblerText(
                  title,
                  style: DabblerType.headline,
                  weight: DabblerTextWeight.semibold,
                  maxLines: titleMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (verified)
              Semantics(
                label: verifiedLabel,
                child: DabblerIcon(
                  'tick-circle',
                  weight: DabblerIconWeight.bold,
                  size: DabblerSizing.iconInline,
                  color: colors.success.base,
                ),
              ),
          ],
        ),
        if (tags.isNotEmpty)
          Wrap(
            spacing: DabblerSpacing.space2,
            runSpacing: DabblerSpacing.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: tags,
          ),
      ],
    );
  }

  Widget? _when() {
    if (dayLabel == null && timeLabel == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      spacing: _drawn ? DabblerSizing.borderDefault : 0,
      children: <Widget>[
        if (dayLabel != null)
          DabblerText(
            dayLabel!,
            style: DabblerType.caption1,
            weight: DabblerTextWeight.semibold,
            tone: DabblerTextTone.brand,
            maxLines: 1,
          ),
        if (timeLabel != null)
          DabblerText(timeLabel!, style: DabblerType.figureLarge, maxLines: 1),
      ],
    );
  }

  Widget? _place() {
    if (meta.isEmpty) return null;
    return DabblerMetaLine(items: meta);
  }

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final Widget? when = _when();
    final Widget? place = _place();
    final Widget? actionRow = action == null
        // A past game has nothing to join: the counts stand alone at the
        // start (Games history, KAN-1117).
        ? trailing == null
              ? null
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: trailing,
                )
        : trailing == null
        ? action
        : DabblerListingActionRow(action: action!, trailing: trailing!);
    final Widget? lower = DabblerCardEventListing.compose(
      progress: progress,
      price: price,
      action: actionRow,
    );
    return DabblerCard(
      // `background: var(--surface-card)` with the card hairline
      // (`Listings.dc.html:524`) — the white variant, not the tonal one.
      variant: DabblerCardVariant.white,
      radius: DabblerCardEventListing.cardRadius,
      padding: DabblerCardEventListing.cardPadding,
      fill: accent?.surfaceOver(
        DabblerCard.fillOf(colors, DabblerCardVariant.white),
      ),
      onTap: onTap,
      enabled: enabled,
      semanticLabel: semanticLabel ?? <String>[title, ?timeLabel].join(', '),
      // Beside a taller card, the counts, price and button stay at the bottom.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: DabblerCardEventListing.sectionGap,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DabblerCardEventListing.sectionGap,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DabblerSpacing.space4,
                children: <Widget>[
                  Expanded(child: _titleRow(context, colors)),
                  ?when,
                ],
              ),
              ?place,
            ],
          ),
          ?lower,
        ],
      ),
    );
  }
}
