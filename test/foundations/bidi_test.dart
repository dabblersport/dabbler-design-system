// KAN-1102: user-written text reads in its own direction (first strong
// character), not the locale's; labels around it keep the locale's.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../forms/_host.dart';

TextDirection _dirOf(WidgetTester tester, String text) {
  final Finder f = find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText() == text,
  );
  return tester.widget<RichText>(f).textDirection ??
      Directionality.of(tester.element(f));
}

void main() {
  test('first strong character', () {
    expect(DabblerBidi.firstStrong('Hello world'), TextDirection.ltr);
    expect(DabblerBidi.firstStrong('مرحبا Hello'), TextDirection.rtl);
    expect(DabblerBidi.firstStrong('12:30 Padel night'), TextDirection.ltr);
    expect(DabblerBidi.firstStrong('٣ لاعبين'), TextDirection.rtl);
    expect(DabblerBidi.firstStrong('#1 ⚽ كورة'), TextDirection.rtl);
    expect(DabblerBidi.firstStrong('\u2068Padel\u2069'), TextDirection.ltr);
    expect(DabblerBidi.firstStrong('123 !!'), isNull);
    expect(DabblerBidi.firstStrong(''), isNull);
    expect(DabblerBidi.of('42', TextDirection.rtl), TextDirection.rtl);
  });

  testWidgets('content direction: English in RTL goes LTR at the left', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DabblerContentDirection(
              text: 'Padel night',
              child: Text('Padel night'),
            ),
            DabblerContentDirection(
              text: 'ليلة بادل',
              child: Text('ليلة بادل'),
            ),
            Text('Label'),
          ],
        ),
        direction: TextDirection.rtl,
      ),
    );
    expect(_dirOf(tester, 'Padel night'), TextDirection.ltr);
    expect(_dirOf(tester, 'ليلة بادل'), TextDirection.rtl);
    expect(_dirOf(tester, 'Label'), TextDirection.rtl);
    final double left = tester.getTopLeft(find.byType(Column)).dx;
    expect(tester.getTopLeft(find.text('Padel night')).dx, left);
  });

  testWidgets('post body and game title follow their text', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SingleChildScrollView(
          child: Column(
            children: <Widget>[
              DabblerPostRow(
                name: 'أحمد',
                time: '2m',
                place: 'دبي',
                body: 'Great game today!',
              ),
              DabblerCardGame(title: 'Friday padel'),
            ],
          ),
        ),
        direction: TextDirection.rtl,
      ),
    );
    expect(_dirOf(tester, 'Great game today!'), TextDirection.ltr);
    expect(_dirOf(tester, 'Friday padel'), TextDirection.ltr);
    expect(_dirOf(tester, 'أحمد'), TextDirection.rtl);
  });
}
