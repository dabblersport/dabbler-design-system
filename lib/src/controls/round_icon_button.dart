import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/expanded_hit_area.dart';
import '../interaction/focus_ring.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/press_scale.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';

/// The diameters a [DabblerRoundIconButton] is drawn at.
enum DabblerRoundIconButtonSize {
  /// `width:40px;height:40px`, glyph `size="20"` — the header back, close and
  /// share circles (`classes-and-courses.dc.html`, frames 2A-2G, 7A, 7B). The
  /// same 40 disc [DabblerNavigationTopBar] draws for its titled back button.
  regular,

  /// `width:48px;height:48px`, glyph `size="22"` — the chat button in the 2A
  /// bottom bar (`aria-label="Chat"`).
  large,
}

/// RoundIconButton — the round page-surface icon button of the Classes &
/// Courses frames: `--surface-card` fill, a 1px `--outline-card` hairline,
/// `--radius-pill`, an `--ink` linear glyph.
///
/// ```dart
/// DabblerRoundIconButton(
///   icon: 'messages-2',
///   semanticLabel: 'Chat',
///   size: DabblerRoundIconButtonSize.large,
///   onPressed: openChat,
/// )
/// ```
///
/// The 40 disc sits centred in a [DabblerSizing.touchTargetMin] (45) hit box;
/// the 48 disc is its own target.
///
/// ## Accessibility
///
/// Announced as a button named [semanticLabel]; focusable with a keyboard
/// focus ring, activated by Enter or Space. A null [onPressed] disables it
/// (45% opacity, `Semantics(enabled: false)`).
class DabblerRoundIconButton extends StatelessWidget {
  /// A round icon button.
  const DabblerRoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.size = DabblerRoundIconButtonSize.regular,
    this.weight = DabblerIconWeight.linear,
    this.mirrorInRtl = false,
    this.color,
    this.borderOutside = false,
  });

  /// The glyph's name in the icon set.
  final String icon;

  /// The accessible name. Required: the button has no visible label.
  final String semanticLabel;

  /// Fired on tap, Enter or Space. Null disables the button.
  final VoidCallback? onPressed;

  /// The disc size. Default [DabblerRoundIconButtonSize.regular] (40).
  final DabblerRoundIconButtonSize size;

  /// Glyph weight. Default linear, as every frame draws it.
  final DabblerIconWeight weight;

  /// Mirror a directional glyph (back arrow) in right-to-left layouts.
  final bool mirrorInRtl;

  /// Overrides the glyph colour (default [DabblerColors.textPrimary]).
  final Color? color;

  /// Whether the hairline sits outside the 40 or 48 disc, as the frames draw
  /// it (`width:40px;height:40px;border:1px solid`, content-box): a 42 or 50
  /// circle that lays out at that size, its 45 target hit-test only. Default
  /// false keeps the hairline inside the disc and the 45 box in layout.
  final bool borderOutside;

  /// The regular disc — `40`.
  static const double regularSide = 40;

  /// The large disc — `48`.
  static const double largeSide = 48;

  /// The regular glyph — `size="20"`.
  static const double regularGlyph = 20;

  /// The large glyph — `size="22"`.
  static const double largeGlyph = 22;

  /// The disabled opacity, shared with `DabblerButton.disabledOpacity`.
  static const double disabledOpacity = 0.45;

  /// The disc's side for [size].
  static double sideOf(DabblerRoundIconButtonSize size) => switch (size) {
    DabblerRoundIconButtonSize.regular => regularSide,
    DabblerRoundIconButtonSize.large => largeSide,
  };

  /// The glyph's size for [size].
  static double glyphOf(DabblerRoundIconButtonSize size) => switch (size) {
    DabblerRoundIconButtonSize.regular => regularGlyph,
    DabblerRoundIconButtonSize.large => largeGlyph,
  };

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final bool enabled = onPressed != null;
    final double side =
        sideOf(size) + (borderOutside ? DabblerSizing.borderDefault * 2 : 0);
    final double target = side < DabblerSizing.touchTargetMin
        ? DabblerSizing.touchTargetMin
        : side;
    Widget disc = Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.borderDefault,
          width: DabblerSizing.borderDefault,
        ),
      ),
      child: DabblerIcon(
        icon,
        weight: weight,
        size: glyphOf(size),
        color: color ?? colors.textPrimary,
        mirrorInRtl: mirrorInRtl,
      ),
    );
    if (!enabled) {
      disc = Opacity(opacity: disabledOpacity, child: disc);
    }
    final Widget button = Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: onPressed,
      child: DabblerFocusSemantics(
        enabled: enabled,
        child: ExcludeSemantics(
          child: Actions(
            actions: <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (ActivateIntent _) {
                  onPressed?.call();
                  return null;
                },
              ),
            },
            child: DabblerFocusRing(
              borderRadius: DabblerRadius.pillAll,
              enabled: enabled,
              canRequestFocus: enabled,
              child: MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onPressed,
                  child: DabblerPressScale.gesture(
                    child: SizedBox.square(
                      dimension: borderOutside ? side : target,
                      child: Center(child: disc),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return borderOutside
        ? DabblerExpandedHitArea(minimum: Size.square(target), child: button)
        : button;
  }
}
