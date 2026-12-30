// KAN-1096: `use24HourFormat` on the picker and the ruler.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '_host.dart';

const TimeOfDay _t1805 = TimeOfDay(hour: 18, minute: 5);

Finder _hour(String label) => find.descendant(
  of: find.byKey(DabblerTimePicker.hourColumnKey),
  matching: find.text(label),
);

String? _read(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data;

void main() {
  test('values: 00 to 23, padded HH:mm, hour replaced whole', () {
    expect(DabblerTimeValues.hours24, List<int>.generate(24, (int i) => i));
    expect(DabblerTimeValues.format24(_t1805), '18:05');
    expect(
      DabblerTimeValues.format24(const TimeOfDay(hour: 0, minute: 0)),
      '00:00',
    );
    expect(
      DabblerTimeValues.withHour(_t1805, 6),
      const TimeOfDay(hour: 6, minute: 5),
    );
  });

  for (final TextDirection direction in TextDirection.values) {
    testWidgets('picker: no pill, 24 padded hours - ${direction.name}', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        host(
          const DabblerTimePicker(value: _t1805, use24HourFormat: true),
          direction: direction,
        ),
      );
      await tester.pump();
      expect(_read(tester, DabblerTimePicker.valueKey), '18:05');
      expect(find.byKey(DabblerTimePicker.amKey), findsNothing);
      expect(find.byKey(DabblerTimePicker.pmKey), findsNothing);
      expect(find.text('AM'), findsNothing);
      expect(find.text('PM'), findsNothing);
      for (int h = 0; h < 24; h++) {
        expect(_hour(h.toString().padLeft(2, '0')), findsOneWidget);
      }
      // The selected hour is scrolled into view.
      expect(_hour('18').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('picker: a tap commits the 24-hour value', (
    WidgetTester tester,
  ) async {
    TimeOfDay? got;
    await tester.pumpWidget(
      host(
        DabblerTimePicker(
          value: const TimeOfDay(hour: 17, minute: 0),
          use24HourFormat: true,
          onChanged: (TimeOfDay t) => got = t,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(_hour('18'));
    expect(got, const TimeOfDay(hour: 18, minute: 0));
  });

  testWidgets('picker: bounds disable by the 24-hour value', (
    WidgetTester tester,
  ) async {
    TimeOfDay value = const TimeOfDay(hour: 9, minute: 0);
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              DabblerTimePicker(
                value: value,
                use24HourFormat: true,
                minimum: const TimeOfDay(hour: 9, minute: 0),
                maximum: const TimeOfDay(hour: 21, minute: 0),
                onChanged: (TimeOfDay t) => setState(() => value = t),
              ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(_hour('08'), warnIfMissed: false);
    await tester.pump();
    expect(value.hour, 9);
    await tester.tap(_hour('09'));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(value.hour, 21);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(value.hour, 9);
  });

  testWidgets('picker: switching the format keeps the value in view', (
    WidgetTester tester,
  ) async {
    Widget at(bool h24, int hour) => host(
      DabblerTimePicker(
        value: TimeOfDay(hour: hour, minute: 0),
        use24HourFormat: h24,
      ),
    );
    await tester.pumpWidget(at(true, 6));
    await tester.pumpWidget(at(false, 6));
    await tester.pump();
    expect(find.byKey(DabblerTimePicker.amKey), findsOneWidget);
    expect(_read(tester, DabblerTimePicker.valueKey), '6:00 AM');
    expect(_hour('6').hitTestable(), findsOneWidget);
  });

  testWidgets('a formatter still wins over the 24-hour readout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        DabblerTimePicker(
          value: _t1805,
          use24HourFormat: true,
          formatter: (_) => 'x',
        ),
      ),
    );
    expect(_read(tester, DabblerTimePicker.valueKey), 'x');
  });

  testWidgets('ruler: no pill, HH:mm, steps past noon', (
    WidgetTester tester,
  ) async {
    TimeOfDay value = const TimeOfDay(hour: 12, minute: 0);
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              DabblerTimeRuler(
                value: value,
                use24HourFormat: true,
                onChanged: (TimeOfDay t) => setState(() => value = t),
              ),
        ),
        width: phoneWidth,
      ),
    );
    expect(_read(tester, DabblerTimeRuler.valueKey), '12:00');
    expect(find.byKey(DabblerTimeRuler.amKey), findsNothing);
    await tester.tap(find.byKey(DabblerTimeRuler.hourColumnKey));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(value, const TimeOfDay(hour: 13, minute: 0));
    expect(_read(tester, DabblerTimeRuler.valueKey), '13:00');
  });

  // KAN-1138/1140: the 24-hour column keeps the 12-hour one's keys and names.
  testWidgets('picker: arrows step, a focused row takes Enter and Space', (
    WidgetTester tester,
  ) async {
    TimeOfDay value = const TimeOfDay(hour: 12, minute: 0);
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              DabblerTimePicker(
                value: value,
                use24HourFormat: true,
                onChanged: (TimeOfDay t) => setState(() => value = t),
              ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(value.hour, 13);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(value.hour, 12);
    for (final (String label, LogicalKeyboardKey key, int hour)
        in <(String, LogicalKeyboardKey, int)>[
          ('14', LogicalKeyboardKey.enter, 14),
          ('13', LogicalKeyboardKey.space, 13),
        ]) {
      Focus.of(tester.element(_hour(label))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(value.hour, hour);
    }
  });

  testWidgets('picker and ruler: columns are named and say the 24-hour value', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        DabblerTimePicker(
          value: _t1805,
          use24HourFormat: true,
          hourColumnLabel: 'Hour',
          minuteColumnLabel: 'Minute',
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    expect(
      find.semantics.byPredicate(
        (SemanticsNode n) => n.label == 'Hour' && n.value == '18',
      ),
      findsOne,
    );
    expect(
      find.semantics.byPredicate(
        (SemanticsNode n) => n.label == 'Minute' && n.value == '05',
      ),
      findsOne,
    );
    await tester.pumpWidget(
      host(
        DabblerTimeRuler(
          value: _t1805,
          use24HourFormat: true,
          hourColumnLabel: 'Hour',
          onChanged: (_) {},
        ),
        width: phoneWidth,
      ),
    );
    await tester.pump();
    expect(
      find.semantics.byPredicate(
        (SemanticsNode n) => n.label == 'Hour' && n.value == '18',
      ),
      findsOne,
    );
    handle.dispose();
  });
}
