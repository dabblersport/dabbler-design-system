import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../interaction/expanded_hit_area.dart';
import '../interaction/focus_ring.dart';
import '../tokens/dabbler_motion.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_home_frame.dart';
import '../tokens/dabbler_type.dart';
import 'tabs_label_fit.dart';

export 'tabs_label_fit.dart';

/// The two treatments a [DabblerTabs] can take, transcribed from the `variant`
/// union in `components/layout/Tabs.d.ts`.
enum DabblerTabsVariant {
  /// Content tabs: a 2px brand indicator riding over a 1px `--faint` rail.
  /// The default, and the one for "a game's overview / players / chat".
  underline,

  /// A `--surface-sunken` pill track whose selected tab is a solid brand
  /// fill. For two or three peer views; always full width.
  segmented,

  /// [segmented]'s track with a **card-coloured thumb** under the selected
  /// segment, for the Auto / Manual mode switch (`LocationModeSwitch`,
  /// `Location.dc.html:1270` "Sunken track, card thumb, 39px segments inside
  /// a 45px target"). Same geometry as [segmented]; only the colours differ
  /// — see [DabblerTabs] *Card thumb*.
  segmentedCard,

  /// The Home Feed's tab rail, as the frame measures it
  /// (`home-design-measure.md` section 5): label-width tabs 21 apart, every
  /// label at the regular weight (active differs by ink and underline only),
  /// 10 under the label and a 3px brand underline over the 1px `--faint`
  /// rail — a 33 tall strip (36 in Arabic, whose leading is 23). The 45px
  /// target is kept as a hit-test-only area around each label.
  feed,

  /// The listing screens' tab rail (`Listings.dc.html:91-95`): label-width
  /// tabs 21 apart, 15/20 at weight **600** when active and **500** otherwise,
  /// 9 under the label and the 2px brand underline over the 1px `--faint`
  /// rail — a 32 tall strip (the underline above the rail, not over it). As
  /// [feed], the 45px target is a hit-test-only
  /// area around each label.
  listing,
}

/// One tab, transcribed from `TabItem` in `components/layout/Tabs.d.ts`.
///
/// ## `icon` and `badge` are slots, not names
///
/// The source's `TabItem.icon` is an **Iconsax name string** rendered through
/// `components/foundations/Icon.jsx`, and `TabItem.badge` is rendered through
/// `components/surfaces/Badge.jsx`. Neither of those components exists in this
/// package yet — Icon is blocked on the Iconsax dependency, which is a `cto`
/// hand-off, and Badge is a separate ticket in the cut. Carrying a bare
/// `String` icon name here would be an API this package cannot honour, so both
/// are taken as [Widget] slots the caller fills. When Icon and Badge land, the
/// caller passes `DabblerIcon(...)` / `DabblerBadge(...)` into these same slots
/// and nothing in this file changes.
///
/// The source switches the icon to its `bold` weight on the active tab and
/// renders it at 18px ([DabblerSizing.iconSm]); with a slot, that choice moves
/// to the caller, which is why [DabblerTabs] does not size or re-tint the
/// widget it is given beyond inheriting the label's colour.
@immutable
class DabblerTabItem {
  /// Creates a tab.
  ///
  /// [id] is the identity the panel is matched on — see [DabblerTabPanel] —
  /// and must be unique within one [DabblerTabs].
  const DabblerTabItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
  });

  /// The tab's identity. `TabPanel` renders when its own `id` equals the
  /// tabs' `value`, so this string — not the tab's position — decides which
  /// panel shows.
  final String id;

  /// The tab's text. Sentence case, one or two words
  /// (`Tabs.prompt.md` — *Composition rules*).
  final String label;

  /// Optional leading widget, drawn before the label. See the class doc: the
  /// source takes an Iconsax **name**; this package takes the widget.
  final Widget? icon;

  /// Optional trailing widget, drawn after the label — a count. See the class
  /// doc: the source takes a `Badge` child; this package takes the widget.
  final Widget? badge;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DabblerTabItem &&
          other.id == id &&
          other.label == label &&
          other.icon == icon &&
          other.badge == badge;

  @override
  int get hashCode => Object.hash(id, label, icon, badge);

  @override
  String toString() => 'DabblerTabItem($id)';
}

/// Tabs — **content** tabs, switching between panels inside one screen.
///
/// Transcribed from `components/layout/Tabs.jsx`, `Tabs.d.ts` and
/// `Tabs.prompt.md`, with the measurements confirmed against the rendered
/// specimen `components/controls/buttons.card.html:140-165` (unverified: file not mirrored).
///
/// Deliberately **not** a navigation bar. The source is explicit that
/// `NavigationTabBar` / `NavigationBottomBar` switch top-level app sections and
/// that *"never use one for the other's job"*; this switches panels of one
/// object — a game's overview / players / chat, a profile's stats / games /
/// mutuals.
///
/// ## Identity, not position
///
/// The active tab is the one whose [DabblerTabItem.id] equals [value], and
/// [DabblerTabPanel] renders on the same `id == value` test
/// (`Tabs.jsx:30, 147`). Reordering [items] therefore never changes which panel
/// is shown. A [value] that matches nothing falls back to the first tab, which
/// is what the source's `Math.max(0, findIndex(...))` does with `findIndex`'s
/// `-1`.
///
/// ## Controlled, like the source
///
/// This widget holds no selection state. It reports [onChanged] and redraws
/// when the caller passes a new [value] — the same contract as the source's
/// `value` / `onChange` pair. A null [onChanged] leaves the tabs inert but
/// visually unchanged, matching the source's optional handler.
///
/// ## Measurements
///
/// | | underline | segmented |
/// |---|---|---|
/// | height | 45 ([DabblerSizing.touchTargetMin]) | 45 track |
/// | gap | 15 ([DabblerSpacing.space5]) | 3 ([DabblerSpacing.space1]) |
/// | indicator | 2px [DabblerColors.brandPrimary] | — (solid fill) |
/// | rail | 1px [DabblerColors.bgTertiary] (`--faint`) | — |
/// | track | — | [DabblerColors.surfaceSunken], [DabblerRadius.pill] |
///
/// ## Card thumb ([DabblerTabsVariant.segmentedCard])
///
/// Read from `Location.dc.html` (Claude Design project 60c6ce9d, synced
/// 2026-10-21): the track is `background: var(--surface-sunken)` (`:539`),
/// and each segment is painted by `:1169` as
/// `bg: on ? var(--surface-card) : transparent`,
/// `fg: on ? var(--ink) : var(--muted)`. `--ink` is `--color-text-primary`
/// and `--muted` is `--color-text-tertiary` (`:29`). The source gives the
/// thumb no border and no shadow (`:541`), so none is drawn. Selected:
/// [DabblerColors.surfaceCard] with [DabblerColors.textPrimary]; unselected:
/// transparent with [DabblerColors.textTertiary].
///
/// Labels are [DabblerType.subheadline] at [DabblerType.medium] when active and
/// [DabblerType.regular] otherwise. Flat throughout: no shadow, no gradient.
///
/// ## Keyboard — roving focus
///
/// Only the active tab is in the tab order ([FocusNode.skipTraversal] on every
/// other), so one Tab press enters the strip and the next leaves it. Inside it,
/// the arrow keys **move and select**, wrapping at both ends, and Home / End
/// jump to the ends. Every tab carries the shared [DabblerFocusRing]; no tab
/// draws a ring of its own.
///
/// ## RTL
///
/// Nothing in this file names `left` or `right`. Visual order reverses with
/// normal flow; the indicator is measured from the **inline start** and
/// positioned with [AnimatedPositionedDirectional]; the scroller is nudged
/// along the same inline-start axis; and the arrow keys swap, so
/// [LogicalKeyboardKey.arrowLeft] advances under RTL. That is the source's own
/// rule (`Tabs.jsx:64-69`, `Tabs.prompt.md` — *RTL behaviour*).
///
/// ## Long segmented labels (DS gaps 6, item 8)
///
/// A segmented strip splits its width evenly, so a long label — routinely an
/// Arabic one — used to ellipsise. [labelFit] set to
/// [DabblerTabsLabelFit.fit] never truncates: all labels scale down together
/// to a [DabblerType.footnote] floor, and below that the track scrolls
/// horizontally with the active segment kept in view. The default stays
/// [DabblerTabsLabelFit.ellipsis] so existing strips render exactly as before.
/// `test/layout/tabs_label_fit_test.dart` reproduces the truncation with a
/// narrow Arabic strip before asserting the fix, in both directions.
class DabblerTabs extends StatefulWidget {
  /// Creates a tab strip.
  const DabblerTabs({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.variant = DabblerTabsVariant.underline,
    this.scrollable = false,
    this.fullWidth = false,
    this.label,
    this.allowNoSelection = false,
    this.labelFit = DabblerTabsLabelFit.ellipsis,
    this.padding = EdgeInsets.zero,
    this.mutedInactive = false,
    this.strongLabels = false,
    this.roomyTrack = false,
    this.naturalLine = false,
  });

  /// Listing labels at `line-height: normal` instead of `15/20` — the Classes
  /// history tabs (`Classes & Courses.dc.html` 6A): the face's own line, 17 in
  /// Glory and 21 in Meral Sans.
  final bool naturalLine;

  /// Glory's natural line at 15.
  static const double naturalLatin = 17;

  /// Meral Sans's natural line at 15.
  static const double naturalArabic = 21;

  /// Draws the segmented pills at the full 45 in a 51 track, as the design
  /// export renders them (`Sport Profile v2.dc.html`: `min-height:45px` tabs
  /// inside `--space-1` of padding), instead of 39 in 45. Segmented only;
  /// default false keeps every other strip as it was.
  final bool roomyTrack;

  /// Draws the inactive labels in [DabblerColors.textTertiary] (`--muted`)
  /// rather than [DabblerColors.textSecondary]: the Classes listing rail
  /// (`Classes & Courses.dc.html` 1A–1C, `color:var(--muted)`). Default
  /// false keeps every other strip as it was. On a segmented strip it needs
  /// [roomyTrack], the design's own segmented look.
  final bool mutedInactive;

  /// The `feed` strip with the Profiles frame's label weights (KAN-1113):
  /// semibold when active, medium otherwise, over a 2px underline that sits on
  /// the rail. The Home Feed's are regular, with a 3px one.
  final bool strongLabels;

  /// Inline padding around the tabs themselves. The 1px rail still spans the
  /// strip's full extent, so the Home Feed's hairline can run edge to edge
  /// while its tabs start at the 18 gutter. Underline and
  /// [DabblerTabsVariant.feed] only; default none.
  final EdgeInsetsGeometry padding;

  /// What a [DabblerTabsVariant.segmented] strip does with labels too long
  /// for their segment. The default, [DabblerTabsLabelFit.ellipsis], is the
  /// previous behaviour; [DabblerTabsLabelFit.fit] never truncates (scale
  /// down to a [DabblerType.footnote] floor, then scroll) and
  /// [DabblerTabsLabelFit.scroll] keeps the size and scrolls. Ignored by the
  /// underline variant.
  final DabblerTabsLabelFit labelFit;

  /// Lets a null [value] mean **no tab is selected**: every tab draws
  /// inactive, no indicator is shown, and [DabblerTabItem.id]s are reported as
  /// unselected to assistive technology. The first tab stays the keyboard entry
  /// point; an arrow key or Home/End from there selects as usual.
  ///
  /// Default false, which keeps the source's `Math.max(0, findIndex(...))`
  /// behaviour (`Tabs.jsx:31`): null, like any unmatched value, selects the
  /// first tab. A non-null value that matches no item selects the first tab
  /// either way.
  final bool allowNoSelection;

  /// The tabs, in visual order. `items` in the source, defaulting to empty.
  final List<DabblerTabItem> items;

  /// The active [DabblerTabItem.id]. A value matching no item selects the
  /// first tab — except null under [allowNoSelection], which selects none.
  final String? value;

  /// Called with the newly selected id on tap, arrow key, Home or End.
  final ValueChanged<String>? onChanged;

  /// `underline` content tabs, or a `segmented` pill track.
  final DabblerTabsVariant variant;

  /// Turns the strip into a horizontal scroller that keeps the active tab in
  /// view. Ignored by [DabblerTabsVariant.segmented], which the source always
  /// lays out full width.
  final bool scrollable;

  /// Splits the available width evenly between the tabs. Always true in
  /// effect for [DabblerTabsVariant.segmented].
  final bool fullWidth;

  /// The accessible name of the tab strip — `aria-label` on the tablist.
  final String? label;

  @override
  State<DabblerTabs> createState() => _DabblerTabsState();
}

class _DabblerTabsState extends State<DabblerTabs> {
  /// Measured on the [Row], so `start` is content-relative and unaffected by
  /// the scroller's offset.
  final GlobalKey _stripKey = GlobalKey();
  final ScrollController _scroll = ScrollController();

  List<GlobalKey> _tabKeys = <GlobalKey>[];
  List<FocusNode> _nodes = <FocusNode>[];

  /// The indicator's inline-start offset and width, in logical pixels.
  /// Null until the first frame has been measured — the source starts at
  /// `{ start: 0, size: 0 }` and measures in an effect, so there is one frame
  /// with no indicator either way.
  double? _start;
  double? _size;

  /// The measured index, so a rebuild that changes nothing does not re-measure.
  int _measuredIndex = -1;
  double _measuredWidth = -1;

  /// `--space-4` (12): the source's scroll-into-view margin, `Tabs.jsx:51-52`.
  static const double _scrollMargin = DabblerSpacing.space4;

  /// Sub-pixel slack, so a rounding difference never provokes a jump. Not a
  /// design value — a floating-point one.
  static const double _scrollEpsilon = 0.01;

  /// -1 when nothing is selected — only ever under [DabblerTabs.allowNoSelection].
  int get _activeIndex {
    if (widget.value == null && widget.allowNoSelection) {
      return -1;
    }
    final int found = widget.items.indexWhere(
      (DabblerTabItem i) => i.id == widget.value,
    );
    // `Math.max(0, findIndex(...))` — Tabs.jsx:31.
    return found < 0 ? 0 : found;
  }

  /// Both segmented treatments share the track, the 39/45 geometry and the
  /// roving focus; [_cardThumb] only switches the thumb and label colours.
  bool get _segmented =>
      widget.variant == DabblerTabsVariant.segmented || _cardThumb;
  bool get _cardThumb => widget.variant == DabblerTabsVariant.segmentedCard;
  bool get _feed => widget.variant == DabblerTabsVariant.feed;
  bool get _listing => widget.variant == DabblerTabsVariant.listing;

  /// Label-width tabs with a hit-test-only 45 target: [feed] and [listing].
  bool get _compact => _feed || _listing;

  /// Segmented tabs are always full width (`Tabs.prompt.md` — *Responsive*),
  /// and the source never scrolls them.
  bool get _fullWidth => (widget.fullWidth || _segmented) && !_fitScroll;
  bool get _scrollable => (widget.scrollable && !_segmented) || _fitScroll;

  /// [DabblerTabsLabelFit.fit]'s resolved label scale and scroll fallback,
  /// set by the [LayoutBuilder] in [build] before the tabs are built.
  double _fitScale = 1;
  bool _fitScroll = false;
  bool get _fitting =>
      _segmented && widget.labelFit != DabblerTabsLabelFit.ellipsis;

  /// [DabblerTabsLabelFit.scroll]'s segment widths, set with [_fitScale].
  List<double>? _fitWidths;

  @override
  void initState() {
    super.initState();
    _syncChildren();
  }

  @override
  void didUpdateWidget(DabblerTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncChildren();
    _scheduleMeasure();
  }

  @override
  void dispose() {
    for (final FocusNode node in _nodes) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps one [GlobalKey] and one [FocusNode] per item, and applies the
  /// roving tab order: every node but the active one is skipped in traversal.
  void _syncChildren() {
    final int count = widget.items.length;
    if (_nodes.length != count) {
      for (final FocusNode node in _nodes.skip(count)) {
        node.dispose();
      }
      _nodes = <FocusNode>[
        ..._nodes.take(count),
        for (int i = _nodes.length; i < count; i++)
          FocusNode(debugLabel: 'DabblerTabs tab $i'),
      ];
      _tabKeys = <GlobalKey>[
        ..._tabKeys.take(count),
        for (int i = _tabKeys.length; i < count; i++) GlobalKey(),
      ];
    }
    final int active = _activeIndex;
    // With nothing selected the first tab is the strip's single tab stop.
    final int stop = active < 0 ? 0 : active;
    for (int i = 0; i < count; i++) {
      _nodes[i].skipTraversal = i != stop;
    }
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _measure());
  }

  /// Measures the active tab against the strip and moves the indicator, then
  /// nudges the scroller so the tab stays in view.
  ///
  /// The source reads `offsetLeft` / `offsetWidth` and converts to an
  /// inline-start offset under RTL with
  /// `scrollWidth - (offsetLeft + offsetWidth)` (`Tabs.jsx:43-45`). The Flutter
  /// equivalent is [RenderBox.localToGlobal] against the strip, mirrored the
  /// same way — and the strip's own width is the content width, because the
  /// [Row] is the scroller's child rather than its viewport.
  void _measure() {
    if (!mounted || widget.items.isEmpty) {
      return;
    }
    final int active = _activeIndex;
    if (active < 0) {
      // Nothing selected: no indicator.
      if (_start != null || _size != null) {
        setState(() {
          _start = null;
          _size = null;
        });
      }
      _measuredIndex = active;
      return;
    }
    final RenderBox? strip =
        _stripKey.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? tab = active < _tabKeys.length
        ? _tabKeys[active].currentContext?.findRenderObject() as RenderBox?
        : null;
    if (strip == null || tab == null || !strip.hasSize || !tab.hasSize) {
      return;
    }

    final double dx = tab.localToGlobal(Offset.zero, ancestor: strip).dx;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double start = rtl ? strip.size.width - (dx + tab.size.width) : dx;
    final double size = tab.size.width;

    if (_start != start || _size != size) {
      setState(() {
        _start = start;
        _size = size;
      });
    }
    _measuredIndex = active;
    _measuredWidth = strip.size.width;

    _keepInView(start: start, size: size);
  }

  /// Keeps the active tab inside the scroller by adjusting the scroller's own
  /// offset — **never** an ensure-visible that could scroll an ancestor. That
  /// is the source's rule verbatim: *"never `scrollIntoView`, which would
  /// scroll the whole page"* (`Tabs.jsx:36-38`).
  void _keepInView({required double start, required double size}) {
    if (!_scrollable || !_scroll.hasClients) {
      return;
    }
    final ScrollPosition position = _scroll.position;
    if (!position.hasViewportDimension || !position.hasContentDimensions) {
      return;
    }
    // Scroll offset runs from the inline start in both directions, which is
    // exactly the axis `start` is measured on.
    final double viewport = position.viewportDimension;
    final double offset = position.pixels;
    final double end = start + size;

    double? target;
    if (start < offset) {
      target = start - _scrollMargin;
    } else if (end > offset + viewport) {
      target = end - viewport + _scrollMargin;
    }
    if (target == null) {
      return;
    }
    final double clamped = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((clamped - offset).abs() > _scrollEpsilon) {
      _scroll.jumpTo(clamped);
    }
  }

  // --- Keyboard: roving focus ---

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (widget.items.isEmpty) {
      return KeyEventResult.ignored;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    // The source swaps the keys, not the order: ArrowLeft advances in RTL.
    final LogicalKeyboardKey forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final LogicalKeyboardKey back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;

    if (event.logicalKey == forward) {
      _move(1);
    } else if (event.logicalKey == back) {
      _move(-1);
    } else if (event.logicalKey == LogicalKeyboardKey.home) {
      _select(0);
    } else if (event.logicalKey == LogicalKeyboardKey.end) {
      _select(widget.items.length - 1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Arrow keys move **and** select, wrapping at both ends —
  /// `(activeIndex + dir + items.length) % items.length`, `Tabs.jsx:55-57`.
  void _move(int direction) {
    final int count = widget.items.length;
    final int from = _activeIndex;
    if (from < 0) {
      // Nothing selected: forward lands on the first tab, back on the last.
      _select(direction > 0 ? 0 : count - 1);
      return;
    }
    _select((from + direction + count) % count);
  }

  /// Selects [index] and moves focus onto it.
  ///
  /// **Deviation, deliberate.** The source moves focus for the arrow keys
  /// (`Tabs.jsx:60-61`) but not for Home / End, which leaves the keyboard focus
  /// on a tab that the roving tab order has just removed from traversal. Focus
  /// follows selection here in all four cases; anything else contradicts the
  /// roving-tabindex contract the same file sets up.
  void _select(int index) {
    final DabblerTabItem item = widget.items[index];
    widget.onChanged?.call(item.id);
    if (index < _nodes.length) {
      _nodes[index].requestFocus();
    }
  }

  // --- Build ---

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = Directionality.of(context);
    final int active = _activeIndex;

    // Re-measure whenever the active tab or the available width changes. The
    // width check is what catches a resize with no state change at all.
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (!mounted) {
        return;
      }
      final RenderBox? strip =
          _stripKey.currentContext?.findRenderObject() as RenderBox?;
      final bool resized =
          strip != null && strip.hasSize && strip.size.width != _measuredWidth;
      if (_measuredIndex != active || resized) {
        _measure();
      }
    });

    if (!_fitting) {
      _fitScale = 1;
      _fitScroll = false;
      _fitWidths = null;
      return _strip(context, colors, direction, active);
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final DabblerTabsFitResult Function({
          required List<String> labels,
          required double width,
          required TextDirection direction,
          required TextScaler textScaler,
        })
        resolve = widget.labelFit == DabblerTabsLabelFit.scroll
            ? dabblerTabsScroll
            : dabblerTabsFit;
        final DabblerTabsFitResult fit = resolve(
          labels: <String>[
            for (final DabblerTabItem item in widget.items) item.label,
          ],
          width: constraints.maxWidth,
          direction: direction,
          textScaler: MediaQuery.textScalerOf(context),
        );
        _fitScale = fit.scale;
        _fitScroll = fit.scroll;
        _fitWidths = fit.widths;
        return _strip(context, colors, direction, active);
      },
    );
  }

  Widget _strip(
    BuildContext context,
    DabblerColors colors,
    TextDirection direction,
    int active,
  ) {
    final List<Widget> tabs = <Widget>[
      for (int i = 0; i < widget.items.length; i++)
        _buildTab(
          context,
          index: i,
          colors: colors,
          direction: direction,
          active: i == active,
        ),
    ];

    Widget strip = Row(
      key: _stripKey,
      // A non-scrolling strip fills the available inline extent, as the
      // source's block-level flex container does, so the rail spans it too.
      mainAxisSize: _scrollable ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: _segmented
          ? DabblerSpacing.space1
          // Full-width listing tabs share the row with no gap: `flex:1` each
          // (`Classes & Courses.dc.html` 6A, KAN-1116).
          : widget.variant == DabblerTabsVariant.listing && _fullWidth
          ? 0
          : (_compact ? DabblerSpacing.space7 : DabblerSpacing.space5),
      children: tabs,
    );

    // The tablist annotation wraps the Row and nothing else. Both the
    // scroller and the indicator stack contribute semantics nodes of their
    // own, and a node between the tabBar and its tabs breaks Flutter's
    // `SemanticsRole.tabBar` invariant — *"Children of TabBar must have the
    // tab role"* (`semantics.dart:_semanticsTabBar`).
    strip = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      label: widget.label,
      child: strip,
    );

    if (_segmented) {
      strip = _segmentedTrack(colors, strip);
    } else {
      strip = _underlineStack(colors, strip);
    }

    return Focus(
      // The strip itself is never a focus stop; it only listens, so an arrow
      // key pressed on any tab is handled here.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: strip,
    );
  }

  /// `--surface-sunken` pill track, 45 tall, with `--space-1` of inline
  /// padding (`Tabs.jsx:87-89`).
  ///
  /// **Deviation, documented.** The source puts 3px of padding on all four
  /// sides of the track and gives each tab a 39px min-height
  /// (`calc(var(--touch-target-min) - var(--space-2))`), which paints correctly
  /// but leaves the tab's own hit area 39px tall — under the 44px floor this
  /// ticket requires. Here the track keeps its inline padding, each tab's hit
  /// box is the full 45, and the 3px block padding is applied **inside** the
  /// tab so the painted pill is still exactly 39. Identical pixels; a hit area
  /// that clears 45×45.
  Widget _segmentedTrack(DabblerColors colors, Widget strip) {
    return Container(
      height: widget.roomyTrack
          ? DabblerSizing.touchTargetMin + DabblerSpacing.space2
          : DabblerSizing.touchTargetMin,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: DabblerSpacing.space1,
        vertical: widget.roomyTrack ? DabblerSpacing.space1 : 0,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: DabblerRadius.pillAll,
      ),
      // [DabblerTabsLabelFit.fit]'s last resort: the segments keep their
      // natural width and the track scrolls rather than truncating.
      child: _fitScroll
          ? SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: strip,
            )
          : strip,
    );
  }

  /// The underline stack: a 1px `--faint` rail across the block end, the tab
  /// strip, and the 2px brand indicator riding over the rail.
  ///
  /// **Deviation, documented.** The source draws the indicator at
  /// `bottom: -1` so it straddles the container's own 1px bottom border
  /// (`Tabs.jsx:135`). A Flutter [Stack] child at a negative offset would be
  /// outside the painted bounds; instead the rail is a sibling at the block
  /// end and the 2px indicator is drawn over it at the same edge. The result
  /// on screen — a 2px brand bar covering the rail beneath the active tab — is
  /// the same.
  Widget _underlineStack(DabblerColors colors, Widget strip) {
    Widget content = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        strip,
        if (_start != null && _size != null && widget.items.isNotEmpty)
          AnimatedPositionedDirectional(
            duration: DabblerMotion.reduceMotion(context)
                ? Duration.zero
                : DabblerMotion.base,
            curve: DabblerMotion.easeOut,
            start: _start,
            // The listing underline is the tab's own border and sits on top
            // of the container's rail, not over it (`Listings.dc.html:91-93`).
            // So does the Profiles frame's: its strip clips the third pixel.
            bottom: _listing || widget.strongLabels
                ? DabblerSizing.borderDefault
                : 0,
            width: _size,
            height: _feed && !widget.strongLabels
                ? DabblerSpacing.space1
                : _indicatorHeight,
            child: ColoredBox(color: colors.brandPrimary),
          ),
      ],
    );

    if (_scrollable) {
      content = SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        // The source hides the scrollbar (`scrollbarWidth: 'none'`).
        child: content,
      );
    } else if (widget.padding != EdgeInsets.zero) {
      content = Padding(padding: widget.padding, child: content);
    }

    return Stack(
      children: <Widget>[
        // Painted first, so the indicator above covers it. Spans the strip's
        // full inline extent, which is what `border-block-end` does.
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: SizedBox(
            height: DabblerSizing.borderDefault,
            child: ColoredBox(color: colors.bgTertiary),
          ),
        ),
        content,
      ],
    );
  }

  /// The indicator is 2px — the specimen's own figure
  /// (`buttons.card.html:158` (unverified: file not mirrored)). It is not a spacing step, so it is stated
  /// here rather than borrowed from a token that happens to equal it.
  static const double _indicatorHeight = 2;

  /// The unscaled label size, for [DabblerTabsLabelFit.fit].
  static double? _baseLabelSize(TextDirection direction) =>
      DabblerType.subheadline.resolveForDirection(direction).fontSize;

  Widget _label(String text, TextStyle style) => Text(
    text,
    style: style,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
  );

  Widget _buildTab(
    BuildContext context, {
    required int index,
    required DabblerColors colors,
    required TextDirection direction,
    required bool active,
  }) {
    final DabblerTabItem item = widget.items[index];

    final Color foreground = _cardThumb
        ? (active ? colors.textPrimary : colors.textTertiary)
        : _segmented
        ? (active
              ? colors.onBrand
              : widget.mutedInactive && widget.roomyTrack
              ? colors.textTertiary
              : colors.textSecondary)
        : (active
              ? colors.textPrimary
              : widget.mutedInactive
              ? colors.textTertiary
              : colors.textSecondary);

    final TextStyle style = DabblerType.subheadline
        .resolveIn(context)
        .copyWith(
          color: foreground,
          fontWeight: _listing || widget.strongLabels
              ? (active ? DabblerType.semibold : DabblerType.medium)
              : active && !_feed
              ? DabblerType.medium
              : DabblerType.regular,
          fontSize: _fitting && _baseLabelSize(direction) != null
              ? _baseLabelSize(direction)! * _fitScale
              : null,
          height: widget.naturalLine
              ? (direction == TextDirection.rtl
                        ? DabblerTabs.naturalArabic
                        : DabblerTabs.naturalLatin) /
                    DabblerType.subheadline.resolveIn(context).fontSize!
              : null,
        );

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      // `gap: var(--space-2)` between glyph, label and badge — Tabs.jsx:107.
      spacing: DabblerSpacing.space2,
      children: <Widget>[
        if (item.icon != null) item.icon!,
        // `whiteSpace: nowrap` — Tabs.jsx:112. Inside a scroller the label is
        // never squeezed, so it is laid out at its natural width; a
        // [Flexible] there would meet unbounded constraints and throw.
        if (_scrollable)
          _label(item.label, style)
        else
          Flexible(child: _label(item.label, style)),
        if (item.badge != null) item.badge!,
      ],
    );

    // The painted body. Colour and background change over `--motion-base`,
    // matching the source's `transition: background …, color …`
    // (`Tabs.jsx:124`); the underline variant has no background to animate.
    final Duration duration = DabblerMotion.reduceMotion(context)
        ? Duration.zero
        : DabblerMotion.base;

    final Widget body = _segmented
        ? AnimatedContainer(
            duration: duration,
            curve: DabblerMotion.easeOut,
            // 45 − `--space-2` = 39: the source's own tab height.
            height: widget.roomyTrack
                ? DabblerSizing.touchTargetMin
                : DabblerSizing.touchTargetMin - DabblerSpacing.space2,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: DabblerSpacing.space5,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? (_cardThumb ? colors.surfaceCard : colors.brandPrimary)
                  : null,
              borderRadius: DabblerRadius.pillAll,
            ),
            child: content,
          )
        : _listing
        ? Padding(
            // `padding: 0 0 9px`, the 2px underline riding below it, and
            // the container's 1px `--faint` rail below that.
            padding: const EdgeInsetsDirectional.only(
              bottom:
                  DabblerSpacing.space3 +
                  _indicatorHeight +
                  DabblerSizing.borderDefault,
            ),
            child: content,
          )
        : _feed
        ? Padding(
            // 10 under the label, plus the 3px underline that rides over it.
            padding: const EdgeInsetsDirectional.only(
              bottom: DabblerHomeFrame.tabPaddingBottom + DabblerSpacing.space1,
            ),
            child: content,
          )
        : Container(
            constraints: const BoxConstraints(
              minWidth: DabblerSizing.touchTargetMin,
              minHeight: DabblerSizing.touchTargetMin,
            ),
            alignment: Alignment.center,
            child: content,
          );

    // The hit box. `HitTestBehavior.opaque` is what lets the segmented tab's
    // target be the full 45 while its pill paints 39.
    final Widget gesture = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onChanged == null
          ? null
          : () {
              widget.onChanged!.call(item.id);
              _nodes[index].requestFocus();
            },
      child: _compact
          ? DabblerFocusRing(
              focusNode: _nodes[index],
              borderRadius: BorderRadius.zero,
              child: body,
            )
          : SizedBox(
              height: DabblerSizing.touchTargetMin,
              child: Center(
                widthFactor: _fullWidth ? null : 1,
                child: DabblerFocusRing(
                  focusNode: _nodes[index],
                  borderRadius: _segmented
                      ? DabblerRadius.pillAll
                      : BorderRadius.zero,
                  child: body,
                ),
              ),
            ),
    );
    final Widget tappable = gesture;

    final Widget tab = Semantics(
      key: _tabKeys[index],
      container: true,
      role: SemanticsRole.tab,
      selected: active,
      label: item.label,
      // `aria-controls={`tabpanel-${item.id}`}` — Tabs.jsx:103.
      controlsNodes: <String>{DabblerTabPanel.semanticsIdentifier(item.id)},
      // Always present: Flutter asserts that *"a tab must have a tap action"*,
      // so an inert strip reports a tab that does nothing rather than a tab
      // that is not a tab. The source's optional `onChange` is honoured by the
      // call itself being a no-op.
      onTap: () => widget.onChanged?.call(item.id),
      child: ExcludeSemantics(child: tappable),
    );

    if (_fullWidth) {
      final List<double>? widths = _fitWidths;
      if (widths != null) {
        return SizedBox(width: widths[index], child: tab);
      }
      return Expanded(child: tab);
    }
    // Feed: the tab lays out at the frame's 33 and the 45 target is a
    // hit-test-only area around the whole tab (every wrapper inside it would
    // otherwise gate the hit at the label's own bounds).
    if (_compact) {
      final Widget wide = DabblerExpandedHitArea(
        minimum: const Size.square(DabblerSizing.touchTargetMin),
        child: tab,
      );
      return _scrollable ? wide : Flexible(child: wide);
    }
    // **Deviation, documented.** The source's tabs are `flex: 0 0 auto` and a
    // CSS overflow is silent; a Flutter [Row] overflow is a reported error.
    // A loose [Flexible] keeps the natural width whenever it fits and lets the
    // labels ellipsise instead of overflowing when it does not — which is what
    // `scrollable` exists to avoid in the first place.
    return _scrollable ? tab : Flexible(child: tab);
  }
}

/// The panel a [DabblerTabs] tab controls.
///
/// Transcribed from `TabPanel` in `components/layout/Tabs.jsx:146-152`. Wire
/// [id] and [value] to the same strings as the tabs:
///
/// ```dart
/// DabblerTabs(items: items, value: tab, onChanged: (String id) => …),
/// DabblerTabPanel(id: 'overview', value: tab, child: …),
/// ```
///
/// ## `id == value`, and nothing else
///
/// The panel renders **only** when its own [id] equals [value] — an identity
/// match on the string, never the tab's position. Reordering the tabs cannot
/// change which panel is shown, and a panel whose id no longer appears in the
/// strip simply never renders.
///
/// The source returns `null` when the ids do not match. A Flutter build cannot
/// return null, so the miss returns a zero-size [SizedBox.shrink]: it
/// contributes no paint, no semantics and no space, which is the same outcome.
class DabblerTabPanel extends StatelessWidget {
  /// Creates a tab panel.
  const DabblerTabPanel({
    super.key,
    required this.id,
    required this.value,
    this.child,
  });

  /// This panel's identity. Must equal a [DabblerTabItem.id].
  final String id;

  /// The tabs' current `value`. The panel renders when it equals [id].
  final String? value;

  /// The panel's content.
  final Widget? child;

  /// The semantics identifier a panel for [id] carries, and the string the
  /// matching tab names in its `controlsNodes`.
  ///
  /// This is the Flutter equivalent of the source's `id="tabpanel-${id}"` /
  /// `aria-controls="tabpanel-${id}"` pair (`Tabs.jsx:106, 149`): the two
  /// sides are generated from one function so they cannot drift apart.
  static String semanticsIdentifier(String id) => 'tabpanel-$id';

  @override
  Widget build(BuildContext context) {
    if (id != value) {
      return const SizedBox.shrink();
    }
    return Semantics(
      container: true,
      role: SemanticsRole.tabPanel,
      identifier: semanticsIdentifier(id),
      // `tabIndex={0}` — the panel is itself a tab stop, so keyboard focus
      // leaving the strip lands on the content it just selected.
      child: Focus(child: child ?? const SizedBox.shrink()),
    );
  }
}
