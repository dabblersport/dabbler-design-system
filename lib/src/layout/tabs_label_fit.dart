import 'package:flutter/widgets.dart';

import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';

/// How a [DabblerTabsVariant.segmented] strip treats labels that do not fit
/// their equal share of the track — DS gaps 6 (item 8).
///
/// Ignored by the underline variant, which already has `scrollable`.
enum DabblerTabsLabelFit {
  /// The previous behaviour, and the default: each label ellipsises inside
  /// its equal-width segment.
  ellipsis,

  /// Never truncate. The labels first scale down together — every segment at
  /// the same size — from [DabblerType.subheadline] to no smaller than
  /// [DabblerType.footnote] (15 → 13 in Latin, 14.1 → 12.1 in Arabic). If
  /// they still do not fit at that floor, the segments drop their equal
  /// widths and the track scrolls horizontally, with the active segment kept
  /// in view. Both directions; under RTL the scroll starts at the right.
  fit,

  /// The web track (`flex: 1 1 0` segments, `white-space: nowrap`,
  /// `overflow-x: auto`), as `Sport Profile v2.dc.html` draws it: labels keep
  /// their size, a segment is never narrower than its label and padding, the
  /// room left over is shared evenly, and the track scrolls when the segments
  /// do not fit.
  scroll,
}

/// The resolved layout of a [DabblerTabsLabelFit.fit] strip.
@immutable
class DabblerTabsFitResult {
  /// Creates a result.
  const DabblerTabsFitResult({
    required this.scale,
    required this.scroll,
    this.widths,
  });

  /// Each segment's width under [DabblerTabsLabelFit.scroll]; null when the
  /// segments share the track evenly or keep their natural width.
  final List<double>? widths;

  /// The factor applied to the label's font size (1 = no change).
  final double scale;

  /// Whether the strip scrolls, with segments at their natural width.
  final bool scroll;
}

/// Works out [DabblerTabsLabelFit.fit] for [labels] in a track of [width].
///
/// Pure apart from text measurement: the widest label at the active weight
/// ([DabblerType.medium]) is measured with [textScaler]; each segment's share
/// is the track's inner width (less [DabblerSpacing.space1] padding at both
/// ends and between segments) over the label count, and a segment needs the
/// label plus [DabblerSpacing.space5] of padding on both sides. Leading icons
/// and badges are not measured — a segmented strip with those should keep
/// [DabblerTabsLabelFit.ellipsis] or be checked by eye.
DabblerTabsFitResult dabblerTabsFit({
  required List<String> labels,
  required double width,
  required TextDirection direction,
  required TextScaler textScaler,
}) {
  if (labels.isEmpty || !width.isFinite) {
    return const DabblerTabsFitResult(scale: 1, scroll: false);
  }
  final TextStyle base = DabblerType.subheadline
      .resolveForDirection(direction)
      .copyWith(fontWeight: DabblerType.medium);
  final double floor =
      DabblerType.footnote.resolveForDirection(direction).fontSize! /
      base.fontSize!;
  double widest = 0;
  for (final String label in labels) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: label, style: base),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    if (painter.width > widest) {
      widest = painter.width;
    }
    painter.dispose();
  }
  final int n = labels.length;
  final double inner =
      width - 2 * DabblerSpacing.space1 - (n - 1) * DabblerSpacing.space1;
  final double room = inner / n - 2 * DabblerSpacing.space5;
  if (widest <= 0 || widest <= room) {
    return const DabblerTabsFitResult(scale: 1, scroll: false);
  }
  // A one-pixel margin against glyph-advance rounding at the smaller size.
  final double scale = (room - 1) / widest;
  if (scale >= floor) {
    return DabblerTabsFitResult(scale: scale, scroll: false);
  }
  return DabblerTabsFitResult(scale: floor, scroll: true);
}

/// Works out [DabblerTabsLabelFit.scroll] for [labels] in a track of [width]:
/// CSS's `flex: 1 1 0` with an automatic minimum. Icons and badges are not
/// measured, as in [dabblerTabsFit].
DabblerTabsFitResult dabblerTabsScroll({
  required List<String> labels,
  required double width,
  required TextDirection direction,
  required TextScaler textScaler,
}) {
  if (labels.isEmpty || !width.isFinite) {
    return const DabblerTabsFitResult(scale: 1, scroll: false);
  }
  final TextStyle style = DabblerType.subheadline
      .resolveForDirection(direction)
      .copyWith(fontWeight: DabblerType.medium);
  final List<double> natural = <double>[
    for (final String label in labels)
      (() {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: direction,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        final double w = painter.width.ceilToDouble();
        painter.dispose();
        return w + 2 * DabblerSpacing.space5;
      })(),
  ];
  double room = width - (labels.length + 1) * DabblerSpacing.space1;
  if (natural.fold<double>(0, (double a, double b) => a + b) > room) {
    return const DabblerTabsFitResult(scale: 1, scroll: true);
  }
  // A segment wider than its even share keeps its own width; the rest share
  // what is left, until every remaining one fits its share.
  final List<double?> fixed = List<double?>.filled(labels.length, null);
  int open = labels.length;
  bool changed = true;
  while (changed && open > 0) {
    changed = false;
    final double share = room / open;
    for (int i = 0; i < natural.length; i++) {
      if (fixed[i] == null && natural[i] > share) {
        fixed[i] = natural[i];
        room -= natural[i];
        open--;
        changed = true;
        break;
      }
    }
  }
  return DabblerTabsFitResult(
    scale: 1,
    scroll: false,
    widths: <double>[
      for (final double? w in fixed) w ?? (open == 0 ? 0 : room / open),
    ],
  );
}
