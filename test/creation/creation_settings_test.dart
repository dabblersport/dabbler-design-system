// KAN-1093: count stepper, settings card and rows, radio card, review card,
// suggestion row, venue card.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_creation_host.dart';

DabblerCountStepper _stepper({
  VoidCallback? minus,
  VoidCallback? plus,
  bool dimmed = false,
}) => DabblerCountStepper(
  value: '12',
  decrementLabel: 'minus',
  incrementLabel: 'add',
  onDecrement: minus,
  onIncrement: plus,
  dimmed: dimmed,
);

void main() {
  group('DabblerCountStepper', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('44 round −/+ at white 10%, 26/32 number, gap 8; − at the '
          'start (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            Align(alignment: Alignment.topLeft, child: _stepper()),
            direction: dir,
          ),
        );
        final Finder minus = find.bySemanticsLabel('minus');
        final Finder plus = find.bySemanticsLabel('add');
        final Rect m = t.getRect(minus);
        final Rect p = t.getRect(plus);
        expect(m.size, const Size(44, 44));
        expect(p.size, const Size(44, 44));
        expect(
          dir == TextDirection.ltr ? m.left < p.left : m.left > p.left,
          isTrue,
        );
        final Rect n = t.getRect(find.text('12'));
        expect(n.width, greaterThanOrEqualTo(40));
        final TextStyle s = textStyle(t, find.text('12'));
        expect(s.height! * s.fontSize!, closeTo(32, 1e-6));
        expect(s.color, DabblerPalette.paper);
        final Container disc = t.widget(
          find.descendant(of: minus, matching: find.byType(Container)),
        );
        expect(
          (disc.decoration! as BoxDecoration).color,
          DabblerPalette.paper.withValues(alpha: 0.1),
        );
        expect((disc.decoration! as BoxDecoration).border, isNull);
        final Rect box = t.getRect(
          find
              .ancestor(
                of: find.text('12'),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        expect(box.width, greaterThanOrEqualTo(40));
        expect(
          dir == TextDirection.ltr ? box.left - m.right : m.left - box.right,
          8,
        );
      });
    }

    testWidgets('taps; dimmed draws at 50%', (WidgetTester t) async {
      int m = 0, p = 0;
      await t.pumpWidget(
        creationHost(
          Align(
            alignment: Alignment.topLeft,
            child: _stepper(minus: () => m++, plus: () => p++),
          ),
        ),
      );
      await t.tap(find.bySemanticsLabel('minus'));
      await t.tap(find.bySemanticsLabel('add'));
      await t.tap(find.bySemanticsLabel('add'));
      expect((m, p), (1, 2));
      expect(find.byType(Opacity), findsNothing);
      await t.pumpWidget(
        creationHost(
          Align(alignment: Alignment.topLeft, child: _stepper(dimmed: true)),
        ),
      );
      expect(t.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
    });
  });

  group('DabblerCreationSettingsCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('stepper row 54, toggle row with a rule, xl card '
          '(${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            DabblerCreationSettingsCard(
              rows: <Widget>[
                DabblerCreationSettingsRow.stepper(
                  label: 'Players',
                  stepper: _stepper(),
                ),
                DabblerCreationSettingsRow.toggle(
                  label: 'Waitlist when full',
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
            direction: dir,
          ),
        );
        final Container card = t.widget(
          find
              .descendant(
                of: find.byType(DabblerCreationSettingsCard),
                matching: find.byType(Container),
              )
              .first,
        );
        final BoxDecoration d = card.decoration! as BoxDecoration;
        expect(d.color, darkActive().surfaceCard);
        expect(d.borderRadius, DabblerRadius.xlAll);
        expect((d.border! as Border).top.color, darkActive().borderDefault);
        final List<Rect> rows = t
            .widgetList<DabblerCreationSettingsRow>(
              find.byType(DabblerCreationSettingsRow),
            )
            .map((Widget w) => t.getRect(find.byWidget(w)))
            .toList();
        expect(rows[0].height, 54);
        expect(rows[1].height, greaterThanOrEqualTo(54));
        final Rect label = t.getRect(find.text('Players'));
        final Rect host = t.getRect(find.byType(DabblerCreationSettingsCard));
        expect(
          dir == TextDirection.ltr
              ? label.left - host.left
              : host.right - label.right,
          1 + 16,
        );
        final Rect plus = t.getRect(find.bySemanticsLabel('add'));
        expect(
          dir == TextDirection.ltr
              ? host.right - plus.right
              : plus.left - host.left,
          1 + 8,
        );
        final TextStyle s = textStyle(t, find.text('Players'));
        expect(s.fontWeight, FontWeight.w600);
        expect(s.color, DabblerPalette.paper);
        // The toggle sits 8 + 8 from the end.
        final Rect toggle = t.getRect(find.byType(DabblerToggle));
        expect(
          dir == TextDirection.ltr
              ? host.right - toggle.right
              : toggle.left - host.left,
          closeTo(1 + 8 + 8, 0.5),
        );
        // The rule between rows.
        final DecoratedBox rule = t.widget(
          find
              .ancestor(
                of: find.text('Waitlist when full'),
                matching: find.byType(DecoratedBox),
              )
              .last,
        );
        expect(
          ((rule.decoration as BoxDecoration).border! as Border).top.width,
          1,
        );
      });
    }

    testWidgets('lone row: 58 min height, 6 padding', (WidgetTester t) async {
      await t.pumpWidget(
        creationHost(
          DabblerCreationSettingsCard(
            rows: <Widget>[
              DabblerCreationSettingsRow.stepper(
                label: 'Sessions',
                minHeight: DabblerCreationSettingsRow.standaloneMinHeight,
                verticalPadding:
                    DabblerCreationSettingsRow.standaloneVerticalPadding,
                stepper: _stepper(),
              ),
            ],
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerCreationSettingsRow)).height, 58);
    });
  });

  group('DabblerCreationRadioCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('22 rings, chosen p-600 with an 11 dot, others white 45% '
          '(${dir.name})', (WidgetTester t) async {
        int? got;
        await t.pumpWidget(
          creationHost(
            DabblerCreationRadioCard(
              selectedIndex: 0,
              onSelected: (int i) => got = i,
              options: const <DabblerCreationRadioOption>[
                DabblerCreationRadioOption(
                  title: 'Course or drop-in',
                  subtitle: 'The full course or a single session',
                ),
                DabblerCreationRadioOption(
                  title: 'Course only',
                  subtitle: 'All 8',
                ),
              ],
            ),
            direction: dir,
          ),
        );
        final List<BoxDecoration> rings = t
            .widgetList<Container>(find.byType(Container))
            .where((Container c) => c.constraints?.maxWidth == 22)
            .map((Container c) => c.decoration! as BoxDecoration)
            .toList();
        expect(rings, hasLength(2));
        expect(
          (rings[0].border! as Border).top.color,
          DabblerPalette.activeP600,
        );
        expect((rings[0].border! as Border).top.width, 2);
        expect(
          (rings[1].border! as Border).top.color,
          DabblerPalette.paper.withValues(alpha: 0.45),
        );
        expect(
          t
              .widgetList<Container>(find.byType(Container))
              .where((Container c) => c.constraints?.maxWidth == 11),
          hasLength(1),
        );
        final TextStyle sub = textStyle(t, find.text('All 8'));
        expect(sub.color, DabblerPalette.paper.withValues(alpha: 0.7));
        final Rect title = t.getRect(find.text('Course or drop-in'));
        final Rect host = t.getRect(find.byType(DabblerCreationRadioCard));
        expect(title.top - host.top, 1 + 7);
        expect(
          dir == TextDirection.ltr
              ? title.left - host.left
              : host.right - title.right,
          1 + 16,
        );
        await t.tap(find.text('Course only'));
        expect(got, 1);
      });
    }
  });

  group('DabblerReviewCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('icon 20 p-300, label 11/15 70%, value 14/19 600, pencil 17 '
          '(${dir.name})', (WidgetTester t) async {
        int edits = 0;
        await t.pumpWidget(
          creationHost(
            DabblerReviewCard(
              rows: <DabblerReviewRow>[
                DabblerReviewRow(
                  icon: 'location',
                  label: 'Place',
                  value: 'Padel Pro JLT',
                  editLabel: 'Edit',
                  onEdit: () => edits++,
                ),
                const DabblerReviewRow(
                  icon: 'money',
                  label: 'Price',
                  value: 'AED 60',
                ),
              ],
            ),
            direction: dir,
          ),
        );
        final DabblerIcon icon = t.widget(
          find.byWidgetPredicate(
            (Widget w) => w is DabblerIcon && w.name == 'location',
          ),
        );
        expect(icon.size, 20);
        expect(icon.color, DabblerPalette.activeP300);
        final TextStyle label = textStyle(t, find.text('Place'));
        expect(label.fontWeight, FontWeight.w400);
        expect(label.color, DabblerPalette.paper.withValues(alpha: 0.7));
        final TextStyle value = textStyle(t, find.text('Padel Pro JLT'));
        expect(value.fontWeight, FontWeight.w600);
        expect(value.color, DabblerPalette.paper);
        final DabblerIcon pencil = t.widget(
          find.byWidgetPredicate(
            (Widget w) => w is DabblerIcon && w.name == 'edit-2',
          ),
        );
        expect(pencil.size, 17);
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is DabblerIcon && w.name == 'edit-2',
          ),
          findsOneWidget,
        );
        final Rect ic = t.getRect(find.byWidget(icon));
        final Rect lb = t.getRect(find.text('Place'));
        expect(
          dir == TextDirection.ltr ? lb.left - ic.right : ic.left - lb.right,
          12,
        );
        await t.tap(find.bySemanticsLabel('Edit'));
        expect(edits, 1);
      });
    }
  });

  group('DabblerSuggestionRow and DabblerVenuePickCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('sparkle bold 20 p-300 before the label; link at the end '
          '(${dir.name})', (WidgetTester t) async {
        int taps = 0;
        await t.pumpWidget(
          creationHost(
            DabblerSuggestionRow(
              label: 'Suggested from your details',
              actionLabel: 'Suggest another',
              onAction: () => taps++,
            ),
            direction: dir,
          ),
        );
        final DabblerIcon star = t.widget(find.byType(DabblerIcon));
        expect(star.name, 'magic-star');
        expect(star.weight, DabblerIconWeight.bold);
        expect(star.color, DabblerPalette.activeP300);
        final Rect s = t.getRect(find.byType(DabblerIcon));
        final Rect l = t.getRect(find.text('Suggested from your details'));
        expect(
          dir == TextDirection.ltr ? l.left - s.right : s.left - l.right,
          6,
        );
        final Rect host = t.getRect(find.byType(DabblerSuggestionRow));
        final Rect link = t.getRect(find.byType(DabblerCreationLink));
        expect(
          dir == TextDirection.ltr ? link.right : link.left,
          dir == TextDirection.ltr ? host.right : host.left,
        );
        await t.tap(find.text('Suggest another'));
        expect(taps, 1);
      });
    }

    testWidgets('venue card: 150 map, 44 pin, title row, Change link', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          DabblerVenuePickCard(
            title: 'Padel Pro JLT',
            subtitle: 'Selected venue',
            actionLabel: 'Change',
            onAction: () {},
          ),
        ),
      );
      final Rect map = t.getRect(
        find.byWidgetPredicate((Widget w) => w is SizedBox && w.height == 150),
      );
      expect(map.height, 150);
      final Finder pin = find.byWidgetPredicate(
        (Widget w) => w is DabblerIcon && w.name == 'location',
      );
      expect(t.widget<DabblerIcon>(pin).size, 24);
      final Rect disc = t.getRect(
        find.ancestor(of: pin, matching: find.byType(Container)).first,
      );
      expect(disc.size, const Size(44, 44));
      expect(disc.center, map.center);
      final Rect title = t.getRect(find.text('Padel Pro JLT'));
      expect(title.top - map.bottom, 11);
      expect(find.text('Change'), findsOneWidget);
    });
  });
}
