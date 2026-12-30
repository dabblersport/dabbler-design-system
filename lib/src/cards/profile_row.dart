import 'package:flutter/material.dart' show Colors;
import 'package:flutter/widgets.dart';

import '../interaction/focus_semantics.dart';
import '../foundations/icon.dart';
import '../forms/input_row.dart' show DabblerChevron;
import '../interaction/focus_ring.dart';
import '../interaction/press_scale.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';

/// The status tint of a [DabblerProfileRow] — the pastel the Profiles design
/// takes from `--color-status-<tone>-surface`.
enum DabblerProfileRowTone {
  /// `--surface-card`, no tint.
  neutral,

  /// `--surface-page` with the faint hairline — the switch-profile sheet's
  /// idle rows, which sit on the sheet's card ground (`Profiles.dc.html:679`).
  page,

  /// No fill, the card hairline — the Profiles Upcoming game cards
  /// (`Profiles.dc.html:261`), whose tone-less fill resolves to nothing, so
  /// the page shows through.
  outline,

  /// The success status surface.
  success,

  /// The warning status surface.
  warning,

  /// The info status surface.
  info,

  /// The error status surface.
  error,
}

/// ProfileRow — the profile screens' list row: an optional lead block (a
/// figure over a caption, or a date's weekday over its day), a title, a
/// sub-line and an optional tag pill, on a card or a status-tinted surface.
///
/// Transcribed from `Profiles.dc.html:208-222` (rows) and `:254-264` (games):
/// radius-lg, 12 padding, 12 gap, one hairline border; the lead block is a
/// `--surface-card` radius-md tile at least 54 wide with a display-face figure
/// and a 11/14 semibold caption; the tag is a card-coloured hairline pill.
///
/// With [onTap] the row is a button with the shared focus ring and press scale
/// and is at least [DabblerSizing.touchTargetMin] tall. The row mirrors in RTL
/// (everything is in flow).
class DabblerProfileRow extends StatefulWidget {
  /// A profile row.
  const DabblerProfileRow({
    super.key,
    required this.title,
    this.subtitle,
    this.lead,
    this.leadCaption,
    this.captionFirst = false,
    this.kind,
    this.tag,
    this.tone = DabblerProfileRowTone.neutral,
    this.onTap,
    this.semanticLabel,
    this.icon,
    this.picture,
    this.chevron = false,
    this.selected = false,
  });

  /// The semibold title.
  final String title;

  /// The secondary line under the title.
  final String? subtitle;

  /// The lead block's figure (`3/4`, `19`). Null draws no lead block.
  final String? lead;

  /// The lead block's caption (`filled`, `Tue`).
  final String? leadCaption;

  /// Draws [leadCaption] above [lead] (the games rows' weekday over day).
  final bool captionFirst;

  /// A small accent pill right after the title, naming the row's kind
  /// (`Course`) — `Profiles.dc.html` partner frames, `r.kind` (KAN-1115).
  final String? kind;

  /// The trailing tag pill's label.
  final String? tag;

  /// The row's tint.
  final DabblerProfileRowTone tone;

  /// Makes the row a button.
  final VoidCallback? onTap;

  /// The accessible name; defaults to title, sub-line and tag.
  final String? semanticLabel;

  /// A glyph (a DS icon name) in a 45 square tile before the text — the
  /// switch-profile sheet's persona rows (`Profiles.dc.html:296-298`).
  final String? icon;

  /// A picture in [icon]'s tile, drawn at [pictureSize] and taking its place —
  /// the Sport profiles sheet's sport artwork (`Profiles.dc.html`
  /// `f.sportRows`, KAN-1119). Its text lines sit [pictureTextGap] apart,
  /// the second in `--muted`.
  final Widget? picture;

  /// Ends the row with the circled chevron, mirrored in RTL.
  final bool chevron;

  /// The chosen row: a brand fill and brand border, on-brand ink, a bold
  /// `tick-circle` at the end and the icon tile on a translucent on-brand
  /// ground (`Profiles.dc.html:679-689`). Neutral-toned rows only.
  final bool selected;

  /// The icon tile's side — `45`.
  static const double iconTileSide = DabblerSizing.touchTargetMin;

  /// The icon glyph's size inside the tile — `21`.
  static const double iconGlyphSize = 21;

  /// The picture's size inside the tile — `24`.
  static const double pictureSize = 24;

  /// The gap between the lines beside a [picture] — `gap: 3`.
  static const double pictureTextGap = DabblerSpacing.space1;

  /// The selected row's tick glyph size — `20`.
  static const double tickGlyphSize = 20;

  /// The selected tile's ground alpha — `rgba(255,255,255,0.18)`.
  static const double selectedTileAlpha = 0.18;

  /// The selected sub-line's alpha — `rgba(255,255,255,0.78)`.
  static const double selectedSubAlpha = 0.78;

  /// The lead block's minimum width — `min-width: 54`.
  static const double leadMinWidth = 54;

  /// The date block's width — `width: 48` (`Profiles.dc.html:262`).
  static const double dateLeadWidth = 48;

  /// The date block's day line height — `22px/24px` (`:264`).
  static const double dateDayLineHeight = 24;

  /// The gap between the title and the sub-line — `gap: 2` (`:223`).
  static const double textGap = 2;

  /// The tag pill's block padding — `padding: 5px 10px` (`:227`).
  static const double tagPaddingBlock = 5;

  /// The tag pill's inline padding — `padding: 5px 10px`.
  static const double tagPaddingInline = 10;

  /// The kind pill's block padding — `padding: 2px 8px`.
  static const double kindPaddingBlock = 2;

  /// The kind pill's inline padding — `padding: 2px 8px`.
  static const double kindPaddingInline = 8;

  /// The lead figure's line height — `20px/24px` (`:216`).
  static const double leadFigureLineHeight = 24;

  /// The lead caption's (and the weekday's) line height — `11px/14px`.
  static const double leadCaptionLineHeight = 14;

  @override
  State<DabblerProfileRow> createState() => _DabblerProfileRowState();
}

class _DabblerProfileRowState extends State<DabblerProfileRow> {
  bool _pressed = false;
  bool _focused = false;

  Color _fill(DabblerColors c) => widget.selected
      ? c.brandPrimary
      : switch (widget.tone) {
          DabblerProfileRowTone.neutral => c.surfaceCard,
          DabblerProfileRowTone.page => c.bgPrimary,
          DabblerProfileRowTone.outline => Colors.transparent,
          DabblerProfileRowTone.success => c.success.surface,
          DabblerProfileRowTone.warning => c.warning.surface,
          DabblerProfileRowTone.info => c.info.surface,
          DabblerProfileRowTone.error => c.error.surface,
        };

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection dir = Directionality.of(context);
    final TextStyle figure = DabblerType.title3
        .resolveForDirection(dir)
        .copyWith(
          color: colors.textPrimary,
          height:
              DabblerProfileRow.leadFigureLineHeight /
              DabblerType.title3.fontSize,
        );
    final TextStyle caption = DabblerType.caption2
        .resolveForDirection(dir)
        .copyWith(
          color: colors.textTertiary,
          fontWeight: DabblerType.semibold,
          height:
              DabblerProfileRow.leadCaptionLineHeight /
              DabblerType.caption2.fontSize,
        );

    Widget? leadBlock;
    final String? lead = widget.lead;
    if (lead != null && widget.captionFirst) {
      // The games' date block (`Profiles.dc.html:262-265`): 48 wide, 6 above
      // and below, the weekday 11/14 semibold in the ink over the day in the
      // display face at 22/24.
      final TextStyle day = DabblerType.title2
          .resolveForDirection(dir)
          .copyWith(
            color: colors.textPrimary,
            height:
                DabblerProfileRow.dateDayLineHeight /
                DabblerType.title2.fontSize,
          );
      final TextStyle weekday = DabblerType.caption2
          .resolveForDirection(dir)
          .copyWith(
            color: colors.textPrimary,
            fontWeight: DabblerType.semibold,
            height:
                DabblerProfileRow.leadCaptionLineHeight /
                DabblerType.caption2.fontSize,
          );
      leadBlock = SizedBox(
        // `width: 48` is the content box; the hairline adds to it.
        width:
            DabblerProfileRow.dateLeadWidth + 2 * DabblerSizing.borderDefault,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: BorderRadius.circular(DabblerRadius.md),
            border: Border.all(
              color: colors.borderDefault,
              width: DabblerSizing.borderDefault,
            ),
          ),
          child: Padding(
            // The design's boxes are border-box: the hairline sits outside
            // the padding, so the padding grows by it here.
            padding: const EdgeInsets.symmetric(
              vertical: DabblerSpacing.space2 + DabblerSizing.borderDefault,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.leadCaption != null)
                  Text(widget.leadCaption!, maxLines: 1, style: weekday),
                Text(lead, maxLines: 1, style: day),
              ],
            ),
          ),
        ),
      );
    } else if (lead != null) {
      final Widget fig = Text(lead, maxLines: 1, style: figure);
      final Widget? cap = widget.leadCaption == null
          ? null
          : Text(widget.leadCaption!, maxLines: 1, style: caption);
      leadBlock = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: DabblerProfileRow.leadMinWidth,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: BorderRadius.circular(DabblerRadius.md),
            border: Border.all(
              color: colors.borderDefault,
              width: DabblerSizing.borderDefault,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: DabblerSpacing.space2 + DabblerSizing.borderDefault,
              horizontal: DabblerSpacing.space3 + DabblerSizing.borderDefault,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[fig, ?cap],
            ),
          ),
        ),
      );
    }

    final bool on = widget.selected;
    final Color ink = on ? colors.onBrand : colors.textPrimary;
    final Color subInk = on
        ? colors.onBrand.withValues(alpha: DabblerProfileRow.selectedSubAlpha)
        : widget.picture != null
        ? colors.textTertiary
        : colors.textSecondary;
    final String? glyph = widget.icon;
    final Widget? picture = widget.picture;
    final Widget? iconTile = glyph == null && picture == null
        ? null
        : SizedBox.square(
            dimension: DabblerProfileRow.iconTileSide,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: on
                    ? colors.onBrand.withValues(
                        alpha: DabblerProfileRow.selectedTileAlpha,
                      )
                    : colors.surfaceCard,
                borderRadius: BorderRadius.circular(DabblerRadius.md),
                border: Border.all(
                  color: on ? Colors.transparent : colors.bgTertiary,
                  width: DabblerSizing.borderDefault,
                ),
              ),
              child: Center(
                child: picture != null
                    ? SizedBox.square(
                        dimension: DabblerProfileRow.pictureSize,
                        child: picture,
                      )
                    : DabblerIcon(
                        glyph!,
                        size: DabblerProfileRow.iconGlyphSize,
                        color: on ? colors.onBrand : colors.brandPrimary,
                      ),
              ),
            ),
          );

    final Widget title = Text(
      widget.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: DabblerType.subheadline
          .resolveForDirection(dir)
          .copyWith(color: ink, fontWeight: DabblerType.semibold),
    );

    final Widget body = Row(
      children: <Widget>[
        if (iconTile != null) ...<Widget>[
          iconTile,
          const SizedBox(width: DabblerSpacing.space4),
        ],
        if (leadBlock != null) ...<Widget>[
          leadBlock,
          const SizedBox(width: DabblerSpacing.space4),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.kind == null)
                title
              else
                Row(
                  children: <Widget>[
                    Flexible(child: title),
                    const SizedBox(width: DabblerSpacing.space2),
                    _KindPill(
                      label: widget.kind!,
                      colors: colors,
                      direction: dir,
                    ),
                  ],
                ),
              if (widget.subtitle != null) ...<Widget>[
                SizedBox(
                  height: picture != null
                      ? DabblerProfileRow.pictureTextGap
                      : DabblerProfileRow.textGap,
                ),
                Text(
                  widget.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DabblerType.footnote
                      .resolveForDirection(dir)
                      .copyWith(color: subInk),
                ),
              ],
            ],
          ),
        ),
        if (on) ...<Widget>[
          const SizedBox(width: DabblerSpacing.space4),
          ExcludeSemantics(
            child: DabblerIcon(
              'tick-circle',
              weight: DabblerIconWeight.bold,
              size: DabblerProfileRow.tickGlyphSize,
              color: colors.onBrand,
            ),
          ),
        ],
        if (widget.tag != null) ...<Widget>[
          const SizedBox(width: DabblerSpacing.space4),
          _TagPill(label: widget.tag!, colors: colors, direction: dir),
        ],
        if (widget.chevron) ...<Widget>[
          const SizedBox(width: DabblerSpacing.space4),
          ExcludeSemantics(
            child: DabblerChevron(circled: true, color: colors.markSubtle),
          ),
        ],
      ],
    );

    final Widget row = DecoratedBox(
      decoration: BoxDecoration(
        color: _fill(colors),
        borderRadius: BorderRadius.circular(DabblerRadius.lg),
        border: Border.all(
          color: on
              ? colors.brandPrimary
              : widget.tone == DabblerProfileRowTone.page
              ? colors.bgTertiary
              : colors.borderDefault,
          width: DabblerSizing.borderDefault,
        ),
      ),
      child: Padding(
        // Border-box, as the lead block: 12 inside the hairline.
        padding: const EdgeInsets.all(
          DabblerSpacing.space4 + DabblerSizing.borderDefault,
        ),
        child: body,
      ),
    );

    final String name =
        widget.semanticLabel ??
        <String>[
          widget.title,
          if (widget.kind != null) widget.kind!,
          if (widget.subtitle != null) widget.subtitle!,
          if (widget.tag != null) widget.tag!,
        ].join(', ');

    if (widget.onTap == null) {
      return Semantics(
        container: true,
        label: name,
        child: ExcludeSemantics(child: row),
      );
    }

    return Semantics(
      button: true,
      label: name,
      onTap: widget.onTap,
      child: DabblerFocusSemantics(
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: DabblerSizing.touchTargetMin,
            ),
            child: FocusableActionDetector(
              mouseCursor: SystemMouseCursors.click,
              onShowFocusHighlight: (bool v) => setState(() => _focused = v),
              actions: <Type, Action<Intent>>{
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (ActivateIntent intent) {
                    widget.onTap?.call();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                onTapDown: (TapDownDetails _) =>
                    setState(() => _pressed = true),
                onTapUp: (TapUpDetails _) => setState(() => _pressed = false),
                onTapCancel: () => setState(() => _pressed = false),
                child: DabblerFocusRing.visible(
                  visible: _focused,
                  enabled: true,
                  borderRadius: BorderRadius.circular(DabblerRadius.lg),
                  child: DabblerPressScale(
                    pressed: _pressed,
                    enabled: true,
                    child: row,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The row's tag: a card-coloured pill with the card hairline, 12/16 600 in
/// the softened ink (`Profiles.dc.html:227, 271`). The design's padding sits
/// inside a content-box hairline, so the hairline adds to it here.
class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.colors,
    required this.direction,
  });

  final String label;
  final DabblerColors colors;
  final TextDirection direction;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: colors.surfaceCard,
      borderRadius: DabblerRadius.pillAll,
      border: Border.all(
        color: colors.borderDefault,
        width: DabblerSizing.borderDefault,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        vertical:
            DabblerProfileRow.tagPaddingBlock + DabblerSizing.borderDefault,
        horizontal:
            DabblerProfileRow.tagPaddingInline + DabblerSizing.borderDefault,
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: DabblerType.caption1
            .resolveForDirection(direction)
            .copyWith(
              color: colors.textSecondary,
              fontWeight: DabblerType.semibold,
            ),
      ),
    ),
  );
}

/// The kind pill after the title: the accent tile's pale ground and ink,
/// 11/15 600, no hairline (`Profiles.dc.html` partner frames, `r.kind`).
class _KindPill extends StatelessWidget {
  const _KindPill({
    required this.label,
    required this.colors,
    required this.direction,
  });

  final String label;
  final DabblerColors colors;
  final TextDirection direction;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: colors.tileAccentTone.surface,
      borderRadius: DabblerRadius.pillAll,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        vertical: DabblerProfileRow.kindPaddingBlock,
        horizontal: DabblerProfileRow.kindPaddingInline,
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: DabblerType.caption2
            .resolveForDirection(direction)
            .copyWith(
              color: colors.tileAccentTone.ink,
              fontWeight: DabblerType.semibold,
            ),
      ),
    ),
  );
}
