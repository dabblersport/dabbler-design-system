/// Gallery entries for the dark class and course creation flow (KAN-1093).
library;

import 'package:flutter/widgets.dart';

import '../gallery/gallery_entry.dart';
import '../gallery/gallery_specimen.dart';
import '../tokens/dabbler_palette.dart';
import '../tokens/dabbler_type.dart';
import 'creation_cards.dart';
import 'creation_entry.dart';
import 'creation_flow_page.dart';
import 'creation_inputs.dart';
import 'creation_parts.dart';
import 'creation_selectors.dart';
import 'creation_settings.dart';
import 'creation_sport_carousel.dart';

/// Creation flow specimens.
const List<GalleryEntry> creationGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'creation-flow',
    page: 'components/creation-flow',
    group: GalleryPurpose.structure,
    title: 'CreationFlowPage — the dark class and course creation steps',
    description:
        'The Type, Schedule, Spots and price, Name and Review steps of the '
        'class flow, and step 0\'s sport carousel, each in a 393×852 frame.',
    builder: _creation,
  ),
];

const double _w = 393;
const double _h = 852;

Widget _frame(Widget page) => SizedBox(width: _w, height: _h, child: page);

DabblerCreationFlowPage _page({
  required int step,
  required String title,
  String? hint,
  String label = 'Padel class',
  List<Widget> children = const <Widget>[],
  Widget? body,
  EdgeInsetsGeometry bodyPadding = DabblerCreationFlowPage.defaultBodyPadding,
  String continueLabel = 'Continue',
  bool enabled = true,
  String? disabledReason,
}) => DabblerCreationFlowPage(
  stepCount: 7,
  stepIndex: step,
  label: label,
  title: title,
  navLabel: step == 0 ? 'Close' : 'Back',
  navKind: step == 0
      ? DabblerCreationNavKind.close
      : DabblerCreationNavKind.back,
  onNav: () {},
  nextHint: hint,
  disabledReason: disabledReason,
  continueLabel: continueLabel,
  onContinue: enabled ? () {} : null,
  body: body,
  bodyPadding: bodyPadding,
  children: children,
);

Widget _creation(BuildContext context) => GalleryStack(
  children: <Widget>[
    GallerySpecimen(
      label: 'step 0 — sport carousel, close button',
      child: _frame(
        _page(
          step: 0,
          label: 'Create class or course',
          title: 'Choose sport',
          hint: 'Next: type',
          continueLabel: 'Continue · Padel',
          bodyPadding: const EdgeInsetsDirectional.only(
            top: DabblerCreationFlowPage.sportCarouselTop,
          ),
          body: const DabblerSportCarousel(
            initialIndex: 1,
            hint: 'Swipe to change sport',
            semanticLabel: 'sports',
            items: <DabblerSportCarouselItem>[
              DabblerSportCarouselItem(
                name: 'Football',
                background: DabblerPalette.sportP600,
              ),
              DabblerSportCarouselItem(
                name: 'Padel',
                background: DabblerPalette.socialP600,
              ),
              DabblerSportCarouselItem(
                name: 'Running',
                background: DabblerPalette.activeP600,
              ),
            ],
          ),
        ),
      ),
    ),
    GallerySpecimen(
      label: 'type — image choice cards, course chosen',
      child: _frame(
        _page(
          step: 1,
          label: 'Padel',
          title: 'Choose type',
          hint: 'Next: place and level',
          children: <Widget>[
            DabblerImageChoiceCard(
              title: 'Single class',
              subtitle: 'One session at a set date and time.',
              selected: false,
              onTap: () {},
              background: DabblerPalette.socialP700,
            ),
            DabblerImageChoiceCard(
              title: 'Course',
              subtitle: 'A series of sessions on fixed weekdays.',
              selected: true,
              onTap: () {},
              background: DabblerPalette.activeP600,
            ),
          ],
        ),
      ),
    ),
    GallerySpecimen(
      label: 'place — compact cards, venue card, level pills',
      child: _frame(
        _page(
          step: 2,
          label: 'Padel course',
          title: 'Place and level',
          hint: 'Next: schedule',
          children: <Widget>[
            DabblerCreationSection(
              label: 'Place',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: DabblerImageChoiceCard(
                          size: DabblerImageChoiceSize.compact,
                          title: 'Venue',
                          subtitle: 'Pick from the list',
                          selected: true,
                          onTap: () {},
                          background: DabblerPalette.socialP600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DabblerImageChoiceCard(
                          size: DabblerImageChoiceSize.compact,
                          title: 'Drop a pin',
                          subtitle: 'Anywhere on the map',
                          selected: false,
                          pinIcon: 'location',
                          onTap: () {},
                          background: DabblerPalette.socialP600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DabblerVenuePickCard.topMargin),
                  DabblerVenuePickCard(
                    title: 'Padel Pro JLT',
                    subtitle: 'Selected venue',
                    actionLabel: 'Change',
                    onAction: () {},
                  ),
                ],
              ),
            ),
            DabblerCreationSection(
              label: 'Level',
              note: 'Optional',
              child: DabblerPillChoices(
                labels: const <String>['Beginner', 'Intermediate', 'Advanced'],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ],
        ),
      ),
    ),
    GallerySpecimen(
      label: 'schedule — hero, date strip, pills, weekdays, sessions',
      child: _frame(
        _page(
          step: 3,
          label: 'Padel course',
          title: 'Schedule',
          hint: 'Next: spots and price',
          children: <Widget>[
            const DabblerArtworkHeroCard(
              height: DabblerArtworkHeroCard.scheduleCourseHeight,
              background: DabblerPalette.activeP600,
              title: 'Mon and Wed, 6:00 PM',
              subtitle: '8 sessions, 5 to 28 Jan',
            ),
            DabblerCreationSection(
              label: 'Start date',
              trailing: DabblerCreationLink(
                label: 'January',
                icon: 'calendar',
                size: DabblerCreationLinkSize.small,
                onTap: () {},
              ),
              child: DabblerDateStrip(
                selectedIndex: 0,
                onSelected: (_) {},
                days: const <DabblerDateStripDay>[
                  DabblerDateStripDay(weekday: 'Mon', day: '5'),
                  DabblerDateStripDay(weekday: 'Tue', day: '6'),
                  DabblerDateStripDay(weekday: 'Wed', day: '7'),
                  DabblerDateStripDay(weekday: 'Thu', day: '8'),
                  DabblerDateStripDay(weekday: 'Fri', day: '9'),
                  DabblerDateStripDay(weekday: 'Sat', day: '10'),
                  DabblerDateStripDay(weekday: 'Sun', day: '11'),
                ],
              ),
            ),
            DabblerCreationSection(
              label: 'Repeats on',
              child: DabblerWeekdayCircles(
                labels: const <String>[
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun',
                ],
                selected: const <int>{0, 2},
                onChanged: (_, _) {},
              ),
            ),
            DabblerCreationSettingsCard(
              rows: <Widget>[
                DabblerCreationSettingsRow.stepper(
                  label: 'Sessions',
                  minHeight: DabblerCreationSettingsRow.standaloneMinHeight,
                  verticalPadding:
                      DabblerCreationSettingsRow.standaloneVerticalPadding,
                  stepper: DabblerCountStepper(
                    value: '8',
                    decrementLabel: 'minus',
                    incrementLabel: 'add',
                    onDecrement: () {},
                    onIncrement: () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    GallerySpecimen(
      label: 'spots and price — settings card, radio card, course price',
      child: _frame(
        _page(
          step: 4,
          label: 'Padel course',
          title: 'Spots and price',
          hint: 'Next: name and description',
          children: <Widget>[
            DabblerCreationSettingsCard(
              rows: <Widget>[
                DabblerCreationSettingsRow.stepper(
                  label: 'Players',
                  stepper: DabblerCountStepper(
                    value: '12',
                    decrementLabel: 'minus',
                    incrementLabel: 'add',
                    onDecrement: () {},
                    onIncrement: () {},
                  ),
                ),
                DabblerCreationSettingsRow.toggle(
                  label: 'Waitlist when full',
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
            DabblerCreationSection(
              label: 'How players book',
              child: DabblerCreationRadioCard(
                selectedIndex: 0,
                onSelected: (_) {},
                options: const <DabblerCreationRadioOption>[
                  DabblerCreationRadioOption(
                    title: 'Course or drop-in',
                    subtitle: 'The full course or a single session',
                  ),
                  DabblerCreationRadioOption(
                    title: 'Course only',
                    subtitle: 'All 8 sessions together',
                  ),
                ],
              ),
            ),
            DabblerCreationSection(
              label: 'Price per player',
              child: DabblerPriceEntryCard(
                height: DabblerArtworkHeroCard.priceCourseHeight,
                background: DabblerPalette.activeP600,
                fields: <Widget>[
                  const DabblerDisplayInput(
                    size: DabblerDisplayInputSize.priceCompact,
                    leadingLabel: 'Full course',
                    prefix: 'AED',
                    placeholder: '0',
                    semanticLabel: 'Full course',
                  ),
                  DabblerSessionPriceRow(
                    title: 'One session',
                    helper: const DabblerSessionPriceHelper(
                      'From the course price',
                    ),
                    stepper: const DabblerCountStepper(
                      value: '0',
                      decrementLabel: 'minus',
                      incrementLabel: 'add',
                      dimmed: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
          enabled: false,
          disabledReason: 'Enter a price to continue',
        ),
      ),
    ),
    GallerySpecimen(
      label: 'name — suggestion, name card, description, add chips',
      child: _frame(
        _page(
          step: 5,
          title: 'Name and description',
          hint: 'Next: review',
          children: <Widget>[
            DabblerSuggestionRow(
              label: 'Suggested from your details',
              actionLabel: 'Suggest another',
              onAction: () {},
            ),
            const DabblerNameEntryCard(
              background: DabblerPalette.socialP700,
              label: 'Name',
              field: DabblerDisplayInput(
                size: DabblerDisplayInputSize.name,
                semanticLabel: 'Name',
              ),
            ),
            const DabblerCreationSection(
              label: 'Description',
              child: DabblerCreationTextArea(semanticLabel: 'Description'),
            ),
            DabblerCreationSection(
              label: 'Add if you like',
              child: Wrap(
                spacing: DabblerAddChip.spacing,
                runSpacing: DabblerAddChip.spacing,
                children: <Widget>[
                  DabblerAddChip(label: 'Ages', onTap: () {}),
                  DabblerAddChip(label: 'What to bring', onTap: () {}),
                  DabblerAddChip(label: 'Coach bio', onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    GallerySpecimen(
      label: 'review — hero and review rows, no hint',
      child: _frame(
        _page(
          step: 6,
          title: 'Review',
          continueLabel: 'Publish class',
          children: <Widget>[
            const DabblerArtworkHeroCard(
              height: DabblerArtworkHeroCard.reviewHeight,
              background: DabblerPalette.socialP700,
              title: 'Padel class for beginners',
              titleStyle: DabblerType.displayHeroTitle,
              singleLineTitle: true,
              subtitle: 'One 60-minute padel class for beginners.',
            ),
            DabblerReviewCard(
              rows: <DabblerReviewRow>[
                DabblerReviewRow(
                  icon: 'location',
                  label: 'Place',
                  value: 'Padel Pro JLT',
                  editLabel: 'Edit',
                  onEdit: () {},
                ),
                DabblerReviewRow(
                  icon: 'money',
                  label: 'Price',
                  value: 'AED 60',
                  editLabel: 'Edit',
                  onEdit: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ],
);
