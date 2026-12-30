/// Enter and Space press a control once, whichever platform's keys send them,
/// and only the control that has the focus (KAN-1140).
library;

import 'dart:ui' show Tristate;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<ShortcutActivator, Intent> _web = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter): ButtonActivateIntent(),
  SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
};

const List<LogicalKeyboardKey> _keys = <LogicalKeyboardKey>[
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.space,
];

int _count = 0;
void _hit() => _count++;

Future<void> _pump(WidgetTester t, Widget child, {bool web = true}) async {
  _count = 0;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await t.pumpWidget(
    MaterialApp(
      theme: galleryTheme(DabblerTheme.main, Brightness.light),
      builder: (BuildContext context, Widget? app) =>
          web ? Shortcuts(shortcuts: _web, child: app!) : app!,
      home: Scaffold(
        body: Center(
          child: SizedBox(key: UniqueKey(), width: 400, child: child),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tab(WidgetTester t, [int times = 1]) async {
  for (int i = 0; i < times; i++) {
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
  }
}

int _rings(WidgetTester t) => t
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .where((CustomPaint p) => '${p.foregroundPainter}'.contains('FocusRing'))
    .length;

/// The names of the nodes that say they can be focused.
List<String> _names(WidgetTester t) {
  final List<String> names = <String>[];
  bool visit(SemanticsNode n) {
    final SemanticsData d = n.getSemanticsData();
    if (d.flagsCollection.isFocused != Tristate.none) names.add(d.label);
    n.visitChildren(visit);
    return true;
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return names;
}

void main() {
  // One of each way a control is built, reached with Tab.
  final Map<String, Widget Function()> once = <String, Widget Function()>{
    'button': () => const DabblerButton(label: 'Go', onPressed: _hit),
    'toggle': () => DabblerToggle(
      checked: false,
      semanticLabel: 'On',
      onChanged: (_) => _hit(),
    ),
    'link chip': () =>
        const DabblerLinkChip(semanticLabel: 'Link', onTap: _hit),
    'pressable': () =>
        const DabblerTabStop.pressable(onTap: _hit, child: Text('Reset')),
    'card': () => const DabblerCard(onTap: _hit, child: Text('Card')),
    'avatar': () => const DabblerAvatar(semanticLabel: 'Sara', onTap: _hit),
    'banner dismiss': () =>
        const DabblerBanner(title: 'Saved', onDismiss: _hit),
    'input row': () => const DabblerInputRow(title: 'Row', onTap: _hit),
    'menu item': () => const DabblerMenuItem(label: 'Edit', onSelect: _hit),
  };

  for (final MapEntry<String, Widget Function()> c in once.entries) {
    testWidgets('${c.key}: Enter and Space press once', (WidgetTester t) async {
      for (final bool web in <bool>[true, false]) {
        for (final LogicalKeyboardKey key in _keys) {
          await _pump(t, c.value(), web: web);
          await _tab(t);
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
          expect(_count, 1, reason: '${key.keyLabel}, web: $web');
        }
      }
    });

    testWidgets('${c.key}: a held key presses once', (WidgetTester t) async {
      await _pump(t, c.value());
      await _tab(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await t.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await t.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      expect(_count, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(_count, 2, reason: 'a new press counts');
      await t.pumpAndSettle();
    });
  }

  testWidgets('a disabled control does nothing and is no stop', (
    WidgetTester t,
  ) async {
    for (final Widget child in <Widget>[
      const DabblerButton(label: 'Go', disabled: true, onPressed: _hit),
      const DabblerToggle(checked: false, semanticLabel: 'On', disabled: true),
      const DabblerLinkChip(semanticLabel: 'Link', onTap: null),
      const DabblerMenuItem(label: 'Edit', disabled: true, onSelect: _hit),
    ]) {
      await _pump(t, child);
      await _tab(t);
      for (final LogicalKeyboardKey key in _keys) {
        await t.sendKeyEvent(key);
      }
      expect(_count, 0);
      expect(_rings(t), 0, reason: '$child');
    }
  });

  testWidgets('an action in a card presses itself, not the card, and only it '
      'shows a ring', (WidgetTester t) async {
    int card = 0;
    for (final LogicalKeyboardKey key in _keys) {
      card = 0;
      await _pump(
        t,
        DabblerCard(
          onTap: () => card++,
          child: const DabblerLinkChip(semanticLabel: 'Link', onTap: _hit),
        ),
      );
      await _tab(t);
      expect(_rings(t), 1);
      await t.sendKeyEvent(key);
      expect((card, _count), (1, 0));
      await _tab(t);
      expect(_rings(t), 1);
      await t.sendKeyEvent(key);
      expect((card, _count), (1, 1));
    }
  });

  testWidgets('a removable chip: the chip, then its remove button', (
    WidgetTester t,
  ) async {
    int removed = 0;
    await _pump(
      t,
      DabblerChip(label: 'Sara', onTap: _hit, onRemove: () => removed++),
    );
    await _tab(t);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect((_count, removed, _rings(t)), (1, 0, 1));
    await _tab(t);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect((_count, removed, _rings(t)), (1, 1, 1));
  });

  testWidgets('Space in a field in a card types; it does not press the card', (
    WidgetTester t,
  ) async {
    await _pump(
      t,
      const DabblerCard(
        onTap: _hit,
        child: DabblerTextField(label: 'Name'),
      ),
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    _count = 0;
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    expect(_count, 0);
  });

  testWidgets('a menu opens from its focused trigger; the held key picks '
      'nothing', (WidgetTester t) async {
    String? picked;
    await _pump(
      t,
      DabblerMenu(
        items: const <DabblerMenuEntry>[DabblerMenuEntry(label: 'Edit')],
        onSelected: (DabblerMenuEntry e) => picked = e.label,
        trigger: const DabblerButton(label: 'More', onPressed: _hit),
      ),
    );
    await _tab(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    await t.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect((picked, _count), (null, 1));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(picked, 'Edit');
  });

  testWidgets('the keyboard of a phone skips the small buttons', (
    WidgetTester t,
  ) async {
    await _pump(t, const DabblerLinkChip(semanticLabel: 'Link', onTap: _hit));
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await _tab(t);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(_count, 0);
  });

  testWidgets('a toggle takes the name of its row, a rail its filters', (
    WidgetTester t,
  ) async {
    final SemanticsHandle handle = t.ensureSemantics();
    await _pump(
      t,
      DabblerInputRow(
        title: 'Show activity',
        trailing: DabblerToggle(checked: true, onChanged: (_) {}),
      ),
    );
    expect(_names(t), <String>['Show activity']);
    await _pump(
      t,
      DabblerFilterRail(
        clearAllLabel: 'Clear',
        onTap: _hit,
        items: <DabblerFilterRailItem>[
          for (final String s in <String>['Football', 'Dubai'])
            DabblerFilterRailItem(label: s, onRemove: _hit),
        ],
      ),
    );
    expect(_names(t).first, 'Football, Dubai');
    expect(_names(t), isNot(contains('')));
    handle.dispose();
  });

  testWidgets('a time column is named and says its value', (
    WidgetTester t,
  ) async {
    final SemanticsHandle handle = t.ensureSemantics();
    await _pump(
      t,
      DabblerTimePicker(
        value: const TimeOfDay(hour: 18, minute: 30),
        hourColumnLabel: 'Hour',
        minuteColumnLabel: 'Minute',
        onChanged: (_) {},
      ),
    );
    expect(_names(t), containsAll(<String>['Hour', 'Minute']));
    handle.dispose();
  });
}
