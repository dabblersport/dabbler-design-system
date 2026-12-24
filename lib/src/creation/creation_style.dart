import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_dark_provisional.dart';
import '../tokens/dabbler_palette.dart';
import '../tokens/dabbler_type.dart';

/// The colours of the dark class and course creation flow
/// (`Creation.dc.html`, class flow 2-7 and step 0, KAN-1093).
///
/// The flow is drawn on a dark page (`rgb(20,20,20)`), with its scrolling body
/// under `data-mode="dark"`, and only dark. Its chrome — the header, the
/// artwork cards, the boxed fields — is set in literal white at fixed
/// opacities rather than in the semantic text roles, so this class names each
/// of those once. The body's cards (`--surface-card`, `--outline-card`,
/// `--ink`) come from the dark [DabblerColors], which
/// [DabblerCreationFlowPage] installs.
///
/// **Provisional.** The dark ramp is provisional
/// ([dabblerDarkRampProvisional]); [artworkShade] lives in it.
///
/// The brand pair follows the section theme: the class flow is
/// `data-theme="active"` and paints `--active-p-600` / `--active-p-300`; the
/// game flow's step 0 is `data-theme="sport"` and paints `--sport-p-600` /
/// `--sport-p-300`. `simple` and `shade` carry no brand ramp and take the
/// `main` pair.
@immutable
class DabblerCreationStyle {
  /// The style of [theme].
  factory DabblerCreationStyle.forTheme(DabblerTheme theme) {
    final (Color p600, Color p300) = switch (theme) {
      DabblerTheme.sport => (
        DabblerPalette.sportP600,
        DabblerPalette.sportP300,
      ),
      DabblerTheme.social => (
        DabblerPalette.socialP600,
        DabblerPalette.socialP300,
      ),
      DabblerTheme.active => (
        DabblerPalette.activeP600,
        DabblerPalette.activeP300,
      ),
      DabblerTheme.bright => (
        DabblerPalette.brightP600,
        DabblerPalette.brightP300,
      ),
      DabblerTheme.main ||
      DabblerTheme.simple ||
      DabblerTheme.shade => (DabblerPalette.mainP600, DabblerPalette.mainP300),
    };
    return DabblerCreationStyle._(theme: theme, primary: p600, label: p300);
  }

  const DabblerCreationStyle._({
    required this.theme,
    required this.primary,
    required this.label,
  });

  /// The style the nearest [DabblerCreationFlowPage] installed, else the one
  /// of the enclosing [DabblerColors]' theme.
  static DabblerCreationStyle of(BuildContext context) {
    final DabblerCreationScope? scope = context
        .dependOnInheritedWidgetOfExactType<DabblerCreationScope>();
    return scope?.style ??
        DabblerCreationStyle.forTheme(DabblerColors.of(context).theme);
  }

  /// The section theme the brand pair comes from.
  final DabblerTheme theme;

  /// `--active-p-600` in the class flow — progress, chosen pills, date cell,
  /// weekday circle, the chosen card's outline and tick, the radio.
  final Color primary;

  /// `--active-p-300` in the class flow — the header's small label, the
  /// links ("January", "Change", "Suggest another"), the review row icons,
  /// the sparkle.
  final Color label;

  /// `--paper`, `#FFFFFF` — ink on [primary], the tick disc's fill.
  Color get onPrimary => DabblerPalette.paper;

  /// `rgb(255,255,255)` — the flow's titles, labels and values.
  Color get ink => DabblerPalette.paper;

  /// `rgba(255,255,255,.7)` — the footer hint, the "Optional" note, sub-lines
  /// and the review labels and edit pencil.
  Color get inkMuted => DabblerPalette.paper.withValues(alpha: 0.7);

  /// `rgba(255,255,255,.6)` — step 0's "Swipe to change sport".
  Color get inkFaint => DabblerPalette.paper.withValues(alpha: 0.6);

  /// `rgba(255,255,255,.55)` — the "0" placeholder of an empty price.
  Color get placeholder => DabblerPalette.paper.withValues(alpha: 0.55);

  /// `rgba(255,255,255,.45)` — an unchosen radio's ring.
  Color get radioRing => DabblerPalette.paper.withValues(alpha: 0.45);

  /// `rgba(255,255,255,.38)` — step 0's inactive page dots.
  Color get dotInactive => DabblerPalette.paper.withValues(alpha: 0.38);

  /// `rgba(255,255,255,.3)` — the course "One session" row's border.
  Color get sessionRowBorder => DabblerPalette.paper.withValues(alpha: 0.3);

  /// `rgba(255,255,255,.2)` — upcoming progress segments.
  Color get track => DabblerPalette.paper.withValues(alpha: 0.2);

  /// `rgba(255,255,255,.16)` — the back/close button's border.
  Color get navStroke => DabblerPalette.paper.withValues(alpha: 0.16);

  /// `rgba(255,255,255,.1)` — the back/close button's and the round −/+
  /// buttons' fill.
  Color get controlFill => DabblerPalette.paper.withValues(alpha: 0.1);

  /// `rgb(20,20,20)` — the page.
  Color get page => DabblerPalette.ink;

  /// `rgba(20,20,20,.25)` — the veil over an unchosen large choice card.
  Color get veilChoice => DabblerPalette.ink.withValues(alpha: 0.25);

  /// `rgba(20,20,20,.35)` — the veil over an unchosen place card.
  Color get veilPlace => DabblerPalette.ink.withValues(alpha: 0.35);

  /// `rgba(20,20,20,.45)` — the veil over a step 0 sport card off centre.
  Color get veilSport => DabblerPalette.ink.withValues(alpha: 0.45);

  /// `rgb(10,10,10)`, provisional — see [DabblerProvisionalDark.artworkShade].
  Color get artworkShade => DabblerProvisionalDark.artworkShade;

  /// `rgba(10,10,10,.45)` — the fill of a boxed field over the artwork.
  Color get fieldFill => artworkShade.withValues(alpha: 0.45);

  /// The artwork cards' bottom gradient: `rgba(10,10,10,.72) 0%`,
  /// `rgba(10,10,10,.42) 40%`, `rgba(10,10,10,0) 75%`, from the bottom up.
  LinearGradient get artworkGradient => LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      artworkShade.withValues(alpha: 0.72),
      artworkShade.withValues(alpha: 0.42),
      artworkShade.withValues(alpha: 0),
    ],
    stops: const <double>[0, 0.4, 0.75],
  );

  /// Step 0's sport card gradient: `.72 0%`, `.35 38%`, `0 65%`.
  LinearGradient get sportGradient => LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[
      artworkShade.withValues(alpha: 0.72),
      artworkShade.withValues(alpha: 0.35),
      artworkShade.withValues(alpha: 0),
    ],
    stops: const <double>[0, 0.38, 0.65],
  );

  @override
  bool operator ==(Object other) =>
      other is DabblerCreationStyle && other.theme == theme;

  @override
  int get hashCode => theme.hashCode;
}

/// Makes a [DabblerCreationStyle] the one its subtree reads.
/// [DabblerCreationFlowPage] installs it; a test or a lone component can too.
class DabblerCreationScope extends InheritedWidget {
  /// Installs [style] over [child].
  const DabblerCreationScope({
    super.key,
    required this.style,
    required super.child,
  });

  /// The style below.
  final DabblerCreationStyle style;

  @override
  bool updateShouldNotify(DabblerCreationScope oldWidget) =>
      style != oldWidget.style;
}

/// Plain text in the creation flow: a ramp step, an explicit colour and an
/// optional weight. The flow sets its chrome in literal white, which
/// `DabblerText`'s semantic tones do not carry.
class DabblerCreationText extends StatelessWidget {
  /// Text [data] in [style] and [color].
  const DabblerCreationText(
    this.data, {
    super.key,
    required this.style,
    required this.color,
    this.weight,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
  });

  /// The text.
  final String data;

  /// The ramp step.
  final DabblerTypeStyle style;

  /// The colour.
  final Color color;

  /// A weight over [style]'s own.
  final FontWeight? weight;

  /// Passed to [Text.maxLines].
  final int? maxLines;

  /// Passed to [Text.overflow].
  final TextOverflow? overflow;

  /// Passed to [Text.textAlign].
  final TextAlign? textAlign;

  /// Passed to [Text.softWrap].
  final bool? softWrap;

  /// [style] resolved for [direction], in [color] and [weight].
  ///
  /// The Latin size and line box in both scripts, in the script's face:
  /// `Creation.dc.html` sets its text with inline `font-size`/`line-height`
  /// that are the same in its AR frames as in its EN frames, not with the
  /// `.t-*` classes whose RTL block takes 0.9 off the size and adds Arabic
  /// leading. With the ramp's Arabic values AR rows came out 2-3 taller
  /// (`copy` 24 for 21, `smallTight` 22 for 19), pushing the course price card
  /// and the review list under the footer, and AR text ~6% narrower, so the
  /// "Add if you like" chips no longer wrapped as drawn (KAN-1093 QA round
  /// 4, B2 and B4).
  static TextStyle resolve(
    DabblerTypeStyle style,
    TextDirection direction,
    Color color, [
    FontWeight? weight,
  ]) => style
      .resolveForDirection(direction)
      .copyWith(
        color: color,
        fontWeight: weight,
        fontSize: style.fontSize,
        height: style.latinLeading / style.fontSize,
      );

  @override
  Widget build(BuildContext context) {
    return Text(
      data,
      style: resolve(style, Directionality.of(context), color, weight),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      softWrap: softWrap,
    );
  }
}
