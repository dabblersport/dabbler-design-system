/// Part of the `text_field.dart` library — the boxed field style.
///
/// A part for the same reason as `text_field_parts.dart`: the 500-line house
/// rule. The imports are the library's.
part of 'text_field.dart';

/// The five shapes a [DabblerTextField] takes.
///
/// `components/forms/TextField.d.ts:3` (unverified: file not mirrored) — *"standard · search · password ·
/// multiline · select"*.
enum DabblerTextFieldVariant {
  /// Plain single-line input. `--radius-xxl`.
  standard,

  /// Adds a leading `search-normal` glyph. `--radius-xxl`.
  search,

  /// Obscured, with a trailing `eye` / `eye-slash` visibility toggle on a 45px
  /// target. `--radius-xxl`.
  password,

  /// Multi-line input, top-aligned. `--radius-xl` — the one variant with a
  /// different radius.
  multiline,

  /// Not an input at all: the same box rendered as a button with a trailing
  /// `arrow-down` that rotates while [DabblerTextField.open]. This is the
  /// shell every picker in the system reuses. `--radius-xxl`.
  select,
}

/// The chrome a [DabblerTextField] is drawn in — its `fieldStyle`.
enum DabblerTextFieldStyle {
  /// The `TextField.jsx` shell: `--radius-xxl` (multiline `--radius-xl`), a
  /// 45 floor, `9px 12px` padding, `.t-body` value, `.t-subheadline` label.
  /// The default, unchanged.
  standard,

  /// The boxed field of the Classes & Courses create frames — 4B *Title* and
  /// *Description*, 4C *Start time* / *Duration* / *Start date*, 4D *Course
  /// price* / *Drop-in price* (`classes-and-courses.dc.html`):
  ///
  /// ```html
  /// <div style="display:flex;flex-direction:column;gap:6px;">
  ///   <div style="display:flex;align-items:center;gap:6px;">
  ///     <span style="font-size:12px;line-height:17px;font-weight:600;
  ///                  color:var(--ink-soft);">Title</span>
  ///     <span style="font-size:11px;line-height:15px;font-weight:400;
  ///                  color:var(--muted);">Optional</span>
  ///   </div>
  ///   <div style="display:flex;align-items:center;gap:9px;height:48px;
  ///               padding:0 14px;border-radius:var(--radius-md);
  ///               background:var(--surface-card);
  ///               border:1px solid var(--outline-card)">
  ///     <span style="color:var(--muted)"><Icon size="18"/></span>
  ///     <span style="font-size:14px;line-height:19px;font-weight:400;
  ///                  color:var(--ink);flex:1">…</span>
  ///   </div>
  /// </div>
  /// ```
  ///
  /// | | value |
  /// |---|---|
  /// | radius | [DabblerRadius.md] (9) |
  /// | box | 48 content high ([DabblerTextField.boxedHeight]), the 1px hairline **outside** it (no `box-sizing` in the frame: 50 on screen, measured on the 4B render) |
  /// | padding | 14 inline ([DabblerTextField.boxedInlinePadding]); the frame's `align-items:center` centres a line in the 48 |
  /// | gap | 9 ([DabblerSpacing.space3]) |
  /// | fill / border | `--surface-card` / `--outline-card` — the shell's own |
  /// | value | [DabblerType.smallTight] (14/19), `--ink` |
  /// | icon | 18 ([DabblerSizing.iconSm]), `--muted` ([DabblerColors.textTertiary]) |
  /// | label | [DabblerType.captionNotif] (12/17) semibold, `--ink-soft` |
  /// | label hint | [DabblerTextField.labelHint], 11/15 regular, `--muted` |
  ///
  /// The multiline variant keeps the same 48 box and grows past it: 4B's
  /// two-line description sits in the 48 box with 5 above and below
  /// ([DabblerTextField.boxedBlockPadding]), so it starts at one line
  /// (`minLines: 1`) and grows to [DabblerTextField.rows]. The `select`
  /// variant draws no trailing chevron: the 4C picker boxes have none.
  /// Focus, error and disabled states are the shell's, unchanged.
  boxed,
}

/// The boxed geometry, read by the build parts.
extension _DabblerTextFieldBoxed on _DabblerTextFieldState {
  bool get _boxed => widget.fieldStyle == DabblerTextFieldStyle.boxed;

  /// The ramp step of the value, placeholder and suffix text.
  DabblerTypeStyle get _valueStyle =>
      _boxed ? DabblerType.smallTight : DabblerType.body;

  /// The corner radius.
  double get _radius =>
      _boxed ? DabblerRadius.md : DabblerTextField.radiusOf(widget.variant);

  /// Size of a prefix or suffix icon slot.
  double get _iconSize => _boxed ? DabblerSizing.iconSm : DabblerSizing.iconMd;

  /// The prefix icon's colour: `--muted` when boxed, brand otherwise.
  Color _prefixColor(DabblerColors colors) =>
      _boxed ? colors.textTertiary : colors.brandPrimary;

  /// The label's step, weight and hint, passed to [DabblerFieldShell].
  DabblerTypeStyle get _labelStyle =>
      _boxed ? DabblerType.captionNotif : DabblerType.subheadline;

  FontWeight? get _labelWeight => _boxed ? DabblerType.semibold : null;

  /// The boxed inner padding: 14 inline, 5 block.
  static const EdgeInsetsDirectional boxedPadding =
      EdgeInsetsDirectional.symmetric(
        horizontal: DabblerTextField.boxedInlinePadding,
        vertical: DabblerTextField.boxedBlockPadding,
      );
}
