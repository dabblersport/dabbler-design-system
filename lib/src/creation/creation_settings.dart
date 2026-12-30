import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../forms/toggle.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_style.dart';

/// CountStepper — a round −, a display number, a round +
/// (`Creation.dc.html` class flow 4 Sessions, 5 Players and One session,
/// KAN-1093).
///
/// `display:flex; align-items:center; gap:8px`. Each button is a 44 circle,
/// white 10% fill, no border, a white 20 `minus` / `add`. The number is the
/// display face at 26/32 ([DabblerType.displaySection]), white, centred in
/// at least 40. [dimmed] draws the whole cluster at 50% (the course price's
/// "One session" before a course price is set).
class DabblerCountStepper extends StatelessWidget {
  /// A stepper.
  const DabblerCountStepper({
    super.key,
    required this.value,
    this.onDecrement,
    this.onIncrement,
    required this.decrementLabel,
    required this.incrementLabel,
    this.dimmed = false,
  });

  /// `width:44px;height:44px`.
  static const double buttonSize = 44;

  /// `min-width:40px`.
  static const double valueMinWidth = 40;

  /// `gap:8px`.
  static const double gap = 8;

  /// `opacity:.5`.
  static const double dimmedOpacity = 0.5;

  /// The number shown ("12").
  final String value;

  /// −. Null leaves it inert.
  final VoidCallback? onDecrement;

  /// +. Null leaves it inert.
  final VoidCallback? onIncrement;

  /// −'s accessible label.
  final String decrementLabel;

  /// +'s accessible label.
  final String incrementLabel;

  /// Whether the cluster is drawn at 50%.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _RoundButton(icon: 'minus', label: decrementLabel, onTap: onDecrement),
        const SizedBox(width: gap),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: valueMinWidth),
          child: Semantics(
            liveRegion: true,
            child: DabblerCreationText(
              value,
              style: DabblerType.displaySection,
              color: style.ink,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(width: gap),
        _RoundButton(icon: 'add', label: incrementLabel, onTap: onIncrement),
      ],
    );
    return dimmed ? Opacity(opacity: dimmedOpacity, child: row) : row;
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, this.onTap});

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            onActivate: onTap,
            enabled: onTap != null,
            borderRadius: DabblerRadius.pillAll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                width: DabblerCountStepper.buttonSize,
                height: DabblerCountStepper.buttonSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.controlFill,
                  shape: BoxShape.circle,
                ),
                child: DabblerIcon(icon, size: 20, color: style.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CreationSettingsCard — a `--surface-card` card with a 1px
/// `--outline-card` border and `--radius-xl`, its rows divided by a 1px
/// `--outline-card` rule (`Creation.dc.html` class flow 4 Sessions, 5
/// Players and Waitlist, KAN-1093).
class DabblerCreationSettingsCard extends StatelessWidget {
  /// A card of [rows].
  const DabblerCreationSettingsCard({super.key, required this.rows});

  /// The rows, top to bottom.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final BorderSide rule = BorderSide(
      color: colors.borderDefault,
      width: DabblerSizing.borderDefault,
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: DabblerRadius.xlAll,
        border: Border.fromBorderSide(rule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < rows.length; i++)
            if (i == 0)
              rows[i]
            else
              DecoratedBox(
                decoration: BoxDecoration(border: Border(top: rule)),
                child: rows[i],
              ),
        ],
      ),
    );
  }
}

/// CreationSettingsRow — one row of a [DabblerCreationSettingsCard]: a label
/// (15/21, weight 600, white) filling the row, then a control.
///
/// `padding-inline:16px 8px; min-height:54px; gap:10px`. [stepper] holds a
/// [DabblerCountStepper]; [toggle] holds a [DabblerToggle] with
/// `padding-inline-end:8px`. A card holding one stepper row alone (the
/// course's Sessions) is `min-height:58px; padding:6px 8px 6px 16px`: pass
/// [standaloneMinHeight] and [standaloneVerticalPadding].
class DabblerCreationSettingsRow extends StatelessWidget {
  /// A row with any [control].
  const DabblerCreationSettingsRow({
    super.key,
    required this.label,
    required this.control,
    this.minHeight = rowMinHeight,
    this.verticalPadding = 0,
  });

  /// A stepper row.
  const DabblerCreationSettingsRow.stepper({
    super.key,
    required this.label,
    required DabblerCountStepper stepper,
    this.minHeight = rowMinHeight,
    this.verticalPadding = 0,
  }) : control = stepper;

  /// A toggle row.
  DabblerCreationSettingsRow.toggle({
    super.key,
    required this.label,
    required bool value,
    ValueChanged<bool>? onChanged,
    this.minHeight = rowMinHeight,
    this.verticalPadding = 0,
  }) : control = Padding(
         padding: const EdgeInsetsDirectional.only(end: 8),
         child: DabblerToggle(
           checked: value,
           onChanged: onChanged,
           semanticLabel: label,
         ),
       );

  /// `min-height:54px`.
  static const double rowMinHeight = 54;

  /// A lone row's `min-height:58px`.
  static const double standaloneMinHeight = 58;

  /// A lone row's `padding:6px …`.
  static const double standaloneVerticalPadding = 6;

  /// "Players", "Waitlist when full".
  final String label;

  /// The control at the end.
  final Widget control;

  /// The row's least height.
  final double minHeight;

  /// Space above and below.
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          16,
          verticalPadding,
          8,
          verticalPadding,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: DabblerCreationText(
                label,
                style: DabblerType.copy,
                weight: DabblerType.semibold,
                color: style.ink,
              ),
            ),
            const SizedBox(width: 10),
            control,
          ],
        ),
      ),
    );
  }
}

/// One option of a [DabblerCreationRadioCard].
@immutable
class DabblerCreationRadioOption {
  /// An option.
  const DabblerCreationRadioOption({required this.title, this.subtitle});

  /// "Course or drop-in".
  final String title;

  /// "The full course or a single session".
  final String? subtitle;
}

/// CreationRadioCard — a grouped radio list in a settings card
/// (`Creation.dc.html` class flow 5 Course, "How players book", KAN-1093).
///
/// Rows `padding:7px 16px; gap:12px`, divided by 1px `--outline-card`: a
/// title (15/21, weight 600, white) over a line (12/17, white 70%), then a
/// 22 ring with a 2px border — `--active-p-600` with an 11 dot when chosen,
/// white 45% otherwise.
class DabblerCreationRadioCard extends StatelessWidget {
  /// A radio card.
  const DabblerCreationRadioCard({
    super.key,
    required this.options,
    required this.selectedIndex,
    this.onSelected,
  });

  /// `width:22px;height:22px`.
  static const double ringSize = 22;

  /// The chosen dot, `11px`.
  static const double dotSize = 11;

  /// The options.
  final List<DabblerCreationRadioOption> options;

  /// The chosen option, or null.
  final int? selectedIndex;

  /// Chooses option `i`.
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return DabblerCreationSettingsCard(
      rows: <Widget>[for (int i = 0; i < options.length; i++) _row(context, i)],
    );
  }

  Widget _row(BuildContext context, int i) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final DabblerCreationRadioOption o = options[i];
    final bool selected = i == selectedIndex;
    final VoidCallback? onTap = onSelected == null
        ? null
        : () => onSelected!(i);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: o.subtitle == null ? o.title : '${o.title}, ${o.subtitle}',
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerFocusRing(
            keyboardOnly: true,
            enabled: onTap != null,
            onActivate: onTap,
            borderRadius: DabblerRadius.smAll,
            offset: -DabblerFocusRing.ringWidth,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          DabblerCreationText(
                            o.title,
                            style: DabblerType.copy,
                            weight: DabblerType.semibold,
                            color: style.ink,
                          ),
                          if (o.subtitle != null)
                            DabblerCreationText(
                              o.subtitle!,
                              style: DabblerType.captionNotif,
                              color: style.inkMuted,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: ringSize,
                      height: ringSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? style.primary : style.radioRing,
                          width: 2,
                        ),
                      ),
                      child: selected
                          ? Container(
                              width: dotSize,
                              height: dotSize,
                              decoration: BoxDecoration(
                                color: style.primary,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
