<!--
Component page, D-033 ten-part template.

Group    : Navigation
Sources  : lib/src/layout/page_layout.dart, app_frame.dart, card_grid.dart,
           detail_page.dart, action_card.dart,
           window_size.dart, lib/src/controls/rail_arrows.dart (dartdoc)
           lib/src/layout/page_layout_gallery.dart (specimens)
           dabbler-docs/dabbler-code/WEB-LAYOUT.md (2026-12-29)
-->

# PageLayout
### `DabblerPageLayout`

PageLayout places a page's parts for the window it is in, from the page's type alone.

Every page names one of eight types and sets no width itself.

## Specimen

The eight types in a wide window — see `page_layout_gallery.dart`.

@specimen page-layout

A list of cards at the three window sizes.

@specimen page-layout/sizes

A details page's action card.

@specimen page-layout/action-card

A row that scrolls sideways gets arrows on a medium or wide window.

@specimen page-layout/rail-arrows

## Using it

**Name the type.** `DabblerPageLayout(type: DabblerPageType.details, …)` is a whole page with its bars; `DabblerPageLayout.bare` is the content alone, for a page that is already one, such as a `DabblerListingPage`.

**Pass the second pane as `side`.** It is drawn on a wide window only. Null hides it and the column stays centred. Leave a part out of the column while the pane shows it by asking `DabblerPageLayout.showsSide`.

**A details page is `DabblerDetailPage`.** It is of type details already: one column of 640 with its bar on a medium window, and on a wide one the same bar in a card beside the column. Pass the card's time and place as `cardFacts`, and `loading` on its placeholder so the column does not move when the content arrives. A bar of your own asks `DabblerActionCardScope.holds` and draws a `DabblerActionCardBody` there.

**Frame a page pushed over the main one with `DabblerAppFrame(pushed: true)`.** The navigation stands still over the one beneath while the page moves beside it.

**Use `DabblerPageLayout.listAndDetail` for a list and its open item.** With nothing open the list shows alone under wide, and the empty answer stands beside it on wide.

**Put cards in rows with `DabblerCardGridBuilder` and `DabblerCardGrid.rows`.** They give one, two or three cards a row, and fewer where a card would be too narrow.

**Wrap a row that scrolls sideways in `DabblerRailArrows`.** Tabs, filter rails, chip rails and tip rails already are.

**Ask `DabblerWindowSize.of(context)` for the size.** It is the only place the breakpoints are stated, and it follows the window's width, never the device.

## Axes

### Type
Feed, cards, details, form, list and detail, profile, reading or focus.

### Size
Phone, medium or wide. A low window stays on the phone layout.

## Direction

The frame, the panes and the arrows follow the reading direction: in Arabic the navigation stands on the right and a feed's side panel on the left.

## Tokens used

Ground: `bgPrimary`. Between the panes: `space8`. Arrow: `surfaceCard` with a `borderDefault` line, `surfaceSunken` under the pointer.

## Change log

- KAN-1127 — adds the window sizes, the frame, the page types, the card rows and the rail arrows for Web layout 1.

- KAN-1129 — details pages take their type: the action card on a wide window; the frame of a pushed page.

## Source

`lib/src/layout/page_layout.dart`, `lib/src/layout/app_frame.dart`, `lib/src/layout/card_grid.dart`, `lib/src/layout/window_size.dart`, `lib/src/controls/rail_arrows.dart`
