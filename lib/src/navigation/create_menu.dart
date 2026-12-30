import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../interaction/focus_semantics.dart';
import '../foundations/icon.dart';
import '../interaction/pointer_target.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_motion.dart';
import '../tokens/dabbler_type.dart';
import 'bottom_bar.dart';

/// The create menu's card: one tile per [items] entry, up to
/// [DabblerNavigationBottomBar.createColumns] in a row.
///
/// The bottom bar grows it from its action; the side navigation opens the same
/// card beside its button.
class DabblerNavigationCreateMenu extends StatelessWidget {
  /// Creates the card.
  const DabblerNavigationCreateMenu({
    super.key,
    required this.items,
    required this.onCreate,
    this.growFrom = AlignmentDirectional.bottomEnd,
    this.textDirection,
  });

  /// The entries, in order.
  final List<DabblerNavigationCreateItem> items;

  /// Called with the pressed entry's id.
  final ValueChanged<String> onCreate;

  /// The corner the card scales up from: the one nearest its button.
  final AlignmentGeometry growFrom;

  /// The captions' direction, where the layout around the card is pinned the
  /// other way (the unmirrored Arabic bar). Null follows the layout.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final TextDirection direction = textDirection ?? Directionality.of(context);
    final int columns = items.length < DabblerNavigationBottomBar.createColumns
        ? (items.isEmpty ? 1 : items.length)
        : DabblerNavigationBottomBar.createColumns;

    final List<Widget> rows = <Widget>[
      for (int start = 0; start < items.length; start += columns)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DabblerNavigationBottomBar.createGridGap,
          children: <Widget>[
            for (int i = start; i < start + columns; i++)
              Expanded(
                child: i < items.length
                    ? _CreateTile(
                        item: items[i],
                        direction: direction,
                        onTap: () => onCreate(items[i].id),
                      )
                    // The last row of a wrapped grid keeps its columns, so the
                    // tiles in it stay the width of the ones above.
                    : const SizedBox.shrink(),
              ),
          ],
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.menu,
      child: TweenAnimationBuilder<double>(
        // `opacity 0 → 1`, `scale .92 → 1` on the frame after mount
        // (`NavigationBottomBar.jsx:53-59, 96-98`). The source's 160/180ms sit
        // between the tokens; `--motion-slow` (200) is the enter duration the
        // system uses for a panel.
        key: ValueKey<int>(items.length),
        tween: Tween<double>(begin: 0, end: 1),
        duration: DabblerMotion.reduceMotion(context)
            ? Duration.zero
            : DabblerMotion.slow,
        curve: DabblerMotion.easeOut,
        builder: (BuildContext context, double t, Widget? child) => Opacity(
          opacity: t,
          // On the first frame `t` is 0, and an [Opacity] of 0 drops its
          // subtree from the semantics tree. The menu publishes
          // [SemanticsRole.menu], which asserts *"a menu cannot be empty"* —
          // so the enter animation's own first frame tripped it. The tiles are
          // a real menu throughout the fade; keep them announced.
          alwaysIncludeSemantics: true,
          child: Transform.scale(
            scale: 0.92 + 0.08 * t,
            alignment: growFrom.resolve(direction),
            child: child,
          ),
        ),
        child: Container(
          padding: const EdgeInsetsDirectional.all(DabblerSpacing.space4),
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: DabblerRadius.xxlAll,
            // `DECISIONS.md` **D-031**: the create menu joins Dialog in
            // carrying `--elevation-2`, the system's one legal shadow, which
            // the ruling scopes to transient overlays rather than to Dialog
            // alone.
            boxShadow: DabblerElevation.dialogFor(colors.brightness),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: DabblerNavigationBottomBar.createGridGap,
            children: rows,
          ),
        ),
      ),
    );
  }
}

class _CreateTile extends StatelessWidget {
  const _CreateTile({
    required this.item,
    required this.direction,
    required this.onTap,
  });

  final DabblerNavigationCreateItem item;
  final TextDirection direction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final Color plate = dabblerNavigationIconPlateFor(item.iconTone, colors);
    final Color ink = dabblerNavigationIconInkFor(item.iconTone, colors);

    return Semantics(
      container: true,
      button: true,
      // `role="menuitem"` (`NavigationBottomBar.jsx:101`). Also a framework
      // requirement: a node carrying [SemanticsRole.menu] asserts *"a menu
      // cannot be empty"* unless its children carry
      // [SemanticsRole.menuItem].
      role: SemanticsRole.menuItem,
      label: item.label,
      onTap: onTap,
      child: DabblerFocusSemantics(
        child: ExcludeSemantics(
          child: DabblerPointerTarget(
            onTap: onTap,
            borderRadius: DabblerRadius.xlAll,
            builder: (BuildContext context, bool hovered) => Column(
              mainAxisSize: MainAxisSize.min,
              // `gap: 7` — transcribed literally, see [createTileGap].
              spacing: DabblerNavigationBottomBar.createTileGap,
              children: <Widget>[
                Container(
                  height: DabblerNavigationBottomBar.createTileHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    // `--neutral-200` is `--surface-sunken`
                    // (`tokens/colors.css:34`) by default; per-tile tone per
                    // DSG-NEW-001. The pointer deepens it by the same share the
                    // theme plates are mixed at.
                    color: hovered
                        ? Color.lerp(plate, ink, dabblerNavigationThemePlateMix)
                        : plate,
                    borderRadius: DabblerRadius.xlAll,
                  ),
                  child: DabblerIcon(
                    item.icon,
                    // `size={26}` (`NavigationBottomBar.jsx:116`) — off-ramp,
                    // transcribed.
                    size: DabblerNavigationBottomBar.glyph26,
                    color: ink,
                  ),
                ),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  textDirection: direction,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  // `fontSize: 12.5, fontWeight: 500, color: var(--text-body)`
                  // (`NavigationBottomBar.jsx:119-124`). `--text-body` is
                  // referenced once and declared nowhere; **D-007(1)** rules it
                  // a defect, and the rendered specimen paints ordinary body ink.
                  style: DabblerType.caption1
                      .resolveForDirection(direction)
                      .copyWith(
                        fontSize: DabblerNavigationBottomBar.createLabelSize,
                        height: 1.25,
                        color: colors.textPrimary,
                        fontWeight: DabblerType.medium,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
