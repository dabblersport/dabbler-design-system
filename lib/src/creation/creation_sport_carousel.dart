import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_motion.dart';
import '../tokens/dabbler_palette.dart';
import '../tokens/dabbler_type.dart';
import 'creation_style.dart';

/// SportChoiceCard — one card of step 0's sport carousel (`Creation.dc.html`
/// "Step 0 · class or course" and "Step 0 · Padel", KAN-1093).
///
/// 300×500, `--radius-xxl`, clipped: the sport's [background], its
/// [artwork] covering the card at `center 35%`, the gradient `rgba(10,10,10,
/// .72 → .35 → 0)` (0%, 38%, 65% from the bottom), and — off centre — a 45%
/// veil of the page ink. At the bottom (20 from the sides, 22 up, `gap:8px`)
/// an optional [tagLabel] pill (the game flow's "Team game": `padding:5px
/// 11px`, `--surface-page` with `--ink`, 12/16 weight 600, a 14 glyph
/// `gap:6px`) over the sport [name] in the display face, 60/60, tracking
/// −0.5, white. Off centre the text block is transparent.
class DabblerSportChoiceCard extends StatelessWidget {
  /// A sport card.
  const DabblerSportChoiceCard({
    super.key,
    required this.name,
    required this.background,
    this.artwork,
    this.focused = true,
    this.tagLabel,
    this.tagIcon,
  });

  /// `width:300px`.
  static const double width = 300;

  /// `height:500px`.
  static const double height = 500;

  /// `object-position:center 35%`.
  static const Alignment artworkAlignment = Alignment(0, -0.3);

  /// "Padel".
  final String name;

  /// The sport's colour under the artwork.
  final Color background;

  /// The sport's main background image, drawn with `BoxFit.cover` at
  /// [artworkAlignment] by the caller.
  final Widget? artwork;

  /// Whether it is the card in the middle.
  final bool focused;

  /// "Team game".
  final String? tagLabel;

  /// `people`, `routing-2`.
  final String? tagIcon;

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final TextDirection direction = Directionality.of(context);
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: DabblerRadius.xxlAll,
        child: ColoredBox(
          color: background,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ?artwork,
              DecoratedBox(
                decoration: BoxDecoration(gradient: style.sportGradient),
              ),
              if (!focused) ColoredBox(color: style.veilSport),
              PositionedDirectional(
                start: 20,
                end: 20,
                bottom: 22,
                child: Opacity(
                  opacity: focused ? 1 : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (tagLabel != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: const BoxDecoration(
                            color: DabblerPalette.surfacePage,
                            borderRadius: DabblerRadius.pillAll,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (tagIcon != null) ...<Widget>[
                                DabblerIcon(
                                  tagIcon!,
                                  size: 14,
                                  color: DabblerPalette.ink,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                tagLabel!,
                                style: DabblerCreationText.resolve(
                                  DabblerType.caption1,
                                  direction,
                                  DabblerPalette.ink,
                                  DabblerType.semibold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      DabblerCreationText(
                        name,
                        style: DabblerType.displaySport,
                        color: style.ink,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One sport of a [DabblerSportCarousel].
@immutable
class DabblerSportCarouselItem {
  /// A sport.
  const DabblerSportCarouselItem({
    required this.name,
    required this.background,
    this.artwork,
    this.tagLabel,
    this.tagIcon,
  });

  /// See [DabblerSportChoiceCard.name].
  final String name;

  /// See [DabblerSportChoiceCard.background].
  final Color background;

  /// See [DabblerSportChoiceCard.artwork].
  final Widget? artwork;

  /// See [DabblerSportChoiceCard.tagLabel].
  final String? tagLabel;

  /// See [DabblerSportChoiceCard.tagIcon].
  final String? tagIcon;
}

/// SportCarousel — step 0's swipe carousel of [DabblerSportChoiceCard]s, its
/// page dots and the swipe hint (`Creation.dc.html` step 0, KAN-1093).
///
/// The cards are 300 wide, 12 apart (`left:46px` then `358px`), centred;
/// off-centre cards are `scale(.92)`. 22 under the cards the dots
/// (`gap:6px`; 6×6 at white 38%, the current one 22×6 white) sit over the
/// [hint] (12, white 60%), `gap:8px`. In a [DabblerCreationFlowPage] it is
/// the `body`, with `bodyPadding` top
/// [DabblerCreationFlowPage.sportCarouselTop].
class DabblerSportCarousel extends StatefulWidget {
  /// A carousel.
  const DabblerSportCarousel({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.onChanged,
    this.hint,
    this.semanticLabel,
  });

  /// `left:46px` → `left:358px`: 300 + 12.
  static const double spacing = 12;

  /// `scale(0.92)` off centre.
  static const double offScale = 0.92;

  /// 22 between the cards and the dots (`top:700px` − 678).
  static const double dotsTop = 22;

  /// The current dot's `width:22px`.
  static const double activeDotWidth = 22;

  /// `height:6px; width:6px`.
  static const double dotSize = 6;

  /// The sports.
  final List<DabblerSportCarouselItem> items;

  /// The sport shown first.
  final int initialIndex;

  /// The centred sport changed.
  final ValueChanged<int>? onChanged;

  /// "Swipe to change sport".
  final String? hint;

  /// The dots' accessible label ("sports").
  final String? semanticLabel;

  @override
  State<DabblerSportCarousel> createState() => _DabblerSportCarouselState();
}

class _DabblerSportCarouselState extends State<DabblerSportCarousel> {
  PageController? _controller;
  late int _index = widget.initialIndex;
  double _viewport = 0;

  PageController _controllerFor(double width) {
    if (_controller == null || _viewport != width) {
      final int page = _controller?.hasClients == true
          ? (_controller!.page ?? _index.toDouble()).round()
          : _index;
      _controller?.dispose();
      _viewport = width;
      _controller = PageController(
        initialPage: page,
        viewportFraction: math.min(
          1,
          (DabblerSportChoiceCard.width + DabblerSportCarousel.spacing) / width,
        ),
      );
    }
    return _controller!;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DabblerCreationStyle style = DabblerCreationStyle.of(context);
    final Duration duration = DabblerMotion.reduceMotion(context)
        ? Duration.zero
        : DabblerMotion.slow;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: DabblerSportChoiceCard.height,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              return PageView.builder(
                controller: _controllerFor(c.maxWidth),
                itemCount: widget.items.length,
                onPageChanged: (int i) {
                  setState(() => _index = i);
                  widget.onChanged?.call(i);
                },
                itemBuilder: (BuildContext context, int i) {
                  final DabblerSportCarouselItem it = widget.items[i];
                  final bool focused = i == _index;
                  return Center(
                    child: AnimatedScale(
                      scale: focused ? 1 : DabblerSportCarousel.offScale,
                      duration: duration,
                      curve: DabblerMotion.easeOut,
                      child: DabblerSportChoiceCard(
                        name: it.name,
                        background: it.background,
                        artwork: it.artwork,
                        tagLabel: it.tagLabel,
                        tagIcon: it.tagIcon,
                        focused: focused,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: DabblerSportCarousel.dotsTop),
        Semantics(
          label: widget.semanticLabel,
          value: '${_index + 1}/${widget.items.length}',
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < widget.items.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: duration,
                    curve: DabblerMotion.easeOut,
                    width: i == _index
                        ? DabblerSportCarousel.activeDotWidth
                        : DabblerSportCarousel.dotSize,
                    height: DabblerSportCarousel.dotSize,
                    decoration: BoxDecoration(
                      color: i == _index ? style.ink : style.dotInactive,
                      borderRadius: DabblerRadius.pillAll,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (widget.hint != null) ...<Widget>[
          const SizedBox(height: 8),
          DabblerCreationText(
            widget.hint!,
            style: DabblerType.caption1,
            color: style.inkFaint,
          ),
        ],
      ],
    );
  }
}
