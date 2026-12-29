import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';

import '../controls/round_icon_button.dart';
import '../layout/window_size.dart';
import '../tokens/dabbler_geometry.dart';

/// The previous and next arrows at the sides of a full-screen viewer on a
/// medium or wide window (Web layout 3, `WEB-LAYOUT.md` §4). A phone swipes and
/// draws [child] alone.
class DabblerViewerArrows extends StatelessWidget {
  /// Creates the arrows over [child].
  const DabblerViewerArrows({
    super.key,
    required this.child,
    this.onPrevious,
    this.onNext,
    this.visible = true,
  });

  /// The pager.
  final Widget child;

  /// Null at the first picture: the arrow is dimmed.
  final VoidCallback? onPrevious;

  /// Null at the last picture.
  final VoidCallback? onNext;

  /// Off for a single picture.
  final bool visible;

  /// The previous arrow.
  static const Key previousKey = Key('DabblerViewerArrows.previous');

  /// The next arrow.
  static const Key nextKey = Key('DabblerViewerArrows.next');

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations? names =
        Localizations.of<MaterialLocalizations>(context, MaterialLocalizations);
    return Stack(
      children: <Widget>[
        Positioned.fill(child: child),
        if (visible && !DabblerWindowSize.of(context).isPhone)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DabblerSpacing.screenGutter,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  DabblerRoundIconButton(
                    key: previousKey,
                    icon: 'arrow-left-2',
                    mirrorInRtl: true,
                    size: DabblerRoundIconButtonSize.large,
                    semanticLabel: names?.previousPageTooltip ?? 'Previous',
                    onPressed: onPrevious,
                  ),
                  DabblerRoundIconButton(
                    key: nextKey,
                    icon: 'arrow-right-3',
                    mirrorInRtl: true,
                    size: DabblerRoundIconButtonSize.large,
                    semanticLabel: names?.nextPageTooltip ?? 'Next',
                    onPressed: onNext,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
