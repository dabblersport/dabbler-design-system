import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../interaction/focus_semantics.dart';
import '../interaction/tab_stop.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'creation_settings.dart';
import 'creation_field_reveal.dart';
import 'creation_style.dart';

/// The three boxed display fields of the creation flow.
enum DabblerDisplayInputSize {
  /// The class price (class flow 5): `height:68px`, the amount at 42/50
  /// ([DabblerType.displayPrice]), a 2×34 caret.
  price,

  /// The course's "Full course" price (class flow 5 Course): `height:56px`,
  /// the amount at 28/34 ([DabblerType.displayPriceSmall]), a 2×22 caret,
  /// and a 15/21 leading label filling the row.
  priceCompact,

  /// The name (class flow 6): `height:58px`, 23/30
  /// ([DabblerType.displayNameField]), a 2×24 caret, `gap:3px`, one line.
  name,
}

/// DisplayInput — a boxed field set in the display face, over artwork
/// (`Creation.dc.html` class flow 5 price, 6 name, KAN-1093).
///
/// The box: `padding:0 14px; border-radius:var(--radius-lg);
/// background:rgba(10,10,10,.45); border:2px solid #FFF;
/// align-items:center; gap:7px`. A price draws its [prefix] ("AED", 15/21,
/// weight 600, white) before the amount in LTR ("AED 60"); in RTL the frames
/// draw the currency after the amount and its caret ("60 | درهم"), so the
/// [prefix] moves to the amount's end side. Empty, it shows the caret then
/// the [placeholder] ("0") in white 55%.
///
/// Editable: it is an [EditableText] with a white 2px caret of the frame's
/// height. It owns a controller and focus node unless given them.
class DabblerDisplayInput extends StatefulWidget {
  /// A display field.
  const DabblerDisplayInput({
    super.key,
    this.size = DabblerDisplayInputSize.price,
    this.controller,
    this.focusNode,
    this.prefix,
    this.leadingLabel,
    this.placeholder,
    required this.semanticLabel,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
  });

  /// `border:2px`.
  static const double borderWidth = 2;

  /// `padding:0 14px`.
  static const double sidePadding = 14;

  /// The box height for [s].
  static double heightOf(DabblerDisplayInputSize s) => switch (s) {
    DabblerDisplayInputSize.price => 68,
    DabblerDisplayInputSize.priceCompact => 56,
    DabblerDisplayInputSize.name => 58,
  };

  /// The caret height for [s].
  static double caretOf(DabblerDisplayInputSize s) => switch (s) {
    DabblerDisplayInputSize.price => 34,
    DabblerDisplayInputSize.priceCompact => 22,
    DabblerDisplayInputSize.name => 24,
  };

  /// The value's ramp step for [s].
  static DabblerTypeStyle styleOf(DabblerDisplayInputSize s) => switch (s) {
    DabblerDisplayInputSize.price => DabblerType.displayPrice,
    DabblerDisplayInputSize.priceCompact => DabblerType.displayPriceSmall,
    DabblerDisplayInputSize.name => DabblerType.displayNameField,
  };

  /// Price, compact price or name.
  final DabblerDisplayInputSize size;

  /// The text. Owned internally when null.
  final TextEditingController? controller;

  /// Focus. Owned internally when null.
  final FocusNode? focusNode;

  /// "AED".
  final String? prefix;

  /// "Full course" — the compact price's label.
  final String? leadingLabel;

  /// Drawn after the caret while empty ("0").
  final String? placeholder;

  /// The field's accessible label ("Enter your price", "Name").
  final String semanticLabel;

  /// Every edit.
  final ValueChanged<String>? onChanged;

  /// The keyboard. Default: a number pad for a price, text for a name.
  final TextInputType? keyboardType;

  /// Passed to [EditableText.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// Passed to [EditableText.textInputAction].
  final TextInputAction? textInputAction;

  @override
  State<DabblerDisplayInput> createState() => _DabblerDisplayInputState();
}

class _DabblerDisplayInputState extends State<DabblerDisplayInput> {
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
  void didUpdateWidget(DabblerDisplayInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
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
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final TextDirection direction = Directionality.of(context);
    final DabblerDisplayInputSize size = widget.size;
    final bool name = size == DabblerDisplayInputSize.name;
    final double caret = DabblerDisplayInput.caretOf(size);
    final double gap = name ? 3 : 7;
    final TextStyle valueStyle = DabblerCreationText.resolve(
      DabblerDisplayInput.styleOf(size),
      direction,
      style.ink,
    );
    final bool empty = _controller.text.isEmpty;

    final Widget editable = EditableText(
      controller: _controller,
      focusNode: _focus,
      style: valueStyle,
      cursorColor: style.ink,
      backgroundCursorColor: style.placeholder,
      cursorWidth: 2,
      cursorHeight: caret,
      maxLines: 1,
      keyboardType:
          widget.keyboardType ??
          (name ? TextInputType.text : TextInputType.number),
      inputFormatters: widget.inputFormatters,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      selectionColor: style.primary.withValues(alpha: 0.4),
    );

    final Widget value = Stack(
      alignment: AlignmentDirectional.centerStart,
      children: <Widget>[
        editable,
        if (empty && widget.placeholder != null)
          IgnorePointer(
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: 2 + gap),
              child: Text(
                widget.placeholder!,
                style: valueStyle.copyWith(color: style.placeholder),
                maxLines: 1,
              ),
            ),
          ),
      ],
    );

    // The frames put the currency before the amount in LTR ("AED 60|") and
    // after the amount and its caret in RTL ("60| درهم").
    final bool currencyAfter = direction == TextDirection.rtl;
    final Widget prefix = widget.prefix == null
        ? const SizedBox.shrink()
        : Padding(
            padding: currencyAfter
                ? EdgeInsetsDirectional.only(start: gap)
                : EdgeInsetsDirectional.only(end: gap),
            child: DabblerCreationText(
              widget.prefix!,
              style: DabblerType.copy,
              weight: DabblerType.semibold,
              color: style.ink,
            ),
          );

    final List<Widget> row;
    if (widget.leadingLabel != null) {
      final Widget amount = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: IntrinsicWidth(stepWidth: 1, child: value),
      );
      row = <Widget>[
        Expanded(
          child: DabblerCreationText(
            widget.leadingLabel!,
            style: DabblerType.copy,
            weight: DabblerType.semibold,
            color: style.ink,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: gap),
        if (currencyAfter) ...<Widget>[amount, prefix] else ...<Widget>[
          prefix,
          amount,
        ],
      ];
    } else if (currencyAfter && widget.prefix != null) {
      // The amount hugs its text so the currency follows it; the row's end
      // stays empty, as in the frame.
      row = <Widget>[
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(child: IntrinsicWidth(stepWidth: 1, child: value)),
                prefix,
              ],
            ),
          ),
        ),
      ];
    } else {
      row = <Widget>[prefix, Expanded(child: value)];
    }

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
            height: DabblerDisplayInput.heightOf(size),
            padding: const EdgeInsets.symmetric(
              horizontal: DabblerDisplayInput.sidePadding,
            ),
            clipBehavior: name ? Clip.hardEdge : Clip.none,
            decoration: BoxDecoration(
              color: style.fieldFill,
              borderRadius: DabblerRadius.lgAll,
              border: Border.all(
                color: style.ink,
                width: DabblerDisplayInput.borderWidth,
              ),
            ),
            child: Row(children: row),
          ),
        ),
      ),
    );
  }
}

/// The helper line of a [DabblerSessionPriceRow].
@immutable
class DabblerSessionPriceHelper {
  /// A plain line ("AED 400 ÷ 8 sessions", "From the course price").
  const DabblerSessionPriceHelper(this.text)
    : resetLabel = null,
      onReset = null;

  /// "Was AED 50." then a bold, underlined [resetLabel] action.
  const DabblerSessionPriceHelper.changed(
    this.text, {
    required String this.resetLabel,
    this.onReset,
  });

  /// The line.
  final String text;

  /// "Reset".
  final String? resetLabel;

  /// Restores the derived price.
  final VoidCallback? onReset;
}

/// SessionPriceRow — the course price's "One session" row
/// (`Creation.dc.html` class flow 5 Course, KAN-1093).
///
/// `min-height:60px; padding-inline:14px 7px; border-radius:var(--radius-lg);
/// background:rgba(10,10,10,.45); border:1px solid rgba(255,255,255,.3);
/// gap:8px`: the title (15/21, weight 600) over the [helper] (12/16, white),
/// then a [DabblerCountStepper] — [dimmed] at 50% until the course has a
/// price.
class DabblerSessionPriceRow extends StatelessWidget {
  /// The row.
  const DabblerSessionPriceRow({
    super.key,
    required this.title,
    required this.helper,
    required this.stepper,
  });

  /// `min-height:60px`.
  static const double minHeight = 60;

  /// "One session".
  final String title;

  /// The line under it.
  final DabblerSessionPriceHelper helper;

  /// The price stepper; set its `dimmed` while the course price is empty.
  final DabblerCountStepper stepper;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final TextDirection direction = Directionality.of(context);
    final TextStyle line = DabblerCreationText.resolve(
      DabblerType.caption1,
      direction,
      style.ink,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsetsDirectional.only(start: 14, end: 7),
      decoration: BoxDecoration(
        color: style.fieldFill,
        borderRadius: DabblerRadius.lgAll,
        border: Border.all(
          color: style.sessionRowBorder,
          width: DabblerSizing.borderDefault,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                DabblerCreationText(
                  title,
                  style: DabblerType.copy,
                  weight: DabblerType.semibold,
                  color: style.ink,
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      helper.resetLabel == null
                          ? helper.text
                          : '${helper.text} ',
                      style: line,
                    ),
                    if (helper.resetLabel != null)
                      Semantics(
                        button: true,
                        label: helper.resetLabel,
                        onTap: helper.onReset,
                        child: DabblerFocusSemantics(
                          enabled: helper.onReset != null,
                          child: ExcludeSemantics(
                            child: DabblerTabStop(
                              onTap: helper.onReset,
                              borderRadius: DabblerRadius.smAll,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: helper.onReset,
                                child: Text(
                                  helper.resetLabel!,
                                  style: line.copyWith(
                                    fontWeight: DabblerType.bold,
                                    decoration: TextDecoration.underline,
                                    decorationColor: style.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          stepper,
        ],
      ),
    );
  }
}
