import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';
import 'calendar.dart';

/// CalendarDayCell — a day of the Classes calendar, frame 1B of
/// `classes-and-courses.dc.html`. Return it from [DabblerCalendar.dayBuilder].
///
/// The frame's cell: `height:50px; border-radius:var(--radius-md);
/// border:1.5px solid …; padding-top:5px; gap:3px`, a 14/18 day number, a
/// row of 13px sport marks (`gap:1px; height:11px`), and — when booked — a
/// 7px dot at `top:2px; inset-inline-end:2px`.
///
/// | State | Fill | Ring | Number | Marks / dot |
/// |---|---|---|---|---|
/// | past ([muted]) | none | none | 500, `--subtle`* | `--subtle`* / success |
/// | default | none | none | 500, `--ink` | brand / success |
/// | today | none | 1.5 brand | 700, `--ink` | brand / success |
/// | selected | brand | none | 700, on-brand | on-brand / on-brand |
///
/// \* `--subtle` is not allowed as a text colour in this system (D-003(a));
/// [DabblerColors.textTertiary] (`--muted`) stands in for it.
///
/// ```dart
/// DabblerCalendar(
///   month: month,
///   today: DateTime.now(),
///   dayBuilder: (context, day) => DabblerCalendarDayCell(
///     day: day,
///     booked: bookedDays.contains(day.date),
///     muted: day.date.isBefore(today),
///     marks: <Widget>[ for (final s in sportsOn(day.date)) sportIcon(s) ],
///   ),
/// )
/// ```
///
/// [marks] are drawn under an [IconTheme] whose colour is [markColorOf], so a
/// tinted glyph or a `ColorFilter`ed sport SVG that reads the icon theme picks
/// up the frame's colour.
class DabblerCalendarDayCell extends StatelessWidget {
  /// A 1B day cell.
  const DabblerCalendarDayCell({
    super.key,
    required this.day,
    this.booked = false,
    this.muted = false,
    this.marks = const <Widget>[],
  });

  /// The day from [DabblerCalendar.dayBuilder].
  final DabblerCalendarDay day;

  /// Draws the booked dot in the inline-end top corner.
  final bool booked;

  /// A past day: the number and marks in the muted ink.
  final bool muted;

  /// The sport marks under the number, each [markSize] square.
  final List<Widget> marks;

  /// `height:50px`.
  static const double height = 50;

  /// `border:1.5px` — the today ring.
  static const double ringWidth = 1.5;

  /// `padding-top:5px`.
  static const double paddingTop = 5;

  /// `gap:3px` between the number and the marks.
  static const double gap = DabblerSpacing.space1;

  /// The marks row's height — `height:11px`.
  static const double marksHeight = 11;

  /// `gap:1px` between marks.
  static const double marksGap = 1;

  /// A mark's side — `width:13px;height:13px`.
  static const double markSize = 13;

  /// The booked dot's inset — `top:2px; inset-inline-end:2px`.
  static const double dotInset = 2;

  /// The colour of the marks for [day] in [colors].
  static Color markColorOf(
    DabblerColors colors,
    DabblerCalendarDay day, {
    bool muted = false,
  }) => day.selected
      ? colors.onBrand
      : muted || day.outside
      ? colors.textTertiary
      : colors.brandPrimary;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    final bool strong = day.selected || day.isToday;
    final Color ink = day.selected
        ? colors.onBrand
        : muted || day.outside
        ? colors.textTertiary
        : colors.textPrimary;
    final Color markColor = markColorOf(colors, day, muted: muted);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: day.selected ? colors.brandPrimary : null,
          borderRadius: DabblerRadius.mdAll,
          border: day.isToday && !day.selected
              ? Border.all(color: colors.brandPrimary, width: ringWidth)
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              child: Padding(
                // `box-sizing:border-box`: the 1.5 ring (painted or not) sits
                // above the 5 padding.
                padding: const EdgeInsets.only(top: ringWidth + paddingTop),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap,
                  children: <Widget>[
                    Text(
                      DabblerType.toWesternDigits('${day.date.day}'),
                      maxLines: 1,
                      style: DabblerType.smallCompact
                          .resolveForDirection(direction)
                          .copyWith(
                            color: ink,
                            fontWeight: strong
                                ? DabblerType.bold
                                : DabblerType.medium,
                          ),
                    ),
                    SizedBox(
                      height: marksHeight,
                      child: OverflowBox(
                        maxHeight: markSize,
                        child: IconTheme(
                          data: IconThemeData(color: markColor, size: markSize),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: marksGap,
                            children: <Widget>[
                              for (final Widget m in marks)
                                SizedBox.square(dimension: markSize, child: m),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (booked)
              PositionedDirectional(
                top: ringWidth + dotInset,
                end: ringWidth + dotInset,
                child: DabblerCalendarBookedDot(
                  color: day.selected ? colors.onBrand : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The booked dot of the Classes calendar (frame 1B): 7px,
/// `--color-status-success-strong`. Used in the cell's corner and in the
/// legend.
class DabblerCalendarBookedDot extends StatelessWidget {
  /// A booked dot.
  const DabblerCalendarBookedDot({super.key, this.color});

  /// Overrides the colour (the selected cell draws it on-brand).
  final Color? color;

  /// `width:7px;height:7px`.
  static const double side = 7;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: side,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? DabblerColors.of(context).success.strong,
        shape: BoxShape.circle,
      ),
    ),
  );
}

/// The "Today" legend swatch of the Classes calendar (frame 1B legend):
/// `width:10px;height:10px;border-radius:4px;border:1.5px solid
/// var(--color-brand-primary)`.
class DabblerCalendarTodayMark extends StatelessWidget {
  /// A today swatch.
  const DabblerCalendarTodayMark({super.key});

  /// `width:10px;height:10px` content box. The `1.5px` border is drawn
  /// outside it (CSS `content-box`), so the swatch measures [outer].
  static const double side = 10;

  /// [side] plus the ring on both sides: 13.
  static const double outer = side + 2 * DabblerCalendarDayCell.ringWidth;

  /// `border-radius:4px`. Off the radius ramp; transcribed.
  static const double radius = 4;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: outer,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(radius)),
        border: Border.all(
          color: DabblerColors.of(context).brandPrimary,
          width: DabblerCalendarDayCell.ringWidth,
        ),
      ),
    ),
  );
}
