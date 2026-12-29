import 'package:flutter/widgets.dart';

import '../foundations/icon.dart';
import '../foundations/text.dart';
import '../tokens/dabbler_geometry.dart';
import '../tokens/dabbler_type.dart';

/// One line of the action card: an icon and what it says, e.g. the time.
@immutable
class DabblerDetailFact {
  /// Creates a fact.
  const DabblerDetailFact({required this.icon, required this.text});

  /// The glyph's name.
  final String icon;

  /// The line, already formatted and localised.
  final String text;
}

/// Tells a bottom bar that it stands in the action card of a wide details page
/// (`WEB-LAYOUT.md` §3, type 3) and gives it the card's facts.
///
/// The bar keeps its own content and logic: it asks [holds], and draws a
/// [DabblerActionCardBody] in place of its pinned row.
class DabblerActionCardScope extends InheritedWidget {
  /// Marks [child] as the content of an action card.
  const DabblerActionCardScope({
    super.key,
    this.facts = const <DabblerDetailFact>[],
    required super.child,
  });

  /// The lines between the price and the actions.
  final List<DabblerDetailFact> facts;

  static DabblerActionCardScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DabblerActionCardScope>();

  /// Whether [context] is inside an action card.
  static bool holds(BuildContext context) => _of(context) != null;

  @override
  bool updateShouldNotify(DabblerActionCardScope oldWidget) =>
      oldWidget.facts != facts;
}

/// What an action card draws: the price, the card's facts, and the actions
/// stacked at the card's width.
class DabblerActionCardBody extends StatelessWidget {
  /// Creates the body.
  const DabblerActionCardBody({
    super.key,
    this.price,
    this.caption,
    this.actions = const <Widget>[],
  });

  /// The price figure.
  final String? price;

  /// The unit under [price].
  final String? caption;

  /// The actions, the first on top.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final List<DabblerDetailFact> facts =
        DabblerActionCardScope._of(context)?.facts ??
        const <DabblerDetailFact>[];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DabblerSpacing.space5,
      children: <Widget>[
        if (price != null || caption != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (price != null) DabblerText(price!, style: DabblerType.title2),
              if (caption != null)
                DabblerText(
                  caption!,
                  style: DabblerType.footnote,
                  tone: DabblerTextTone.secondary,
                ),
            ],
          ),
        if (facts.isNotEmpty)
          Column(
            spacing: DabblerSpacing.space3,
            children: <Widget>[
              for (final DabblerDetailFact fact in facts)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: DabblerSpacing.space3,
                  children: <Widget>[
                    DabblerIcon(fact.icon, size: DabblerSizing.iconSm),
                    Expanded(
                      child: DabblerText(
                        fact.text,
                        style: DabblerType.smallTight,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        if (actions.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DabblerSpacing.space3,
            children: actions,
          ),
      ],
    );
  }
}
