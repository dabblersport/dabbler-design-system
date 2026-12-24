<!--
Component page, D-033 ten-part template.

Group    : Structure
Sources  : lib/src/creation/*.dart (class dartdocs)
           lib/src/creation/creation_gallery.dart (specimen
           "CreationFlowPage — the dark class and course creation steps")
           design: Creation.dc.html, class flow 2-7 (EN and AR) and step 0
-->

# CreationFlowPage
### `DabblerCreationFlowPage`

CreationFlowPage is the dark screen of the class and course creation flow, with the parts its steps are built from.

Every step of the flow draws the same header, body and footer at fixed positions on a dark page, so the page owns them and a step only supplies its label, title, body and button.

## Specimen

Step 0's sport carousel and the Type, Place, Schedule, Spots and price, Name and Review steps, each in a 393x852 frame — see `creation_gallery.dart`.

@specimen creation-flow

## Using it

**Give every step its progress, label and title.** `stepCount` is 7 for the class flow; `stepIndex` fills the segments up to and including it.

**Use the close button on step 0 only.** Later steps use the back arrow, which mirrors in RTL.

**Disable Continue by leaving `onContinue` null.** Give `disabledReason`; it replaces the "Next" hint while the button is disabled.

**Build the body from the creation parts.** `DabblerImageChoiceCard`, `DabblerArtworkHeroCard`, `DabblerDateStrip`, `DabblerPillChoices`, `DabblerWeekdayCircles`, `DabblerCountStepper` in a `DabblerCreationSettingsCard`, `DabblerCreationRadioCard`, `DabblerPriceEntryCard`, `DabblerNameEntryCard`, `DabblerCreationTextArea`, `DabblerAddChip`, `DabblerSuggestionRow`, `DabblerReviewCard`, `DabblerVenuePickCard` and `DabblerSportCarousel`, each under a `DabblerCreationSection` label where the frame draws one.

**Pass the artwork's frame placement.** The frames place each artwork by hand; `DabblerArtworkPlacement.offset` takes the frame's left, top and width for the reading direction.

## Axes

### Layout
Header 10 under the 50 status bar, 20 from the sides; body 86 under the header's top with `8/20/12` padding and a 16 gap; footer 84 tall above the 34 home indicator.

### Colour
Dark only. The body renders under the dark colours of the section theme, the footer under its light colours, as the frames do.

### Direction
The header row and body follow the reading direction; the back arrow mirrors and the close glyph does not.

## Tokens used

Display roles `displayFlowTitle` (29/35), `displayChoice` (46/55), `displayChoiceSmall` (23/28), `displaySummary` (25/30), `displayHeroTitle` (26/31), `displayPrice` (42/50), `displayPriceSmall` (28/34), `displayNameField` (23/30), `displaySport` (60/60), and `displaySection` (26/32) for the steppers. Sans steps `footnote`, `captionNotif`, `smallTight`, `copy`, `copyRelaxed`, `tag`, `body` and `caption1` at the frames' weights. Colour: the theme's `p-600` and `p-300` brand pair, paper white at fixed opacities, the dark `surfaceCard`, `borderDefault` and `textPrimary`, and the provisional `artworkShade`. Radii `lg`, `xl`, `xxl`, `pill`.

## Change log

- KAN-1093 — adds this component and its parts; adds `activeColor` and `trackColor` to `DabblerStepProgress` (null keeps the brand and `bgTertiary` defaults).

## Source

`lib/src/creation/`
