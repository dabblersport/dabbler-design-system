<!--
Component page, D-033 ten-part template.

Group    : Content containers
Sources  : lib/src/cards/tip_rail.dart (class dartdoc)
           lib/src/cards/listing_answer_gallery.dart (specimen)
           design: Listings.dc.html, Play · empty_*
-->

# TipRail
### `DabblerTipRail`

TipRail is a swipeable row of short tips with its page dots.

The cards are all as tall as the tallest one, and that height comes from the text, so a tip is never
cut.

## Specimen

Three tips of different lengths — see `listing_answer_gallery.dart`.

@specimen tip-rail

## Using it

**Give it the full screen width, not a padded column.** The rail runs from edge to edge and `gutter`
places the first card; inside a padded column the next card would be clipped early.

**Pass a localised `dotLabelBuilder`.** The default reads "Page N of M" in English.

**Don't put an action in a tip.** The cards are for reading; the screen's button goes under the dots.

## Axes

### Tips
Any number. Each has a glyph, a title and a text.

### Gutter
The screen margin at both ends, `space6` by default.

## Tokens used

Card: `DabblerCard` at `white`, radius `xl`. Tile: 40 square, radius `md`, the brand at 10%, a bold
brand glyph. Title: `itemTitle` in `textPrimary`. Text: `footnoteCopy` in `textSecondary`. Dots:
`DabblerPageDots` with an 18 wide current dot, `space4` under the cards.

## Change log

- KAN-1103 — adds this component, from the Listings empty tabs.

## Source

`lib/src/cards/tip_rail.dart`
