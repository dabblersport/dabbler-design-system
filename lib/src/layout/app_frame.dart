import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import 'window_size.dart';

/// The frame around every page of the main navigation (Web layout 1,
/// `WEB-LAYOUT.md` §2): the page alone on a phone, and the side [navigation]
/// at the inline start of it on a medium or wide window.
///
/// The page keeps one place in the tree at every size, so a resize never
/// rebuilds it: the open tab, the scroll positions and anything typed stay.
/// The bottom bar is the page's own on a phone (`DabblerPage.bottomOverlay`).
class DabblerAppFrame extends StatelessWidget {
  /// Creates the frame.
  const DabblerAppFrame({
    super.key,
    required this.navigation,
    required this.child,
    this.pushed = false,
  });

  /// The side navigation, drawn on a medium and a wide window only.
  final Widget navigation;

  /// The page.
  final Widget child;

  /// Whether this frames a page pushed over the frame of the main navigation:
  /// [child] then carries the page's own transition. The page beneath shows
  /// through while it moves, and it never slides over the [navigation], which
  /// stands exactly over the one beneath.
  final bool pushed;

  /// The widest a page's content gets on a wide window.
  static const double maxContentWidth = 1120;

  /// The widest a short message gets at the bottom of the content.
  static const double maxMessageWidth = 420;

  @override
  Widget build(BuildContext context) {
    final bool phone = DabblerWindowSize.of(context).isPhone;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return ColoredBox(
      color: DabblerColors.of(
        context,
      ).bgPrimary.withValues(alpha: pushed ? 0 : 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // One slot at every size, so the page is always the second child.
          KeyedSubtree(
            key: const ValueKey<String>('dabbler-app-frame/navigation'),
            // Groups, so Tab walks the navigation before the page.
            child: FocusTraversalGroup(
              child: phone ? const SizedBox.shrink() : navigation,
            ),
          ),
          Expanded(
            key: const ValueKey<String>('dabbler-app-frame/page'),
            child: FocusTraversalGroup(
              child: ClipRect(
                clipBehavior: pushed && !phone ? Clip.hardEdge : Clip.none,
                child: MediaQuery.removePadding(
                  context: context,
                  // The navigation stands in that side's inset and pads it.
                  removeLeft: !phone && !rtl,
                  removeRight: !phone && rtl,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
