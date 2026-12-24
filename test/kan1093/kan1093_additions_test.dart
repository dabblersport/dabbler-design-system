import 'dart:typed_data';

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DabblerColors _c(Brightness b) =>
    DabblerColors.resolve(theme: DabblerTheme.main, brightness: b);

Widget _host(
  Widget child, {
  Brightness b = Brightness.light,
  TextDirection dir = TextDirection.ltr,
  Size size = const Size(393, 852),
}) => MaterialApp(
  theme: ThemeData(brightness: b, extensions: <ThemeExtension<dynamic>>[_c(b)]),
  home: MediaQuery(
    data: MediaQueryData(size: size, padding: const EdgeInsets.only(top: 50)),
    child: Directionality(
      textDirection: dir,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(size: size, child: child),
      ),
    ),
  ),
);

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(393, 852);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  group('tileAccent tone', () {
    test('ink is --active-p-700 light, #F9C2DB dark; tile tone unchanged', () {
      expect(_c(Brightness.light).tileAccentInk, DabblerColors.tileAccent.ink);
      expect(_c(Brightness.dark).tileAccentInk, const Color(0xFFF9C2DB));
      expect(
        _c(Brightness.dark).tileAccentTone.ink,
        isNot(const Color(0xFFF9C2DB)),
      );
    });

    for (final Brightness b in Brightness.values) {
      test('ListingTag tileAccent = tile-accent surface + ink ($b)', () {
        final DabblerColors c = _c(b);
        expect(
          DabblerListingTag.fillOf(c, DabblerListingTagTone.tileAccent),
          c.tileAccentTone.surface,
        );
        expect(
          DabblerListingTag.inkOf(c, DabblerListingTagTone.tileAccent),
          c.tileAccentInk,
        );
        expect(DabblerTextTone.tileAccent.colorIn(c), c.tileAccentInk);
      });
    }

    testWidgets('renders the Course tag', (WidgetTester t) async {
      await t.pumpWidget(
        _host(
          const Center(
            child: DabblerListingTag(
              label: 'Course',
              tone: DabblerListingTagTone.tileAccent,
            ),
          ),
        ),
      );
      final Text text = t.widget<Text>(find.text('Course'));
      expect(text.style!.color, _c(Brightness.light).tileAccentInk);
    });
  });

  group('DabblerRoundIconButton', () {
    testWidgets('regular is a 40 disc in a 45 target', (WidgetTester t) async {
      int taps = 0;
      await t.pumpWidget(
        _host(
          Center(
            child: DabblerRoundIconButton(
              icon: 'share',
              semanticLabel: 'Share',
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      final Finder disc = find.byWidgetPredicate(
        (Widget w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      expect(t.getSize(disc), const Size(40, 40));
      expect(
        t.getSize(find.byType(DabblerRoundIconButton)),
        const Size(45, 45),
      );
      final BoxDecoration d =
          t.widget<Container>(disc).decoration! as BoxDecoration;
      expect(d.color, _c(Brightness.light).surfaceCard);
      expect(d.border!.top.color, _c(Brightness.light).borderDefault);
      expect(t.widget<DabblerIcon>(find.byType(DabblerIcon)).size, 20);
      await t.tap(find.byType(DabblerRoundIconButton));
      expect(taps, 1);
      expect(find.bySemanticsLabel('Share'), findsOneWidget);
    });

    testWidgets('large is 48 with a 22 glyph', (WidgetTester t) async {
      await t.pumpWidget(
        _host(
          const Center(
            child: DabblerRoundIconButton(
              icon: 'messages-2',
              semanticLabel: 'Chat',
              size: DabblerRoundIconButtonSize.large,
            ),
          ),
        ),
      );
      expect(
        t.getSize(find.byType(DabblerRoundIconButton)),
        const Size(48, 48),
      );
      expect(t.widget<DabblerIcon>(find.byType(DabblerIcon)).size, 22);
      expect(find.byType(Opacity), findsOneWidget); // disabled: no onPressed
    });
  });

  group('DabblerMapPlaceholder', () {
    testWidgets('110 tall striped well with a 34 bold location pin', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        _host(
          const Center(
            child: SizedBox(width: 300, child: DabblerMapPlaceholder()),
          ),
        ),
      );
      expect(
        t.getSize(find.byType(DabblerMapPlaceholder)),
        const Size(300, 110),
      );
      final DabblerIcon icon = t.widget<DabblerIcon>(find.byType(DabblerIcon));
      expect(icon.name, 'location');
      expect(icon.size, 34);
      expect(icon.weight, DabblerIconWeight.bold);
      expect(icon.color, _c(Brightness.light).brandPrimary);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is CustomPaint && w.painter is DabblerStripePainter,
        ),
        findsOneWidget,
      );
      expect(DabblerMapPlaceholder.stripeBase, const Color(0xFFEDE7DA));
      expect(DabblerMapPlaceholder.stripeLine, const Color(0xFFE6DFCF));
    });

    testWidgets('icon: null draws stripes only', (WidgetTester t) async {
      await t.pumpWidget(_host(const DabblerMapPlaceholder(icon: null)));
      expect(find.byType(DabblerIcon), findsNothing);
    });
  });

  group('DabblerArtworkHeroPage', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('sheet at the bottom, header inset 18 ($dir)', (
        WidgetTester t,
      ) async {
        _phone(t);
        await t.pumpWidget(
          _host(
            dir: dir,
            const DabblerArtworkHeroPage(
              leading: SizedBox(key: Key('lead'), width: 40, height: 40),
              actions: <Widget>[
                SizedBox(key: Key('act'), width: 40, height: 40),
              ],
              children: <Widget>[SizedBox(height: 100)],
            ),
          ),
        );
        final Rect sheet = t.getRect(
          find.byKey(DabblerArtworkHeroPage.sheetKey),
        );
        expect(sheet.bottom, 852);
        expect(sheet.left, 0);
        expect(sheet.right, 393);
        // 1 hairline + 22 + 100 + 34.
        expect(sheet.height, 157);
        final Rect lead = t.getRect(find.byKey(const Key('lead')));
        final Rect act = t.getRect(find.byKey(const Key('act')));
        expect(lead.top, 56);
        if (dir == TextDirection.ltr) {
          expect(lead.left, 18);
          expect(act.right, 393 - 18);
        } else {
          expect(lead.right, 393 - 18);
          expect(act.left, 18);
        }
        final DecoratedBox box = t.widget<DecoratedBox>(
          find.byKey(DabblerArtworkHeroPage.sheetKey),
        );
        final BoxDecoration d = box.decoration as BoxDecoration;
        expect(d.borderRadius, DabblerArtworkHeroPage.sheetBorderRadius);
        expect(
          DabblerArtworkHeroPage.sheetBorderRadius.bottomLeft,
          Radius.zero,
        );
      });
    }

    testWidgets('artwork covers the screen at center 30%', (
      WidgetTester t,
    ) async {
      _phone(t);
      await t.pumpWidget(
        _host(
          DabblerArtworkHeroPage(
            artwork: MemoryImage(kTransparentPng),
            children: const <Widget>[SizedBox(height: 10)],
          ),
        ),
      );
      final Image img = t.widget<Image>(find.byType(Image));
      expect(img.fit, BoxFit.cover);
      expect(img.alignment, const Alignment(0, -0.4));
      expect(t.getSize(find.byType(Image)), const Size(393, 852));
    });
  });

  group('DabblerCalendar.dayBuilder', () {
    testWidgets('null keeps the default pill', (WidgetTester t) async {
      await t.pumpWidget(
        _host(
          Center(
            child: DabblerCalendar(
              month: DateTime(2026, 1),
              showActions: false,
            ),
          ),
        ),
      );
      expect(find.byType(DabblerCalendarDayCell), findsNothing);
    });

    testWidgets('builds 1B cells with today, selected and booked', (
      WidgetTester t,
    ) async {
      final List<DabblerCalendarDay> seen = <DabblerCalendarDay>[];
      DateTime? tapped;
      await t.pumpWidget(
        _host(
          SingleChildScrollView(
            child: DabblerCalendar(
              month: DateTime(2026, 1),
              showActions: false,
              today: DateTime(2026, 1, 5, 14, 30),
              selected: <DateTime>{DateTime(2026, 1, 7)},
              onSelect: (DateTime d) => tapped = d,
              dayBuilder: (BuildContext context, DabblerCalendarDay day) {
                seen.add(day);
                return DabblerCalendarDayCell(
                  day: day,
                  booked: day.date.day == 5 || day.date.day == 7,
                  muted: day.date.day < 5,
                  marks: const <Widget>[Icon(Icons.circle)],
                );
              },
            ),
          ),
        ),
      );
      expect(seen.where((DabblerCalendarDay d) => d.isToday).length, 1);
      expect(
        seen.firstWhere((DabblerCalendarDay d) => d.isToday).date,
        DateTime(2026, 1, 5),
      );
      final Finder today = find.descendant(
        of: find.byKey(DabblerCalendar.dayKey(DateTime(2026, 1, 5))),
        matching: find.byType(DabblerCalendarDayCell),
      );
      expect(t.getSize(today).height, 50);
      final BoxDecoration td =
          t
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: today,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      final DabblerColors c = _c(Brightness.light);
      expect(td.border!.top.color, c.brandPrimary);
      expect(td.border!.top.width, 1.5);
      expect(td.borderRadius, DabblerRadius.mdAll);
      expect(
        find.descendant(
          of: today,
          matching: find.byType(DabblerCalendarBookedDot),
        ),
        findsOneWidget,
      );
      final Finder sel = find.descendant(
        of: find.byKey(DabblerCalendar.dayKey(DateTime(2026, 1, 7))),
        matching: find.byType(DabblerCalendarDayCell),
      );
      final BoxDecoration sd =
          t
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: sel,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(sd.color, c.brandPrimary);
      await t.tap(find.byKey(DabblerCalendar.dayKey(DateTime(2026, 1, 12))));
      expect(tapped, DateTime(2026, 1, 12));
    });

    testWidgets('legend marks', (WidgetTester t) async {
      await t.pumpWidget(
        _host(
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                DabblerCalendarBookedDot(),
                DabblerCalendarTodayMark(),
              ],
            ),
          ),
        ),
      );
      expect(
        t.getSize(find.byType(DabblerCalendarBookedDot)),
        const Size(7, 7),
      );
      expect(
        t.getSize(find.byType(DabblerCalendarTodayMark)),
        const Size(10, 10),
      );
    });
  });
}

/// A 1x1 transparent PNG.
final List<int> _png = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];
final Uint8List kTransparentPng = Uint8List.fromList(_png);
