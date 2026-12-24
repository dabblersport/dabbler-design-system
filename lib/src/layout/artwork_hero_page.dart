import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_palette.dart';

/// ArtworkHeroPage — a full-screen sport artwork with a sheet over its lower
/// part: frames 7A (Booked) and 7B (Waitlist position) of
/// `classes-and-courses.dc.html`.
///
/// The frame's recipe, transcribed:
///
/// * page — `background:#2E7D3E` ([defaultBackground]) under the artwork;
/// * artwork — `position:absolute; inset:0; object-fit:cover;
///   object-position:center 30%` ([artworkAlignment]): it fills the **whole**
///   screen and the sheet covers its lower part;
/// * header — `position:absolute; top:56px; left:18px; right:18px;
///   justify-content:space-between`: [leading] at the inline start, [actions]
///   at the inline end, [headerInset] (18) from each side, [headerGap] (6)
///   below the status bar (the frame's 50px status bar + 6 = 56);
/// * sheet — `position:absolute; left:0; right:0; bottom:0;
///   background:var(--surface-page); border-top:1px solid var(--outline-card);
///   border-top-left-radius:28px; border-top-right-radius:28px;
///   padding:22px 18px 34px; flex-direction:column; gap:14px` — only its top
///   corners are rounded ([sheetRadius]).
///
/// ```dart
/// DabblerArtworkHeroPage(
///   artwork: const AssetImage('assets/sports/football-main-background.png'),
///   leading: DabblerRoundIconButton(icon: 'close-circle', ...),
///   actions: <Widget>[DabblerRoundIconButton(icon: 'share', ...)],
///   children: <Widget>[ ... ],
/// )
/// ```
///
/// ## RTL
///
/// The header is a directional row, so [leading] sits on the right in Arabic.
///
/// ## Accessibility
///
/// The artwork is decorative (`alt=""`) and excluded from semantics.
class DabblerArtworkHeroPage extends StatelessWidget {
  /// An artwork hero page.
  const DabblerArtworkHeroPage({
    super.key,
    required this.children,
    this.artwork,
    this.background = defaultBackground,
    this.leading,
    this.actions = const <Widget>[],
  });

  /// The sport artwork. Null shows [background] alone.
  final ImageProvider? artwork;

  /// The colour under the artwork (and in its place while it loads or when
  /// it fails). Default [defaultBackground].
  final Color background;

  /// The inline-start header button — close.
  final Widget? leading;

  /// The inline-end header buttons — share.
  final List<Widget> actions;

  /// The sheet's content, stacked [sheetGap] apart.
  final List<Widget> children;

  /// `background:#2E7D3E` on the 7A/7B frame.
  static const Color defaultBackground = DabblerPalette.artworkHeroGround;

  /// `object-position: center 30%`.
  static const Alignment artworkAlignment = Alignment(0, -0.4);

  /// `left:18px; right:18px` on the header row.
  static const double headerInset = DabblerSpacing.space6;

  /// The header's distance below the status bar: `top:56px` under the
  /// frame's 50px status bar.
  static const double headerGap = DabblerSpacing.space2;

  /// `gap` between header actions.
  static const double headerActionGap = DabblerSpacing.space2;

  /// `border-top-left-radius:28px; border-top-right-radius:28px`. Off the
  /// radius ramp; transcribed.
  static const double sheetRadius = 28;

  /// The sheet's top-only corners.
  static const BorderRadius sheetBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheetRadius),
  );

  /// `padding:22px 18px 34px`.
  static const EdgeInsets sheetPadding = EdgeInsets.fromLTRB(
    DabblerSpacing.space6,
    22,
    DabblerSpacing.space6,
    34,
  );

  /// `gap:14px` between the sheet's children.
  static const double sheetGap = 14;

  /// The key of the sheet.
  static const Key sheetKey = ValueKey<String>('DabblerArtworkHeroPage.sheet');

  /// The key of the header row.
  static const Key headerKey = ValueKey<String>(
    'DabblerArtworkHeroPage.header',
  );

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final double top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: background,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (artwork != null)
            ExcludeSemantics(
              child: Image(
                image: artwork!,
                fit: BoxFit.cover,
                alignment: artworkAlignment,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            // The 1px top hairline is the outline colour showing through a
            // 1px gap above the page fill, both with the same top-only
            // corners — a Flutter [Border] cannot pair one side with a radius.
            child: DecoratedBox(
              key: sheetKey,
              decoration: BoxDecoration(
                color: colors.borderDefault,
                borderRadius: sheetBorderRadius,
              ),
              child: Padding(
                padding: const EdgeInsets.only(
                  top: DabblerSizing.borderDefault,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.bgPrimary,
                    borderRadius: sheetBorderRadius,
                  ),
                  child: Padding(
                    padding: sheetPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: sheetGap,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: top + headerGap,
            start: headerInset,
            end: headerInset,
            child: Row(
              key: headerKey,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                leading ?? const SizedBox.shrink(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: headerActionGap,
                  children: actions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
