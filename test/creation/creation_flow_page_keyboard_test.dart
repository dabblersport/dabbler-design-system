// KAN-1107: the creation flow page with the on-screen keyboard open.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const double _numberPad = 336;

/// The iPhone text keyboard with its suggestion bar.
const double _textKeyboard = 380;
const ValueKey<String> _price = ValueKey<String>('price');
const ValueKey<String> _name = ValueKey<String>('name');
const ValueKey<String> _about = ValueKey<String>('about');
const ValueKey<String> _ages = ValueKey<String>('ages');
const ValueKey<String> _last = ValueKey<String>('last');

void main() {
  late int continued;
  late int nav;
  late int stepped;

  setUp(() => continued = nav = stepped = 0);

  Future<void> pumpPage(
    WidgetTester t,
    List<Widget> children, {
    Size size = const Size(393, 852),
    Widget Function(Widget page)? wrap,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.view.padding = const FakeViewPadding(top: 50, bottom: 34);
    addTearDown(t.view.reset);
    final Widget page = DabblerCreationFlowPage(
      stepCount: 7,
      stepIndex: 4,
      label: 'Padel class',
      title: 'Spots and price',
      navLabel: 'Back',
      onNav: () => nav++,
      nextHint: 'Next: name',
      continueLabel: 'Continue',
      onContinue: () => continued++,
      children: children,
    );
    await t.pumpWidget(MaterialApp(home: wrap?.call(page) ?? page));
  }

  /// A stepper, a gap, then the price field low on the page.
  Future<void> pumpPrice(
    WidgetTester t, {
    Size size = const Size(393, 852),
    double space = 500,
    Widget Function(Widget page)? wrap,
  }) => pumpPage(
    t,
    <Widget>[
      DabblerCountStepper(
        value: '12',
        decrementLabel: 'Fewer',
        incrementLabel: 'More',
        onDecrement: () => stepped--,
        onIncrement: () => stepped++,
      ),
      SizedBox(key: const ValueKey<String>('empty'), height: space),
      const DabblerDisplayInput(
        key: _price,
        prefix: 'AED',
        placeholder: '0',
        semanticLabel: 'Price',
      ),
    ],
    size: size,
    wrap: wrap,
  );

  Future<void> pumpName(WidgetTester t, {required Size size}) =>
      pumpPage(t, <Widget>[
        const SizedBox(height: 160),
        const DabblerDisplayInput(
          key: _name,
          size: DabblerDisplayInputSize.name,
          semanticLabel: 'Name',
          textInputAction: TextInputAction.next,
        ),
        const DabblerCreationTextArea(
          key: _about,
          semanticLabel: 'Description',
        ),
        const DabblerCreationTextArea(key: _ages, semanticLabel: 'Ages'),
        const SizedBox(key: _last, height: 44),
      ], size: size);

  Future<void> openKeyboard(
    WidgetTester t,
    Key field, [
    double keyboard = _numberPad,
  ]) async {
    await t.showKeyboard(find.byKey(field));
    t.view.viewInsets = FakeViewPadding(bottom: keyboard);
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue);
  }

  Rect button(WidgetTester t) =>
      t.getRect(find.byKey(DabblerCreationFlowPage.continueKey));

  Rect body(WidgetTester t) =>
      t.getRect(find.byType(SingleChildScrollView).first);

  void expectInside(Rect inner, Rect outer) {
    expect(inner.top, greaterThanOrEqualTo(outer.top - 0.01));
    expect(inner.bottom, lessThanOrEqualTo(outer.bottom + 0.01));
  }

  /// The caret's line, on screen.
  Rect caret(WidgetTester t, Key field) {
    final EditableTextState s = t.state(
      find.descendant(
        of: find.byKey(field),
        matching: find.byType(EditableText),
      ),
    );
    final Rect r = s.renderEditable.getLocalRectForCaret(
      s.textEditingValue.selection.extent,
    );
    return r.shift(s.renderEditable.localToGlobal(Offset.zero));
  }

  for (final Size size in const <Size>[Size(393, 852), Size(360, 640)]) {
    testWidgets('$size: the footer rides on the keyboard and the whole field '
        'is in view; closed, everything is where it was', (
      WidgetTester t,
    ) async {
      await pumpPrice(t, size: size);
      final Rect closed = button(t);
      expect(closed.bottom, size.height - 34);
      final Rect header = t.getRect(find.byType(DabblerCreationNavButton));

      await openKeyboard(t, _price);
      expect(
        button(t).bottom,
        size.height - _numberPad - DabblerCreationFlowPage.keyboardGap,
      );
      expect(button(t).size, closed.size);
      expect(t.getRect(find.byType(DabblerCreationNavButton)), header);
      expectInside(t.getRect(find.byKey(_price)), body(t));
      expect(body(t).bottom, lessThan(button(t).top));

      t.view.viewInsets = FakeViewPadding.zero;
      await t.pumpAndSettle();
      expect(button(t), closed);
    });

    testWidgets('$size: name, a growing description and the next field stay '
        'above the footer', (WidgetTester t) async {
      await pumpName(t, size: size);
      await openKeyboard(t, _name, _textKeyboard);
      expectInside(t.getRect(find.byKey(_name)), body(t));

      // Return on the name moves on, with the keyboard still open.
      await t.testTextInput.receiveAction(TextInputAction.next);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isTrue);
      expect(
        t.testTextInput.setClientArgs!['inputAction'],
        'TextInputAction.newline',
      );

      String text = '';
      for (int line = 1; line <= 5; line++) {
        text = line == 1 ? 'Line 1' : '$text\nLine $line';
        t.testTextInput.enterText(text);
        await t.pumpAndSettle();
        final Rect box = t.getRect(find.byKey(_about));
        if (box.height <= body(t).height) expectInside(box, body(t));
        expectInside(caret(t, _about), body(t));
      }

      await t.showKeyboard(find.byKey(_ages));
      await t.pumpAndSettle();
      expectInside(t.getRect(find.byKey(_ages)), body(t));

      // The end of the step can be reached with the keyboard open.
      final ScrollPosition p = Scrollable.of(
        t.element(find.byKey(_last)),
      ).position;
      p.jumpTo(p.maxScrollExtent);
      await t.pump();
      expect(t.testTextInput.isVisible, isTrue);
      expectInside(t.getRect(find.byKey(_last)), body(t));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a short screen gives the header row to the body, and takes it '
      'back', (WidgetTester t) async {
    await pumpName(t, size: const Size(360, 640));
    final Rect header = t.getRect(find.byType(DabblerCreationNavButton));
    await openKeyboard(t, _name, _textKeyboard);
    expect(find.byType(DabblerCreationNavButton), findsNothing);
    expect(find.byType(DabblerStepProgress), findsOneWidget);
    t.view.viewInsets = FakeViewPadding.zero;
    await t.pumpAndSettle();
    expect(t.getRect(find.byType(DabblerCreationNavButton)), header);
  });

  testWidgets('the footer never drops or jumps as the keyboard rises', (
    WidgetTester t,
  ) async {
    await pumpPrice(t);
    double last = button(t).bottom;
    for (double k = 0; k <= _numberPad; k += 4) {
      t.view.viewInsets = FakeViewPadding(bottom: k);
      await t.pump();
      final double now = button(t).bottom;
      expect(now, lessThanOrEqualTo(last));
      expect(last - now, lessThanOrEqualTo(8));
      last = now;
    }
  });

  testWidgets('an inset an ancestor consumed is not applied again', (
    WidgetTester t,
  ) async {
    await pumpPrice(t, wrap: (Widget page) => Scaffold(body: page));
    await openKeyboard(t, _price);
    expect(button(t).bottom, 852 - _numberPad - 34);
  });

  testWidgets('a tap on an empty area closes the keyboard', (
    WidgetTester t,
  ) async {
    await pumpPrice(t, space: 60);
    await openKeyboard(t, _price);
    await t.tapAt(t.getCenter(find.byKey(const ValueKey<String>('empty'))));
    await t.pump();
    expect(t.testTextInput.isVisible, isFalse);
  });

  for (final double space in const <double>[60, 500]) {
    testWidgets('dragging the body closes the keyboard (space $space)', (
      WidgetTester t,
    ) async {
      await pumpPrice(t, space: space);
      await openKeyboard(t, _price);
      await t.dragFrom(
        body(t).topCenter + const Offset(0, 20),
        const Offset(0, 60),
      );
      await t.pump();
      expect(t.testTextInput.isVisible, isFalse);
      await t.pumpAndSettle();
    });
  }

  testWidgets('Continue acts on the first tap, closes the keyboard, and the '
      'field does not take the focus back after a route', (
    WidgetTester t,
  ) async {
    await pumpPrice(t);
    await openKeyboard(t, _price);
    await t.tap(find.byKey(DabblerCreationFlowPage.continueKey));
    await t.pump();
    expect(continued, 1);
    expect(t.testTextInput.isVisible, isFalse);

    final BuildContext context = t.element(
      find.byType(DabblerCreationFlowPage),
    );
    showDialog<void>(context: context, builder: (_) => const SizedBox());
    await t.pumpAndSettle();
    Navigator.of(context).pop();
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isFalse);
  });

  testWidgets('Back acts on the first tap and closes the keyboard', (
    WidgetTester t,
  ) async {
    await pumpPrice(t);
    await openKeyboard(t, _price);
    await t.tap(find.byType(DabblerCreationNavButton));
    await t.pump();
    expect(nav, 1);
    expect(t.testTextInput.isVisible, isFalse);
  });

  testWidgets('a stepper acts on the first tap', (WidgetTester t) async {
    await pumpPrice(t, space: 60);
    await openKeyboard(t, _price);
    await t.tap(find.bySemanticsLabel('More'));
    await t.pump();
    expect(stepped, 1);
  });
}
