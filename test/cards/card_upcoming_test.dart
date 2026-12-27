import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../forms/_host.dart';

Widget _tile({
  TextDirection direction = TextDirection.ltr,
  String title = 'Tuesday 5-a-side',
  VoidCallback? onTap,
}) => host(
  DabblerCardUpcoming(
    title: title,
    fraction: 0.4,
    countdownValue: '3',
    countdownUnit: 'hours',
    when: 'Sep 2 · 7:30 PM',
    place: 'Dubai Sports City',
    distance: '3.1 km',
    onTap: onTap,
  ),
  direction: direction,
  width: 300,
);

void main() {
  testWidgets('draws ring centre, title, date and place', (tester) async {
    await tester.pumpWidget(_tile());
    expect(find.byType(DabblerRing), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('hours'), findsOneWidget);
    expect(find.text('Tuesday 5-a-side'), findsOneWidget);
    expect(find.text('Sep 2 · 7:30 PM'), findsOneWidget);
    // Place and distance are separate facts on a MetaLine, split by a dot.
    expect(find.text('Dubai Sports City'), findsOneWidget);
    expect(find.text('3.1 km'), findsOneWidget);
    expect(find.byType(DabblerMetaLine), findsOneWidget);
  });

  testWidgets('fills with the tile tone', (tester) async {
    await tester.pumpWidget(_tile());
    final DabblerCard card = tester.widget(find.byType(DabblerCard));
    final DabblerColors colors = testColors();
    expect(
      card.fill,
      DabblerCardUpcoming.fillOf(colors, DabblerCardUpcomingTone.amber),
    );
  });

  testWidgets('tap fires', (tester) async {
    int n = 0;
    await tester.pumpWidget(_tile(onTap: () => n++));
    await tester.tap(find.text('Tuesday 5-a-side'));
    expect(n, 1);
  });

  testWidgets('RTL Arabic: the ring leads at the right', (tester) async {
    await tester.pumpWidget(
      _tile(direction: TextDirection.rtl, title: 'دوري البادل الزوجي'),
    );
    final double ring = tester.getCenter(find.byType(DabblerRing)).dx;
    final double title = tester.getCenter(find.text('دوري البادل الزوجي')).dx;
    expect(ring, greaterThan(title));
  });

  for (final bool rail in <bool>[true, false]) {
    testWidgets('a tag is drawn in the tile inks in dark (rail: $rail)', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          DabblerCardUpcoming(
            rail: rail,
            month: rail ? null : 'JAN',
            day: rail ? null : '5',
            title: 'Junior Football Skills',
            fraction: 0.89,
            countdownValue: '8',
            countdownUnit: 'hours',
            when: '6:00 PM',
            place: 'Al Quoz Pitch 3',
            tag: const DabblerListingTag(
              label: 'Booked',
              tone: DabblerListingTagTone.success,
            ),
          ),
          brightness: Brightness.dark,
          width: 357,
        ),
      );
      expect(tester.takeException(), isNull);
      final Text words = tester.widget<Text>(find.text('Booked'));
      expect(
        words.style!.color,
        testColors().success.strong,
        reason: 'the tile stays light in dark mode, so its tag does too',
      );
      final DabblerRing ring = tester.widget(find.byType(DabblerRing));
      expect(ring.color, testColors().warning.strong);
      // Rail: beside the title. Date first: under the place and time.
      final double title = tester
          .getCenter(find.text('Junior Football Skills'))
          .dy;
      final double tag = tester.getCenter(find.text('Booked')).dy;
      expect(rail ? (tag - title).abs() < 2 : tag > title + 20, isTrue);
    });
  }

  testWidgets('a past game card: counts at the start, a neutral bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const DabblerCardGame(
          title: 'Tuesday 5-a-side',
          meta: <String>[
            'A venue with a long name of its own',
            '2.1 km',
            '90 min',
          ],
          progress: DabblerCardEventPlayers(
            label: '10 of 10 players',
            joined: 10,
            capacity: 10,
            note: 'Ended',
            tone: DabblerProgressBarTone.neutral,
          ),
          trailing: DabblerFeedAction(icon: 'heart', count: 14),
        ),
        width: 320,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byType(DabblerFeedAction)).dx -
          tester.getTopLeft(find.byType(DabblerCardGame)).dx,
      lessThan(30),
    );
    expect(
      tester.widget<Text>(find.text('Ended')).style!.color,
      testColors().textTertiary,
    );
    // The place gives way, not the distance or the length.
    final RenderParagraph km = tester.renderObject(find.text('2.1 km'));
    expect(km.didExceedMaxLines, isFalse);
  });
}
