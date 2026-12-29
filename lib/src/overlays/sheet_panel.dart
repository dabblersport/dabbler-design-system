/// Part of the `sheet.dart` library — [DabblerSheet]'s state: the panel,
/// the detent maths, the drag gesture, the close affordance and the footer.
///
/// **Why `part`, not separate libraries (KAN-265).** `sheet.dart` stood at 684
/// lines against the project's 500-line house rule, roughly 40% of it the
/// source-citation documentation this package's traceability discipline
/// requires and which therefore cannot be cut. [_DabblerSheetState] is
/// library-private and [DabblerSheetRoute] is tightly coupled to
/// [DabblerSheet]'s private state; a plain second-file split would have forced
/// private detail public, which this package does not do anywhere else.
/// `part`/`part of` keeps one logical library, keeps private access between
/// the pieces, changes no public API, and gets every resulting file under the
/// rule. No exemption was recorded — the rule holds and the file complies.
///
/// The imports are the library's — a part file declares none of its own.
part of 'sheet.dart';

class _DabblerSheetState extends State<DabblerSheet> {
  late List<double> _stops = _sorted(widget.detents);
  late int _index = widget.snapTo ?? _stops.length - 1;
  final GlobalKey _panelKey = GlobalKey();
  bool get _contentSized => widget.detent == DabblerSheetDetent.content;
  double _drag = 0;
  bool _dragging = false;

  // Where a menu's opener was, and the window it was in.
  final Rect? _anchor = DabblerPressTracker.last;
  Size? _anchorWindow;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _anchorWindow ??= MediaQuery.sizeOf(context);
  }

  _SheetPlace _placeIn(Size window) {
    if (widget.presentation == DabblerSheetPresentation.inline ||
        DabblerWindowSize.fromSize(window).isPhone) {
      return const _SheetPlace(phone: true, width: DabblerSheet.maxPanelWidth);
    }
    final Rect? anchor =
        widget.wide == DabblerSheetWide.menu && window == _anchorWindow
        ? _anchor
        : null;
    return _SheetPlace(
      phone: false,
      anchor: anchor,
      width: anchor != null
          ? DabblerSheet.menuPanelWidth
          : widget.wide == DabblerSheetWide.form
          ? DabblerSheet.formPanelWidth
          : DabblerSheet.maxPanelWidth,
    );
  }

  static List<double> _sorted(List<double> detents) {
    final List<double> copy = detents.isEmpty
        ? <double>[0.5]
        : List<double>.of(detents);
    copy.sort();
    return copy;
  }

  @override
  void didUpdateWidget(DabblerSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.detents, widget.detents)) {
      _stops = _sorted(widget.detents);
      _index = math.min(_index, _stops.length - 1);
    }
    if (widget.snapTo != null && widget.snapTo != oldWidget.snapTo) {
      _index = widget.snapTo!.clamp(0, _stops.length - 1);
    }
  }

  bool get _canDismiss => widget.dismissible && widget.onClose != null;

  void _close() {
    if (_canDismiss) {
      widget.onClose!();
    }
  }

  void _onDragStart(DragStartDetails _) {
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _drag = math.max(-DabblerSheet.dragResistance, _drag + details.delta.dy);
    });
  }

  void _onDragEnd(double panelHeight, double viewportHeight) {
    // Where the panel ended up, as a fraction of the viewport — the source's
    // `settled = (h - drag) / vh` (`Sheet.jsx:64`).
    // A content-sized panel has one height, so its fraction is of itself.
    final double basis = _contentSized ? panelHeight : viewportHeight;
    final double settled = basis == 0 ? 0 : (panelHeight - _drag) / basis;
    final double floor = _contentSized ? 1 : _stops.first;
    if (_canDismiss && settled < floor * DabblerSheet.dismissFraction) {
      setState(() {
        _drag = 0;
        _dragging = false;
      });
      _close();
      return;
    }
    if (_contentSized) {
      // One height only: a shorter drag springs back.
      setState(() {
        _drag = 0;
        _dragging = false;
      });
      return;
    }
    int nearest = 0;
    for (int i = 0; i < _stops.length; i++) {
      if ((_stops[i] - settled).abs() < (_stops[nearest] - settled).abs()) {
        nearest = i;
      }
    }
    setState(() {
      _index = nearest;
      _drag = 0;
      _dragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool modal = widget.presentation == DabblerSheetPresentation.modal;
    if (!modal) {
      return _panel(
        context,
        modal: false,
        height: null,
        place: _placeIn(Size.zero),
      );
    }

    final Size viewport = MediaQuery.sizeOf(context);
    final _SheetPlace place = _placeIn(viewport);
    final double cap = place.phone
        ? DabblerSheet.maxHeightFraction
        : DabblerSheet.widePanelMaxFraction;
    final double fraction = _stops[math.min(_index, _stops.length - 1)];
    // Content-sized: no fixed height, only a cap (`max-height`, not `height`).
    final double? height = _contentSized
        ? null
        : math.min(viewport.height * fraction, viewport.height * cap);
    final double? maxHeight = _contentSized
        ? dabblerSheetContentMaxHeight(
            viewport.height,
            math.min(widget.contentMaxFraction, cap),
          )
        : null;

    final bool reduceMotion = DabblerMotion.reduceMotion(context);
    final Widget body = _panel(
      context,
      modal: true,
      height: height,
      maxHeight: maxHeight,
      viewportHeight: viewport.height,
      place: place,
    );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): _close,
      },
      child: FocusScope(
        autofocus: true,
        child: place.floats
            ? _WideSheet(
                place: place,
                open: widget.open,
                onDismiss: _canDismiss ? _close : null,
                dismissLabel: widget.scrimLabel,
                panel: body,
              )
            : DabblerScrim(
                visible: widget.open,
                onDismiss: _canDismiss ? _close : null,
                dismissLabel: widget.scrimLabel,
                // The wash leaves over the same time as the panel slide
                // (KAN-619).
                fadeDuration: DabblerMotion.slow,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: IgnorePointer(
                    ignoring: !widget.open,
                    child: AnimatedSlide(
                      offset: widget.open ? Offset.zero : const Offset(0, 1),
                      duration: reduceMotion
                          ? Duration.zero
                          : DabblerMotion.slow,
                      curve: DabblerMotion.easeOut,
                      child: body,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _panel(
    BuildContext context, {
    required bool modal,
    required double? height,
    required _SheetPlace place,
    double? maxHeight,
    double viewportHeight = 0,
  }) {
    // A sheet on the bottom edge: round on top, open below, with its grab bar.
    final bool docked = modal && place.phone;
    final bool handle = widget.dragHandle && place.phone;
    final DabblerColors colors = DabblerColors.of(context);
    final bool reduceMotion = DabblerMotion.reduceMotion(context);

    final BorderSide edge = BorderSide(
      color: colors.borderDefault,
      width: DabblerSizing.borderDefault,
    );
    final Widget body = DecoratedBox(
      decoration: BoxDecoration(
        // `background: var(--surface-card)` (`Sheet.jsx:86`).
        color: widget.pageBackground ? colors.bgPrimary : colors.surfaceCard,
        // `1px solid var(--outline-card)`; the modal presentation drops the
        // bottom edge, which sits off-screen (`Sheet.jsx:87-88`).
        border: Border(
          top: BorderSide(
            color: colors.borderDefault,
            width: DabblerSizing.borderDefault,
          ),
          // A compact sheet draws the top edge only (`border-top:1px solid`,
          // `Classes & Courses.dc.html` 5B, 7C, 7E).
          left: widget.compactHandle && place.phone ? BorderSide.none : edge,
          right: widget.compactHandle && place.phone ? BorderSide.none : edge,
          bottom: docked
              ? BorderSide.none
              : BorderSide(
                  color: colors.borderDefault,
                  width: DabblerSizing.borderDefault,
                ),
        ),
        // Top corners only when modal (`Sheet.jsx:89`).
        borderRadius: docked
            ? BorderRadius.vertical(top: Radius.circular(_modalRadius))
            : DabblerRadius.xlAll,
      ),
      child: Padding(
        padding: widget.hairlineOutside && place.floats
            ? const EdgeInsets.all(DabblerSizing.borderDefault)
            : widget.hairlineOutside
            ? EdgeInsetsDirectional.only(
                start: widget.compactHandle ? 0 : DabblerSizing.borderDefault,
                end: widget.compactHandle ? 0 : DabblerSizing.borderDefault,
                top: DabblerSizing.borderDefault,
              )
            : EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _header(context, colors, viewportHeight, place),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  DabblerSpacing.space6,
                  handle || _hasTitle || (place.floats && _hasHeaderRow(place))
                      ? 0
                      : DabblerSpacing.space6,
                  DabblerSpacing.space6,
                  // A compact sheet's `padding-bottom:34px` is the frame's
                  // home-indicator inset: the device's, never under 18.
                  widget.compactHandle && place.phone
                      ? math.max(
                          DabblerSpacing.space6,
                          MediaQuery.paddingOf(context).bottom,
                        )
                      : DabblerSpacing.space6,
                ),
                child: widget.child ?? const SizedBox.shrink(),
              ),
            ),
            if (widget.footer != null) _footerBar(context, colors, place),
          ],
        ),
      ),
    );

    final Widget sized = ConstrainedBox(
      key: _panelKey,
      constraints: BoxConstraints(
        maxWidth: place.width,
        maxHeight: maxHeight ?? double.infinity,
      ),
      child: height == null ? body : SizedBox(height: height, child: body),
    );

    final Widget clipped = ClipRRect(
      borderRadius: docked
          ? BorderRadius.vertical(top: Radius.circular(_modalRadius))
          : DabblerRadius.xlAll,
      child: sized,
    );

    if (!modal) {
      return clipped;
    }
    // The drag and the snap back are both a translation and nothing else —
    // never height, top or margin (`Sheet.prompt.md:58`, unverified: file not mirrored). During an active
    // drag the transition is off so the panel tracks the finger; on release
    // it animates home over `--motion-slow` (`Sheet.prompt.md:69`, unverified: file not mirrored).
    return AnimatedContainer(
      duration: _dragging || reduceMotion ? Duration.zero : DabblerMotion.slow,
      curve: DabblerMotion.easeOut,
      transform: Matrix4.translationValues(0, _drag, 0),
      child: Semantics(
        container: true,
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: _semanticTitle != null,
        label: _semanticTitle,
        child: clipped,
      ),
    );
  }

  /// The modal panel's top corners: [DabblerRadius.xl], or
  /// [DabblerSheet.compactRadius] for a [DabblerSheet.compactHandle] sheet.
  double get _modalRadius =>
      widget.compactHandle ? DabblerSheet.compactRadius : DabblerRadius.xl;

  Widget _header(
    BuildContext context,
    DabblerColors colors,
    double viewportHeight,
    _SheetPlace place,
  ) {
    final List<Widget> rows = <Widget>[];

    if (widget.dragHandle && place.phone) {
      rows.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: _onDragStart,
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: (DragEndDetails _) =>
              _onDragEnd(_measuredHeight(viewportHeight), viewportHeight),
          onVerticalDragCancel: () => setState(() {
            _drag = 0;
            _dragging = false;
          }),
          child: widget.compactHandle
              // `padding-top:9px`, the 42×4 bar, then `gap:15px`
              // (`Classes & Courses.dc.html` 7C, 7E).
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: DabblerSpacing.space3,
                    bottom: DabblerSpacing.space5,
                  ),
                  child: Center(child: _bar(colors, compact: true)),
                )
              : SizedBox(
                  // `min-height: var(--touch-target-min)` (`Sheet.jsx:101`).
                  height: DabblerSizing.touchTargetMin,
                  child: Center(child: _bar(colors, compact: false)),
                ),
        ),
      );
    }

    final Widget? close = _showsClose(place)
        ? _closeButton(context, colors)
        : null;

    if (_hasHeaderRow(place)) {
      final Widget header = Padding(
        // `padding: 0 var(--space-6) var(--space-4)` (`Sheet.jsx:108`).
        padding: EdgeInsetsDirectional.fromSTEB(
          DabblerSpacing.space6,
          place.phone ? 0 : DabblerSpacing.space6,
          DabblerSpacing.space6,
          DabblerSpacing.space4,
        ),
        child: Row(
          // `gap: 12` between the title and the action
          // (`Listings.dc.html:286`) — [DabblerSpacing.space4].
          spacing: widget.headerAction == null ? 0 : DabblerSpacing.space4,
          children: <Widget>[
            Expanded(child: _titleContent(context, colors)),
            ?widget.headerAction,
            ?close,
          ],
        ),
      );
      rows.add(
        widget.headerDivider
            ? DecoratedBox(
                decoration: BoxDecoration(
                  // `border-bottom: 1px solid var(--faint)`
                  // (`Listings.dc.html:289`).
                  border: Border(
                    bottom: BorderSide(
                      color: colors.bgTertiary,
                      width: DabblerSizing.borderDefault,
                    ),
                  ),
                ),
                child: header,
              )
            : header,
      );
    }

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }

  bool get _hasTitle =>
      widget.title != null ||
      widget.titleSpan != null ||
      widget.titleWidget != null;

  /// Whether the row of title, header action and close button is drawn.
  bool _hasHeaderRow(_SheetPlace place) =>
      _hasTitle || widget.headerAction != null || _showsClose(place);

  /// Without its grab bar a dialog needs a visible way out: the close button
  /// is drawn even when [DabblerSheet.showCloseButton] is off, unless the
  /// header already has an action there (the composers' Cancel). A menu beside
  /// its button has none.
  bool _showsClose(_SheetPlace place) =>
      _canDismiss &&
      place.anchor == null &&
      (widget.showCloseButton ||
          (place.floats && widget.dragHandle && widget.headerAction == null));

  /// The route's accessible name: [DabblerSheet.title], else the plain text
  /// of [DabblerSheet.titleSpan].
  String? get _semanticTitle => widget.title ?? widget.titleSpan?.toPlainText();

  Widget _titleContent(BuildContext context, DabblerColors colors) {
    if (widget.titleWidget != null) {
      return widget.titleWidget!;
    }
    final TextStyle style = (widget.titleStyle ?? DabblerType.title3)
        .resolveForDirection(Directionality.of(context))
        .copyWith(color: colors.textPrimary);
    if (widget.titleSpan != null) {
      return Text.rich(widget.titleSpan!, style: style);
    }
    if (widget.title != null) {
      return Text(widget.title!, style: style);
    }
    return const SizedBox.shrink();
  }

  double _measuredHeight(double viewportHeight) {
    if (_contentSized) {
      final RenderObject? box = _panelKey.currentContext?.findRenderObject();
      return box is RenderBox && box.hasSize ? box.size.height : 0;
    }
    return viewportHeight * _stops[math.min(_index, _stops.length - 1)];
  }
}
