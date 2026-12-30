import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/dabbler_colors.dart';
import 'wheel_area.dart';
import 'window_size.dart';

/// The frame around every page of the main navigation (Web layout 1,
/// `WEB-LAYOUT.md` §2): the page alone on a phone, and the side [navigation]
/// at the inline start of it on a medium or wide window.
///
/// The page keeps one place in the tree at every size, so a resize never
/// rebuilds it: the open tab, the scroll positions and anything typed stay.
/// The bottom bar is the page's own on a phone (`DabblerPage.bottomOverlay`).
///
/// The first Tab on a page just opened goes to the navigation, and the wheel
/// scrolls the page from anywhere beside it, the navigation included.
class DabblerAppFrame extends StatefulWidget {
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
  State<DabblerAppFrame> createState() => _DabblerAppFrameState();
}

class _DabblerAppFrameState extends State<DabblerAppFrame> {
  final FocusNode _navigation = FocusNode(
    debugLabel: 'side navigation',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Whether Tab has been used here yet.
  bool _tabbed = false;

  @override
  void dispose() {
    _navigation.dispose();
    super.dispose();
  }

  /// An opened page holds the focus with none of its controls focused, so Tab
  /// would start inside it, and a long feed never gives the navigation a turn.
  KeyEventResult _onPageKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.tab ||
        DabblerWindowSize.of(context).isPhone) {
      return KeyEventResult.ignored;
    }
    final bool first = !_tabbed;
    _tabbed = true;
    if (!first ||
        HardwareKeyboard.instance.isShiftPressed ||
        FocusManager.instance.primaryFocus is! FocusScopeNode) {
      return KeyEventResult.ignored;
    }
    final FocusNode? entry = _navigation.traversalDescendants.firstOrNull;
    if (entry == null) return KeyEventResult.ignored;
    entry.requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final bool phone = DabblerWindowSize.of(context).isPhone;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return ColoredBox(
      color: DabblerColors.of(
        context,
      ).bgPrimary.withValues(alpha: widget.pushed ? 0 : 1),
      child: DabblerWheelArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // One slot at every size, so the page is always the second child.
            KeyedSubtree(
              key: const ValueKey<String>('dabbler-app-frame/navigation'),
              // Groups, so Tab walks the navigation before the page.
              child: FocusTraversalGroup(
                child: Focus(
                  focusNode: _navigation,
                  onFocusChange: (bool within) {
                    if (within) _tabbed = true;
                  },
                  child: phone
                      ? const SizedBox.shrink()
                      : DabblerWheelAside(child: widget.navigation),
                ),
              ),
            ),
            Expanded(
              key: const ValueKey<String>('dabbler-app-frame/page'),
              // Its own semantics node: a route's barrier drops everything
              // painted before it up to the nearest one, and the navigation is
              // painted before the page.
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onKeyEvent: _onPageKey,
                  child: FocusTraversalGroup(
                    child: ClipRect(
                      clipBehavior: widget.pushed && !phone
                          ? Clip.hardEdge
                          : Clip.none,
                      child: MediaQuery.removePadding(
                        context: context,
                        // The navigation stands in that side's inset and pads
                        // it.
                        removeLeft: !phone && !rtl,
                        removeRight: !phone && rtl,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
