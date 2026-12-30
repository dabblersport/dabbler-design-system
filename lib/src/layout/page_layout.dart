import 'package:flutter/widgets.dart';

import '../navigation/side_navigation.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import 'app_frame.dart';
import 'form_panel.dart';
import 'page.dart';
import 'wheel_area.dart';
import 'window_size.dart';

/// The eight kinds of page (Web layout 1, `WEB-LAYOUT.md` §3). Every page is
/// exactly one of them, and names it instead of setting a width.
enum DabblerPageType {
  /// Home, a hashtag, a post: a column, and a side panel on wide.
  feed(column: 600, side: 320),

  /// Venues, Play, Classes, search, favourites, history: rows of cards
  /// ([DabblerCardGridBuilder]) across the content width.
  cards(column: DabblerAppFrame.maxContentWidth),

  /// Game, venue, class, course, meetup, squad: a column with its action bar
  /// under it, and on wide a card that stays in view in place of the bar.
  details(column: 640, side: 360),

  /// Create, edit, report, support: a panel in the centre
  /// ([DabblerFormPanel]).
  form(column: 560),

  /// Messages, notifications, settings: the list or the open item, and on wide
  /// the list beside the item. Built with [DabblerPageLayout.listAndDetail].
  listAndDetail(column: 640, side: 360, sideFirst: true, fillsWide: true),

  /// Any profile: a column, and on wide the person card and figures beside the
  /// tabs and content.
  profile(column: 640, side: 360, sideFirst: true, fillsWide: true),

  /// Privacy, terms, licences, an article: a text column.
  reading(column: 680),

  /// Sign-in, onboarding, error, update required: a narrow centred column.
  focus(column: DabblerPage.readableWidth);

  const DabblerPageType({
    required this.column,
    this.side,
    this.sideFirst = false,
    this.fillsWide = false,
  });

  /// The content column, on medium, and on wide with no side pane.
  final double column;

  /// The second pane on wide, for a type that has one.
  final double? side;

  /// Whether the second pane stands at the inline start of the column.
  final bool sideFirst;

  /// Whether the column beside the second pane takes the rest of the content
  /// width instead of keeping [column].
  final bool fillsWide;
}

/// Lays a page out by its [DabblerPageType] at every window size
/// (Web layout 1, `WEB-LAYOUT.md` §3).
///
/// The default constructor is a whole page on [DabblerPage]: a [topBar] and a
/// [bottomBar] as wide as the content, and the [child] with its optional
/// [side] between them. [DabblerPageLayout.bare] is the content alone, for a
/// page that already is a page (a [DabblerListingPage], a detail page).
///
/// On a phone the page is full width and [side] is not built: the phone design
/// is the source for what the page holds, so [child] draws it. Ask
/// [showsSide] to leave a part out of the column when the pane has it.
///
/// Where a wide window is still too narrow for both panes at their widths, the
/// second pane keeps its width and the column takes what is left. A
/// [DabblerPageType.details] page does that only down to [minDetailsColumn];
/// under it the page is the medium one, a column with its action bar. (A menu
/// of 240, 640, a gap and 360 need 1264; a window of 1024 would leave the
/// column narrower than a phone.)
class DabblerPageLayout extends StatelessWidget {
  /// A whole page: bars, background, safe areas and keyboard.
  const DabblerPageLayout({
    super.key,
    required this.type,
    required this.child,
    this.side,
    this.topBar,
    this.bottomBar,
    this.resizeForKeyboard = true,
    this.phoneColumn = false,
  }) : _bare = false,
       _list = null,
       _detail = null,
       _emptyDetail = null,
       assert(
         type != DabblerPageType.listAndDetail,
         'use DabblerPageLayout.listAndDetail',
       );

  /// The content alone: centred at the type's width, with its second pane.
  const DabblerPageLayout.bare({
    super.key,
    required this.type,
    required this.child,
    this.side,
  }) : _bare = true,
       phoneColumn = false,
       topBar = null,
       bottomBar = null,
       resizeForKeyboard = true,
       _list = null,
       _detail = null,
       _emptyDetail = null,
       assert(
         type != DabblerPageType.listAndDetail,
         'use DabblerPageLayout.listAndDetail',
       );

  /// A list and its open item: one at a time under wide, side by side on wide.
  ///
  /// [detail] null means nothing is open: the list shows alone under wide, and
  /// [emptyDetail], which says so, stands beside it on wide. The list keeps its
  /// scroll while an item covers it.
  ///
  /// [bare] is for panes that are pages themselves, each with its own header
  /// and safe area: the layout then adds only the page ground around them.
  const DabblerPageLayout.listAndDetail({
    super.key,
    required Widget list,
    required Widget? detail,
    required Widget emptyDetail,
    this.topBar,
    this.bottomBar,
    this.resizeForKeyboard = true,
    bool bare = false,
  }) : type = DabblerPageType.listAndDetail,
       phoneColumn = false,
       _bare = bare,
       assert(!bare || (topBar == null && bottomBar == null)),
       child = emptyDetail,
       side = null,
       _list = list,
       _detail = detail,
       _emptyDetail = emptyDetail;

  /// Which kind of page this is.
  final DabblerPageType type;

  /// The content column.
  final Widget child;

  /// The second pane, on a wide window. Null hides it and the column stays
  /// centred.
  final Widget? side;

  /// The page header, as wide as the content.
  final Widget? topBar;

  /// The action bar at the bottom of the column. A [DabblerPageType.details]
  /// page drops it on wide when it has a [side], which holds the action there.
  final Widget? bottomBar;

  /// See [DabblerPage.resizeForKeyboard].
  final bool resizeForKeyboard;

  /// Whether the phone layout keeps the design's phone column
  /// ([DabblerPage.readableWidth]) in a window wider than that: a phone on its
  /// side. Off, it fills the window.
  final bool phoneColumn;

  final bool _bare;
  final Widget? _list;
  final Widget? _detail;
  final Widget? _emptyDetail;

  /// Between the column and the second pane.
  static const double paneGap = DabblerSpacing.space8;

  /// Whether [type] draws its second pane in the window [context] is in.
  static bool showsSide(BuildContext context, DabblerPageType type) {
    final double? side = type.side;
    if (side == null || !DabblerWindowSize.of(context).isWide) return false;
    return type != DabblerPageType.details ||
        MediaQuery.sizeOf(context).width -
                DabblerSideNavigation.menuWidth -
                pageMargin * 2 -
                paneGap -
                side >=
            minDetailsColumn;
  }

  /// Between the two panes of a [DabblerPageType.details] page and the edges of
  /// the space they stand in.
  static const double pageMargin = DabblerSpacing.space8;

  /// The narrowest the column of a [DabblerPageType.details] page gets beside
  /// its card.
  static const double minDetailsColumn = DabblerPage.readableWidth;

  /// The content width of a [type] page: [double.infinity] for the full width
  /// of a phone, or the phone column with [phoneColumn].
  static double contentWidthOf(
    DabblerWindowSize size,
    DabblerPageType type, {
    bool hasSide = false,
    bool phoneColumn = false,
  }) {
    if (size.isPhone) {
      return phoneColumn ? DabblerPage.readableWidth : double.infinity;
    }
    final double? side = type.side;
    // Cards fill the space left of a medium window; only wide caps them.
    if (type == DabblerPageType.cards && !size.isWide) return double.infinity;
    if (!size.isWide || side == null || !hasSide) return type.column;
    return type.fillsWide
        ? DabblerAppFrame.maxContentWidth
        : type.column + paneGap + side;
  }

  @override
  Widget build(BuildContext context) {
    final DabblerWindowSize size = DabblerWindowSize.of(context);
    if (type == DabblerPageType.form) {
      return DabblerFormPanel(
        child: _bare
            ? child
            : DabblerPage(
                topBar: topBar,
                bottomBar: bottomBar,
                resizeForKeyboard: resizeForKeyboard,
                maxContentWidth: size.isPhone && phoneColumn
                    ? DabblerPage.readableWidth
                    : double.infinity,
                body: child,
              ),
      );
    }
    final bool listed = _list != null;
    final bool two = showsSide(context, type) && (listed || side != null);
    final double width = contentWidthOf(
      size,
      type,
      hasSide: two,
      phoneColumn: phoneColumn,
    );

    final double margin = two && type == DabblerPageType.details
        ? pageMargin
        : 0;

    final Widget panes = _Panes(
      sideWidth: type.side ?? 0,
      side: listed
          ? _list
          : two
          ? side
          : null,
      sideFirst: type.sideFirst,
      showSide: two || (listed && _detail == null),
      showMain: two || !listed || _detail != null,
      main: listed ? (_detail ?? _emptyDetail!) : child,
      apart: type.fillsWide,
    );
    final Widget body = Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: panes,
    );

    if (_bare) {
      final Widget centred = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width + margin * 2),
          child: body,
        ),
      );
      return DabblerWheelArea(
        child: listed
            ? ColoredBox(
                color: DabblerColors.of(context).bgPrimary,
                child: centred,
              )
            : centred,
      );
    }
    return DabblerWheelArea(
      child: DabblerPage(
        topBar: margin == 0 || topBar == null
            ? topBar
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: pageMargin),
                child: topBar,
              ),
        bottomBar: type == DabblerPageType.details && two ? null : bottomBar,
        resizeForKeyboard: resizeForKeyboard,
        maxContentWidth: width + margin * 2,
        body: body,
      ),
    );
  }
}

/// The column and the second pane, each in one keyed slot, so a resize moves
/// neither to another parent.
class _Panes extends StatelessWidget {
  const _Panes({
    required this.side,
    required this.sideWidth,
    required this.sideFirst,
    required this.showSide,
    required this.showMain,
    required this.main,
    required this.apart,
  });

  final Widget? side;
  final double sideWidth;
  final bool sideFirst;
  final bool showSide;
  final bool showMain;
  final Widget main;

  /// Whether each pane stands on its own: Tab finishes one before it goes to
  /// the other, and the wheel over a pane's header scrolls that pane.
  final bool apart;

  Widget _pane(Widget child) => apart
      ? FocusTraversalGroup(child: DabblerWheelArea(child: child))
      : child;

  static const Key _mainKey = ValueKey<String>('dabbler-page/main');
  static const Key _sideKey = ValueKey<String>('dabbler-page/side');

  @override
  Widget build(BuildContext context) {
    final bool both = showSide && showMain && side != null;
    final Widget column = Expanded(
      key: _mainKey,
      flex: showMain ? 1 : 0,
      child: showMain ? _pane(main) : const SizedBox.shrink(),
    );
    final List<Widget> pane = <Widget>[
      if (side != null)
        // A pane alone fills the row; beside the column it has its width; and
        // covered by the column it stays alive, offstage and taking no room.
        Flexible(
          key: _sideKey,
          flex: showSide && !both ? 1 : 0,
          fit: FlexFit.tight,
          child: Visibility(
            visible: showSide,
            maintainState: true,
            child: SizedBox(
              width: showSide && !both ? null : sideWidth,
              child: _pane(side!),
            ),
          ),
        ),
    ];
    const Widget gap = SizedBox(width: DabblerPageLayout.paneGap);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (sideFirst) ...<Widget>[...pane, if (both) gap],
        column,
        if (!sideFirst) ...<Widget>[if (both) gap, ...pane],
      ],
    );
  }
}
