import 'package:flutter/widgets.dart';

/// The three window sizes every page is laid out for (Web layout 1,
/// `WEB-LAYOUT.md` §1).
///
/// Decided by the **window's** width, never by the device, so one rule covers
/// the web, tablets and foldables. This is the only place the breakpoints are
/// stated.
enum DabblerWindowSize {
  /// Under [mediumFrom] wide, or under [minHeight] high.
  phone,

  /// From [mediumFrom] to just under [wideFrom].
  medium,

  /// [wideFrom] and up.
  wide;

  /// 600: the first medium width.
  static const double mediumFrom = 600;

  /// 1024: the first wide width.
  static const double wideFrom = 1024;

  /// 480: a window lower than this stays on the phone layout, so a phone on
  /// its side does not change layout.
  static const double minHeight = 480;

  /// The size of a window measuring [window].
  static DabblerWindowSize fromSize(Size window) {
    if (window.height < minHeight || window.width < mediumFrom) return phone;
    return window.width < wideFrom ? medium : wide;
  }

  /// The size of the window [context] is in. Rebuilds when it changes.
  static DabblerWindowSize of(BuildContext context) =>
      fromSize(MediaQuery.sizeOf(context));

  /// Whether this is [phone], the layout the phone design draws.
  bool get isPhone => this == phone;

  /// Whether this is [wide], the only size with a second pane.
  bool get isWide => this == wide;
}
