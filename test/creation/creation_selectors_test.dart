// KAN-1093: date strip, pill choices, weekday circles, section and link.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_creation_host.dart';

const List<DabblerDateStripDay> _week = <DabblerDateStripDay>[
  DabblerDateStripDay(weekday: 'Mon', day: '5'),
  DabblerDateStripDay(weekday: 'Tue', day: '6'),
  DabblerDateStripDay(weekday: 'Wed', day: '7'),
  DabblerDateStripDay(weekday: 'Thu', day: '8'),
  DabblerDateStripDay(weekday: 'Fri', day: '9'),
  DabblerDateStripDay(weekday: 'Sat', day: '10'),
  DabblerDateStripDay(weekday: 'Sun', day: '11'),
];

BoxDecoration _boxOf(WidgetTester t, Finder text) =>
    t
            .widget<DecoratedBox>(
              find
                  .ancestor(of: text, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  group('DabblerDateStrip', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('7 cells 58 tall, gap 6, radius lg; first at the start '
          '(${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            DabblerDateStrip(days: _week, selectedIndex: 0, onSelected: (_) {}),
            direction: dir,
          ),
        );
        final Rect mon = t.getRect(find.text('Mon'));
        final Rect tue = t.getRect(find.text('Tue'));
        expect(
          dir == TextDirection.ltr ? mon.left < tue.left : mon.left > tue.left,
          isTrue,
        );
        final Finder cells = find.byWidgetPredicate(
          (Widget w) => w is SizedBox && w.height == 58,
        );
        expect(cells, findsNWidgets(7));
        final List<Rect> r = cells
            .evaluate()
            .map((Element e) => t.getRect(find.byWidget(e.widget)))
            .toList();
        expect(r.first.width, closeTo((353 - 36) / 7, 0.01));
        final List<Rect> sorted = r
          ..sort((Rect a, Rect b) => a.left.compareTo(b.left));
        expect(sorted[1].left - sorted[0].right, closeTo(6, 0.01));
        expect(_boxOf(t, find.text('Mon')).borderRadius, DabblerRadius.lgAll);
      });
    }

    testWidgets('chosen p-600 + paper; others card, 1px outline, ink', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(DabblerDateStrip(days: _week, selectedIndex: 0)),
      );
      final BoxDecoration on = _boxOf(t, find.text('Mon'));
      expect(on.color, DabblerPalette.activeP600);
      expect(on.border, isNull);
      expect(textStyle(t, find.text('5')).color, DabblerPalette.paper);
      final BoxDecoration off = _boxOf(t, find.text('Tue'));
      expect(off.color, darkActive().surfaceCard);
      expect((off.border! as Border).top.color, darkActive().borderDefault);
      expect(textStyle(t, find.text('6')).color, darkActive().textPrimary);
      final TextStyle wd = textStyle(t, find.text('Tue'));
      expect(wd.fontSize, 11);
      expect(wd.height! * 11, closeTo(15, 1e-6));
      expect(wd.fontWeight, FontWeight.w400);
      final TextStyle day = textStyle(t, find.text('6'));
      expect(day.fontSize, 16);
      expect(day.height! * 16, closeTo(21, 1e-6));
      expect(day.fontWeight, FontWeight.w700);
    });

    testWidgets('tap reports the day', (WidgetTester t) async {
      int? got;
      await t.pumpWidget(
        creationHost(
          DabblerDateStrip(
            days: _week,
            selectedIndex: 0,
            onSelected: (int i) => got = i,
          ),
        ),
      );
      await t.tap(find.text('Thu'));
      expect(got, 3);
    });
  });

  group('DabblerPillChoices', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('equal flex pills 44 tall, gap 8, 14/19 600 (${dir.name})', (
        WidgetTester t,
      ) async {
        await t.pumpWidget(
          creationHost(
            DabblerPillChoices(
              labels: const <String>['45 min', '60 min', '90 min'],
              selectedIndex: 1,
              onSelected: (_) {},
            ),
            direction: dir,
          ),
        );
        final Finder pills = find.byWidgetPredicate(
          (Widget w) => w is SizedBox && w.height == 44,
        );
        expect(pills, findsNWidgets(3));
        final double w = (353 - 16) / 3;
        for (final Element e in pills.evaluate()) {
          expect(t.getSize(find.byWidget(e.widget)).width, closeTo(w, 0.01));
        }
        final TextStyle s = textStyle(t, find.text('60 min'));
        expect(s.fontSize, dir == TextDirection.ltr ? 14 : 13.1);
        expect(
          s.height! * s.fontSize!,
          closeTo(dir == TextDirection.ltr ? 19 : 22, 1e-6),
        );
        expect(s.fontWeight, FontWeight.w600);
        expect(s.color, DabblerPalette.paper);
        expect(_boxOf(t, find.text('60 min')).color, DabblerPalette.activeP600);
        expect(
          _boxOf(t, find.text('60 min')).borderRadius,
          DabblerRadius.pillAll,
        );
        expect(_boxOf(t, find.text('45 min')).color, darkActive().surfaceCard);
      });
    }

    testWidgets('null selection draws none chosen; tap reports', (
      WidgetTester t,
    ) async {
      int? got;
      await t.pumpWidget(
        creationHost(
          DabblerPillChoices(
            labels: const <String>['Beginner', 'Intermediate', 'Advanced'],
            selectedIndex: null,
            onSelected: (int i) => got = i,
          ),
        ),
      );
      for (final String l in <String>['Beginner', 'Intermediate', 'Advanced']) {
        expect(_boxOf(t, find.text(l)).color, darkActive().surfaceCard);
      }
      await t.tap(find.text('Advanced'));
      expect(got, 2);
    });
  });

  group('DabblerWeekdayCircles', () {
    const List<String> days = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('seven 44 circles spread edge to edge (${dir.name})', (
        WidgetTester t,
      ) async {
        await t.pumpWidget(
          creationHost(
            DabblerWeekdayCircles(labels: days, selected: const <int>{0, 2}),
            direction: dir,
          ),
        );
        final Rect mon = t.getRect(
          find
              .ancestor(of: find.text('Mon'), matching: find.byType(SizedBox))
              .first,
        );
        expect(mon.size, const Size(44, 44));
        final Rect host = t.getRect(find.byType(DabblerWeekdayCircles));
        if (dir == TextDirection.ltr) {
          expect(mon.left, host.left);
        } else {
          expect(mon.right, host.right);
        }
        final BoxDecoration on = _boxOf(t, find.text('Wed'));
        expect(on.shape, BoxShape.circle);
        expect(on.color, DabblerPalette.activeP600);
        expect(_boxOf(t, find.text('Tue')).color, darkActive().surfaceCard);
        final TextStyle s = textStyle(t, find.text('Tue'));
        expect(s.fontWeight, FontWeight.w600);
      });
    }

    testWidgets('multi-select: toggles report index and next state', (
      WidgetTester t,
    ) async {
      final List<(int, bool)> got = <(int, bool)>[];
      await t.pumpWidget(
        creationHost(
          DabblerWeekdayCircles(
            labels: days,
            selected: const <int>{0},
            onChanged: (int i, bool v) => got.add((i, v)),
          ),
        ),
      );
      await t.tap(find.text('Mon'));
      await t.tap(find.text('Fri'));
      expect(got, <(int, bool)>[(0, false), (4, true)]);
      final SemanticsHandle h = t.ensureSemantics();
      expect(
        t.getSemantics(find.text('Mon')),
        matchesSemantics(
          label: 'Mon',
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      h.dispose();
    });
  });

  group('DabblerCreationSection and DabblerCreationLink', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('label 13/18 600 white, note 12/17 70%, link at the end, '
          'gap 8 (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            DabblerCreationSection(
              label: 'Level',
              note: 'Optional',
              trailing: DabblerCreationLink(
                label: 'January',
                icon: 'calendar',
                size: DabblerCreationLinkSize.small,
                onTap: () {},
              ),
              child: const SizedBox(key: ValueKey<String>('c'), height: 10),
            ),
            direction: dir,
          ),
        );
        final TextStyle label = textStyle(t, find.text('Level'));
        expect(label.fontWeight, FontWeight.w600);
        expect(label.color, DabblerPalette.paper);
        expect(label.height! * label.fontSize!, closeTo(18, 1e-6));
        final TextStyle note = textStyle(t, find.text('Optional'));
        expect(note.color, DabblerPalette.paper.withValues(alpha: 0.7));
        expect(note.height! * note.fontSize!, closeTo(17, 1e-6));
        final Rect l = t.getRect(find.text('Level'));
        final Rect n = t.getRect(find.text('Optional'));
        expect(
          dir == TextDirection.ltr ? n.left - l.right : l.left - n.right,
          6,
        );
        final Rect c = t.getRect(find.byKey(const ValueKey<String>('c')));
        expect(c.top - l.bottom, 8);
        final Rect link = t.getRect(find.byType(DabblerCreationLink));
        final Rect host = t.getRect(find.byType(DabblerCreationSection));
        expect(
          dir == TextDirection.ltr ? link.right : link.left,
          dir == TextDirection.ltr ? host.right : host.left,
        );
        final TextStyle ls = textStyle(t, find.text('January'));
        expect(ls.color, DabblerPalette.activeP300);
        expect(ls.height! * ls.fontSize!, closeTo(18, 1e-6));
        final DabblerIcon cal = t.widget(find.byType(DabblerIcon));
        expect(cal.size, 16);
      });
    }

    testWidgets('regular link is 14/19 and taps', (WidgetTester t) async {
      int taps = 0;
      await t.pumpWidget(
        creationHost(
          Align(
            alignment: Alignment.topLeft,
            child: DabblerCreationLink(label: 'Change', onTap: () => taps++),
          ),
        ),
      );
      final TextStyle s = textStyle(t, find.text('Change'));
      expect(s.fontSize, 14);
      expect(s.height! * 14, closeTo(19, 1e-6));
      await t.tap(find.text('Change'));
      expect(taps, 1);
    });
  });
}
