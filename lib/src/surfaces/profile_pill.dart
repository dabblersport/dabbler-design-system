import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../interaction/expanded_hit_area.dart';
import '../interaction/focus_semantics.dart';
import '../interaction/tab_stop.dart';
import '../tokens/dabbler_colors.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_home_frame.dart';
import '../tokens/dabbler_type.dart';
import 'surface.dart';

/// The two small outlined pills in a profile's identity block
/// (`Profiles.dc.html`, KAN-1113): the place pill (a location glyph and the
/// city, 30 tall) and the copy-link pill beside the handle (26 tall).
///
/// Both sit on the card surface with the card outline, a 14 glyph and a 12/16
/// semibold label in the soft ink, 5 apart.
class DabblerProfilePill extends StatelessWidget {
  /// The city under the avatar: `padding:6px 12px 6px 10px` inside the hairline.
  const DabblerProfilePill.place({super.key, required String this.label})
    : icon = 'location',
      semanticLabel = null,
      onTap = null,
      copied = false,
      _link = false;

  /// The copy-link pill. [copied] swaps the link for a tick and [copiedLabel]
  /// on the success tint.
  const DabblerProfilePill.link({
    super.key,
    required String this.semanticLabel,
    required this.onTap,
    this.copied = false,
    String copiedLabel = '',
  }) : icon = copied ? 'tick-circle' : 'link-21',
       label = copied ? copiedLabel : null,
       _link = true;

  /// The Iconsax glyph. The frame's web `link` is iconsax_flutter's `link-21`.
  final String icon;

  /// The visible label; null draws the glyph alone.
  final String? label;

  /// The link pill's name while it shows no label.
  final String? semanticLabel;

  /// Copies the link.
  final VoidCallback? onTap;

  /// The link pill's confirmed state.
  final bool copied;

  final bool _link;

  /// The link pill's height: `height:26px`, border included.
  static const double linkHeight = 26;

  /// `gap:5px` between the glyph and the label.
  static const double gap = 5;

  /// The place pill's inline-start padding: `10px`.
  static const double placePaddingStart = 10;

  /// The glyph's side: `14`.
  static const double glyph = DabblerHomeFrame.subChipGlyph;

  @override
  Widget build(BuildContext context) {
    final DabblerColors colors = DabblerColors.of(context);
    final Color ink = copied ? colors.success.strong : colors.textSecondary;
    const double line = DabblerSizing.borderDefault;
    final Widget pill = DabblerSurface(
      radius: DabblerRadius.pill,
      fill: copied ? colors.success.surface : colors.surfaceCard,
      borderColor: copied ? colors.success.surface : colors.borderDefault,
      height: _link ? linkHeight : null,
      padding: _link
          ? const EdgeInsets.symmetric(horizontal: DabblerSpacing.space3 + line)
          : const EdgeInsetsDirectional.fromSTEB(
              placePaddingStart + line,
              DabblerSpacing.space2 + line,
              DabblerSpacing.space4 + line,
              DabblerSpacing.space2 + line,
            ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DabblerIcon(icon, size: glyph, color: ink),
          if (label != null) ...<Widget>[
            const SizedBox(width: gap),
            Flexible(
              child: Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DabblerType.caption1
                    .resolveForDirection(Directionality.of(context))
                    .copyWith(color: ink, fontWeight: DabblerType.semibold),
              ),
            ),
          ],
        ],
      ),
    );
    if (!_link) return pill;
    return Semantics(
      button: true,
      label: label ?? semanticLabel,
      onTap: onTap,
      child: DabblerFocusSemantics(
        enabled: onTap != null,
        child: ExcludeSemantics(
          child: DabblerExpandedHitArea(
            minimum: const Size.square(DabblerSizing.touchTargetMin),
            child: DabblerTabStop(
              onTap: onTap,
              borderRadius: DabblerRadius.pillAll,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: pill,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
