/// Web layout 4 (KAN-1131): the list beside its open item — panes that are
/// pages themselves, one wheel and one Tab order each, and the open row.
library;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);
const Size _medium = Size(768, 1024);
const Size _wide = Size(1440, 900);

Future<void> _pump(WidgetTester t, Size size, Widget child) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        extensions: <ThemeExtension<dynamic>>[
          DabblerColors.resolve(
            theme: DabblerTheme.main,
            brightness: Brightness.light,
          ),
        ],
      ),
      home: Material(child: child),
    ),
  );
  await t.pumpAndSettle();
}

Widget _page(String name, ScrollController c, {List<Widget>? buttons}) =>
    DabblerPage(
      topBar: SizedBox(height: 80, child: Text('$name bar')),
      body: ListView(
        controller: c,
        children: <Widget>[
          ...?buttons,
          for (int i = 0; i < 60; i++) SizedBox(height: 50, child: Text('$i')),
        ],
      ),
    );

DabblerConversationRow _row({bool selected = false, VoidCallback? onTap}) =>
    DabblerConversationRow(
      title: 'Sara',
      timestamp: '2h',
      selected: selected,
      onTap: onTap ?? () {},
    );

double _ground(WidgetTester t) {
  final Finder box = find.descendant(
    of: find.byType(DabblerConversationRow),
    matching: find.byType(AnimatedContainer),
  );
  return ((t.widget<AnimatedContainer>(box.first).decoration!) as BoxDecoration)
      .color!
      .a;
}

void main() {
  testWidgets('bare panes are whole pages, side by side on wide', (t) async {
    final ScrollController list = ScrollController();
    final ScrollController item = ScrollController();
    addTearDown(list.dispose);
    addTearDown(item.dispose);
    Widget page({bool open = true}) => DabblerPageLayout.listAndDetail(
      bare: true,
      list: _page('list', list),
      detail: open ? _page('item', item) : null,
      emptyDetail: const Text('nothing open'),
    );
    await _pump(t, _wide, page());
    expect(find.byType(DabblerPage), findsNWidgets(2));
    expect(t.getSize(find.byType(DabblerPage).first).width, 360);
    expect(t.getTopLeft(find.text('list bar')).dy, 0);

    // The wheel over a pane's own header scrolls that pane only.
    final TestPointer mouse = TestPointer(1, PointerDeviceKind.mouse);
    mouse.hover(t.getCenter(find.text('list bar')));
    await t.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
    await t.pumpAndSettle();
    expect(list.offset, 120);
    expect(item.offset, 0);

    await _pump(t, _wide, page(open: false));
    expect(find.text('nothing open'), findsOneWidget);
    await _pump(t, _medium, page(open: false));
    expect(find.text('nothing open'), findsNothing);
    expect(t.getSize(find.byType(DabblerPage)).width, 640);
    expect(list.offset, 120, reason: 'kept across the resize');
    await _pump(t, _phone, page());
    expect(find.text('item bar'), findsOneWidget);
    expect(find.text('list bar'), findsNothing);
  });

  testWidgets('Tab finishes a pane before the next', (t) async {
    final ScrollController list = ScrollController();
    final ScrollController item = ScrollController();
    addTearDown(list.dispose);
    addTearDown(item.dispose);
    final List<FocusNode> nodes = <FocusNode>[
      for (int i = 0; i < 4; i++) FocusNode(debugLabel: '$i'),
    ];
    addTearDown(() {
      for (final FocusNode n in nodes) {
        n.dispose();
      }
    });
    Widget button(int i) => SizedBox(
      height: 50,
      child: TextButton(
        focusNode: nodes[i],
        onPressed: () {},
        child: Text('b$i'),
      ),
    );
    await _pump(
      t,
      _wide,
      DabblerPageLayout.listAndDetail(
        bare: true,
        list: _page('list', list, buttons: <Widget>[button(0), button(1)]),
        detail: _page('item', item, buttons: <Widget>[button(2), button(3)]),
        emptyDetail: const SizedBox(),
      ),
    );
    nodes[0].requestFocus();
    await t.pump();
    for (int i = 1; i < 4; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(nodes[i].hasFocus, isTrue, reason: 'b$i');
    }
  });

  testWidgets('the open row is marked and read out as selected', (t) async {
    final SemanticsHandle handle = t.ensureSemantics();
    await _pump(t, _wide, _row());
    expect(_ground(t), 0);
    await _pump(t, _wide, _row(selected: true));
    expect(_ground(t), 1);
    expect(
      t.getSemantics(find.byType(DabblerConversationRow)),
      isSemantics(isSelected: true, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('a mouse lights a row up, not on a phone', (t) async {
    for (final Size size in <Size>[_wide, _phone]) {
      await _pump(t, size, _row());
      final TestGesture mouse = await t.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: const Offset(5, 800));
      await mouse.moveTo(t.getCenter(find.text('Sara')));
      await t.pumpAndSettle();
      expect(
        _ground(t),
        closeTo(size == _wide ? DabblerConversationRow.hoverAlpha : 0, 0.01),
      );
      await mouse.removePointer();
      await t.pumpAndSettle();
    }
  });

  testWidgets('Enter opens a focused row', (t) async {
    int taps = 0;
    await _pump(t, _wide, _row(onTap: () => taps++));
    Focus.of(t.element(find.text('Sara'))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);
  });

  testWidgets('the header can leave Back out', (t) async {
    DabblerConversationHeader header({bool showBack = true}) =>
        DabblerConversationHeader(
          title: 'Sara',
          backLabel: 'Back',
          showBack: showBack,
          onBack: () {},
        );
    await _pump(t, _wide, header());
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await _pump(t, _wide, header(showBack: false));
    expect(find.bySemanticsLabel('Back'), findsNothing);
  });
}
