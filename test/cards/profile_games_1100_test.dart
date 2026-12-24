import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../feed/thread_host.dart';

/// KAN-1100: the Profiles game card, organiser row and section heading.
void main() {
  testWidgets('date lead is 48 + hairlines wide; row is 78 tall', (
    tester,
  ) async {
    await tester.pumpWidget(
      threadHost(
        const DabblerProfileRow(
          title: 'Padel doubles',
          subtitle: '7:00 PM · Reform Padel Club · 3/4',
          lead: '19',
          leadCaption: 'Tue',
          captionFirst: true,
          tag: 'Playing',
          tone: DabblerProfileRowTone.outline,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final Finder lead = find
        .ancestor(of: find.text('19'), matching: find.byType(SizedBox))
        .first;
    expect(
      tester.getSize(lead).width,
      DabblerProfileRow.dateLeadWidth + 2 * DabblerSizing.borderDefault,
    );
    // 1 + 12 + (1 + 6 + 14 + 24 + 6 + 1) + 12 + 1 (`Profiles.dc.html:261`).
    expect(tester.getSize(find.byType(DabblerProfileRow)).height, 78);
  });

  testWidgets('outline tone has no fill', (tester) async {
    await tester.pumpWidget(
      threadHost(
        const DabblerProfileRow(
          title: 'T',
          tone: DabblerProfileRowTone.outline,
        ),
      ),
    );
    final DecoratedBox box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(DabblerProfileRow),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, Colors.transparent);
  });

  for (final TextDirection d in TextDirection.values) {
    testWidgets('note section: note under title, action trailing (${d.name})', (
      tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        threadHost(
          DabblerSection(
            title: 'Upcoming',
            subtitle: 'Games you joined',
            style: DabblerSectionStyle.note,
            action: DabblerTextLink(
              label: 'Calendar',
              underline: false,
              onPressed: () => taps++,
            ),
            children: const <Widget>[
              SizedBox(height: 10),
              SizedBox(height: 10),
            ],
          ),
          direction: d,
        ),
      );
      expect(tester.takeException(), isNull);
      final Offset title = tester.getTopLeft(find.text('Upcoming'));
      final Offset note = tester.getTopLeft(find.text('Games you joined'));
      expect(note.dy, greaterThan(title.dy));
      final double actionX = tester.getCenter(find.text('Calendar')).dx;
      final double titleX = tester.getCenter(find.text('Upcoming')).dx;
      expect(
        d == TextDirection.rtl ? actionX < titleX : actionX > titleX,
        isTrue,
      );
      // The link's 45 target bleeds over the header instead of sizing it:
      // title, 2, note, then 12 to the content (9 between the children).
      final Size size = tester.getSize(find.byType(DabblerSection));
      expect(
        size.height,
        tester.getSize(find.text('Upcoming')).height +
            2 +
            tester.getSize(find.text('Games you joined')).height +
            12 +
            10 +
            9 +
            10,
      );
      await tester.tap(find.text('Calendar'));
      expect(taps, 1);
    });
  }
}
