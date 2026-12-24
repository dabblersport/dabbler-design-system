// KAN-1093 QA round 4, B1/B2/B4: Creation.dc.html sets the same inline
// font-size and line-height in its AR frames as in its EN frames, so the
// creation text keeps the Latin size and line box in Arabic (in the Arabic
// face); and the review's `repeat` is drawn two-tone (Iconsax bulk).

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final DabblerTypeStyle style in <DabblerTypeStyle>[
    DabblerType.copy,
    DabblerType.smallTight,
    DabblerType.footnote,
    DabblerType.displayFlowTitle,
  ]) {
    test('${style.name}: AR keeps the Latin size and leading', () {
      const Color c = Color(0xFFFFFFFF);
      final TextStyle en = DabblerCreationText.resolve(
        style,
        TextDirection.ltr,
        c,
      );
      final TextStyle ar = DabblerCreationText.resolve(
        style,
        TextDirection.rtl,
        c,
      );
      expect(ar.fontSize, style.fontSize);
      expect(ar.fontSize! * ar.height!, closeTo(style.latinLeading, 1e-9));
      expect(en.fontSize! * en.height!, closeTo(style.latinLeading, 1e-9));
      expect(
        ar.fontFamily,
        style.resolveForDirection(TextDirection.rtl).fontFamily,
      );
    });
  }

  test('repeat has a two-tone drawing; other names do not', () {
    expect(DabblerTwoToneIcon.supports('repeat'), isTrue);
    expect(DabblerTwoToneIcon.supports('calendar-1'), isFalse);
  });

  testWidgets('the two-tone repeat paints the bold glyph twice, one at 0.4', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: DabblerTwoToneIcon('repeat', size: 20)),
      ),
    );
    final icons = tester.widgetList<DabblerIcon>(find.byType(DabblerIcon));
    expect(icons.map((i) => (i.name, i.weight)), <(String, DabblerIconWeight)>[
      ('repeat', DabblerIconWeight.bold),
      ('repeat', DabblerIconWeight.bold),
    ]);
    expect(
      tester.widget<Opacity>(find.byType(Opacity)).opacity,
      DabblerTwoToneIcon.secondaryOpacity,
    );
    expect(tester.getSize(find.byType(DabblerTwoToneIcon)), const Size(20, 20));
  });
}
