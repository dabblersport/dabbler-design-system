import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../interaction/focus_semantics.dart';
import '../controls/fab.dart';
import '../foundations/icon.dart';
import '../interaction/pointer_target.dart';
import '../overlays/tooltip.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_dark_provisional.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_home_frame.dart';
import '../tokens/dabbler_motion.dart';
import '../tokens/dabbler_type.dart';
import 'bottom_bar.dart';
import 'create_menu.dart';
import 'top_bar.dart' show DabblerWordmark;

/// The main navigation on a window wider than a phone (Web layout 1,
/// `WEB-LAYOUT.md` §2): [DabblerNavigationBottomBar] turned on its side.
///
/// It takes the bar's own items and create entries and draws them in the bar's
/// own language: the detached brand action, now on top, then the brand pill
/// whose active destination is the card-surface chip. [extended] false is the
/// medium window's rail, icons only and [railWidth] wide; true is the wide
/// window's menu, [menuWidth] wide, with the wordmark and every name.
///
/// It is a child of the frame ([DabblerAppFrame]), which puts it on the inline
/// start, so in Arabic it stands on the right.
class DabblerSideNavigation extends StatefulWidget {
  /// Creates the navigation.
  const DabblerSideNavigation({
    super.key,
    required this.items,
    required this.active,
    required this.onSelect,
    required this.extended,
    this.actionIcon = 'add',
    this.actionLabel = 'Create',
    this.closeLabel = 'Close menu',
    this.createItems = DabblerNavigationBottomBar.defaultCreateItems,
    this.menuOpen = false,
    this.onAction,
    this.onCreate,
    this.semanticLabel,
  });

  /// The destinations, the bottom bar's list in the bottom bar's order.
  final List<DabblerNavigationItem> items;

  /// The current destination's id.
  final String? active;

  /// Called with the pressed destination's id.
  final ValueChanged<String> onSelect;

  /// Names beside the icons (wide), or icons only (medium).
  final bool extended;

  /// The create action's glyph.
  final String actionIcon;

  /// The create action's name: drawn when [extended], announced always.
  final String actionLabel;

  /// The action's accessible name while the menu is open.
  final String closeLabel;

  /// The create menu's entries.
  final List<DabblerNavigationCreateItem> createItems;

  /// Whether the create menu is open. The owner holds it, as with the bar, so
  /// it survives a resize.
  final bool menuOpen;

  /// Called with the menu's next state: the action, a press outside, or Esc.
  final ValueChanged<bool>? onAction;

  /// Called with the pressed create entry's id.
  final ValueChanged<String>? onCreate;

  /// The navigation landmark's accessible name.
  final String? semanticLabel;

  /// The rail, on a medium window.
  static const double railWidth = 80;

  /// The menu, on a wide window.
  static const double menuWidth = 240;

  /// One create tile, as the phone frame measures it: 83 wide.
  static const double createTileWidth = 83;

  /// The brand panel's inset around its destinations, the bar's own.
  static const double panelPadding = DabblerSpacing.space3;

  /// The share of the card surface a hovered destination takes.
  static const double hoverShare = 0.14;

  /// The brand panel's corner: concentric with the chips inside it.
  static const double panelRadius = DabblerSizing.navItem / 2 + panelPadding;

  /// An unselected destination's ink on the brand panel: the bottom bar's own
  /// tone, unless it would leave the name under 4.5:1 (a light Play or Classes
  /// tab, and every dark theme). Then white, or the near-black.
  static Color inkOnPanel(DabblerColors colors) =>
      <Color>[
        colors.borderDefault,
        colors.onBrand,
        DabblerProvisionalDark.artworkShade,
      ].firstWhere(
        (Color c) => _contrast(c, colors.brandPrimary) >= 4.5,
        orElse: () => colors.onBrand,
      );

  static double _contrast(Color a, Color b) {
    final double x = a.computeLuminance(), y = b.computeLuminance();
    return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
  }

  /// The create action, for tests.
  static const Key actionKey = ValueKey<String>('dabbler-side-nav-action');

  /// A destination, for tests.
  static Key itemKeyFor(String id) =>
      ValueKey<String>('dabbler-side-nav-item/$id');

  @override
  State<DabblerSideNavigation> createState() => _DabblerSideNavigationState();
}

class _DabblerSideNavigationState extends State<DabblerSideNavigation> {
  final LayerLink _link = LayerLink();
  // Always showing; its child is empty while the menu is closed. Showing and
  // hiding it would have to wait for the end of the frame.
  final OverlayPortalController _portal = OverlayPortalController()..show();
  final FocusNode _actionNode = FocusNode(debugLabel: 'side nav create');
  final FocusScopeNode _menuScope = FocusScopeNode(debugLabel: 'create menu');
  List<FocusNode> _nodes = <FocusNode>[];

  @override
  void initState() {
    super.initState();
    _syncNodes();
    if (widget.menuOpen) _focusMenu();
  }

  @override
  void didUpdateWidget(DabblerSideNavigation old) {
    super.didUpdateWidget(old);
    _syncNodes();
    if (widget.menuOpen == old.menuOpen) return;
    if (widget.menuOpen) {
      _focusMenu();
    } else if (_menuScope.hasFocus) {
      _actionNode.requestFocus();
    }
  }

  @override
  void dispose() {
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    _actionNode.dispose();
    _menuScope.dispose();
    super.dispose();
  }

  void _syncNodes() {
    final int count = widget.items.length;
    if (_nodes.length == count) return;
    for (final FocusNode n in _nodes.skip(count)) {
      n.dispose();
    }
    _nodes = <FocusNode>[
      ..._nodes.take(count),
      for (int i = _nodes.length; i < count; i++)
        FocusNode(debugLabel: 'side nav item $i'),
    ];
  }

  /// The open menu takes the keyboard: Tab walks its tiles and Esc closes it.
  void _focusMenu() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && widget.menuOpen) _menuScope.requestFocus();
  });

  /// Up and Down walk the destinations; Home and End jump to the ends.
  KeyEventResult _onItemsKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || _nodes.isEmpty) return KeyEventResult.ignored;
    final int at = _nodes.indexWhere((FocusNode n) => n.hasFocus);
    final int count = _nodes.length;
    final int? to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => (at + 1) % count,
      LogicalKeyboardKey.arrowUp => (at - 1 + count) % count,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => count - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _nodes[to].requestFocus();
    return KeyEventResult.handled;
  }

  KeyEventResult _onMenuKey(FocusNode _, KeyEvent event) {
    if (!widget.menuOpen ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    widget.onAction?.call(false);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final bool extended = widget.extended;
    final EdgeInsets inset = MediaQuery.paddingOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double side = rtl ? inset.right : inset.left;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bgPrimary,
          border: BorderDirectional(
            end: BorderSide(
              color: colors.borderDefault,
              width: DabblerSizing.borderDefault,
            ),
          ),
        ),
        child: SizedBox(
          width:
              side +
              (extended
                  ? DabblerSideNavigation.menuWidth
                  : DabblerSideNavigation.railWidth),
          child: FocusTraversalGroup(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.only(
                start: side,
                top: inset.top + DabblerSpacing.space8,
                bottom: inset.bottom + DabblerSpacing.space8,
              ),
              child: Padding(
                padding: extended
                    ? const EdgeInsetsDirectional.symmetric(
                        horizontal: DabblerSpacing.space6,
                      )
                    : EdgeInsetsDirectional.zero,
                child: Column(
                  crossAxisAlignment: extended
                      ? CrossAxisAlignment.stretch
                      : CrossAxisAlignment.center,
                  children: <Widget>[
                    if (extended)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: DabblerSpacing.space3,
                          bottom: DabblerSpacing.space8,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: DabblerWordmark(
                            color: colors.brandPrimary,
                            size: DabblerHomeFrame.logoSize,
                          ),
                        ),
                      ),
                    KeyedSubtree(
                      key: const ValueKey<String>('action'),
                      child: _action(colors),
                    ),
                    const SizedBox(height: DabblerSpacing.space6),
                    KeyedSubtree(
                      key: const ValueKey<String>('items'),
                      child: _items(colors),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _named(String name, Widget child) => widget.extended
      ? child
      : DabblerTooltip(
          message: name,
          placement: DabblerTooltipPlacement.end,
          child: child,
        );

  TextStyle _label(Color color) => DabblerType.subheadline
      .resolveForDirection(Directionality.of(context))
      .copyWith(color: color, fontWeight: DabblerType.medium);

  Widget _items(DabblerColors colors) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _onItemsKey,
    child: Container(
      padding: const EdgeInsets.all(DabblerSideNavigation.panelPadding),
      decoration: BoxDecoration(
        color: colors.brandPrimary,
        borderRadius: BorderRadius.circular(DabblerSideNavigation.panelRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.extended
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        spacing: DabblerSpacing.space2,
        children: <Widget>[
          for (final (int i, DabblerNavigationItem item)
              in widget.items.indexed)
            _item(colors, item, _nodes[i]),
        ],
      ),
    ),
  );

  Widget _item(DabblerColors colors, DabblerNavigationItem item, FocusNode n) {
    final bool active = item.id == widget.active;
    // The bar's two inks: the brand on the chip, a readable one on the brand.
    final Color onPanel = DabblerSideNavigation.inkOnPanel(colors);
    final Color ink = active ? colors.brandPrimary : onPanel;
    final Widget glyph = DabblerNavigationItemBadge.wrap(
      item: item,
      colors: colors,
      glyph: DabblerIcon(
        item.icon,
        weight: active ? DabblerIconWeight.bold : DabblerIconWeight.linear,
        size: DabblerSizing.iconMd,
        color: ink,
      ),
    );
    void select() => widget.onSelect(item.id);
    return _named(
      item.label,
      Semantics(
        key: DabblerSideNavigation.itemKeyFor(item.id),
        container: true,
        button: true,
        selected: active,
        label: DabblerNavigationItemBadge.semanticLabel(item),
        onTap: select,
        child: DabblerFocusSemantics(
          child: ExcludeSemantics(
            child: DabblerPointerTarget(
              focusNode: n,
              ringColor: onPanel,
              onTap: select,
              borderRadius: DabblerRadius.pillAll,
              builder: (BuildContext context, bool hovered) =>
                  AnimatedContainer(
                    duration: DabblerMotion.durationOf(
                      context,
                      DabblerMotion.base,
                    ),
                    curve: DabblerMotion.easeOut,
                    width: widget.extended ? null : DabblerSizing.navItem,
                    constraints: const BoxConstraints(
                      minHeight: DabblerSizing.navItem,
                    ),
                    padding: widget.extended
                        ? const EdgeInsetsDirectional.symmetric(
                            horizontal: DabblerSpacing.space5,
                          )
                        : EdgeInsetsDirectional.zero,
                    decoration: BoxDecoration(
                      color: active
                          ? colors.surfaceCard
                          : colors.surfaceCard.withValues(
                              alpha: hovered
                                  ? DabblerSideNavigation.hoverShare
                                  : 0,
                            ),
                      borderRadius: DabblerRadius.pillAll,
                    ),
                    child: Row(
                      mainAxisAlignment: widget.extended
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      spacing: widget.extended ? DabblerSpacing.space4 : 0,
                      children: <Widget>[
                        glyph,
                        if (widget.extended)
                          Expanded(
                            child: Text(
                              item.label,
                              style: _label(ink),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _action(DabblerColors colors) {
    final bool open = widget.menuOpen;
    void toggle() => widget.onAction?.call(!open);
    final Widget button = Semantics(
      key: DabblerSideNavigation.actionKey,
      container: true,
      button: true,
      expanded: open,
      label: open ? widget.closeLabel : widget.actionLabel,
      onTap: toggle,
      child: DabblerFocusSemantics(
        child: ExcludeSemantics(
          child: DabblerPointerTarget(
            focusNode: _actionNode,
            onTap: toggle,
            borderRadius: DabblerRadius.pillAll,
            builder: (BuildContext context, bool hovered) => AnimatedContainer(
              duration: DabblerMotion.durationOf(context, DabblerMotion.base),
              curve: DabblerMotion.easeOut,
              height: DabblerFab.size,
              width: widget.extended ? null : DabblerFab.size,
              padding: widget.extended
                  ? const EdgeInsetsDirectional.symmetric(
                      horizontal: DabblerSpacing.space6,
                    )
                  : EdgeInsetsDirectional.zero,
              decoration: BoxDecoration(
                color: hovered ? colors.brandPrimaryHover : colors.brandPrimary,
                borderRadius: DabblerRadius.pillAll,
                // D-031: the bar's action is a FAB and carries its shadow.
                boxShadow: DabblerFab.shadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: widget.extended
                    ? DabblerNavigationBottomBar.activeGap
                    : 0,
                children: <Widget>[
                  AnimatedRotation(
                    turns: open
                        ? DabblerNavigationBottomBar.actionOpenTurns
                        : 0,
                    duration: DabblerMotion.durationOf(
                      context,
                      DabblerMotion.slow,
                    ),
                    curve: DabblerMotion.easeOut,
                    child: DabblerIcon(
                      widget.actionIcon,
                      weight: DabblerIconWeight.bold,
                      size: DabblerNavigationBottomBar.glyph26,
                      color: colors.onBrand,
                    ),
                  ),
                  if (widget.extended)
                    Flexible(
                      child: Text(
                        widget.actionLabel,
                        style: _label(colors.onBrand),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onMenuKey,
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: _menu,
          child: _named(widget.actionLabel, button),
        ),
      ),
    );
  }

  /// The menu beside its button, over a transparent barrier: a press anywhere
  /// else closes it and does nothing more.
  Widget _menu(BuildContext context) {
    if (!widget.menuOpen) return const SizedBox.shrink();
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final int columns = widget.createItems.length.clamp(
      1,
      DabblerNavigationBottomBar.createColumns,
    );
    const double gap = DabblerSpacing.space4;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onAction?.call(false),
            ),
          ),
        ),
        Positioned(
          width:
              columns * DabblerSideNavigation.createTileWidth +
              (columns - 1) * DabblerNavigationBottomBar.createGridGap +
              DabblerSpacing.space4 * 2,
          child: CompositedTransformFollower(
            link: _link,
            targetAnchor: AlignmentDirectional.topEnd.resolve(
              Directionality.of(context),
            ),
            followerAnchor: AlignmentDirectional.topStart.resolve(
              Directionality.of(context),
            ),
            offset: Offset(rtl ? -gap : gap, 0),
            child: FocusScope(
              node: _menuScope,
              onKeyEvent: _onMenuKey,
              child: DabblerNavigationCreateMenu(
                items: widget.createItems,
                growFrom: AlignmentDirectional.topStart,
                onCreate: (String id) => widget.onCreate?.call(id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
