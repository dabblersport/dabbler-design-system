/// Gallery entries for the frame and the page types (Web layout 1).
library;

import 'package:flutter/widgets.dart';

import '../cards/card.dart';
import '../controls/button.dart';
import '../controls/rail_arrows.dart';
import '../foundations/text.dart';
import '../gallery/gallery_entry.dart';
import '../gallery/gallery_specimen.dart';
import '../navigation/action_bar.dart';
import '../navigation/bottom_bar.dart';
import '../navigation/side_navigation.dart';
import '../tokens/dabbler_geometry.dart';
import 'action_card.dart';
import 'app_frame.dart';
import 'card_grid.dart';
import 'page_layout.dart';

/// PageLayout specimens.
const List<GalleryEntry> pageLayoutGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'page-layout',
    page: 'components/page-layout',
    group: GalleryPurpose.navigation,
    title: 'PageLayout — the eight page types',
    description:
        'Each type in the frame of a wide window, scaled down: the column, and '
        'the second pane of a type that has one.',
    builder: _types,
  ),
  GalleryEntry(
    id: 'page-layout/sizes',
    page: 'components/page-layout',
    group: GalleryPurpose.navigation,
    title: 'PageLayout — a list of cards at the three sizes',
    description: 'One, two and three cards a row; the navigation follows.',
    builder: _sizes,
  ),
  GalleryEntry(
    id: 'page-layout/action-card',
    page: 'components/page-layout',
    group: GalleryPurpose.navigation,
    title: 'PageLayout — the action card of a details page',
    description:
        'The action bar as it stands beside the content on a wide window: the '
        'price, the facts and the action.',
    builder: _actionCard,
  ),
  GalleryEntry(
    id: 'page-layout/rail-arrows',
    page: 'components/page-layout',
    group: GalleryPurpose.navigation,
    title: 'RailArrows — a sideways row for a mouse',
    description: 'An arrow at each end of the row that has more to show.',
    builder: _arrows,
  ),
];

const Size _phone = Size(390, 844);
const Size _medium = Size(768, 1024);
const Size _wide = Size(1440, 900);

Widget _types(BuildContext context) => GalleryStack(
  children: <Widget>[
    for (final DabblerPageType type in DabblerPageType.values)
      GallerySpecimen(
        label: type.name,
        child: _Window(size: _wide, child: _page(type)),
      ),
  ],
);

Widget _sizes(BuildContext context) => GalleryStack(
  children: <Widget>[
    for (final (String label, Size size) in <(String, Size)>[
      ('phone, 390', _phone),
      ('medium, 768', _medium),
      ('wide, 1440', _wide),
    ])
      GallerySpecimen(
        label: label,
        child: _Window(size: size, child: _page(DabblerPageType.cards)),
      ),
  ],
);

Widget _actionCard(BuildContext context) => GallerySpecimen(
  label: 'action bar in a card',
  child: DabblerCard(
    width: DabblerPageType.details.side,
    child: DabblerActionCardScope(
      facts: const <DabblerDetailFact>[
        DabblerDetailFact(icon: 'calendar', text: 'Tue 6 Jan · 7:00 PM'),
        DabblerDetailFact(icon: 'location', text: 'Al Quoz Pitch 3'),
      ],
      child: DabblerActionBar(
        price: 'AED 40',
        caption: 'per player',
        primary: DabblerButton(
          label: 'Join game',
          size: DabblerButtonSize.full,
          fullWidth: true,
          onPressed: () {},
        ),
      ),
    ),
  ),
);

Widget _arrows(BuildContext context) => GallerySpecimen(
  label: 'medium window',
  child: MediaQuery(
    data: MediaQuery.of(context).copyWith(size: _medium),
    child: DabblerRailArrows(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: DabblerSpacing.space4,
          children: <Widget>[
            for (int i = 1; i <= 8; i++)
              SizedBox(
                width: DabblerSizing.railCardWidth,
                child: _Block('Card $i'),
              ),
          ],
        ),
      ),
    ),
  ),
);

Widget _page(DabblerPageType type) => switch (type) {
  DabblerPageType.listAndDetail => const DabblerPageLayout.listAndDetail(
    list: _Block('List'),
    detail: null,
    emptyDetail: _Block('Nothing chosen yet'),
  ),
  DabblerPageType.cards => DabblerPageLayout(
    type: type,
    child: DabblerCardGridBuilder(
      builder: (BuildContext context, int columns) => ListView(
        padding: const EdgeInsets.all(DabblerSpacing.space6),
        children: <Widget>[
          for (final Widget row in DabblerCardGrid.rows(
            columns: columns,
            cards: <Widget>[for (int i = 1; i <= 6; i++) _Block('Card $i')],
          ))
            Padding(
              padding: const EdgeInsets.only(bottom: DabblerSpacing.space4),
              child: row,
            ),
        ],
      ),
    ),
  ),
  _ => DabblerPageLayout(
    type: type,
    side: type.side == null ? null : const _Block('Side'),
    child: _Block('${type.column.toInt()}'),
  ),
};

/// A window of [size] holding the frame, scaled into the specimen.
class _Window extends StatelessWidget {
  const _Window({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.topStart,
    child: SizedBox.fromSize(
      size: size,
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(size: size, padding: EdgeInsets.zero),
        child: DabblerAppFrame(
          navigation: DabblerSideNavigation(
            extended: size == _wide,
            items: DabblerNavigationBottomBar.defaultItems,
            active: 'home',
            onSelect: (_) {},
          ),
          child: child,
        ),
      ),
    ),
  );
}

class _Block extends StatelessWidget {
  const _Block(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DabblerCard(child: DabblerText(label));
}
