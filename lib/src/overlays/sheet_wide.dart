/// Part of the `sheet.dart` library: how a sheet stands on a medium or wide
/// window (Web layout 3, `WEB-LAYOUT.md` §4).
///
/// The imports are the library's — a part file declares none of its own.
part of 'sheet.dart';

/// What a [DabblerSheet] becomes on a medium or wide window. On a phone it is
/// always the bottom sheet.
enum DabblerSheetWide {
  /// A dialog in the centre, [DabblerSheet.maxPanelWidth] (520) at most.
  dialog,

  /// A form's panel in the centre, [DabblerSheet.formPanelWidth] (560): the
  /// create and edit drawers.
  form,

  /// A small panel beside the button that opened it, with nothing dimmed: a
  /// list of actions, a date or a time picker. The button is the last press
  /// ([DabblerPressTracker]); with none known, or once the window has been
  /// resized under it, the panel is a [dialog]. It draws no close button.
  menu,
}

/// A sheet's place in the window it is in.
class _SheetPlace {
  const _SheetPlace({required this.phone, required this.width, this.anchor});

  /// The bottom sheet.
  final bool phone;

  /// The panel's cap.
  final double width;

  /// The opener's box, for a panel beside it.
  final Rect? anchor;

  /// The panel stands in the window, not on its bottom edge.
  bool get floats => !phone;
}

/// The wide panel over [child]'s place: centred, or beside [_SheetPlace.anchor].
class _WideSheet extends StatelessWidget {
  const _WideSheet({
    required this.place,
    required this.open,
    required this.onDismiss,
    required this.dismissLabel,
    required this.panel,
  });

  final _SheetPlace place;
  final bool open;
  final VoidCallback? onDismiss;
  final String dismissLabel;
  final Widget panel;

  @override
  Widget build(BuildContext context) {
    final Widget faded = AnimatedOpacity(
      opacity: open ? 1 : 0,
      duration: DabblerMotion.reduceMotion(context)
          ? Duration.zero
          : DabblerMotion.slow,
      curve: DabblerMotion.easeOut,
      child: IgnorePointer(ignoring: !open, child: panel),
    );
    final Rect? anchor = place.anchor;
    if (anchor != null) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (onDismiss != null)
            Semantics(
              button: true,
              label: dismissLabel,
              onTap: onDismiss,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: onDismiss,
              ),
            ),
          CustomSingleChildLayout(
            delegate: _BesideLayout(anchor, Directionality.of(context)),
            child: Listener(
              onPointerDown: (_) => DabblerPressTracker.keep(anchor),
              child: faded,
            ),
          ),
        ],
      );
    }
    return DabblerScrim(
      visible: open,
      onDismiss: onDismiss,
      dismissLabel: dismissLabel,
      fadeDuration: DabblerMotion.slow,
      child: Positioned.fill(
        child: Padding(
          // The gutter [DabblerDialog] keeps off the window's edge.
          padding: const EdgeInsets.all(DabblerSpacing.space8),
          child: Center(child: faded),
        ),
      ),
    );
  }
}

/// Below the opener and aligned with its start, flipped and kept inside the
/// window as [DabblerMenu] is.
class _BesideLayout extends SingleChildLayoutDelegate {
  const _BesideLayout(this.anchor, this.direction);

  final Rect anchor;
  final TextDirection direction;

  static const double _gap = DabblerSpacing.space2;
  static const double _margin = DabblerSpacing.space3;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final double under = anchor.bottom + _gap;
    final double over = anchor.top - _gap - child.height;
    final bool fitsUnder = under + child.height <= size.height - _margin;
    final double start = direction == TextDirection.ltr
        ? anchor.left
        : anchor.right - child.width;
    return Offset(
      start.clamp(
        _margin,
        math.max(_margin, size.width - _margin - child.width),
      ),
      (fitsUnder || over < _margin ? under : over).clamp(
        _margin,
        math.max(_margin, size.height - _margin - child.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_BesideLayout old) =>
      old.anchor != anchor || old.direction != direction;
}
