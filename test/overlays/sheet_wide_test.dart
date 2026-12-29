// Web layout 3 (KAN-1130): a sheet, a form drawer and a menu on a medium or
// wide window, and the panel a form page stands in.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);
const Size _medium = Size(768, 1024);
const Size _wide = Size(1440, 900);

final ThemeData _theme = ThemeData(
  extensions: <ThemeExtension<dynamic>>[
    DabblerColors.resolve(
      theme: DabblerTheme.main,
      brightness: Brightness.light,
    ),
  ],
);

const Key _button = Key('open');

Finder get _panel => find
    .descendant(of: find.byType(DabblerSheet), matching: find.byType(ClipRRect))
    .first;

Future<void> _pump(
  WidgetTester t,
  Size size, {
  DabblerSheetWide wide = DabblerSheetWide.dialog,
  bool dismissible = true,
  double height = 200,
  AlignmentGeometry at = AlignmentDirectional.topStart,
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    DabblerPressTracker(
      child: MaterialApp(
        theme: _theme,
        home: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (BuildContext context) => Align(
              alignment: at,
              child: DabblerButton(
                key: _button,
                label: 'Open',
                onPressed: () => showDabblerSheet<void>(
                  context: context,
                  title: 'Title',
                  detent: DabblerSheetDetent.content,
                  contentMaxFraction: DabblerSheet.contentMaxFractionFull,
                  dismissible: dismissible,
                  wide: wide,
                  builder: (_) => Directionality(
                    textDirection: direction,
                    child: Column(
                      children: <Widget>[
                        const Material(child: TextField()),
                        SizedBox(height: height),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester t) async {
  await t.tap(find.byKey(_button));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a phone keeps the bottom sheet', (WidgetTester t) async {
    await _pump(t, _phone);
    await _open(t);
    expect(t.getRect(_panel).bottom, 844);
    expect(t.getRect(_panel).width, 390);
  });

  for (final Size size in <Size>[_medium, _wide]) {
    testWidgets('a dialog 520 wide in the centre of $size', (
      WidgetTester t,
    ) async {
      await _pump(t, size, height: 4000);
      await _open(t);
      final Rect r = t.getRect(_panel);
      expect(r.width, 520);
      expect(r.center, size.center(Offset.zero));
      expect(r.height, closeTo(size.height * 0.8, 0.5));
    });
  }

  testWidgets('a form drawer is as wide as a form page', (
    WidgetTester t,
  ) async {
    await _pump(t, _wide, wide: DabblerSheetWide.form);
    await _open(t);
    expect(t.getRect(_panel).width, DabblerPageType.form.column);
  });

  testWidgets('a short phone on its side keeps the sheet', (
    WidgetTester t,
  ) async {
    await _pump(t, const Size(844, 390), height: 50);
    await _open(t);
    expect(t.getRect(_panel).bottom, 390);
  });

  for (final DabblerSheetWide wide in DabblerSheetWide.values) {
    group('$wide', () {
      testWidgets('Esc, a press outside and the close button close it', (
        WidgetTester t,
      ) async {
        await _pump(t, _wide, wide: wide);
        await _open(t);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(DabblerSheet), findsNothing);

        await _open(t);
        await t.tapAt(const Offset(1400, 880));
        await t.pumpAndSettle();
        expect(find.byType(DabblerSheet), findsNothing);

        await _open(t);
        // A menu has the press outside only.
        final bool menu = wide == DabblerSheetWide.menu;
        expect(
          find.bySemanticsLabel('Close'),
          menu ? findsNothing : findsOneWidget,
        );
        if (menu) return;
        await t.tap(find.bySemanticsLabel('Close'));
        await t.pumpAndSettle();
        expect(find.byType(DabblerSheet), findsNothing);
      });

      testWidgets('one that a press outside does not close stays', (
        WidgetTester t,
      ) async {
        await _pump(t, _wide, wide: wide, dismissible: false);
        await _open(t);
        await t.tapAt(const Offset(1400, 880));
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(DabblerSheet), findsOneWidget);
      });

      testWidgets('Tab stays inside, and focus returns to the opener', (
        WidgetTester t,
      ) async {
        await _pump(t, _wide, wide: wide);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final FocusNode opener = FocusManager.instance.primaryFocus!;
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(find.byType(DabblerSheet), findsOneWidget);
        for (int i = 0; i < 6; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
          expect(
            find
                .ancestor(
                  of: find.byElementPredicate(
                    (Element e) =>
                        e == FocusManager.instance.primaryFocus!.context,
                  ),
                  matching: find.byType(DabblerSheet),
                )
                .evaluate(),
            isNotEmpty,
          );
        }
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(FocusManager.instance.primaryFocus, same(opener));
      });

      testWidgets('a resize across 600 keeps the text and one sheet', (
        WidgetTester t,
      ) async {
        await _pump(t, _wide, wide: wide);
        await _open(t);
        await t.enterText(find.byType(TextField), 'typed');
        for (final Size size in <Size>[_phone, _medium, _phone, _wide]) {
          t.view.physicalSize = size;
          await t.pumpAndSettle();
          expect(find.byType(DabblerSheet), findsOneWidget);
          expect(find.text('typed'), findsOneWidget);
          expect(
            t.getRect(_panel).bottom,
            size == _phone ? 844 : lessThan(size.height),
          );
        }
        expect(t.takeException(), isNull);
      });
    });
  }

  testWidgets('a menu stands under its button, and over it at the bottom', (
    WidgetTester t,
  ) async {
    await _pump(t, _wide, wide: DabblerSheetWide.menu);
    await _open(t);
    expect(
      t.getRect(_panel).top,
      greaterThan(t.getCenter(find.byKey(_button)).dy),
    );
    expect(t.getRect(_panel).left, lessThan(60));
    expect(t.getRect(_panel).width, DabblerSheet.menuPanelWidth);
    expect(find.byType(DabblerScrim), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();

    await _pump(
      t,
      _wide,
      wide: DabblerSheetWide.menu,
      at: AlignmentDirectional.bottomEnd,
    );
    await _open(t);
    expect(
      t.getRect(_panel).bottom,
      lessThan(t.getCenter(find.byKey(_button)).dy),
    );
    expect(t.getRect(_panel).right, lessThanOrEqualTo(1440));
  });

  testWidgets('a menu lines up with its button on the right in Arabic', (
    WidgetTester t,
  ) async {
    await _pump(
      t,
      _wide,
      wide: DabblerSheetWide.menu,
      direction: TextDirection.rtl,
    );
    await _open(t);
    expect(t.getRect(_panel).right, greaterThan(1380));
  });

  testWidgets('a form page is its phone self, then a panel of 560', (
    WidgetTester t,
  ) async {
    const Key page = Key('page');
    t.view.physicalSize = _phone;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: const DabblerPageLayout.bare(
          type: DabblerPageType.form,
          child: Material(key: page, child: TextField()),
        ),
      ),
    );
    expect(t.getRect(find.byKey(page)), Offset.zero & _phone);
    await t.enterText(find.byType(TextField), 'typed');
    for (final Size size in <Size>[_medium, _wide]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      final Rect r = t.getRect(find.byKey(page));
      expect(r.width, 560);
      expect(r.center, size.center(Offset.zero));
      expect(r.top, DabblerFormPanel.margin);
      expect(find.text('typed'), findsOneWidget);
    }
  });
}
