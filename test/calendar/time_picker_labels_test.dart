import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_host.dart';

Widget _host(Widget child) => host(child, direction: TextDirection.rtl);

void main() {
  testWidgets('defaults keep AM/PM and H:MM AM', (tester) async {
    await tester.pumpWidget(
      _host(const DabblerTimePicker(value: TimeOfDay(hour: 18, minute: 0))),
    );
    expect(find.text('6:00 PM'), findsOneWidget);
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('PM'), findsOneWidget);
  });

  testWidgets('amLabel, pmLabel and formatter replace the text', (
    tester,
  ) async {
    TimeOfDay? got;
    await tester.pumpWidget(
      _host(
        DabblerTimePicker(
          value: const TimeOfDay(hour: 18, minute: 0),
          amLabel: 'ص',
          pmLabel: 'م',
          formatter: (t) => '${t.hourOfPeriod}:00 م',
          onChanged: (t) => got = t,
        ),
      ),
    );
    expect(find.text('6:00 م'), findsOneWidget);
    expect(find.text('ص'), findsOneWidget);
    expect(find.text('AM'), findsNothing);
    await tester.tap(find.byKey(DabblerTimePicker.amKey));
    await tester.pump();
    expect(got, const TimeOfDay(hour: 6, minute: 0));
  });
}
