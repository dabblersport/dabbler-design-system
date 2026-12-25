part of 'bottom_bar.dart';

/// The pill's horizontal spacing for one width (KAN-1108).
///
/// The drawn spacing is used whenever the widest destination name fits beside
/// the 44 squares. When it does not (a 360 phone with four destinations), the
/// missing pixels are taken from the spacing alone, every part giving up the
/// same fraction of its own slack:
///
/// | part | drawn | tightest |
/// |---|---|---|
/// | active chip's side padding | 18 | 9 |
/// | gap between destinations | 6 | 0 |
/// | pill's side padding | 9 | 6 |
/// | glyph to name | 8 | 6 |
///
/// The type size, the 44 hit boxes and the gap to the action never change.
/// The fit is decided by the widest name, not the active one, so the spacing
/// stays put when the active destination changes.
@immutable
class _PillSpacing {
  const _PillSpacing._(this._tightness);

  /// Works out the spacing for a pill at most [available] wide, holding
  /// [count] destinations, the widest of which is named [widestLabel] wide.
  factory _PillSpacing.fit({
    required double available,
    required int count,
    required double widestLabel,
  }) {
    if (count == 0 || !available.isFinite) {
      return drawn;
    }
    final double missing =
        drawn.chipWidth(widestLabel) + drawn._squares(count) - available;
    if (missing <= 0) {
      return drawn;
    }
    const _PillSpacing tightest = _PillSpacing._(1);
    final double slack =
        drawn.chipWidth(0) +
        drawn._squares(count) -
        tightest.chipWidth(0) -
        tightest._squares(count);
    // Up to a pixel over, so rounding never costs the name its last letter.
    return _PillSpacing._(((missing.ceilToDouble()) / slack).clamp(0.0, 1.0));
  }

  /// The design's own spacing.
  static const _PillSpacing drawn = _PillSpacing._(0);

  /// 0 is the drawn spacing, 1 the tightest.
  final double _tightness;

  double _lerp(double drawn, double tightest) =>
      drawn + (tightest - drawn) * _tightness;

  double get pillPadding => _lerp(DabblerSpacing.space3, DabblerSpacing.space2);
  double get itemGap => _lerp(DabblerSpacing.space2, 0);
  double get chipPadding => _lerp(DabblerSpacing.space6, DabblerSpacing.space3);
  double get labelGap =>
      _lerp(DabblerNavigationBottomBar.activeGap, DabblerSpacing.space2);

  /// The active chip's width around a name [label] wide. With 0 it is the
  /// chip's floor: below that its own row would overflow.
  double chipWidth(double label) =>
      chipPadding * 2 + DabblerSizing.iconMd + labelGap + label;

  /// Everything in the pill but the active chip.
  double _squares(int count) =>
      pillPadding * 2 +
      (itemGap + DabblerNavigationBottomBar.itemSize) * (count - 1);
}
