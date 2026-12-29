<!--
Component page, D-033 ten-part template.

Group    : Content containers
Sources  : lib/src/cards/photo_hero.dart (class dartdoc)
           lib/src/cards/listing_answer_gallery.dart (specimen)
           design: Listings.dc.html, Play · empty_*
-->

# PhotoHero
### `DabblerPhotoHero`

PhotoHero is one rounded photograph that carries a badge and a display title.

It opens a sport's empty listing tab. The picture and the words are one card, and nothing in it can
be tapped.

## Specimen

With a badge and without one — see `listing_answer_gallery.dart`.

@specimen photo-hero

## Using it

**Draw the photograph with `BoxFit.cover` at `DabblerPhotoHero.photoAlignment`.** That is the frame's
own `object-position`, so the subject sits where the design puts it.

**Pass the sport's ground colour.** It shows while the photograph loads, and the shade over it keeps
the white title readable before the picture arrives.

**Keep the title short.** The card is 190 tall at least and grows for a longer title or a larger text
scale, so nothing is cut, but the picture is what the space is for.

## Axes

### Badge
A label with an optional linear glyph, or none.

### Photo
The caller's widget, or none, which leaves the ground.

## Tokens used

Radius: `xl`. Shade: `DabblerProvisionalDark.artworkShade`, strongest at the bottom edge and gone
above the middle. Badge: `bgPrimary` with `textPrimary`, `caption1` at 600. Title: `displayPhoto` in
`DabblerPalette.paper`.

## Change log

- KAN-1103 — adds this component, from the Listings empty tabs.
- KAN-1127 — keeps its shape when it is wider than a phone.

## Source

`lib/src/cards/photo_hero.dart`
