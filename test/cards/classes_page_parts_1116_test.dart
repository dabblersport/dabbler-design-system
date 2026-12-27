import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../forms/_host.dart';

/// KAN-1116: what the Classes page and its history measure to the frame
/// (`Classes & Courses.dc.html`, 1A, 1B, 6A-6D).
void main() {
  TextStyle styleOf(WidgetTester tester, Finder f) =>
      tester.renderObject<RenderParagraph>(f).text.style!;

  testWidgets('drawn type keeps the frame size in Arabic, only below it', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          children: <Widget>[
            DabblerDrawnType(child: DabblerText('فوق')),
            DabblerText('تحت'),
          ],
        ),
        direction: TextDirection.rtl,
      ),
    );
    final TextStyle ramp = DabblerType.body.resolveForDirection(
      TextDirection.rtl,
    );
    final TextStyle drawn = DabblerType.body.resolveDrawn(TextDirection.rtl);
    expect(drawn.fontSize, isNot(ramp.fontSize));
    expect(styleOf(tester, find.text('فوق')).fontSize, drawn.fontSize);
    expect(styleOf(tester, find.text('تحت')).fontSize, ramp.fontSize);
  });

  testWidgets('flexOf shares a line by natural width, so neither is cut', (
    tester,
  ) async {
    const String short = 'Ace';
    const String long = 'Pin · Safa Park Gate 2 entrance';
    await tester.pumpWidget(
      host(
        Builder(
          builder: (BuildContext context) => Row(
            children: <Widget>[
              for (final String t in <String>[short, long])
                Flexible(
                  flex: DabblerText.flexOf(context, t),
                  child: DabblerText(
                    t,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
        width: 560,
      ),
    );
    final RenderParagraph p = tester.renderObject<RenderParagraph>(
      find.text(long),
    );
    expect(p.getMaxIntrinsicWidth(double.infinity), greaterThan(130));
    expect(p.didExceedMaxLines, isFalse);
  });

  for (final TextDirection dir in TextDirection.values) {
    final bool rtl = dir == TextDirection.rtl;

    testWidgets('the header: 52 row 6 under the top, the line in tertiary '
        '(${dir.name})', (tester) async {
      await tester.pumpWidget(
        host(
          DabblerPageHeader(
            safeArea: false,
            contentPadding: DabblerPageHeader.classesPadding,
            title: rtl ? 'الحصص' : 'Classes',
            titleStyle: DabblerType.displayPage,
            locationLabel: 'Al Quoz',
            onLocationPressed: () {},
            actions: <DabblerPageHeaderAction>[
              for (final String icon in <String>['clock', 'filter'])
                DabblerPageHeaderAction(
                  icon: icon,
                  semanticLabel: icon,
                  onPressed: () {},
                ),
            ],
          ),
          direction: dir,
          width: 393,
        ),
      );
      final Rect title = tester.getRect(find.text(rtl ? 'الحصص' : 'Classes'));
      final Rect line = tester.getRect(find.text('Al Quoz'));
      final Rect button = tester.getRect(
        find.byWidgetPredicate(
          (Widget w) => w is DabblerIcon && w.name == 'clock',
        ),
      );
      // The text block and the buttons share one centre line.
      expect(
        (title.top + line.bottom) / 2,
        moreOrLessEquals(button.center.dy, epsilon: 1),
      );
      expect(
        styleOf(tester, find.text('Al Quoz')).color,
        testColors().textTertiary,
      );
    });

    testWidgets('weekday heads take the face\'s natural line (${dir.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const DabblerCalendarWeekdays(labels: <String>['Mon', 'Tue']),
          direction: dir,
        ),
      );
      expect(
        tester.getSize(find.byType(DabblerCalendarWeekdays)).height,
        moreOrLessEquals(
          rtl
              ? DabblerCalendarWeekdays.arabicHeight
              : DabblerCalendarWeekdays.latinHeight,
          epsilon: 0.01,
        ),
      );
    });

    testWidgets('naturalLine makes the tab rail shorter (${dir.name})', (
      tester,
    ) async {
      Future<double> height(bool natural) async {
        await tester.pumpWidget(
          host(
            DabblerDrawnType(
              child: DabblerTabs(
                variant: DabblerTabsVariant.listing,
                naturalLine: natural,
                items: const <DabblerTabItem>[
                  DabblerTabItem(id: 'a', label: 'Hosted'),
                  DabblerTabItem(id: 'b', label: 'Attended'),
                ],
                value: 'a',
                onChanged: (_) {},
              ),
            ),
            direction: dir,
          ),
        );
        return tester.getSize(find.text('Hosted')).height;
      }

      expect(await height(false), moreOrLessEquals(20, epsilon: 0.01));
      expect(
        await height(true),
        moreOrLessEquals(
          rtl ? DabblerTabs.naturalArabic : DabblerTabs.naturalLatin,
          epsilon: 0.01,
        ),
      );
    });
  }

  testWidgets('the listing empty card is 174 high: 36 inside its hairline', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DabblerEmptyState(
              size: DabblerEmptyStateSize.listing,
              icon: 'clock',
              title: 'None yet',
            ),
          ],
        ),
        width: 357,
      ),
    );
    expect(tester.getSize(find.byType(DabblerCard)).height, 174);
  });
}
