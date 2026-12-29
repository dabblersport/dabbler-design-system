import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells what is drawn above the router (a toast, a banner) where the content
/// of the page is, so a message stands in the middle of it and not of the
/// window (Web layout 3, `WEB-LAYOUT.md` §4, "Short message").
///
/// Wrap a page beside the side navigation in one, with the navigation's width
/// as [startInset]. A page drawn alone reports nothing. A page covered by an
/// opaque one stops reporting; under a dialog it still does.
class DabblerContentArea extends StatefulWidget {
  /// Creates the reporter.
  const DabblerContentArea({
    super.key,
    required this.startInset,
    required this.child,
  });

  /// The width at the inline start of the window that is not content.
  final double startInset;

  /// The page.
  final Widget child;

  /// The inset of the page on top, 0 when it has the whole window.
  static ValueListenable<double> get start => _start;
  static final ValueNotifier<double> _start = ValueNotifier<double>(0);
  static final List<_DabblerContentAreaState> _shown =
      <_DabblerContentAreaState>[];

  static void _publish() {
    // Between frames: what listens is an ancestor of what reports.
    scheduleMicrotask(
      () => _start.value = _shown.isEmpty ? 0 : _shown.last.widget.startInset,
    );
  }

  @override
  State<DabblerContentArea> createState() => _DabblerContentAreaState();
}

class _DabblerContentAreaState extends State<DabblerContentArea> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off for a route under an opaque one.
    final bool shown = TickerMode.valuesOf(context).enabled;
    if (shown == DabblerContentArea._shown.contains(this)) return;
    shown
        ? DabblerContentArea._shown.add(this)
        : DabblerContentArea._shown.remove(this);
    DabblerContentArea._publish();
  }

  @override
  void didUpdateWidget(DabblerContentArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startInset != widget.startInset) {
      DabblerContentArea._publish();
    }
  }

  @override
  void dispose() {
    DabblerContentArea._shown.remove(this);
    DabblerContentArea._publish();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Keeps [child] over the content of the page on top ([DabblerContentArea]).
class DabblerOverContent extends StatelessWidget {
  /// Creates it.
  const DabblerOverContent({super.key, required this.child});

  /// The message, placed as if the content were the whole window.
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: DabblerContentArea.start,
    child: child,
    builder: (BuildContext context, double start, Widget? child) => Padding(
      padding: EdgeInsetsDirectional.only(start: start),
      child: child,
    ),
  );
}
