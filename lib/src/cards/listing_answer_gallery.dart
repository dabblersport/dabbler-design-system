/// Gallery entries for a listing tab with nothing in it (KAN-1103):
/// [DabblerPhotoHero], [DabblerIconStack], [DabblerTipRail] and
/// [DabblerEmptyState.filtered].
///
/// Mirrors `Listings.dc.html`, `Play · empty_all`, `empty_padel`,
/// `empty_swim` and `empty_filter`.
library;

import 'package:flutter/widgets.dart';

import '../controls/button.dart';
import '../foundations/sport_icon.dart';
import '../foundations/sports.dart';
import '../gallery/gallery_entry.dart';
import '../gallery/gallery_specimen.dart';
import '../surfaces/icon_stack.dart';
import '../tokens/dabbler_palette.dart';
import 'empty_state.dart';
import 'empty_state_actions.dart';
import 'photo_hero.dart';
import 'tip_rail.dart';

/// Listing answer specimens.
const List<GalleryEntry> listingAnswerGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'photo-hero',
    page: 'components/photo-hero',
    group: GalleryPurpose.contentContainers,
    title: 'PhotoHero — a badge and a title on a photograph',
    description:
        'With a badge, and without one. The specimen draws the ground only; '
        'the photograph is the caller\'s.',
    builder: _hero,
  ),
  GalleryEntry(
    id: 'tip-rail',
    page: 'components/tip-rail',
    group: GalleryPurpose.contentContainers,
    title: 'TipRail — swipeable tips with page dots',
    description: 'Three tips of different lengths, all as tall as the tallest.',
    builder: _rail,
  ),
  GalleryEntry(
    id: 'icon-stack',
    page: 'components/icon-stack',
    group: GalleryPurpose.contentContainers,
    title: 'IconStack — overlapping circles',
    description: 'Five sport pictures, each over the one before it.',
    builder: _stack,
  ),
  GalleryEntry(
    id: 'empty-state/filtered',
    page: 'components/empty-state',
    group: GalleryPurpose.statusAndFeedback,
    title: 'EmptyState — filtered',
    description: 'Two buttons side by side, and one filling the row.',
    builder: _filtered,
  ),
];

/// The frames' content width at a 393 screen.
const double _width = 357;

Widget _hero(BuildContext context) => const GalleryStack(
  children: <Widget>[
    GallerySpecimen(
      label: 'With a badge',
      child: SizedBox(
        width: _width,
        child: DabblerPhotoHero(
          title: 'No padel games yet',
          ground: DabblerPalette.ink,
          badgeLabel: 'Team game',
          badgeIcon: 'people',
        ),
      ),
    ),
    GallerySpecimen(
      label: 'Title only',
      child: SizedBox(
        width: _width,
        child: DabblerPhotoHero(
          title: 'No padel games yet',
          ground: DabblerPalette.ink,
        ),
      ),
    ),
  ],
);

Widget _rail(BuildContext context) => const DabblerTipRail(
  tips: <DabblerTip>[
    DabblerTip(
      icon: 'book',
      title: 'Rules in a minute',
      text:
          'Two against two, scored like tennis. The ball must bounce on your '
          'floor first; after that it can hit the glass and stay in play.',
    ),
    DabblerTip(
      icon: 'bag-2',
      title: 'What to bring',
      text: 'A racket, shoes and water.',
    ),
    DabblerTip(
      icon: 'flash',
      title: 'Warm up',
      text: 'Five easy minutes before the first point.',
    ),
  ],
);

Widget _stack(BuildContext context) => const DabblerIconStack(
  children: <Widget>[
    DabblerSportIcon(DabblerSport.football),
    DabblerSportIcon(DabblerSport.padel),
    DabblerSportIcon(DabblerSport.basketball),
    DabblerSportIcon(DabblerSport.swimming),
    DabblerSportIcon(DabblerSport.tennis),
  ],
);

Widget _filtered(BuildContext context) => GalleryStack(
  children: <Widget>[
    GallerySpecimen(
      label: 'Two actions',
      child: SizedBox(
        width: _width,
        child: DabblerEmptyState.filtered(
          title: 'No padel games with these filters',
          text: 'Try changing the filters, or create a game yourself.',
          actions: <DabblerEmptyStateAction>[
            DabblerEmptyStateAction(
              label: 'Clear filters',
              tone: DabblerButtonTone.secondary,
              onPressed: () {},
            ),
            DabblerEmptyStateAction(
              label: 'Create a padel game',
              onPressed: () {},
            ),
          ],
        ),
      ),
    ),
    GallerySpecimen(
      label: 'One action',
      child: SizedBox(
        width: _width,
        child: DabblerEmptyState.filtered(
          title: 'No classes with these filters',
          text: 'Try changing the filters.',
          actions: <DabblerEmptyStateAction>[
            DabblerEmptyStateAction(
              label: 'Clear filters',
              tone: DabblerButtonTone.secondary,
              onPressed: () {},
            ),
          ],
        ),
      ),
    ),
  ],
);
