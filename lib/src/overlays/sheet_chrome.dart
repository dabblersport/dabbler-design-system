/// Part of the `sheet.dart` library: the grab bar, the close button and the
/// footer of the panel.
///
/// The imports are the library's — a part file declares none of its own.
part of 'sheet.dart';

extension _SheetChrome on _DabblerSheetState {
  /// The grab bar. It carries no semantics: it is a pointer affordance, and
  /// the named, focusable route out is the close button.
  Widget _bar(DabblerColors colors, {required bool compact}) =>
      ExcludeSemantics(
        child: Container(
          width: compact
              ? DabblerSheet.compactHandleWidth
              : DabblerSheet.handleWidth,
          height: DabblerSheet.handleHeight,
          decoration: BoxDecoration(
            color: colors.borderStrong,
            borderRadius: DabblerRadius.pillAll,
          ),
        ),
      );

  Widget _closeButton(BuildContext context, DabblerColors colors) {
    return Semantics(
      button: true,
      label: widget.closeLabel,
      child: DabblerFocusRing(
        onActivate: _close,
        borderRadius: DabblerRadius.pillAll,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _close,
          child: DabblerPressScale.gesture(
            child: SizedBox(
              // ≥44×44: the source's own `--touch-target-min` is 45.
              width: DabblerSizing.touchTargetMin,
              height: DabblerSizing.touchTargetMin,
              child: Center(
                // KAN-265: the ✕ was two hand-drawn strokes while the icon
                // package was still a `cto` hand-off. DS-300 (KAN-235) landed
                // `iconsax_flutter` (T-083), so the real glyph is drawn here
                // and the stand-in painter is gone rather than kept as a
                // fallback. `close-square` is not in
                // [DabblerIconRegistry.vocabulary], which is documentation and
                // a test fixture rather than a gate — `resolve` never consults
                // it — so no registry change is needed.
                child: DabblerIcon(
                  'close-square',
                  size: DabblerSizing.iconSm,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerBar(
    BuildContext context,
    DabblerColors colors,
    _SheetPlace place,
  ) {
    final double safeBottom = place.phone
        ? MediaQuery.viewPaddingOf(context).bottom
        : 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        // `border-block-start: 1px solid var(--faint)` (`Sheet.jsx:121`).
        border: Border(
          top: BorderSide(
            color: colors.bgTertiary,
            width: DabblerSizing.borderDefault,
          ),
        ),
      ),
      child: Padding(
        // `var(--space-4) var(--space-6)`, with the bottom at
        // `calc(var(--space-6) + env(safe-area-inset-bottom))`
        // (`Sheet.jsx:119-120`).
        padding: EdgeInsetsDirectional.fromSTEB(
          DabblerSpacing.space6,
          DabblerSpacing.space4,
          DabblerSpacing.space6,
          DabblerSpacing.space6 + safeBottom,
        ),
        child: widget.footer,
      ),
    );
  }
}
