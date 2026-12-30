/// A focus ring is for the keyboard: a mouse press leaves none (KAN-1138).
library;

import 'dart:ui' show PointerDeviceKind;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:dabbler_design_system/src/interaction/keyboard_focus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

int _rings(WidgetTester t) => t
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .where((CustomPaint p) => '${p.foregroundPainter}'.contains('FocusRing'))
    .length;

Future<void> _pump(WidgetTester t, Widget child) => t.pumpWidget(
  MaterialApp(
    theme: galleryTheme(DabblerTheme.main, Brightness.light),
    home: Scaffold(
      body: Center(child: SizedBox(width: 400, child: child)),
    ),
  ),
);

void main() {
  setUp(DabblerKeyboardFocus.reset);

  testWidgets('a clicked tab has the focus and no ring; the next key brings '
      'the ring', (WidgetTester t) async {
    String active = 'a';
    await _pump(
      t,
      StatefulBuilder(
        builder: (BuildContext context, StateSetter set) => DabblerTabs(
          items: const <DabblerTabItem>[
            DabblerTabItem(id: 'a', label: 'First'),
            DabblerTabItem(id: 'b', label: 'Second'),
          ],
          value: active,
          onChanged: (String id) => set(() => active = id),
        ),
      ),
    );
    await t.tap(find.text('Second'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(active, 'b');
    expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
    expect(_rings(t), 0);

    // A modifier alone says nothing.
    await t.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await t.pump();
    expect(_rings(t), 0);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(active, 'a');
    expect(_rings(t), 1);
    await t.tap(find.text('Second'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(_rings(t), 0);
  });

  testWidgets('a control that reports its own focus: the same', (
    WidgetTester t,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await _pump(t, DabblerButton(label: 'Go', onPressed: () {}));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_rings(t), 1);
    await t.tap(find.text('Go'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(_rings(t), 0);
  });

  testWidgets('a mark that is not the focus stays', (WidgetTester t) async {
    await _pump(
      t,
      const Column(
        children: <Widget>[
          DabblerFocusRing.visible(
            visible: true,
            focus: false,
            child: Text('Selected'),
          ),
        ],
      ),
    );
    await t.tap(find.text('Selected'), kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(_rings(t), 1);
  });

  testWidgets('nothing focused: a scope, not a control', (
    WidgetTester t,
  ) async {
    final FocusNode node = FocusNode();
    addTearDown(node.dispose);
    await _pump(t, Focus(focusNode: node, child: const Text('x')));
    expect(DabblerKeyboardFocus.nothingFocused, isTrue);
    node.requestFocus();
    await t.pump();
    expect(DabblerKeyboardFocus.nothingFocused, isFalse);
  });
}
