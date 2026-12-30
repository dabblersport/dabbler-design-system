import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_style.dart';

/// The fill, border and ink of a creation selector cell: chosen is the
/// primary with paper ink; otherwise `--surface-card` with a 1px
/// `--outline-card` border and `--ink` (the dark [DabblerColors]).
BoxDecoration _cellDecoration(
  BuildContext context,
  bool selected,
  BorderRadius? radius, {
  bool circle = false,
}) {
  final DabblerCreationStyle style = DabblerCreationStyle.of(context);
  final DabblerColors colors = DabblerColors.of(context);
  return BoxDecoration(
    color: selected ? style.primary : colors.surfaceCard,
    borderRadius: circle ? null : radius,
    shape: circle ? BoxShape.circle : BoxShape.rectangle,
    border: selected
        ? null
        : Border.all(
            color: colors.borderDefault,
            width: DabblerSizing.borderDefault,
          ),
  );
}

Color _cellInk(BuildContext context, bool selected) => selected
    ? DabblerCreationStyle.of(context).onPrimary
    : DabblerColors.of(context).textPrimary;

/// One tappable selector cell with radio or checkbox semantics.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.selected,
    required this.onTap,
    required this.label,
    required this.radius,
    required this.child,
    this.checkbox = false,
    this.circle = false,
  });

  final bool selected;
  final VoidCallback? onTap;
  final String label;
  final BorderRadius radius;
  final Widget child;
  final bool checkbox;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: !checkbox,
      checked: selected,
      button: true,
      label: label,
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            onActivate: onTap,
            enabled: onTap != null,
            borderRadius: radius,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: DecoratedBox(
                decoration: _cellDecoration(
                  context,
                  selected,
                  radius,
                  circle: circle,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One day of a [DabblerDateStrip].
@immutable
class DabblerDateStripDay {
  /// A day: its short weekday ("Mon") and its day number ("5"), localised.
  const DabblerDateStripDay({
    required this.weekday,
    required this.day,
    this.semanticLabel,
  });

  /// "Mon".
  final String weekday;

  /// "5".
  final String day;

  /// The full date read aloud ("Monday 5 January"). Default: weekday and day.
  final String? semanticLabel;
}

/// DateStrip — a week of equal date cells, one chosen (`Creation.dc.html`
/// class flow 4 Schedule, KAN-1093).
///
/// `display:flex; gap:6px`, each cell `flex:1; height:58px;
/// border-radius:var(--radius-lg)`: the weekday at 11/15 over the day at
/// 16/21 weight 700, `gap:1px`. Chosen is `--active-p-600` with paper ink;
/// others `--surface-card` with a 1px `--outline-card` border and `--ink`.
/// The "January" month link above it is a [DabblerCreationLink] in the
/// section's trailing slot.
class DabblerDateStrip extends StatelessWidget {
  /// A date strip.
  const DabblerDateStrip({
    super.key,
    required this.days,
    required this.selectedIndex,
    this.onSelected,
  });

  /// `height:58px`.
  static const double cellHeight = 58;

  /// `gap:6px`.
  static const double gap = 6;

  /// The days, in reading order.
  final List<DabblerDateStripDay> days;

  /// The chosen day, or null.
  final int? selectedIndex;

  /// Chooses day `i`.
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < days.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: gap),
          Expanded(child: _day(context, i)),
        ],
      ],
    );
  }

  Widget _day(BuildContext context, int i) {
    final bool selected = i == selectedIndex;
    final DabblerDateStripDay d = days[i];
    final Color ink = _cellInk(context, selected);
    return _Cell(
      selected: selected,
      onTap: onSelected == null ? null : () => onSelected!(i),
      label: d.semanticLabel ?? '${d.weekday} ${d.day}',
      radius: DabblerRadius.lgAll,
      child: SizedBox(
        height: cellHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            DabblerCreationText(
              d.weekday,
              style: DabblerType.tag,
              weight: DabblerType.regular,
              color: ink,
              maxLines: 1,
            ),
            const SizedBox(height: 1),
            DabblerCreationText(
              d.day,
              style: DabblerType.body,
              weight: DabblerType.bold,
              color: ink,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

/// PillChoices — a row of equal-width pills, one chosen (`Creation.dc.html`
/// class flow 3 Level, 4 Start time and Duration, KAN-1093).
///
/// `display:flex; gap:8px`, each pill `flex:1; height:44px;
/// border-radius:var(--radius-pill)`, its label 14/19 weight 600, one line.
/// Chosen is `--active-p-600` with paper ink; others `--surface-card`, 1px
/// `--outline-card`, `--ink`. [selectedIndex] may be null (an optional
/// level).
class DabblerPillChoices extends StatelessWidget {
  /// A pill row.
  const DabblerPillChoices({
    super.key,
    required this.labels,
    required this.selectedIndex,
    this.onSelected,
  });

  /// `height:44px`.
  static const double height = 44;

  /// `gap:8px`.
  static const double gap = 8;

  /// The pills' labels, localised.
  final List<String> labels;

  /// The chosen pill, or null.
  final int? selectedIndex;

  /// Chooses pill `i`.
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < labels.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: gap),
          Expanded(
            child: _Cell(
              selected: i == selectedIndex,
              onTap: onSelected == null ? null : () => onSelected!(i),
              label: labels[i],
              radius: DabblerRadius.pillAll,
              child: SizedBox(
                height: height,
                child: Center(
                  child: DabblerCreationText(
                    labels[i],
                    style: DabblerType.smallTight,
                    weight: DabblerType.semibold,
                    color: _cellInk(context, i == selectedIndex),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// WeekdayCircles — "Repeats on": seven 44 circles, any number chosen
/// (`Creation.dc.html` class flow 4 Schedule, Course, KAN-1093).
///
/// `justify-content:space-between`; each `width:44px; height:44px;
/// border-radius:9999px`, its label 13 weight 600. Chosen is
/// `--active-p-600` with paper ink; others `--surface-card`, 1px
/// `--outline-card`, `--ink`. Checkbox semantics.
class DabblerWeekdayCircles extends StatelessWidget {
  /// A weekday picker.
  const DabblerWeekdayCircles({
    super.key,
    required this.labels,
    required this.selected,
    this.onChanged,
    this.semanticLabels,
  });

  /// `width:44px; height:44px`.
  static const double size = 44;

  /// Short weekday labels in reading order ("Mon" … "Sun"), localised.
  final List<String> labels;

  /// The indexes chosen.
  final Set<int> selected;

  /// Toggles day `i`; the bool is its new state.
  final void Function(int index, bool selected)? onChanged;

  /// Full weekday names read aloud. Default [labels].
  final List<String>? semanticLabels;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        for (int i = 0; i < labels.length; i++)
          _Cell(
            selected: selected.contains(i),
            checkbox: true,
            circle: true,
            onTap: onChanged == null
                ? null
                : () => onChanged!(i, !selected.contains(i)),
            label: semanticLabels?[i] ?? labels[i],
            radius: DabblerRadius.pillAll,
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: DabblerCreationText(
                  labels[i],
                  style: DabblerType.footnote,
                  weight: DabblerType.semibold,
                  color: _cellInk(context, selected.contains(i)),
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// CreationSection — a labelled group of the creation body
/// (`Creation.dc.html`, KAN-1093): a header row over [child], `gap:8px`.
///
/// The header is the [label] (13/18, weight 600, white) and an optional
/// [note] ("Optional": 12/17, white 70%), `gap:6px`, with an optional
/// [trailing] widget (a [DabblerCreationLink]) at the end,
/// `justify-content:space-between`.
class DabblerCreationSection extends StatelessWidget {
  /// A section.
  const DabblerCreationSection({
    super.key,
    required this.label,
    this.note,
    this.trailing,
    required this.child,
  });

  /// `gap:8px` between the header and [child].
  static const double gap = 8;

  /// "Date", "Price per player".
  final String label;

  /// "Optional".
  final String? note;

  /// The month link.
  final Widget? trailing;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final Widget head = Row(
      children: <Widget>[
        Flexible(
          child: Semantics(
            header: true,
            child: DabblerCreationText(
              label,
              style: DabblerType.footnote,
              weight: DabblerType.semibold,
              color: style.ink,
            ),
          ),
        ),
        if (note != null) ...<Widget>[
          const SizedBox(width: 6),
          DabblerCreationText(
            note!,
            style: DabblerType.captionNotif,
            color: style.inkMuted,
          ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (trailing == null)
          head
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(child: head),
              trailing!,
            ],
          ),
        const SizedBox(height: gap),
        child,
      ],
    );
  }
}

/// The two sizes of [DabblerCreationLink].
enum DabblerCreationLinkSize {
  /// 13/18, weight 600 — the "January" month link (with a 16 `calendar`
  /// glyph, `gap:5px`).
  small,

  /// 14/19, weight 600 — "Change", "Suggest another".
  regular,
}

/// CreationLink — a text action in `--active-p-300` (`Creation.dc.html`,
/// KAN-1093), with an optional trailing 16 glyph `gap:5px` after it.
class DabblerCreationLink extends StatelessWidget {
  /// A link.
  const DabblerCreationLink({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.size = DabblerCreationLinkSize.regular,
  });

  /// The text.
  final String label;

  /// The action.
  final VoidCallback? onTap;

  /// A trailing glyph (`calendar`).
  final String? icon;

  /// Small or regular.
  final DabblerCreationLinkSize size;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            onActivate: onTap,
            enabled: onTap != null,
            borderRadius: DabblerRadius.smAll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DabblerCreationText(
                    label,
                    style: size == DabblerCreationLinkSize.small
                        ? DabblerType.footnote
                        : DabblerType.smallTight,
                    weight: DabblerType.semibold,
                    color: style.label,
                    maxLines: 1,
                    softWrap: false,
                  ),
                  if (icon != null) ...<Widget>[
                    const SizedBox(width: 5),
                    DabblerIcon(icon!, size: 16, color: style.label),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
