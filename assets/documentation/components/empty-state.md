<!--
Component page, D-033 ten-part template.

Group    : Status and feedback
Sources  : lib/src/cards/empty_state.dart:1-70 (DabblerEmptyStateSize in
           full, class dartdoc through the "which shell each size composes"
           section — composition rules, the no-illustration constraint and
           its reasoning)
           lib/src/cards/cards_gallery.dart:42 (specimen title: "EmptyState
           — inline and page")
           DECISIONS.md — grepped "EmptyState": no D-numbered ruling on this
           component's own behaviour (one incidental mention inside D-013,
           listing EmptyState among components that correctly reach title3
           through the shared class).
-->

# EmptyState
### `DabblerEmptyState`

EmptyState is the "nothing here yet" state for a section, a list, or a whole screen — the only one
this system has.

There's no illustration slot, deliberately. The design source has one and it isn't ported at
all — not as a widget slot, not as an asset hook — because an escape hatch would make "no elaborate
hero illustration" an advisory constraint rather than a real one, and the first screen to use it
would be exactly the illustration this component exists to refuse. What remains is an icon inside
the card shell, which is the whole of its visual vocabulary on purpose.

## Specimen

@specimen empty-state/listing

Both sizes — see `cards_gallery.dart`'s *EmptyState* section.

@specimen empty-state

A filtered list with nothing in it, with two buttons and with one.

@specimen empty-state/filtered

## Using it

**This is the only empty state in the system — never build a screen-specific one.** A screen that
needs to say "nothing here yet" composes this component; inventing a bespoke empty-state layout
for one screen is exactly the drift this component exists to prevent.

**Give at most one action.** Two actions means the screen is really presenting a decision, not an
empty state — if a caller finds itself wanting a second button here, that's a sign the screen needs
a different component, not a second action slot on this one.

**The one exception is `DabblerEmptyState.filtered`.** When filters hid everything, the Listings
frame puts Clear filters and the create button side by side in the card. The two share the row
equally; one button alone fills it; when two labels cannot fit beside each other they stack.

**Don't reach past the icon well for anything more elaborate.** There's no illustration prop and no
asset slot to work around that — an icon inside the card shell is the entire visual language this
component is allowed, and that's an intentional constraint, not an unfinished feature.

**`plain` is the bare form.** It draws a 42px glyph, the title and the copy straight on the page with no frame and no icon well — the empty replies area of a post.

**Use `listing` for an empty listing (games, meetups, venues).** It is the Listings frame's own
answer — the listing card shell with a brand well and a display title — and the screen places it
60 below its chrome.

**Use `page` for a whole empty screen, `inline` for an empty section or list.** `page` drops the
card frame entirely and centres in the viewport; `inline` keeps the bordered card shell so it reads
as one empty section among others rather than taking over the screen.

## Axes

### Size
`inline` (bordered card shell, 45×45 icon well — the default, for a section or list), `page`
(no frame, centred in the viewport, for a whole empty screen).

### Action
Zero or one; one or two on `DabblerEmptyState.filtered`.

### Tone
`neutral` (the default) or `error`, which only `DabblerEmptyState.error` sets: the well takes the
status error `surface` fill and hairline and `strong` ink, and an optional `onRetry` draws one
secondary `Button` (label `retryLabel`, default "Try again"). It defaults to `page`. Use it where
the region did not load — "no results" and "the request failed" must not look alike. No design
frame exists for it; the design files carry only an error `Banner`.

@figure 45 lib/src/cards/empty_state.dart#wellSide


## Tokens used

`inline` composes `Card` at the `white` variant. `page` composes no card at all — transparent
background, no border, no radius, matching the source exactly.

## Change log

- KAN-1103 — adds `DabblerEmptyState.filtered`: the listing shell at 28/22 padding and gap 14, a 56 sunken well with a 28 bold glyph, the title at 20/25, copy 14/19, and one or two buttons in a row.
- Listings fidelity pass — adds the `listing` size: the listing card shell at 18, 36/24 padding, gap 15, a 60 brand-tinted well with a 30 bold glyph, the title at `title3`, copy 14/21 capped at 250.

## Source

`lib/src/cards/empty_state.dart`
