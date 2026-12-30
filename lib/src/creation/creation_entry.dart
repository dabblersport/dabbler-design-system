import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_cards.dart';
import 'creation_field_reveal.dart';
import 'creation_inputs.dart';
import 'creation_style.dart';

/// PriceEntryCard — the price over the artwork (`Creation.dc.html` class
/// flow 5, KAN-1093): a [DabblerArtworkHeroCard] whose content is an
/// optional [label] ("Enter your price", 13/18, weight 600) `gap:6px` over
/// the [fields] (`gap:8px` between them), then an optional [note] ("Paid at
/// the venue", 13/18) 8 below.
///
/// Class: `height:240px`, label, one [DabblerDisplayInput] (price), note.
/// Course: `height:232px`, no label, a compact [DabblerDisplayInput] ("Full
/// course") over a [DabblerSessionPriceRow].
class DabblerPriceEntryCard extends StatelessWidget {
  /// A price card.
  const DabblerPriceEntryCard({
    super.key,
    this.height = DabblerArtworkHeroCard.priceClassHeight,
    required this.background,
    this.artwork,
    this.placement = const DabblerArtworkPlacement.cover(),
    this.label,
    required this.fields,
    this.note,
  });

  /// The card height (240 class, 232 course).
  final double height;

  /// The ground under the artwork.
  final Color background;

  /// The artwork.
  final Widget? artwork;

  /// Where it sits.
  final DabblerArtworkPlacement placement;

  /// "Enter your price".
  final String? label;

  /// The fields.
  final List<Widget> fields;

  /// "Paid at the venue".
  final String? note;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    return DabblerArtworkHeroCard(
      height: height,
      background: background,
      artwork: artwork,
      placement: placement,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (label != null) ...<Widget>[
            DabblerCreationText(
              label!,
              style: DabblerType.footnote,
              weight: DabblerType.semibold,
              color: style.ink,
            ),
            const SizedBox(height: 6),
          ],
          for (int i = 0; i < fields.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            fields[i],
          ],
          if (note != null) ...<Widget>[
            const SizedBox(height: 8),
            DabblerCreationText(
              note!,
              style: DabblerType.footnote,
              color: style.ink,
            ),
          ],
        ],
      ),
    );
  }
}

/// NameEntryCard — the name over the artwork (`Creation.dc.html` class flow
/// 6, KAN-1093): a 226 [DabblerArtworkHeroCard] holding the [label] ("Name",
/// 13/18, weight 600) `gap:6px` over a name [DabblerDisplayInput].
class DabblerNameEntryCard extends StatelessWidget {
  /// A name card.
  const DabblerNameEntryCard({
    super.key,
    required this.background,
    this.artwork,
    this.placement = const DabblerArtworkPlacement.cover(),
    required this.label,
    required this.field,
  });

  /// The ground under the artwork.
  final Color background;

  /// The artwork.
  final Widget? artwork;

  /// Where it sits.
  final DabblerArtworkPlacement placement;

  /// "Name".
  final String label;

  /// The name field.
  final Widget field;

  @override
  Widget build(BuildContext context) {
    return DabblerPriceEntryCard(
      height: DabblerArtworkHeroCard.nameHeight,
      background: background,
      artwork: artwork,
      placement: placement,
      label: label,
      fields: <Widget>[field],
    );
  }
}

/// CreationTextArea — the description box (`Creation.dc.html` class flow 6,
/// KAN-1093): `--surface-card`, 1px `--outline-card`, `--radius-xl`,
/// `padding:14px 16px`, 15/22 `--ink`, growing with its text.
class DabblerCreationTextArea extends StatefulWidget {
  /// A text area.
  const DabblerCreationTextArea({
    super.key,
    this.controller,
    this.focusNode,
    required this.semanticLabel,
    this.placeholder,
    this.onChanged,
  });

  /// The text. Owned internally when null.
  final TextEditingController? controller;

  /// Focus. Owned internally when null.
  final FocusNode? focusNode;

  /// The accessible label ("Description").
  final String semanticLabel;

  /// Shown while empty, in `--ink-soft`.
  final String? placeholder;

  /// Every edit.
  final ValueChanged<String>? onChanged;

  @override
  State<DabblerCreationTextArea> createState() =>
      _DabblerCreationTextAreaState();
}

class _DabblerCreationTextAreaState extends State<DabblerCreationTextArea> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final TextStyle text = DabblerCreationText.resolve(
      DabblerType.copyRelaxed,
      Directionality.of(context),
      colors.textPrimary,
    );
    return Semantics(
      textField: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: CreationFieldReveal(
          focusNode: _focus,
          controller: _controller,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surfaceCard,
              borderRadius: DabblerRadius.xlAll,
              border: Border.all(
                color: colors.borderDefault,
                width: DabblerSizing.borderDefault,
              ),
            ),
            child: Stack(
              children: <Widget>[
                if (_controller.text.isEmpty && widget.placeholder != null)
                  Text(
                    widget.placeholder!,
                    style: text.copyWith(color: colors.textSecondary),
                  ),
                EditableText(
                  controller: _controller,
                  focusNode: _focus,
                  style: text,
                  cursorColor: colors.textPrimary,
                  backgroundCursorColor: colors.textTertiary,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  onChanged: widget.onChanged,
                  selectionColor: style.primary.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// AddChip — an "+ label" chip (`Creation.dc.html` class flow 6, "Add if you
/// like", KAN-1093): `height:44px; padding:0 14px;
/// border-radius:var(--radius-pill)`, `--surface-card` with a 1px
/// `--outline-card` border, a 16 `add` then the label (13, weight 600,
/// `--ink`), `gap:5px`. Chips sit in a [Wrap] with [spacing] both ways.
class DabblerAddChip extends StatelessWidget {
  /// A chip.
  const DabblerAddChip({super.key, required this.label, this.onTap});

  /// `height:44px`.
  static const double height = 44;

  /// The wrap's `gap:8px`.
  static const double spacing = 8;

  /// "Ages".
  final String label;

  /// Adds the field.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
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
            borderRadius: DabblerRadius.pillAll,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: DabblerRadius.pillAll,
                  border: Border.all(
                    color: colors.borderDefault,
                    width: DabblerSizing.borderDefault,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DabblerIcon('add', size: 16, color: colors.textPrimary),
                    const SizedBox(width: 5),
                    DabblerCreationText(
                      label,
                      style: DabblerType.footnote,
                      weight: DabblerType.semibold,
                      color: colors.textPrimary,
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
