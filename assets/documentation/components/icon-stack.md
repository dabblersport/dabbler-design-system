<!--
Component page, D-033 ten-part template.

Group    : Content containers
Sources  : lib/src/surfaces/icon_stack.dart (class dartdoc)
           lib/src/cards/listing_answer_gallery.dart (specimen)
           design: Listings.dc.html, Play · empty_*
-->

# IconStack
### `DabblerIconStack`

IconStack is a short row of overlapping circles with one small picture in each.

It heads a listing tab that covers every sport, where no single photograph would be right.

## Specimen

Five sport pictures — see `listing_answer_gallery.dart`.

@specimen icon-stack

## Using it

**Pass pictures that fill their box.** Each child is laid out at 24 square.

**Leave `semanticLabel` out when the title beside it says the same thing.** The row is decoration
then, and stays silent.

**Use an avatar group for people.** This one has no count and no initials.

## Axes

### Children
Any number, the first at the inline start and each over the one before it. The row mirrors in
right-to-left text; the pictures do not.

## Tokens used

Circle: 40 inside a `borderDefault` outline, `surfaceCard` fill, `borderDefault` colour. Overlap: 8.
Picture: `iconMd`.

## Change log

- KAN-1103 — adds this component, from the Listings empty tabs.

## Source

`lib/src/surfaces/icon_stack.dart`
