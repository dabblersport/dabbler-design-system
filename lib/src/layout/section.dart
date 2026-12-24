import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';

/// How a [DabblerSection] sets its heading.
enum DabblerSectionStyle {
  /// The system's section heading: `title3` (20/25, display), the subtitle on
  /// its own line below, 12 between the header and the content.
  heading,

  /// The small label the Details frames use (`Details.dc.html:117, 156, 436`):
  /// `subheadline` (15/20) at weight 600 in the primary ink, with the subtitle
  /// **beside** it on the baseline in `caption1` (12/16, secondary ink), and 9
  /// between the header and the content.
  label,

  /// The Profiles section heading (`Profiles.dc.html:179-204`): `subheadline`
  /// (15/20) at weight 600 in the primary ink, the subtitle as a note on its
  /// own line 2 below in `footnote` (13/18) at the muted ink, the action on
  /// the title's baseline at the trailing edge, 12 between the header and the
  /// content, and [DabblerSection.gap] between the children.
  note,
}

/// Section — a titled group of content.
///
/// Transcribed from `components/layout/Section.jsx`, `Section.d.ts` and
/// `Section.prompt.md`: an optional [title] with an optional trailing [action],
/// an optional [subtitle], then [children] stacked with 12px gaps.
///
/// Named `DabblerSection` and distinct from `DabblerSurfaceSection` — the
/// source's own comment calls this out, because the latter is the theme-section
/// enum, not a layout. This one is layout only: it draws no surface, no border
/// and no rule of its own. The source is explicit that a decorative rule under
/// a heading is *not* a `Divider`'s job precisely because *"`Section` already
/// carries that structure"*.
///
/// ## The geometry, and where each number comes from
///
/// | gap | design source | token |
/// |---|---|---|
/// | title ↔ action | `gap: 12`, `Section.jsx:16` | [DabblerSpacing.stackDefault] (12) |
/// | header ↔ subtitle | `margin-top: var(--stack-tight)`, `:25` | [DabblerSpacing.stackTight] (6) |
/// | header ↔ children | `margin-top: var(--stack-default)`, `:29` | [DabblerSpacing.stackDefault] (12) |
/// | child ↔ child | `gap: var(--stack-default)`, `:28` | [DabblerSpacing.stackDefault] (12) |
///
/// `Section.jsx:16` writes the header gap as the bare number `12` rather than
/// `var(--stack-default)`. It is the same value, and the two neighbouring gaps
/// in the same component are both `--stack-default`, so it is transcribed as
/// the token. Carrying it as a literal would put a number in the Dart that the
/// spacing scale already names.
///
/// The header→children gap appears **only when there is both a header and at
/// least one child** (`hasHeader && items.length ? … : 0`, `:29`). A subtitle
/// alone does not open it.
///
/// Section does **not** apply [DabblerSpacing.sectionGap] or
/// [DabblerSpacing.screenGutter] to itself. Those are the caller's: the gap
/// *between* sections belongs to whatever stacks them, and the screen gutter
/// belongs to the screen. A Section that padded itself could not be placed
/// flush.
///
/// ## Type
///
/// [title] is set in [DabblerType.title3] (20/25) at
/// [DabblerColors.textPrimary]; [subtitle] in [DabblerType.footnote] (13/18) at
/// [DabblerColors.textSecondary].
///
/// **Deviation, settled by `DECISIONS.md` D-013.** `Section.jsx:18-19` sets
/// the title inline as `font-sans` at `fontWeight: 300`, while the same file's
/// own header comment, its `.d.ts` and `Section.prompt.md` all say **title3**.
/// `cxo` ruled [DabblerType.title3] (20/25 at weight 400) correct; the inline
/// style in `Section.jsx` is the defect, and is corrected in the design source
/// separately.
///
/// **The reason is not that 300 is unrenderable — D-013 explicitly withdraws
/// that argument, and it must not be carried forward.** `--weight-light: 300`
/// *is* declared (`tokens/typography.css:55`) and `meral-sans-light.ttf` does
/// ship, so a 300-weight **sans** title is perfectly renderable. (What cannot
/// run Light is the *display* ramp — Gloock and Wingx each ship one weight.)
///
/// It is rejected because it is **unmotivated, unique and inconsistent**: the
/// inline style carries no rationale, and `Dialog.jsx`, `Sheet.jsx` and
/// `EmptyState.jsx` all reach `title3` through the `.t-title-3` class while
/// `Section.jsx` alone hand-rolls it — dropping the family (`--font-display`)
/// and the weight in the transcription, the two properties a hand-copy loses.
/// A declared step with exactly one user is a ramp entry waiting for a reason,
/// and it does not get one here. D-013 does **not** pre-refuse a light sans
/// heading: if one is ever wanted it is an ordinary new ramp step with a
/// stated role.
///
/// ## RTL
///
/// `Section.prompt.md`: *"Header swaps sides under RTL."* The title takes the
/// leading edge and the [action] the trailing edge, which a [Row] does on its
/// own from the ambient [Directionality] — so the swap is structural, not a
/// conditional. Nothing in this widget names `left` or `right`; the subtitle
/// and every child stretch to the section's width and lay their text out from
/// the leading edge in both directions.
class DabblerSection extends StatelessWidget {
  /// A section with an optional header, subtitle and stacked [children].
  const DabblerSection({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    this.children = const <Widget>[],
    this.style = DabblerSectionStyle.heading,
    this.icon,
    this.iconWeight = DabblerIconWeight.bold,
    this.iconColor,
    this.compact = false,
    this.gap,
  });

  /// The section heading. Set in [DabblerType.title3].
  final String? title;

  /// A line under the header. Set in [DabblerType.footnote] at
  /// [DabblerColors.textSecondary].
  final String? subtitle;

  /// Trailing header action — typically a small text button ("See all").
  ///
  /// Lands on the trailing edge in both directions. Present without a [title],
  /// it still sits trailing: the source keeps an empty flexing spacer in the
  /// title's place (`Section.jsx:20`).
  final Widget? action;

  /// A bold brand-coloured glyph before the [title] — the list headings of
  /// `Search.dc.html` (`people`, `hashtag`, `game`…). Null draws none.
  final String? icon;

  /// The weight of [icon]. Default bold.
  final DabblerIconWeight iconWeight;

  /// The colour of [icon]. Null is the brand colour.
  final Color? iconColor;

  /// The compact heading: [title] in [DabblerType.subheadline] at semibold
  /// instead of [DabblerType.title3] — the result-list headings of
  /// `Search.dc.html:216-224`. Default `false`.
  final bool compact;

  /// The section's content, stacked with [DabblerSpacing.stackDefault] gaps.
  final List<Widget> children;

  /// How the heading is set. Defaults to [DabblerSectionStyle.heading], the
  /// original treatment; [DabblerSectionStyle.label] is the small Details
  /// label, with its subtitle beside it and 9 (not 12) between the parts.
  final DabblerSectionStyle style;

  /// The gap between [children] in [DabblerSectionStyle.note]; null is
  /// [DabblerSpacing.space3] (9, the Profiles game cards). The other styles
  /// keep their own gaps.
  final double? gap;

  /// The note's distance under the title in [DabblerSectionStyle.note] —
  /// `gap: 2` (`Profiles.dc.html:191`).
  static const double noteGap = 2;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    if (style == DabblerSectionStyle.label) {
      return _buildLabel(colors, direction);
    }
    if (style == DabblerSectionStyle.note) {
      return _buildNote(colors, direction);
    }
    // Section.jsx:12 — `title != null || action != null`.
    final bool hasHeader = title != null || action != null;

    final List<Widget> column = <Widget>[];

    if (hasHeader) {
      final String? title = this.title;
      column.add(
        Row(
          children: <Widget>[
            // `flex: 1` on the title, or on an empty span when there is none,
            // so the action stays on the trailing edge either way.
            if (icon != null) ...<Widget>[
              DabblerIcon(
                icon!,
                weight: iconWeight,
                size: DabblerSizing.iconSm,
                color: iconColor ?? colors.brandPrimary,
              ),
              const SizedBox(width: DabblerSpacing.stackTight),
            ],
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Text(
                      title,
                      // `.t-title-3` at its own weight 400 — never Light. See
                      // the D-013 note in the class dartdoc above. Compact:
                      // subheadline semibold.
                      style: compact
                          ? DabblerType.subheadline
                                .resolveForDirection(direction)
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: DabblerType.semibold,
                                )
                          : DabblerType.title3
                                .resolveForDirection(direction)
                                .copyWith(color: colors.textPrimary),
                    ),
            ),
            if (action != null) ...<Widget>[
              const SizedBox(width: DabblerSpacing.stackDefault),
              action!,
            ],
          ],
        ),
      );
    }

    if (subtitle != null) {
      if (column.isNotEmpty) {
        column.add(const SizedBox(height: DabblerSpacing.stackTight));
      }
      column.add(
        Text(
          subtitle!,
          style: DabblerType.footnote
              .resolveForDirection(direction)
              .copyWith(color: colors.textSecondary),
        ),
      );
    }

    if (children.isNotEmpty) {
      if (hasHeader) {
        column.add(const SizedBox(height: DabblerSpacing.stackDefault));
      }
      for (int i = 0; i < children.length; i++) {
        if (i > 0) {
          column.add(const SizedBox(height: DabblerSpacing.stackDefault));
        }
        column.add(children[i]);
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      // `display: flex; flex-direction: column` with the CSS default
      // `align-items: stretch` — children take the section's full width.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: column,
    );
  }

  /// The Details frames' label: title and subtitle on one baseline row, then
  /// the children 9 apart (`Details.dc.html:155-157, 193-194`).
  Widget _buildLabel(DabblerColors colors, TextDirection direction) {
    final bool hasHeader = title != null || action != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DabblerSpacing.space3,
      children: <Widget>[
        if (hasHeader)
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              if (title != null)
                Text(
                  title!,
                  style: DabblerType.subheadline
                      .resolveForDirection(direction)
                      .copyWith(
                        color: colors.textPrimary,
                        fontWeight: DabblerType.semibold,
                      ),
                ),
              if (title != null && subtitle != null)
                const SizedBox(width: DabblerSpacing.space3),
              if (subtitle != null)
                Expanded(
                  child: Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DabblerType.caption1
                        .resolveForDirection(direction)
                        .copyWith(color: colors.textSecondary),
                  ),
                )
              else
                const Spacer(),
              ?action,
            ],
          ),
        ...children,
      ],
    );
  }

  /// The Profiles heading: title over its note, action on the title's
  /// baseline, then the children [gap] apart.
  Widget _buildNote(DabblerColors colors, TextDirection direction) {
    final bool hasHeader = title != null || action != null || subtitle != null;
    final double between = gap ?? DabblerSpacing.space3;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasHeader)
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (title != null)
                      Text(
                        title!,
                        style: DabblerType.subheadline
                            .resolveForDirection(direction)
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: DabblerType.semibold,
                            ),
                      ),
                    if (title != null && subtitle != null)
                      const SizedBox(height: noteGap),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: DabblerType.footnote
                            .resolveForDirection(direction)
                            .copyWith(color: colors.textTertiary),
                      ),
                  ],
                ),
              ),
              if (action != null) ...<Widget>[
                const SizedBox(width: DabblerSpacing.space3),
                _ActionBleed(
                  lineHeight: _footnoteLine(direction),
                  child: action!,
                ),
              ],
            ],
          ),
        if (hasHeader && children.isNotEmpty)
          const SizedBox(height: DabblerSpacing.stackDefault),
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: between),
          children[i],
        ],
      ],
    );
  }

  static double _footnoteLine(TextDirection direction) {
    final TextStyle t = DabblerType.footnote.resolveForDirection(direction);
    return (t.height ?? 1) * (t.fontSize ?? 0);
  }
}

/// Lays the header action out at its painted line in
/// [DabblerSectionStyle.note]: a standalone [DabblerTextLink] is padded to a
/// 45 touch target, and in a baseline row that padding would push the title
/// down and the content away (the design's link is one 13/18 line). The
/// padding still takes taps; it bleeds over the header instead of sizing it.
class _ActionBleed extends SingleChildRenderObjectWidget {
  const _ActionBleed({required this.lineHeight, required super.child});

  final double lineHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderActionBleed(lineHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderActionBleed renderObject,
  ) => renderObject.lineHeight = lineHeight;
}

class _RenderActionBleed extends RenderShiftedBox {
  _RenderActionBleed(this._lineHeight) : super(null);

  double _lineHeight;
  set lineHeight(double v) {
    if (v == _lineHeight) return;
    _lineHeight = v;
    markNeedsLayout();
  }

  double _bleed = 0;

  @override
  void performLayout() {
    final RenderBox? c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.loosen(), parentUsesSize: true);
    _bleed = ((c.size.height - _lineHeight) / 2).clamp(0, double.infinity);
    (c.parentData! as BoxParentData).offset = Offset(0, -_bleed);
    size = constraints.constrain(
      Size(c.size.width, c.size.height - 2 * _bleed),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final Rect area = Rect.fromLTWH(
      0,
      -_bleed,
      size.width,
      size.height + 2 * _bleed,
    );
    if (!area.contains(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
