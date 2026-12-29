<!--
Component page, D-033 ten-part template.

Group    : Navigation
Sources  : lib/src/navigation/side_navigation.dart (class dartdoc)
           lib/src/navigation/side_navigation_gallery.dart (specimen
           "SideNavigation — the rail and the menu")
           dabbler-docs/dabbler-code/WEB-LAYOUT.md section 2 (2026-12-29)
-->

# SideNavigation
### `DabblerSideNavigation`

SideNavigation is the main navigation on a window wider than a phone: the bottom bar's destinations and create action, standing at the side of the page.

It is a rail of icons on a medium window and a menu of icons and names on a wide one.

## Specimen

The rail and the menu, with an unread dot on Play — see `side_navigation_gallery.dart`.

@specimen side-navigation

## Using it

**Give it the bottom bar's own lists.** Build the items and the create entries once and pass the same lists to both, so the order, the unread marks and the persona rules cannot differ between sizes.

**Let the frame place it.** `DabblerAppFrame` draws it on a medium and a wide window and leaves it out on a phone; pass `extended` from `DabblerWindowSize.of(context).isWide`.

**Hold the menu's open state yourself.** `menuOpen` and `onAction` are the bar's, so an open menu stays open when the window is resized. A press outside, or Esc, asks to close it.

**Keyboard.** Tab reaches the create action and every destination, Up and Down walk the destinations, Enter or Space opens one. The open create menu takes the focus and gives it back when it closes.

## Axes

### Width
Rail (default for a medium window) or menu (`extended`).

### Menu
Closed, or open beside the create action.

## Direction

It stands at the inline start of the page, so in Arabic it is on the right, and its create menu opens towards the page.

## Tokens used

Panel fill: `brandPrimary`. Chip: `surfaceCard` with a `brandPrimary` glyph and name. Other destinations: `borderDefault`. Create action: `brandPrimary` with `onBrand`, `brandPrimaryHover` under the pointer, and the Fab shadow. Edge: a `borderDefault` line. Label: `subheadline`, medium.

## Change log

- KAN-1127 — adds this component for Web layout 1.

## Source

`lib/src/navigation/side_navigation.dart`, `lib/src/navigation/create_menu.dart`
