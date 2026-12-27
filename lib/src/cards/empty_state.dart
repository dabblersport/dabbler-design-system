import 'package:flutter/widgets.dart';

import '../controls/button.dart';
import '../foundations/icon.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'card.dart';
import 'card_event_listing.dart';
import 'empty_state_actions.dart';

/// The two shapes an empty state takes.
///
/// Transcribed from `components/cards/EmptyState.prompt.md` → *Variants*.
enum DabblerEmptyStateSize {
  /// The bordered card that sits inside a section — `--surface-card`, 1px
  /// `--outline-card`, `--radius-lg`, 30/12 padding, 45×45 icon well. The
  /// source's default.
  inline,

  /// The same content centred in the viewport with 36px of vertical padding,
  /// no frame, `min-height: 60dvh`, title at `.t-title-3` and copy capped at
  /// 320px. For a whole empty screen.
  page,

  /// No frame and no icon well: a bare 42px glyph in the subtle ink over the
  /// title and copy, centred, with 48/36 padding. The empty replies area of
  /// `Post.dc.html` (lines 82-87), where the state sits straight on the page.
  plain,

  /// A listing's empty answer (`Listings.dc.html:192-203, 505-516,
  /// 737-748`): the listing card shell (`--surface-card`, 1px
  /// `--outline-card`, `--radius-xl`), `36 24` padding and `gap: 15`; a 60²
  /// brand-tinted well (brand 10% fill, brand 28% hairline, `--radius-lg`)
  /// holding a 30px bold brand glyph; the title at `.t-title-3` in the display
  /// face; the copy at 14/21 capped at 250, 6 under the title. The screen
  /// places it — the frame sets it 60 below the chrome.
  listing,
}

/// The tone of an empty state's icon well.
enum DabblerEmptyStateTone {
  /// The neutral well — `--surface-page` fill, `--faint` hairline, `--subtle`
  /// ink. The default, and the only tone before KAN-412.
  neutral,

  /// The error well — [DabblerColors.error] `surface` fill and hairline,
  /// `strong` ink. Set by [DabblerEmptyState.error]; the region did not load,
  /// which must not look like "nothing here" (bound 1 of the class doc).
  error,
}

/// EmptyState — the "nothing here yet" state for a section, a list, or a whole
/// screen.
///
/// Transcribed from `components/cards/EmptyState.jsx`, `EmptyState.d.ts` and
/// `EmptyState.prompt.md`, and checked against the specimen at
/// `components/cards/cards.card.html:100` (unverified: file not mirrored).
///
/// ```dart
/// DabblerEmptyState(
///   icon: 'game',
///   title: 'no games near you',
///   text: 'widen the distance filter or create your own.',
/// )
/// ```
///
/// From `EmptyState.prompt.md` → *Composition rules*: *"This is the **only**
/// empty state… Do not build a screen-specific empty state."* and *"One action
/// at most. Two actions means the screen is really a decision."* — hence the
/// single [action]. The one exception is drawn by the frames:
/// [DabblerEmptyState.filtered] puts a create button beside Clear filters.
///
/// ## When NOT to use it — the third outcome, `D-040`
///
/// An empty region has **three** outcomes, and this component covers two of
/// them. The third is to draw nothing at all.
///
/// | The empty region is… | Outcome |
/// |---|---|
/// | the answer to what the user came for | [DabblerEmptyStateSize.page] |
/// | a subordinate section holding the **only** way to create the first item | [DabblerEmptyStateSize.inline] |
/// | a subordinate section offering no affordance the user cannot reach elsewhere | **omitted entirely, heading and all** |
///
/// The one-line test: **is this empty region the answer to what the user came
/// for?** If it is not, and it offers nothing the user cannot get to another
/// way, the section does not appear — an empty card that only says "nothing
/// here" is chrome charging rent on a screen.
///
/// **Two bounds, or this reads as licence to hide things.**
///
/// 1. **Never omit where absence is ambiguous with failure.** "No results" and
///    "the request did not load" must not look alike. A region that might be
///    empty *because something broke* belongs to the *Telling the user
///    something happened* pattern, not to this one.
/// 2. **Never omit the only path to the first item.** If the section holds the
///    sole affordance for creating the thing, omitting it strands the user
///    with no way in. That case is exactly what
///    [DabblerEmptyStateSize.inline] exists for.
///
/// This section is here because a component documenting two sizes and no
/// "when not to use" will keep reproducing the question it just answered.
///
/// ## AC1: there is no illustration, and that is the feature
///
/// KAN-242's only acceptance criterion is a **constraint**: *"No elaborate hero
/// illustration (cpo §5.2 "What the App Avoids") — composes DS-300's Icon
/// inside DS-800/DS-500 only."*
///
/// The design source has an `illustration` prop. `EmptyState.jsx:34` swaps the
/// icon well for artwork from `assets/illustrations/*` (`court.svg`,
/// `crowd.svg`, `racket.svg`, `whistle.svg`) at 120px inline and 180px on a
/// page. **It is not ported, and no equivalent is offered** — not as a
/// `Widget? illustration`, not as an asset hook, not as a slot a caller could
/// fill. An escape hatch would make the ticket's constraint advisory, and the
/// first screen to use it would be the elaborate hero the criterion forbids.
///
/// What remains is the icon well: [DabblerIcon] (DS-300) inside the
/// [DabblerCard] shell (DS-800). That is the whole of the visual vocabulary
/// here, deliberately.
///
/// ## Which shell each size composes
///
/// [DabblerEmptyStateSize.inline] is a [DabblerCard] on
/// [DabblerCardVariant.white] — the source's `--surface-card` fill with a 1px
/// `--outline-card` hairline, which is that variant precisely, and DS-800's own
/// doc names `EmptyState (size: 'inline')` as the shell's user.
///
/// [DabblerEmptyStateSize.page] composes **no card**, because the source gives
/// it none: `background: transparent`, `border: none`, `borderRadius: 0`. A
/// [DabblerCard] rendered invisible would be chrome pretending not to be
/// chrome. The content is identical; only the frame differs.
///
/// ## The radius, for once, needs no correction
///
/// `--radius-lg` is written as a token here rather than as a Figma literal, so
/// [DabblerCard.defaultRadius] is already the right answer and nothing is
/// overridden.
class DabblerEmptyState extends StatelessWidget {
  /// An empty state.
  const DabblerEmptyState({
    super.key,
    this.icon,
    this.iconWidget,
    this.title,
    this.text,
    this.size = DabblerEmptyStateSize.inline,
    this.action,
    this.plainWell = false,
    this.iconSize,
    this.iconColor,
    this.radius,
    this.feed = false,
    this.snugAction = false,
  }) : tone = DabblerEmptyStateTone.neutral,
       actions = null,
       onRetry = null,
       retryLabel = null;

  /// The filters hide everything (`Listings.dc.html`, `Play · empty_filter`,
  /// KAN-1103): the listing card at `28 22` padding and `gap:14`, a 56 well in
  /// `--surface-sunken` (`--radius-lg`, no hairline) with a 28 bold
  /// `--ink-soft` glyph, the title 20/25, the copy 14/19 in `--muted`, and
  /// one or two [actions] side by side at the card's width
  /// ([DabblerEmptyStateActions]).
  ///
  /// The one empty state with two buttons: undoing the filters and creating
  /// something are both direct answers to it. The title, the copy and each
  /// button are separate semantics nodes.
  const DabblerEmptyState.filtered({
    super.key,
    this.icon = 'filter-remove',
    required String this.title,
    this.text,
    required List<DabblerEmptyStateAction> this.actions,
  }) : tone = DabblerEmptyStateTone.neutral,
       size = DabblerEmptyStateSize.listing,
       iconWidget = null,
       action = null,
       plainWell = false,
       iconColor = null,
       radius = null,
       feed = false,
       snugAction = false,
       iconSize = null,
       onRetry = null,
       retryLabel = null;

  /// The error page — "the request did not load", KAN-412 item 5.
  ///
  /// An error-toned well ([DabblerEmptyStateTone.error]: the status error
  /// `surface` and `strong` roles), [title], [text] and, when [onRetry] is
  /// given, one secondary [DabblerButton] labelled [retryLabel]. Defaults to
  /// [DabblerEmptyStateSize.page] and the `danger` glyph.
  ///
  /// **No design frame exists for this.** The design files carry an error
  /// `Banner` (`Auth and Onboarding.dc.html:447,484`) and no error EmptyState;
  /// this variant reuses the neutral layout and swaps only the well's roles.
  const DabblerEmptyState.error({
    super.key,
    this.icon = 'danger',
    required String this.title,
    this.text,
    this.size = DabblerEmptyStateSize.page,
    this.onRetry,
    this.retryLabel = 'Try again',
  }) : tone = DabblerEmptyStateTone.error,
       actions = null,
       iconWidget = null,
       action = null,
       plainWell = false,
       iconColor = null,
       radius = null,
       feed = false,
       snugAction = false,
       iconSize = null;

  /// The Classes empty answer (`Classes & Courses.dc.html` 1C) on
  /// [DabblerEmptyStateSize.listing]: the well has no hairline, and the copy
  /// is `14/19` in `--muted` ([DabblerType.smallTight],
  /// [DabblerColors.textTertiary]) at the card's full measure, so it holds
  /// one line. Default false: the Listings answer.
  final bool plainWell;

  /// The glyph's size in the 45 well; null is [DabblerSizing.iconMd]. The
  /// Profiles sections draw it at [sectionGlyph].
  final double? iconSize;

  /// The glyph's colour in place of the muted ink (KAN-1113). A glyph only:
  /// it never paints the copy. An error glyph keeps the error colour.
  final Color? iconColor;

  /// The [DabblerEmptyStateSize.inline] card's corner in place of the card's
  /// own; the Profiles frame draws `--radius-lg` (KAN-1113).
  final double? radius;

  /// The Profiles frames' empty feed tab: [DabblerEmptyStateSize.plain] with
  /// `padding:60px 36px`, 9 between the parts and the 14/19 muted copy.
  final bool feed;

  /// Sets [action] at the column's own [gap], without the extra [actionGap]:
  /// the new Partner card of `Profiles.dc.html` (KAN-1115), whose action is
  /// the row of its two starts, Create class and Add venue.
  final bool snugAction;

  /// The empty feed tab's block padding, `60px`.
  static const double feedPaddingBlock = DabblerSpacing.space9 * 2;

  /// The Profiles section well's glyph — `size="21"` (`Profiles.dc.html:280`).
  static const double sectionGlyph = 21;

  /// The kebab-case Iconsax name shown in the 45×45 well — see
  /// [DabblerIconRegistry] for the vocabulary. Null, with [iconWidget] also
  /// null, drops the well.
  final String? icon;

  /// A pre-built mark for the well, for the rare caller that has one. Wins over
  /// [icon].
  ///
  /// This is **not** the illustration hatch: it is rendered inside the same
  /// 45×45 well, clipped to it, and tinted by the well's [IconTheme]. See the
  /// class doc's AC1 note.
  final Widget? iconWidget;

  /// The heading — *"no games near you"*. `EmptyState.prompt.md` →
  /// *Accessibility*: *"make the title a statement of fact… rather than an
  /// error."*
  final String? title;

  /// The body copy — *"widen the distance filter or create your own."*
  final String? text;

  /// Which shape to draw. Defaults to [DabblerEmptyStateSize.inline], the
  /// source's default.
  final DabblerEmptyStateSize size;

  /// The single optional action, usually a button. At most one — see the class
  /// doc.
  final Widget? action;

  /// The buttons of [DabblerEmptyState.filtered], one or two; null elsewhere.
  final List<DabblerEmptyStateAction>? actions;

  /// [DabblerEmptyState.filtered]'s `padding:28px 22px`, inside the hairline.
  static const EdgeInsets filteredPadding = EdgeInsets.symmetric(
    vertical: 28 + DabblerSizing.borderDefault,
    horizontal: 22 + DabblerSizing.borderDefault,
  );

  /// [DabblerEmptyState.filtered]'s `gap:14px`.
  static const double filteredGap = 14;

  /// [DabblerEmptyState.filtered]'s well, `56 × 56`.
  static const double filteredWellSide = 56;

  /// [DabblerEmptyState.filtered]'s glyph, `size="28"`, bold.
  static const double filteredGlyph = 28;

  /// The well's tone. [DabblerEmptyStateTone.neutral] except on
  /// [DabblerEmptyState.error].
  final DabblerEmptyStateTone tone;

  /// The retry handler on [DabblerEmptyState.error]. Null draws no button.
  final VoidCallback? onRetry;

  /// The retry button's label on [DabblerEmptyState.error].
  final String? retryLabel;

  /// The icon well's side — `width: 45, height: 45`.
  ///
  /// This is [DabblerSizing.touchTargetMin] by value, which is a coincidence
  /// worth stating rather than relying on: the well is decorative and takes no
  /// input, so it is written as its own constant and would not follow a change
  /// to the touch-target token.
  static const double wellSide = 45;

  /// The well's radius — `--radius-md` ([DabblerRadius.md], 9). A token in the
  /// source, so no deviation.
  static const double wellRadius = DabblerRadius.md;

  /// The vertical gap between well, title, copy and action — `gap: 12`
  /// ([DabblerSpacing.stackDefault]) at both sizes.
  static const double gap = DabblerSpacing.stackDefault;

  /// The extra space above [action] — `marginBlockStart: var(--space-2)` (6).
  static const double actionGap = DabblerSpacing.stackTight;

  /// `size: 'inline'` padding — `'30px 12px'`, i.e.
  /// [DabblerSpacing.space9] and [DabblerSpacing.space4].
  static const EdgeInsetsDirectional inlinePadding =
      EdgeInsetsDirectional.symmetric(
        // `boxSizing: 'border-box'`: the 30/12 sit inside the hairline, which
        // the card draws over its padding, so the padding grows by it.
        vertical: DabblerSpacing.space9 + DabblerSizing.borderDefault,
        horizontal: DabblerSpacing.space4 + DabblerSizing.borderDefault,
      );

  /// `size: 'page'` padding — `var(--space-10) var(--space-6)`, i.e. 36 and 18.
  static const EdgeInsetsDirectional pagePadding =
      EdgeInsetsDirectional.symmetric(
        vertical: DabblerSpacing.space10,
        horizontal: DabblerSpacing.space6,
      );

  /// `min-height: 60dvh` on the page size, as a fraction of the viewport.
  static const double pageMinHeightFraction = 0.60;

  /// `max-width: 320` on the page size's copy.
  ///
  /// **Off the base-3 grid, and transcribed anyway** — it is a measure, not a
  /// spacing step, and there is no token for one.
  static const double pageTextMaxWidth = 320;

  /// The title's style at [size].
  ///
  /// * `page` — `.t-title-3`, which the source names by class (`t-title-3`).
  /// * `inline` — `fontSize: 16, lineHeight: '21px', fontWeight: 600`, which is
  ///   `.t-body`'s metrics exactly at Semibold where the step carries 400. The
  ///   source's weight is applied on top of the step rather than a step being
  ///   invented — the precedent `lib/src/surfaces/badge.dart` set.
  static TextStyle titleStyleFor(
    DabblerEmptyStateSize size,
    TextDirection direction,
  ) => switch (size) {
    DabblerEmptyStateSize.page || DabblerEmptyStateSize.listing =>
      DabblerType.title3.resolveForDirection(direction),
    DabblerEmptyStateSize.inline || DabblerEmptyStateSize.plain =>
      DabblerType.body
          .resolveForDirection(direction)
          .copyWith(fontWeight: DabblerType.semibold),
  };

  /// [DabblerEmptyStateSize.listing]'s padding — `padding: 36px 24px` inside
  /// the card's 1px hairline.
  static const EdgeInsetsDirectional listingPadding =
      EdgeInsetsDirectional.symmetric(
        vertical: DabblerSpacing.space10 + DabblerSizing.borderDefault,
        horizontal: DabblerSpacing.space8 + DabblerSizing.borderDefault,
      );

  /// [DabblerEmptyStateSize.listing]'s gap — `gap: 15px`.
  static const double listingGap = DabblerSpacing.space5;

  /// [DabblerEmptyStateSize.listing]'s title-to-copy gap — `gap: 6px`.
  static const double listingTextGap = DabblerSpacing.space2;

  /// [DabblerEmptyStateSize.listing]'s well — `60 × 60`.
  static const double listingWellSide = DabblerSpacing.space9 * 2;

  /// [DabblerEmptyStateSize.listing]'s glyph — `size="30"`, bold.
  static const double listingGlyph = DabblerSizing.iconLg;

  /// The listing well's brand share in its fill — `10%`.
  static const double listingWellFillMix = 0.10;

  /// The listing well's brand share in its hairline — `28%`.
  static const double listingWellLineMix = 0.28;

  /// [DabblerEmptyStateSize.listing]'s copy measure — `max-width: 250px`.
  static const double listingTextMaxWidth = 250;

  /// The copy's style — `fontSize: 14, lineHeight: '19px'` at both sizes,
  /// which is [DabblerType.smallTight] (KAN-1100; the ramp had no 14 when this
  /// was first ported, and `.t-footnote` 13/18 stood in for it).
  static TextStyle textStyleFor(TextDirection direction) =>
      DabblerType.smallTight.resolveForDirection(direction);

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    if (actions != null) return _filtered(colors, direction);
    final Widget content = _content(context, colors, direction);

    return switch (size) {
      DabblerEmptyStateSize.plain => Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: feed ? feedPaddingBlock : DabblerSpacing.space11,
          horizontal: DabblerSpacing.space10,
        ),
        child: Center(child: content),
      ),
      DabblerEmptyStateSize.listing => DabblerCard(
        variant: DabblerCardVariant.white,
        radius: DabblerCardEventListing.cardRadius,
        padding: listingPadding,
        child: Center(child: content),
      ),
      DabblerEmptyStateSize.inline => DabblerCard(
        variant: DabblerCardVariant.white,
        radius: radius,
        padding: inlinePadding,
        child: content,
      ),
      DabblerEmptyStateSize.page => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height * pageMinHeightFraction,
        ),
        child: Padding(
          padding: pagePadding,
          child: Center(child: content),
        ),
      ),
    };
  }

  Widget _filtered(DabblerColors colors, TextDirection direction) =>
      DabblerCard(
        variant: DabblerCardVariant.white,
        radius: DabblerCardEventListing.cardRadius,
        padding: filteredPadding,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: filteredGap,
            children: <Widget>[
              Center(
                child: Container(
                  width: filteredWellSide,
                  height: filteredWellSide,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    borderRadius: DabblerRadius.lgAll,
                  ),
                  child: DabblerIcon(
                    icon!,
                    weight: DabblerIconWeight.bold,
                    size: filteredGlyph,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Text(
                title!,
                textAlign: TextAlign.center,
                style: DabblerType.title3
                    .resolveDrawn(direction)
                    .copyWith(color: colors.textPrimary),
              ),
              if (text != null)
                Text(
                  text!,
                  textAlign: TextAlign.center,
                  style: DabblerType.smallTight
                      .resolveDrawn(direction)
                      .copyWith(color: colors.textTertiary),
                ),
              DabblerEmptyStateActions(actions: actions!),
            ],
          ),
        ),
      );

  /// Well, title, copy and action — identical at both sizes bar the title step
  /// and the copy's measure.
  Widget _content(
    BuildContext context,
    DabblerColors colors,
    TextDirection direction,
  ) {
    final bool page = size == DabblerEmptyStateSize.page;
    final bool listing = size == DabblerEmptyStateSize.listing;
    final double step = listing
        ? listingGap
        : feed
        ? DabblerSpacing.space3
        : gap;
    final List<Widget> children = <Widget>[];

    void add(Widget child, {double? space}) {
      space ??= step;
      if (children.isNotEmpty) children.add(SizedBox(height: space));
      children.add(child);
    }

    if (size == DabblerEmptyStateSize.plain && icon != null) {
      add(
        DabblerIcon(icon!, size: 42, color: iconColor ?? colors.textTertiary),
      );
    } else if (icon != null || iconWidget != null) {
      add(_well(colors));
    }

    if (title != null) {
      add(
        Text(
          title!,
          textAlign: TextAlign.center,
          style:
              (listing
                      ? DabblerType.title3.resolveIn(context)
                      : titleStyleFor(size, direction))
                  .copyWith(color: colors.textPrimary),
        ),
      );
    }

    if (text != null) {
      final Widget copy = Text(
        text!,
        textAlign: TextAlign.center,
        // The listing copy is `14/21` — `.t-small-relaxed`. Inline and page
        // are `EmptyState.jsx`'s own copy, 14/19 in `--muted` (KAN-1100);
        // plain keeps the footnote in the secondary ink.
        style: listing && plainWell
            ? DabblerType.smallTight
                  .resolveIn(context)
                  .copyWith(color: colors.textTertiary)
            : listing
            ? DabblerType.smallRelaxed
                  .resolveIn(context)
                  .copyWith(color: colors.textSecondary)
            : size == DabblerEmptyStateSize.plain && !feed
            ? DabblerType.footnote
                  .resolveForDirection(direction)
                  .copyWith(color: colors.textSecondary)
            : textStyleFor(direction).copyWith(color: colors.textTertiary),
      );
      add(
        page || (listing && !plainWell)
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: listing ? listingTextMaxWidth : pageTextMaxWidth,
                ),
                child: copy,
              )
            : copy,
        space: listing && title != null ? listingTextGap : null,
      );
    }

    final Widget? act =
        action ??
        (onRetry == null
            ? null
            : DabblerButton(
                label: retryLabel ?? '',
                tone: DabblerButtonTone.secondary,
                onPressed: onRetry,
              ));
    if (act != null) {
      add(
        act,
        space: listing
            ? listingGap
            : snugAction
            ? gap
            : gap + actionGap,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }

  /// The 45×45 icon well: `--surface-page` fill, 1px `--faint` hairline,
  /// `--subtle` ink.
  ///
  /// Those three aliases resolve through `tokens/colors.css:112-121` to
  /// [DabblerColors.bgPrimary], [DabblerColors.bgTertiary] and
  /// [DabblerColors.textTertiary] respectively, which is why no literal
  /// appears here.
  ///
  /// On [DabblerEmptyStateTone.error] the three become
  /// [DabblerColors.error]'s `surface` (fill and hairline) and `strong` (ink).
  Widget _well(DabblerColors colors) {
    final bool error = tone == DabblerEmptyStateTone.error;
    if (size == DabblerEmptyStateSize.listing && !error) {
      // `Listings.dc.html:194`: brand 10% over white, a brand 28% hairline,
      // `--radius-lg`, the glyph bold in brand ink.
      return Container(
        width: listingWellSide,
        height: listingWellSide,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color.lerp(
            colors.surfaceCard,
            colors.brandPrimary,
            listingWellFillMix,
          ),
          borderRadius: DabblerRadius.lgAll,
          border: plainWell
              ? null
              : Border.all(
                  color: Color.lerp(
                    colors.surfaceCard,
                    colors.brandPrimary,
                    listingWellLineMix,
                  )!,
                  width: DabblerSizing.borderDefault,
                ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.brandPrimary),
          child:
              iconWidget ??
              DabblerIcon(
                icon!,
                weight: DabblerIconWeight.bold,
                size: listingGlyph,
                color: colors.brandPrimary,
              ),
        ),
      );
    }
    final Color fill = error ? colors.error.surface : colors.bgPrimary;
    final Color line = error ? colors.error.surface : colors.bgTertiary;
    final Color ink = error
        ? colors.error.strong
        : iconColor ?? colors.textTertiary;
    // `width: 45; height: 45` is the content box; the hairline adds to it.
    return Container(
      width: wellSide + 2 * DabblerSizing.borderDefault,
      height: wellSide + 2 * DabblerSizing.borderDefault,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(wellRadius)),
        border: Border.all(color: line, width: DabblerSizing.borderDefault),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: ink),
        child:
            iconWidget ??
            DabblerIcon(
              icon!,
              size: iconSize ?? DabblerSizing.iconMd,
              color: ink,
            ),
      ),
    );
  }
}
