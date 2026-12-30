import 'dart:math' as math;

// `material.dart` for the [Theme] carrier only (D-017): the page installs the
// dark DabblerColors over its body and the light ones over its footer.
import 'package:flutter/material.dart';

import '../controls/button.dart';
import '../foundations/icon.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../navigation/step_progress.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import '../layout/window_size.dart';
import 'creation_style.dart';

/// Which control the creation header's round button is.
enum DabblerCreationNavKind {
  /// `arrow-circle-left`, mirrored in RTL — every step after the first.
  back,

  /// `close-circle`, never mirrored — step 0, which leaves the flow.
  close,
}

/// CreationFlowPage — the dark screen of the class and course creation flow
/// (`Creation.dc.html`, class flow 2-7 and step 0, KAN-1093).
///
/// The frame is a 393×852 phone with a 50 status bar and a 34 home
/// indicator; every step draws the same three bands at fixed positions:
///
/// | band | frame | here |
/// |---|---|---|
/// | header | `top:60; left/right:20; gap:16` — progress, then a row of the round button, a small label and the title (`gap:12`) | [headerTop] below the status bar's 50, sides [gutter] |
/// | body | `inset:146px 0 118px; padding:8px 20px 12px; gap:16px`, scrolling | starts [bodyTop] below the header's top, ends [footerBand] above the bottom inset |
/// | footer | `bottom:34; gap:10` — the "Next: …" hint over Continue | [footerBand] tall, content at its bottom |
///
/// On a device the top band starts at the larger of the system top inset and
/// the frame's 50, plus 10, and the footer sits on the larger of the system
/// bottom inset and the frame's 34.
///
/// On a medium or wide window the page stands in a form's panel
/// (`DabblerFormPanel`), so both ends are [gutter] instead.
///
/// ## Colour
///
/// The page is `rgb(20,20,20)`. The body renders under the dark
/// [DabblerColors] of [theme] (the frame's `data-mode="dark"` body), so its
/// cards take `--surface-card`, `--outline-card` and `--ink` dark. The footer
/// renders under the **light** colours of [theme], as the frame's footer sits
/// outside the dark body: Continue is `--color-brand-primary` of the light
/// active theme, `--active-p-600`. Dark only, provisional
/// ([dabblerDarkRampProvisional]).
///
/// ## Disabled
///
/// With [onContinue] null the button draws at 45% and the hint line reads
/// [disabledReason] ("Enter a price to continue") in place of [nextHint].
///
/// ## Keyboard
///
/// With the on-screen keyboard open the page lifts its content above it by
/// the view insets, as `DabblerPage` does: the footer rides [keyboardGap]
/// above the keyboard in place of the bottom inset, and the body shrinks and
/// scrolls the focused field into view. An inset an ancestor has already
/// consumed is not applied again. An iOS number pad has no key that closes
/// it, so a tap on an empty area, a drag of the body, the round button and
/// Continue all close the keyboard. A tap on a control keeps its own action.
///
/// On a screen too short for the bands and the keyboard (a tall keyboard on a
/// 640 phone), the header's row gives its room to the body until the keyboard
/// closes; the progress stays.
///
/// ## RTL
///
/// The back arrow mirrors; the close glyph does not. The header row and the
/// body follow the reading direction.
class DabblerCreationFlowPage extends StatelessWidget {
  /// A creation step.
  const DabblerCreationFlowPage({
    super.key,
    required this.stepCount,
    required this.stepIndex,
    this.stepLabel,
    required this.label,
    required this.title,
    required this.navLabel,
    this.onNav,
    this.navKind = DabblerCreationNavKind.back,
    this.children = const <Widget>[],
    this.body,
    this.bodyGap = defaultBodyGap,
    this.bodyPadding = defaultBodyPadding,
    this.nextHint,
    this.disabledReason,
    this.hintStyle = DabblerType.captionNotif,
    required this.continueLabel,
    this.onContinue,
    this.theme = DabblerTheme.active,
  }) : assert(stepCount > 0 && stepIndex >= 0 && stepIndex < stepCount);

  /// `top:60px` less the frame's 50 status bar.
  static const double headerTop = 10;

  /// The frame's status bar, `height:50px`.
  static const double frameStatusBar = 50;

  /// The frame's home indicator band, `bottom:34px`.
  static const double frameHomeIndicator = 34;

  /// `left:20px; right:20px` (header, footer) and the body's side padding.
  static const double gutter = 20;

  /// The header's `gap:16px` between the progress and the row.
  static const double headerGap = 16;

  /// The header row's `gap:12px` between the button and the text.
  static const double headerRowGap = 12;

  /// `inset:146px …` less the header's `top:60px`: the body starts 86 below
  /// the header's top.
  static const double bodyTop = 86;

  /// `inset:… 118px` less the footer's `bottom:34px`: the footer band.
  static const double footerBand = 84;

  /// The space between Continue and an open keyboard.
  static const double keyboardGap = DabblerSpacing.space2;

  /// The least body an open keyboard leaves before the header's row gives way:
  /// the tallest field, [DabblerDisplayInputSize.price], and its margins.
  static const double minKeyboardBody = 72;

  /// The header without its row: the progress, and the gap under it.
  static const double _progressBand = 16;

  /// The footer's `gap:10px` between the hint and the button.
  static const double footerGap = 10;

  /// The body's `gap:16px`. The course schedule frame gives
  /// [courseScheduleBodyGap] and the course spots-and-price frame
  /// [coursePriceBodyGap].
  static const double defaultBodyGap = 16;

  /// Class flow 4 · Schedule · Course: the body's `gap:11px`.
  static const double courseScheduleBodyGap = 11;

  /// Class flow 5 · Spots and price · Course: the body's `gap:12px`.
  static const double coursePriceBodyGap = 12;

  /// The Continue button's key, for tests and drivers.
  static const Key continueKey = ValueKey<String>('dabbler-creation-continue');

  /// The Continue button's semantics identifier (`resource-id` on Android,
  /// `accessibilityIdentifier` on iOS, `flt-semantics-identifier` on web).
  static const String continueIdentifier = 'dabbler-creation-continue';

  /// The body's `padding:8px 20px 12px`.
  static const EdgeInsetsDirectional defaultBodyPadding =
      EdgeInsetsDirectional.fromSTEB(20, 8, 20, 12);

  /// Step 0's carousel sits at `top:178px`, 32 under the body's top.
  static const double sportCarouselTop = 32;

  /// How many segments.
  final int stepCount;

  /// The zero-based step; segments up to and including it are filled.
  final int stepIndex;

  /// What assistive technology reads for the step bar, already localised
  /// ("Step 2 of 7"). Null is the bar's own English.
  final String? stepLabel;

  /// The small label over the title ("Padel class"): 13/18, weight 600,
  /// `--active-p-300`.
  final String label;

  /// The title: display, 29/35, white, one line.
  final String title;

  /// The round button's accessible label.
  final String navLabel;

  /// The round button's action. Null draws it inert.
  final VoidCallback? onNav;

  /// Back (default) or close.
  final DabblerCreationNavKind navKind;

  /// The scrolling body's children, [bodyGap] apart. Ignored when [body] is
  /// given.
  final List<Widget> children;

  /// A body that is not the scrolling column — step 0's carousel. Laid out in
  /// the body band with [bodyPadding] and no scroll, at its own height. When
  /// the band is shorter than the body plus its padding (a 844-tall screen
  /// against the design's 852), the top padding gives way first, so the body
  /// moves up rather than overflowing.
  final Widget? body;

  /// The space between [children].
  final double bodyGap;

  /// The body's padding.
  final EdgeInsetsGeometry bodyPadding;

  /// The "Next: …" line over the button: 12/17, weight 600, white 70%. Null
  /// draws none (the review step).
  final String? nextHint;

  /// The line that replaces [nextHint] while [onContinue] is null.
  final String? disabledReason;

  /// The hint's ramp step. 12/17 ([DabblerType.captionNotif]); step 0 draws
  /// 12/16 ([DabblerType.caption1]).
  final DabblerTypeStyle hintStyle;

  /// The button's label ("Continue", "Publish course").
  final String continueLabel;

  /// The button's action. Null disables it.
  final VoidCallback? onContinue;

  /// The section theme: `active` for classes, `sport` for games.
  final DabblerTheme theme;

  /// Closes the keyboard, and keeps the field from taking the focus back when
  /// a route opened over the page closes.
  static void _closeKeyboard() {
    final FocusNode? node = FocusManager.instance.primaryFocus;
    if (node != null && node is! FocusScopeNode) node.unfocus();
  }

  /// [action] behind [_closeKeyboard]; null stays null (disabled).
  static VoidCallback? _closing(VoidCallback? action) => action == null
      ? null
      : () {
          _closeKeyboard();
          action();
        };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints box) =>
        _page(context, box.maxHeight),
  );

  Widget _page(BuildContext context, double height) {
    final DabblerCreationStyle style = DabblerCreationStyle.forTheme(theme);
    final EdgeInsets inset = MediaQuery.paddingOf(context);
    // In the panel of a medium or wide window there is no phone frame to clear.
    final bool phone = DabblerWindowSize.of(context).isPhone;
    final double top = phone
        ? math.max(inset.top, frameStatusBar) + headerTop
        : gutter;
    final double bottom = phone
        ? math.max(inset.bottom, frameHomeIndicator)
        : gutter;
    // The keyboard covers the bottom inset, so the two never add up; the gap
    // grows in with the keyboard, so the footer does not jump.
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final double lift = math.max(0, keyboard - bottom);
    final double gap = math.min(lift, keyboardGap);
    final bool tight =
        lift > 0 &&
        height - top - bodyTop - footerBand - keyboard < minKeyboardBody;
    final bool disabled = onContinue == null;
    final String? hint = disabled ? (disabledReason ?? nextHint) : nextHint;

    final Widget header = Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DabblerStepProgress(
            count: stepCount,
            current: stepIndex,
            semanticLabel: stepLabel,
            activeColor: style.primary,
            trackColor: style.track,
          ),
          if (!tight) ...<Widget>[
            const SizedBox(height: headerGap),
            Row(
              children: <Widget>[
                DabblerCreationNavButton(
                  kind: navKind,
                  semanticLabel: navLabel,
                  onPressed: _closing(onNav),
                ),
                const SizedBox(width: headerRowGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DabblerCreationText(
                        label,
                        style: DabblerType.footnote,
                        weight: DabblerType.semibold,
                        color: style.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Semantics(
                        header: true,
                        child: DabblerCreationText(
                          title,
                          style: DabblerType.displayFlowTitle,
                          color: style.ink,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    final Widget bodyBand =
        body ??
        NotificationListener<ScrollStartNotification>(
          onNotification: (ScrollStartNotification n) {
            // The body's own drag: not a field's inner scroll, nor the
            // scroll that brings the focused field into view.
            if (n.depth == 0 && n.dragDetails != null) _closeKeyboard();
            return false;
          },
          child: SingleChildScrollView(
            // A body shorter than the band still takes the closing drag.
            physics: lift > 0 ? const AlwaysScrollableScrollPhysics() : null,
            padding: bodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) SizedBox(height: bodyGap),
                  children[i],
                ],
              ],
            ),
          ),
        );

    final Widget footer = Theme(
      data: ThemeData(
        brightness: Brightness.light,
        extensions: <DabblerColors>[
          DabblerColors.resolve(theme: theme, brightness: Brightness.light),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(gutter, 0, gutter, gap),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            if (hint != null) ...<Widget>[
              DabblerCreationText(
                hint,
                style: hintStyle,
                weight: DabblerType.semibold,
                color: style.inkMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: footerGap),
            ],
            SizedBox(
              width: double.infinity,
              child: Semantics(
                identifier: continueIdentifier,
                child: DabblerButton(
                  key: continueKey,
                  label: continueLabel,
                  fullWidth: true,
                  disabled: disabled,
                  onPressed: _closing(onContinue),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return DabblerCreationScope(
      style: style,
      child: Theme(
        data: ThemeData(
          brightness: Brightness.dark,
          extensions: <DabblerColors>[
            DabblerColors.resolve(theme: theme, brightness: Brightness.dark),
          ],
        ),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            // Deeper controls win the tap: only an empty area reaches this.
            onTap: _closeKeyboard,
            child: ColoredBox(
              color: style.page,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(height: top),
                  SizedBox(
                    height: tight ? _progressBand : bodyTop,
                    child: Align(alignment: Alignment.topCenter, child: header),
                  ),
                  Expanded(
                    // Its own group: "next" on a field goes to the field after
                    // it, not to Continue, which sits above what is scrolled
                    // out of view.
                    child: FocusTraversalGroup(
                      child: body == null
                          ? bodyBand
                          : CustomSingleChildLayout(
                              delegate: _ElasticTopLayout(
                                bodyPadding.resolve(Directionality.of(context)),
                              ),
                              child: bodyBand,
                            ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: footerBand),
                    child: footer,
                  ),
                  SizedBox(height: math.max(bottom, keyboard)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays a fixed body out in the body band with its padding, the top padding
/// shrinking (to zero at most) when the band is too short for both.
class _ElasticTopLayout extends SingleChildLayoutDelegate {
  const _ElasticTopLayout(this.padding);

  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: math.max(0, constraints.maxWidth - padding.horizontal),
      ).copyWith(
        maxHeight: math.max(0, constraints.maxHeight - padding.bottom),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double room = size.height - padding.bottom - childSize.height;
    return Offset(padding.left, math.max(0, math.min(padding.top, room)));
  }

  @override
  bool shouldRelayout(_ElasticTopLayout old) => old.padding != padding;
}

/// The creation header's round button (`Creation.dc.html`, every step): a
/// 44 circle, white 10% fill, 1px white 16% border, a white 22 glyph —
/// `arrow-circle-left` (mirrored in RTL) or `close-circle`.
class DabblerCreationNavButton extends StatelessWidget {
  /// A back or close button.
  const DabblerCreationNavButton({
    super.key,
    this.kind = DabblerCreationNavKind.back,
    required this.semanticLabel,
    this.onPressed,
  });

  /// `width:44px;height:44px`.
  static const double size = 44;

  /// The glyph, `size="22"`.
  static const double glyph = 22;

  /// Back or close.
  final DabblerCreationNavKind kind;

  /// The accessible label.
  final String semanticLabel;

  /// The action.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final bool back = kind == DabblerCreationNavKind.back;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      child: DabblerFocusSemantics(
        enabled: onPressed != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            onActivate: onPressed,
            enabled: onPressed != null,
            borderRadius: DabblerRadius.pillAll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.controlFill,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: style.navStroke,
                    width: DabblerSizing.borderDefault,
                  ),
                ),
                child: DabblerIcon(
                  back ? 'arrow-circle-left' : 'close-circle',
                  size: glyph,
                  mirrorInRtl: back,
                  color: style.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
