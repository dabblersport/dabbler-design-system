import 'dart:ui' show SemanticsAction;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/png_harness.dart';

/// KAN-1103: the parts of a listing tab with nothing in it, against
/// `Listings.dc.html`, `Play · empty_*`.
final DabblerColors _colors = DabblerColors.resolve(
  theme: DabblerTheme.sport,
  brightness: Brightness.light,
);

const List<DabblerTip> _tips = <DabblerTip>[
  DabblerTip(icon: 'book', title: 'One', text: 'Short.'),
  DabblerTip(
    icon: 'bag-2',
    title: 'Two',
    text:
        'Two against two, scored like tennis. The ball must bounce on your '
        'floor first; after that it can hit the glass and stay in play.',
  ),
  DabblerTip(icon: 'flash', title: 'Three', text: 'Short.'),
  DabblerTip(icon: 'flash', title: 'Four', text: 'Short.'),
];

Future<void> _pump(
  WidgetTester t,
  Widget child, {
  double width = 393,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) async {
  t.view.physicalSize = const Size(393, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: <ThemeExtension<dynamic>>[_colors]),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );
  await t.pump();
}

Finder _cards() => find.descendant(
  of: find.byType(DabblerTipRail),
  matching: find.byType(DabblerCard),
);

int _dot(WidgetTester t) =>
    t.widget<DabblerPageDots>(find.byType(DabblerPageDots)).index;

void main() {
  setUpAll(loadDesignSystemFonts);

  group('PhotoHero', () {
    const DabblerPhotoHero hero = DabblerPhotoHero(
      title: 'No padel games yet',
      ground: DabblerPalette.ink,
      badgeLabel: 'Team game',
      badgeIcon: 'people',
    );

    testWidgets('190 tall, title 16 from the side and 14 from the bottom', (
      WidgetTester t,
    ) async {
      await _pump(t, hero, width: 357);
      final Rect card = t.getRect(find.byType(DabblerPhotoHero));
      final Finder title = find.text('No padel games yet');
      expect(card.size, const Size(357, 190));
      expect(t.getRect(title).left - card.left, 16);
      expect(card.bottom - t.getRect(title).bottom, 14);
      final TextStyle s = t.widget<Text>(title).style!;
      expect(s.fontSize, 30);
      expect(s.height! * s.fontSize!, moreOrLessEquals(34));
      expect(s.color, DabblerPalette.paper);
    });

    testWidgets('grows instead of cutting a large title', (
      WidgetTester t,
    ) async {
      await _pump(t, hero, width: 357, scale: 3);
      expect(t.getSize(find.byType(DabblerPhotoHero)).height, greaterThan(190));
      expect(t.takeException(), isNull);
    });

    testWidgets('one node, no action', (WidgetTester t) async {
      final SemanticsHandle h = t.ensureSemantics();
      await _pump(t, hero, width: 357);
      final Finder n = find.bySemanticsLabel('Team game\nNo padel games yet');
      expect(n, findsOneWidget);
      expect(
        t.getSemantics(n).getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
      );
      h.dispose();
    });
  });

  testWidgets('IconStack: 40 circles in a 1px outline, 8 over each other', (
    WidgetTester t,
  ) async {
    for (final TextDirection d in TextDirection.values) {
      await _pump(
        t,
        const Align(
          alignment: AlignmentDirectional.topStart,
          child: DabblerIconStack(
            children: <Widget>[
              SizedBox.expand(key: ValueKey<int>(0)),
              SizedBox.expand(key: ValueKey<int>(1)),
            ],
          ),
        ),
        direction: d,
      );
      expect(t.getSize(find.byType(DabblerIconStack)), const Size(76, 42));
      final Rect a = t.getRect(find.byKey(const ValueKey<int>(0)));
      final Rect b = t.getRect(find.byKey(const ValueKey<int>(1)));
      expect(a.size, const Size(24, 24));
      expect(b.left - a.left, d == TextDirection.ltr ? 34 : -34);
    }
  });

  group('TipRail', () {
    testWidgets('292 wide, 10 apart, all as tall as the tallest', (
      WidgetTester t,
    ) async {
      await _pump(t, const DabblerTipRail(tips: _tips));
      final List<Rect> r = <Rect>[
        for (int i = 0; i < 4; i++) t.getRect(_cards().at(i)),
      ];
      expect(r.first.left, 18);
      expect(r.first.width, 292);
      expect(r[1].left - r[0].right, 10);
      expect(r.map((Rect e) => e.height).toSet(), hasLength(1));
      expect(t.getRect(find.byType(DabblerPageDots)).top - r.first.bottom, 12);
      // It runs to both screen edges.
      expect(t.getSize(find.byType(SingleChildScrollView)).width, 393);
    });

    for (final TextDirection d in TextDirection.values) {
      testWidgets('swipe settles on a card and moves the dots, $d', (
        WidgetTester t,
      ) async {
        await _pump(t, const DabblerTipRail(tips: _tips), direction: d);
        final double sign = d == TextDirection.ltr ? -1 : 1;
        Future<void> swipe() async {
          await t.fling(
            find.byType(SingleChildScrollView),
            Offset(sign * 200, 0),
            800,
          );
          await t.pumpAndSettle();
        }

        expect(_dot(t), 0);
        await swipe();
        expect(_dot(t), 1);
        final Rect second = t.getRect(_cards().at(1));
        expect(
          d == TextDirection.ltr ? second.left : 393 - second.right,
          moreOrLessEquals(18, epsilon: 1),
        );
        await swipe();
        await swipe();
        expect(_dot(t), 3);
      });
    }

    testWidgets('a mouse can drag it', (WidgetTester t) async {
      await _pump(t, const DabblerTipRail(tips: _tips));
      await t.drag(
        find.byType(SingleChildScrollView),
        const Offset(-250, 0),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(_dot(t), 1);
    });

    testWidgets('large text makes the cards taller, never cut', (
      WidgetTester t,
    ) async {
      await _pump(t, const DabblerTipRail(tips: _tips), scale: 2);
      final Finder text = find.text(_tips[1].text);
      final Rect card = t.getRect(_cards().at(1));
      expect(t.getRect(text).bottom, lessThanOrEqualTo(card.bottom - 16));
      expect(t.takeException(), isNull);
    });
  });

  group('EmptyState.filtered', () {
    Widget state(List<String> labels, [List<String>? taps]) =>
        DabblerEmptyState.filtered(
          title: 'No padel games with these filters',
          text: 'Try changing the filters.',
          actions: <DabblerEmptyStateAction>[
            for (final String l in labels)
              DabblerEmptyStateAction(label: l, onPressed: () => taps?.add(l)),
          ],
        );

    Rect button(WidgetTester t, int i) =>
        t.getRect(find.byType(DabblerButton).at(i));

    testWidgets('two buttons share the row, 9 apart', (WidgetTester t) async {
      for (final TextDirection d in TextDirection.values) {
        await _pump(
          t,
          state(<String>['Clear', 'Create']),
          width: 357,
          direction: d,
        );
        final Rect a = button(t, 0);
        final Rect b = button(t, 1);
        expect(a.width, b.width);
        expect(a.top, b.top);
        expect(a.width + b.width + 9, 357 - 2 * 23);
        expect(d == TextDirection.ltr ? b.left - a.right : a.left - b.right, 9);
      }
    });

    testWidgets('one button fills the row', (WidgetTester t) async {
      await _pump(t, state(<String>['Clear']), width: 357);
      expect(button(t, 0).width, 357 - 2 * 23);
    });

    testWidgets('labels that cannot share the row stack, whole', (
      WidgetTester t,
    ) async {
      await _pump(
        t,
        state(<String>['Clear filters', 'Create a basketball meetup']),
        width: 357,
        scale: 2,
      );
      expect(button(t, 1).top, greaterThan(button(t, 0).bottom));
      expect(t.takeException(), isNull);
    });

    testWidgets('each button is its own node', (WidgetTester t) async {
      final SemanticsHandle h = t.ensureSemantics();
      final List<String> taps = <String>[];
      await _pump(t, state(<String>['Clear', 'Create'], taps), width: 357);
      for (final String l in <String>['Clear', 'Create']) {
        expect(
          t.getSemantics(find.bySemanticsLabel(l)),
          isSemantics(isButton: true, hasTapAction: true),
        );
        await t.tap(find.text(l));
      }
      expect(taps, <String>['Clear', 'Create']);
      h.dispose();
    });
  });

  testWidgets('PageDots: activeDotWidth narrows the current dot only', (
    WidgetTester t,
  ) async {
    await _pump(
      t,
      const Center(
        child: DabblerPageDots(count: 5, index: 0, activeDotWidth: 18),
      ),
    );
    expect(t.getSize(find.byKey(const ValueKey<int>(0))).width, 18);
    expect(t.getSize(find.byKey(const ValueKey<int>(1))).width, 6);
  });

  testWidgets('Text.drawnSize keeps the Latin size in Arabic', (
    WidgetTester t,
  ) async {
    double size(String s) => t.widget<Text>(find.text(s)).style!.fontSize!;
    await _pump(
      t,
      const Column(
        children: <Widget>[
          DabblerText('drawn', style: DabblerType.displayNote, drawnSize: true),
          DabblerText('resolved', style: DabblerType.displayNote),
        ],
      ),
      direction: TextDirection.rtl,
    );
    expect(size('drawn'), 18);
    expect(size('resolved'), lessThan(18));
  });
}
