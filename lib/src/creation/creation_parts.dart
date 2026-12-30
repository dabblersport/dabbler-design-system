import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../foundations/icon_two_tone.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_selectors.dart';
import 'creation_settings.dart';
import 'creation_style.dart';

/// SuggestionRow — "Suggested from your details · Suggest another"
/// (`Creation.dc.html` class flow 6 Name, KAN-1093).
///
/// `justify-content:space-between; gap:8px`: a bold 20 `magic-star` in
/// `--active-p-300` `gap:6px` before the [label] (13/18, weight 600, white),
/// then a [DabblerCreationLink] ([actionLabel], 14/19).
class DabblerSuggestionRow extends StatelessWidget {
  /// The row.
  const DabblerSuggestionRow({
    super.key,
    required this.label,
    required this.actionLabel,
    this.onAction,
  });

  /// "Suggested from your details".
  final String label;

  /// "Suggest another".
  final String actionLabel;

  /// Suggests another name.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return Row(
      children: <Widget>[
        DabblerIcon(
          'magic-star',
          size: 20,
          weight: DabblerIconWeight.bold,
          color: style.label,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: DabblerCreationText(
            label,
            style: DabblerType.footnote,
            weight: DabblerType.semibold,
            color: style.ink,
          ),
        ),
        const SizedBox(width: 8),
        DabblerCreationLink(label: actionLabel, onTap: onAction),
      ],
    );
  }
}

/// One row of a [DabblerReviewCard].
@immutable
class DabblerReviewRow {
  /// A row: an [icon], a small [label] and a bold [value].
  const DabblerReviewRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onEdit,
    this.editLabel,
  });

  /// `location`, `ranking`, `calendar`, `repeat`, `people`, `ticket`, `money`.
  final String icon;

  /// "Place".
  final String label;

  /// "Padel Pro JLT".
  final String value;

  /// Goes back to the step. Null draws no pencil.
  final VoidCallback? onEdit;

  /// The pencil's accessible label ("Edit").
  final String? editLabel;
}

/// ReviewCard — the review step's summary rows (`Creation.dc.html` class
/// flow 7, KAN-1093): a [DabblerCreationSettingsCard] of rows
/// `padding:7px 16px; gap:12px` — a 20 glyph in `--active-p-300`, the label
/// (11/15, white 70%) over the value (14/19, weight 600, white), and a 17
/// `edit-2` pencil in white 70%.
class DabblerReviewCard extends StatelessWidget {
  /// The card.
  const DabblerReviewCard({super.key, required this.rows});

  /// The rows.
  final List<DabblerReviewRow> rows;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return DabblerCreationSettingsCard(
      rows: <Widget>[
        for (final DabblerReviewRow r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            child: Row(
              children: <Widget>[
                // The frame draws `repeat` two-tone (Iconsax bulk).
                if (DabblerTwoToneIcon.supports(r.icon))
                  DabblerTwoToneIcon(r.icon, size: 20, color: style.label)
                else
                  DabblerIcon(r.icon, size: 20, color: style.label),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    container: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        DabblerCreationText(
                          r.label,
                          style: DabblerType.tag,
                          weight: DabblerType.regular,
                          color: style.inkMuted,
                        ),
                        DabblerCreationText(
                          r.value,
                          style: DabblerType.smallTight,
                          weight: DabblerType.semibold,
                          color: style.ink,
                        ),
                      ],
                    ),
                  ),
                ),
                if (r.onEdit != null) ...<Widget>[
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: r.editLabel ?? r.label,
                    onTap: r.onEdit,
                    child: DabblerFocusSemantics(
                      child: ExcludeSemantics(
                        child: DabblerFocusRing(
                          onActivate: r.onEdit,
                          borderRadius: DabblerRadius.smAll,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: r.onEdit,
                            child: DabblerIcon(
                              'edit-2',
                              size: 17,
                              color: style.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// VenuePickCard — the chosen place under the Place cards
/// (`Creation.dc.html` class flow 3, KAN-1093).
///
/// `--surface-card`, 1px `--outline-card`, `--radius-xl`, clipped: a 150
/// [map] with a 44 `--active-p-600` disc holding a bold 24 `location` at its
/// centre, then a row `padding:11px 16px; gap:11px` — the [title] (15/21,
/// weight 600, white) over the [subtitle] (12/17, white 70%), and an
/// optional [actionLabel] link ("Change"). The frame sets it `margin-top:6px`
/// under the cards.
class DabblerVenuePickCard extends StatelessWidget {
  /// The card.
  const DabblerVenuePickCard({
    super.key,
    this.map,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  /// `height:150px`.
  static const double mapHeight = 150;

  /// The pin disc, `44px`.
  static const double pinSize = 44;

  /// The frame's `margin-top:6px` above the card.
  static const double topMargin = 6;

  /// The map. The app supplies it; null leaves the card ground.
  final Widget? map;

  /// "Padel Pro JLT", "Safa Park Gate 2".
  final String title;

  /// "Selected venue", "Move the map to adjust".
  final String? subtitle;

  /// "Change".
  final String? actionLabel;

  /// Changes the venue.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: DabblerRadius.xlAll,
        border: Border.all(
          color: colors.borderDefault,
          width: DabblerSizing.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: mapHeight,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ?map,
                Center(
                  child: Container(
                    width: pinSize,
                    height: pinSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: style.primary,
                      shape: BoxShape.circle,
                    ),
                    child: DabblerIcon(
                      'location',
                      size: 24,
                      weight: DabblerIconWeight.bold,
                      color: style.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DabblerCreationText(
                        title,
                        style: DabblerType.copy,
                        weight: DabblerType.semibold,
                        color: style.ink,
                      ),
                      if (subtitle != null)
                        DabblerCreationText(
                          subtitle!,
                          style: DabblerType.captionNotif,
                          color: style.inkMuted,
                        ),
                    ],
                  ),
                ),
                if (actionLabel != null) ...<Widget>[
                  const SizedBox(width: 11),
                  DabblerCreationLink(label: actionLabel!, onTap: onAction),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
