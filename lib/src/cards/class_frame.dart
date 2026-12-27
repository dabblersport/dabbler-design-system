import '../tokens/dabbler_geometry.dart';

/// ClassFrame — the measures of the Classes list, calendar and history cards
/// that sit off the 3-point grid (`Classes & Courses.dc.html`, frames 1A, 1B
/// and 6A-6D). Transcribed from the frames, as [DabblerCalendarDayCell]'s are.
abstract final class DabblerClassFrame {
  /// `padding: 15px` inside the card's 1px hairline.
  static const double cardPadding =
      DabblerSpacing.space5 + DabblerSizing.borderDefault;

  /// `gap: 11px` — the card's rows, and the tile, copy and time beside each
  /// other.
  static const double cardGap = 11;

  /// `gap: 5px` — the tags, the tags over the title, and the host line.
  static const double inlineGap = 5;

  /// The sport tile — `width: 44px; height: 44px`.
  static const double sportTile = 44;

  /// The place pin — `size="14"`.
  static const double placeIcon = 14;

  /// A day heading's own `margin-top: 4px`.
  static const double dayHeadingTop = 4;

  /// The scroll area's `padding: 18px 18px 150px` — what the header band
  /// leaves to the container.
  static const double contentTop = DabblerSpacing.space6;

  /// The filtered answer's own `margin-top: 40px` (`Empty States.dc.html` 1E).
  static const double filteredTop = 40;

  /// The month card's `padding: 12px` inside its hairline.
  static const double monthPadding =
      DabblerSpacing.space4 + DabblerSizing.borderDefault;

  /// `gap: 8px` — the month card's rows, the legend's `padding-top` and the
  /// timeline's time and card.
  static const double monthGap = 8;

  /// The legend's sport mark — `width: 11px`.
  static const double legendMark = 11;

  /// The timeline's time column — `width: 62px`.
  static const double timeColumn = 62;

  /// The timeline card's rule — `width: 4px`.
  static const double timelineRule = 4;

  /// The timeline card's `gap: 10px` between the rule and the copy.
  static const double timelineGap = 10;

  /// The timeline card's sport mark — `width: 16px`.
  static const double timelineMark = 16;

  /// The list's end over the screen's bottom edge, behind the bar —
  /// `padding: 18px 18px 150px`.
  static const double contentBottom = 150;
}
