import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../forms/_host.dart';

const DabblerMatchSide _home = DabblerMatchSide(
  names: 'Moataz / Rami',
  seeds: <String>['a', 'b'],
  score: '6–3',
);
const DabblerMatchSide _away = DabblerMatchSide(
  names: 'Aisha / Leo',
  seeds: <String>['c', 'd'],
  score: '3–6',
);

void main() {
  test('the meter rounds to twelve steps, and never breaks on bad input', () {
    expect(DabblerEfficiencyCard.filled(0.92), 11);
    expect(DabblerEfficiencyCard.filled(0), 0);
    expect(DabblerEfficiencyCard.filled(2), 12);
    expect(DabblerEfficiencyCard.filled(double.nan), 0);
  });

  for (final TextDirection dir in TextDirection.values) {
    final bool ltr = dir == TextDirection.ltr;

    testWidgets(
      'match card: the sides mirror, the score does not (${dir.name})',
      (WidgetTester t) async {
        int taps = 0;
        await t.pumpWidget(
          host(
            Center(
              child: DabblerMatchCard(
                home: _home,
                away: _away,
                versusLabel: 'VS',
                meta: 'Reform Padel',
                outcome: DabblerMatchOutcome.won,
                outcomeLabel: 'Won',
                onTap: () => taps++,
              ),
            ),
            direction: dir,
          ),
        );
        expect(t.getSize(find.byType(DabblerMatchCard)).width, 216);
        final double vs = t.getCenter(find.text('VS')).dx;
        final double first = t
            .getCenter(find.byType(DabblerAvatarGroup).first)
            .dx;
        expect(ltr ? first < vs : first > vs, isTrue);
        final double name = t.getCenter(find.text('Moataz / Rami')).dx;
        expect(
          ltr ? name < vs : name > vs,
          isTrue,
          reason: 'the name sits at the start, the score at the end',
        );
        expect(find.text('6–3'), findsOneWidget);
        expect(find.text('3–6'), findsOneWidget);
        await t.tap(find.text('Won'));
        expect(taps, 1);
      },
    );

    testWidgets('tier pill is 33 tall with a 31 number block (${dir.name})', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        host(
          const Center(
            child: DabblerTierPill(label: 'CHALLENGER', number: '2'),
          ),
          direction: dir,
        ),
      );
      expect(t.getSize(find.byType(DabblerTierPill)).height, 33);
      final double n = t.getCenter(find.text('2')).dx;
      final double l = t.getCenter(find.text('CHALLENGER')).dx;
      expect(ltr ? n < l : n > l, isTrue);
    });
  }

  testWidgets('unknown sides draw one group, no VS and no outcome', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(
      host(
        const DabblerMatchCard(
          home: DabblerMatchSide(
            names: 'Moataz / Rami / Aisha',
            seeds: <String>['a', 'b', 'c'],
          ),
          versusLabel: 'VS',
          meta: 'Reform Padel',
        ),
      ),
    );
    expect(find.text('VS'), findsNothing);
    expect(find.byType(DabblerAvatarGroup), findsOneWidget);
  });

  testWidgets('rail header is 44 tall and its link opens the list', (
    WidgetTester t,
  ) async {
    int opens = 0;
    await t.pumpWidget(
      host(
        DabblerSportRailHeader(
          title: 'Recent matches',
          actionLabel: 'See all',
          onAction: () => opens++,
        ),
      ),
    );
    expect(t.getSize(find.byType(DabblerSportRailHeader)).height, 44);
    await t.tap(find.text('See all'));
    expect(opens, 1);
  });

  testWidgets('game stats: the button opens', (WidgetTester t) async {
    int opens = 0;
    await t.pumpWidget(
      host(
        DabblerGameStatsCard(
          title: 'Complete game stats',
          points: '1,650',
          pointsLabel: 'Player points',
          openLabel: 'Open',
          onOpen: () => opens++,
        ),
      ),
    );
    await t.tap(find.bySemanticsLabel('Open'));
    expect(opens, 1);
  });

  for (final bool roomy in <bool>[false, true]) {
    testWidgets('segmented track is ${roomy ? 51 : 45} (roomy $roomy)', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        host(
          Center(
            child: DabblerTabs(
              variant: DabblerTabsVariant.segmented,
              mutedInactive: true,
              roomyTrack: roomy,
              value: 'a',
              onChanged: (_) {},
              items: const <DabblerTabItem>[
                DabblerTabItem(id: 'a', label: 'a'),
                DabblerTabItem(id: 'b', label: 'b'),
              ],
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerTabs)).height, roomy ? 51 : 45);
      final DabblerColors c = testColors();
      expect(
        t.widget<Text>(find.text('b')).style!.color,
        roomy ? c.textTertiary : c.textSecondary,
      );
    });
  }

  group('segmented tabs, labelFit.scroll', () {
    DabblerTabsFitResult fit(List<String> labels, double width) =>
        dabblerTabsScroll(
          labels: labels,
          width: width,
          direction: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        );
    // The test font draws each glyph 15 wide; padding is 30 a segment.

    test('segments that fit fill the track, a long one keeps its width', () {
      final DabblerTabsFitResult r = fit(<String>['ab', 'abcdefgh', 'ab'], 319);
      expect(r.scroll, isFalse);
      expect(r.scale, 1);
      expect(r.widths![1], 150);
      expect(r.widths![0], r.widths![2]);
      expect(r.widths!.reduce((double a, double b) => a + b), 319 - 12);
    });

    test('segments that do not fit scroll at full size', () {
      final DabblerTabsFitResult r = fit(<String>[
        'abcdefgh',
        'abcdefgh',
        'abcdefgh',
      ], 319);
      expect(r.scroll, isTrue);
      expect(r.scale, 1);
    });

    testWidgets('the strip lays out and a later tab can be chosen', (
      WidgetTester t,
    ) async {
      String? picked;
      await t.pumpWidget(
        host(
          Center(
            child: SizedBox(
              width: 319,
              child: DabblerTabs(
                variant: DabblerTabsVariant.segmented,
                labelFit: DabblerTabsLabelFit.scroll,
                value: 'a',
                onChanged: (String v) => picked = v,
                items: const <DabblerTabItem>[
                  DabblerTabItem(id: 'a', label: 'ab'),
                  DabblerTabItem(id: 'b', label: 'abcdefgh'),
                  DabblerTabItem(id: 'c', label: 'ab'),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(t.getSize(find.byType(DabblerTabs)).width, 319);
      await t.tap(find.text('abcdefgh'));
      expect(picked, 'b');
    });
  });
}
