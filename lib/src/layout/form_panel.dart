import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import 'page_layout.dart';
import 'window_size.dart';

/// The panel a form stands in on a medium or wide window (Web layout 3,
/// `WEB-LAYOUT.md` §3, type 4): the whole form page, header and main button
/// included, in one column of [DabblerPageType.form] in the centre, with a
/// hairline and round corners. A phone draws [child] as it is.
///
/// Reached through a [DabblerPageLayout] of [DabblerPageType.form], whole or
/// [DabblerPageLayout.bare]. [child] keeps one place in the tree at every size,
/// so a resize never loses what was typed.
class DabblerFormPanel extends StatelessWidget {
  /// Creates the panel.
  const DabblerFormPanel({super.key, required this.child});

  /// The form page.
  final Widget child;

  /// Between the panel and the edges of the space it stands in.
  static const double margin = DabblerSpacing.space8;

  /// Whether [context] is inside a panel drawn on a medium or wide window. The
  /// titled top bar then closes the panel with an X instead of a back arrow.
  static bool holds(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PanelScope>()?.drawn ?? false;

  @override
  Widget build(BuildContext context) {
    final bool phone = DabblerWindowSize.of(context).isPhone;
    final DabblerColors colors = DabblerColors.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final EdgeInsets outer = phone
        ? EdgeInsets.zero
        : media.padding + const EdgeInsets.all(margin);
    return ColoredBox(
      color: colors.bgPrimary.withValues(alpha: phone ? 0 : 1),
      child: Padding(
        padding: outer,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: phone ? double.infinity : DabblerPageType.form.column,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: phone
                  ? const BoxDecoration()
                  : BoxDecoration(
                      borderRadius: DabblerRadius.xlAll,
                      border: Border.all(
                        color: colors.borderDefault,
                        width: DabblerSizing.borderDefault,
                      ),
                    ),
              child: ClipRRect(
                clipBehavior: phone ? Clip.none : Clip.antiAlias,
                borderRadius: DabblerRadius.xlAll,
                child: MediaQuery(
                  // The panel stands clear of the window's insets, and the
                  // keyboard covers its margin first.
                  data: phone
                      ? media
                      : media.copyWith(
                          padding: EdgeInsets.zero,
                          viewPadding: EdgeInsets.zero,
                          viewInsets: media.viewInsets.copyWith(
                            bottom: math.max(
                              0,
                              media.viewInsets.bottom - outer.bottom,
                            ),
                          ),
                        ),
                  child: _PanelScope(
                    drawn: !phone,
                    child: SizedBox.expand(child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelScope extends InheritedWidget {
  const _PanelScope({required this.drawn, required super.child});

  final bool drawn;

  @override
  bool updateShouldNotify(_PanelScope old) => drawn != old.drawn;
}
