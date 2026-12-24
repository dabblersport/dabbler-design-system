import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// KAN-1093 re-QA 3: the compact confirm-sheet handle (7C, 7E), the toast
/// placement a screen can set (7D), and the calendar's today swatch (1B).
Widget _theme(Widget child, {Size size = const Size(393, 852)}) => MediaQuery(
  data: MediaQueryData(size: size, disableAnimations: true),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Theme(
      data: ThemeData(
        extensions: <ThemeExtension<dynamic>>[
          DabblerColors.resolve(
            theme: DabblerTheme.main,
            brightness: Brightness.light,
          ),
        ],
      ),
      child: child,
    ),
  ),
);

Widget _sheet({required bool compact}) => _theme(
  DabblerSheet(
    open: true,
    detent: DabblerSheetDetent.content,
    showCloseButton: false,
    hairlineOutside: true,
    compactHandle: compact,
    child: const SizedBox(key: Key('c'), height: 20),
  ),
);

/// The grab bar: the 4-tall pill under the sheet.
Rect _bar(WidgetTester tester) => tester.getRect(
  find
      .byWidgetPredicate(
        (Widget w) =>
            w is Container &&
            w.constraints?.maxHeight == DabblerSheet.handleHeight,
      )
      .first,
);

/// The panel's top edge: the first DecoratedBox carrying the top hairline.
double _panelTop(WidgetTester tester) => tester
    .getRect(
      find
          .descendant(
            of: find.byType(DabblerSheet),
            matching: find.byType(ClipRRect),
          )
          .first,
    )
    .top;

void main() {
  group('compactHandle (7C, 7E: padding:9px … gap:15px, 42×4 bar)', () {
    testWidgets('the bar sits 1 + 9 under the top, 42 wide', (tester) async {
      await tester.pumpWidget(_sheet(compact: true));
      await tester.pump(const Duration(seconds: 1));
      final double top = _panelTop(tester);
      final Rect bar = _bar(tester);
      expect(
        bar.top - top,
        DabblerSizing.borderDefault + DabblerSpacing.space3,
      );
      expect(bar.width, DabblerSheet.compactHandleWidth);
      expect(bar.height, DabblerSheet.handleHeight);
      final Rect c = tester.getRect(find.byKey(const Key('c')));
      expect(c.top - bar.bottom, DabblerSpacing.space5);
    });

    testWidgets('top corners are 24', (tester) async {
      await tester.pumpWidget(_sheet(compact: true));
      await tester.pump(const Duration(seconds: 1));
      final ClipRRect clip = tester.widget<ClipRRect>(
        find
            .descendant(
              of: find.byType(DabblerSheet),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(
        (clip.borderRadius as BorderRadius).topLeft,
        const Radius.circular(DabblerSheet.compactRadius),
      );
    });

    testWidgets('default keeps the 44 touch row and the 40 bar', (
      tester,
    ) async {
      await tester.pumpWidget(_sheet(compact: false));
      await tester.pump(const Duration(seconds: 1));
      final double top = _panelTop(tester);
      final Rect bar = _bar(tester);
      expect(bar.width, DabblerSheet.handleWidth);
      expect(
        bar.top - top,
        DabblerSizing.borderDefault +
            (DabblerSizing.touchTargetMin - DabblerSheet.handleHeight) / 2,
      );
    });
  });

  group('toast placement (7D)', () {
    Future<DabblerToastController> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late DabblerToastController controller;
      await tester.pumpWidget(
        _theme(
          DabblerToastProvider(
            child: Builder(
              builder: (BuildContext context) {
                controller = DabblerToastProvider.of(context);
                return const SizedBox.expand();
              },
            ),
          ),
          size: const Size(390, 844),
        ),
      );
      return controller;
    }

    testWidgets('default: 12 gutter, 12 above the bottom', (tester) async {
      final DabblerToastController c = await pump(tester);
      c.show(const DabblerToastSpec(message: 'Hi', duration: Duration.zero));
      await tester.pump(const Duration(seconds: 1));
      final Rect r = tester.getRect(find.byType(DabblerToast));
      expect(r.left, DabblerSpacing.space4);
      expect(844 - r.bottom, DabblerSpacing.space4);
    });

    testWidgets('gutter and bottom from the newest spec', (tester) async {
      final DabblerToastController c = await pump(tester);
      c.show(
        const DabblerToastSpec(
          message: 'Hi',
          duration: Duration.zero,
          gutter: DabblerSpacing.space6,
          bottom: 120,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final Rect r = tester.getRect(find.byType(DabblerToast));
      expect(r.left, DabblerSpacing.space6);
      expect(r.right, 390 - DabblerSpacing.space6);
      expect(844 - r.bottom, 120);
    });
  });

  testWidgets('today swatch: 10 content box plus the 1.5 ring each side', (
    tester,
  ) async {
    await tester.pumpWidget(
      _theme(const Center(child: DabblerCalendarTodayMark())),
    );
    expect(
      tester.getSize(find.byType(DabblerCalendarTodayMark)),
      const Size.square(DabblerCalendarTodayMark.outer),
    );
    expect(DabblerCalendarTodayMark.outer, 13);
  });
}
