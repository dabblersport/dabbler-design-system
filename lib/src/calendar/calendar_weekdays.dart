import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';

/// CalendarWeekdays — the weekday heads of the Classes calendar, frame 1B of
/// `Classes & Courses.dc.html`: seven equal columns `gap: 3px` apart, each a
/// centred `11px 600` `--muted` label at `line-height: normal`.
///
/// The natural line is the face's own, so it differs by script: 12 in Glory,
/// 15 in Meral Sans.
///
/// ```dart
/// DabblerCalendarWeekdays(labels: <String>['Mon', 'Tue', …]);
/// ```
class DabblerCalendarWeekdays extends StatelessWidget {
  /// The heads for [labels], first day first.
  const DabblerCalendarWeekdays({super.key, required this.labels});

  /// The day names, already localised.
  final List<String> labels;

  /// Glory's natural line at 11.
  static const double latinHeight = 12;

  /// Meral Sans's natural line at 11.
  static const double arabicHeight = 15;

  @override
  Widget build(BuildContext context) {
    final double height = Directionality.of(context) == TextDirection.rtl
        ? arabicHeight
        : latinHeight;
    final TextStyle base = DabblerType.tag.resolveIn(context);
    final TextStyle style = base.copyWith(
      color: DabblerColors.of(context).textTertiary,
      fontWeight: DabblerType.semibold,
      height: height / base.fontSize!,
    );
    return Row(
      spacing: DabblerSpacing.space1,
      children: <Widget>[
        for (final String label in labels)
          Expanded(
            child: Text(
              label,
              style: style,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
