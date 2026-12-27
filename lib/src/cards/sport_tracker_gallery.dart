/// Gallery entry for the sport profile tracker cards.
library;

import 'package:flutter/widgets.dart';

import '../gallery/gallery_entry.dart';
import '../gallery/gallery_specimen.dart';
import '../tokens/dabbler_geometry.dart';
import 'sport_tracker.dart';

/// Sport tracker specimens.
const List<GalleryEntry> sportTrackerGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'sport-tracker',
    page: 'components/sport-tracker',
    group: GalleryPurpose.contentContainers,
    title: 'Sport tracker — the sport profile cards',
    description: 'The frame of Sport Profile v2, with its sample figures.',
    builder: _specimens,
  ),
];

Widget _specimens(BuildContext context) => GalleryStack(
  children: <Widget>[
    const GallerySpecimen(
      label: 'title and tier',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DabblerSpacing.space3,
        children: <Widget>[
          DabblerSportTitle(
            name: 'Padel',
            subtitle: 'Padel · overall level 1.0',
          ),
          DabblerTierPill(label: 'CHALLENGER', number: '2'),
        ],
      ),
    ),
    const GallerySpecimen(
      label: 'minutes and efficiency',
      child: SizedBox(
        width: 340,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DabblerSpacing.space3,
            children: <Widget>[
              Expanded(
                child: DabblerMinutesPlayedCard(
                  value: '480',
                  label: 'MIN PLAYED',
                  caption: 'across 24 booked games',
                ),
              ),
              DabblerEfficiencyCard(
                fraction: 0.92,
                value: '92%',
                label: 'efficiency',
              ),
            ],
          ),
        ),
      ),
    ),
    GallerySpecimen(
      label: 'points and completed matches',
      child: SizedBox(
        width: 357,
        child: Row(
          spacing: DabblerSpacing.space3,
          children: <Widget>[
            Expanded(
              child: DabblerGameStatsCard(
                title: 'Complete game stats',
                points: '1,650',
                pointsLabel: 'Player points',
                openLabel: 'Open',
                onOpen: () {},
              ),
            ),
            const SizedBox(
              width: DabblerCompletedMatchesCard.width,
              child: DabblerCompletedMatchesCard(
                title: 'Completed matches',
                count: '72',
                fraction: 0.9,
                percent: '90%',
              ),
            ),
          ],
        ),
      ),
    ),
    const GallerySpecimen(
      label: 'recent match',
      child: DabblerMatchCard(
        home: DabblerMatchSide(
          names: 'Moataz / Rami',
          seeds: <String>['Moataz Mustapha', 'Rami Haddad'],
          score: '6–3',
        ),
        away: DabblerMatchSide(
          names: 'Aisha / Leo',
          seeds: <String>['Aisha Khan', 'Leo Fernandes'],
          score: '3–6',
        ),
        versusLabel: 'VS',
        meta: 'Reform Padel · Tue 7:00 PM',
        outcome: DabblerMatchOutcome.won,
        outcomeLabel: 'Won',
      ),
    ),
  ],
);
