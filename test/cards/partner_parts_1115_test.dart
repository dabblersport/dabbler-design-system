import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../feed/thread_host.dart';

/// KAN-1115: the Partner profile's additions.
void main() {
  for (final TextDirection d in TextDirection.values) {
    testWidgets('the kind pill follows the title (${d.name})', (tester) async {
      await tester.pumpWidget(
        threadHost(
          const DabblerProfileRow(
            title: 'Padel',
            subtitle: '7:00 PM',
            lead: '19',
            kind: 'Course',
          ),
          direction: d,
        ),
      );
      expect(tester.takeException(), isNull);
      final double title = tester.getCenter(find.text('Padel')).dx;
      final double kind = tester.getCenter(find.text('Course')).dx;
      expect(d == TextDirection.rtl ? kind < title : kind > title, isTrue);
    });
  }

  testWidgets('snugAction brings the action closer', (tester) async {
    Future<double> gap(bool snug) async {
      await tester.pumpWidget(
        threadHost(
          DabblerEmptyState(
            title: 'Nothing here',
            snugAction: snug,
            action: const Text('Go'),
          ),
        ),
      );
      return tester.getTopLeft(find.text('Go')).dy -
          tester.getBottomLeft(find.text('Nothing here')).dy;
    }

    expect(await gap(true), lessThan(await gap(false)));
  });
}
