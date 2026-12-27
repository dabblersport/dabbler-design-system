<!--
Component page, D-033 ten-part template.

Group    : Content containers
Sources  : lib/src/cards/sport_tracker.dart (class dartdoc)
           lib/src/cards/sport_tracker_gallery.dart (specimen)
           design: Sport Profile v2.dc.html
-->

# SportTracker
### `DabblerSportTitle` · `DabblerTierPill` · `DabblerMinutesPlayedCard` · `DabblerEfficiencyCard` · `DabblerGameStatsCard` · `DabblerCompletedMatchesCard` · `DabblerMatchCard`

The cards of the sport profile tracker, from the sport's title down to one recent match.

Each card draws a figure the caller already has, and works nothing out itself.

## Specimen

The Sport Profile v2 frame, card by card — see `sport_tracker_gallery.dart`.

@specimen sport-tracker

## Using it

**Leave out what you do not know.** A card with no real figure behind it is not drawn; it never shows a
zero in place of an unknown.

**Pass `away: null` on a match whose sides are unknown.** The card then shows every player in one group,
without "VS", instead of guessing who played whom.

**Stretch `DabblerEfficiencyCard`.** Its meter fills the height it is given, so put it in a row that
stretches to the minutes card.

## Tokens used

Cards: `DabblerCard` at `white`, radius `xl`, padding `space5` with the hairline outside. Figures:
`displayStat`, `displayStatHero` and `displayStatMid`. Labels: `caption1`, `footnote` and `smallTight`.
The filled meter and ring use `brandPrimary` over `bgTertiary`. Outcomes use the status pairs.

## Change log

- KAN-1113 — adds these cards and `DabblerTabsLabelFit.scroll`, from Sport Profile v2.

## Source

`lib/src/cards/sport_tracker.dart`
