/// A pressable card is one button named by its title, and the actions in it
/// are reached on their own (KAN-1138).
library;

import 'dart:ui' show Tristate;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
      home: Material(child: SingleChildScrollView(child: child)),
    ),
  );
  await t.pumpAndSettle();
}

SemanticsData _node(WidgetTester t, String label) =>
    t.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

bool _focused(WidgetTester t, String label) =>
    _node(t, label).flagsCollection.isFocused == Tristate.isTrue;

void main() {
  // The card's name, the name of an action in it, and the card.
  final Map<
    String,
    (String, String, Widget Function(VoidCallback card, VoidCallback action))
  >
  cards =
      <
        String,
        (
          String,
          String,
          Widget Function(VoidCallback card, VoidCallback action),
        )
      >{
        'game card': (
          'Tuesday 5-a-side, 7:30 PM',
          'Join game',
          (VoidCallback card, VoidCallback action) => DabblerCardGame(
            title: 'Tuesday 5-a-side',
            timeLabel: '7:30 PM',
            onTap: card,
            action: DabblerButton(label: 'Join game', onPressed: action),
          ),
        ),
        'post': (
          'Suraj Mehta, Anyone for cricket?',
          'Like, 0',
          (VoidCallback card, VoidCallback action) => DabblerPostRow(
            name: 'Suraj Mehta',
            time: '2h',
            place: 'Al Quoz',
            body: 'Anyone for cricket?',
            likes: 0,
            likeLabel: 'Like',
            onLike: action,
            onTap: card,
          ),
        ),
        'plain card': (
          'Padel basics',
          'Save',
          (VoidCallback card, VoidCallback action) => DabblerCard(
            semanticLabel: 'Padel basics',
            onTap: card,
            child: Row(
              children: <Widget>[
                const Text('Padel'),
                DabblerFavouriteButton(
                  selected: false,
                  semanticLabel: 'Save',
                  onPressed: action,
                ),
              ],
            ),
          ),
        ),
        'card with no name of its own': (
          'Padel basics',
          'Save',
          (VoidCallback card, VoidCallback action) => DabblerCard(
            onTap: card,
            child: Row(
              children: <Widget>[
                const Text('Padel basics'),
                DabblerFavouriteButton(
                  selected: false,
                  semanticLabel: 'Save',
                  onPressed: action,
                ),
              ],
            ),
          ),
        ),
      };

  for (final MapEntry<
        String,
        (String, String, Widget Function(VoidCallback, VoidCallback))
      >
      e
      in cards.entries) {
    testWidgets('a ${e.key} is one button named by its title', (
      WidgetTester t,
    ) async {
      final SemanticsHandle handle = t.ensureSemantics();
      final (
        String name,
        String action,
        Widget Function(VoidCallback, VoidCallback) build,
      ) = e.value;
      int opened = 0, acted = 0;
      await _pump(
        t,
        const Size(1440, 900),
        build(() => opened++, () => acted++),
      );

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(_node(t, name).flagsCollection.isButton, isTrue);
      expect(_focused(t, name), isTrue);

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(_node(t, action).flagsCollection.isButton, isTrue);
      expect(_focused(t, action), isTrue);
      expect(_focused(t, name), isFalse, reason: 'one thing has the keyboard');

      final SemanticsOwner owner = t
          .getSemantics(find.bySemanticsLabel(name))
          .owner!;
      owner.performAction(
        t.getSemantics(find.bySemanticsLabel(name)).id,
        SemanticsAction.tap,
      );
      expect((opened, acted), (1, 0));
      owner.performAction(
        t.getSemantics(find.bySemanticsLabel(action)).id,
        SemanticsAction.tap,
      );
      expect((opened, acted), (1, 1));

      // A screen reader can put the keyboard on the card.
      owner.performAction(
        t.getSemantics(find.bySemanticsLabel(name)).id,
        SemanticsAction.focus,
      );
      await t.pumpAndSettle();
      expect(_focused(t, name), isTrue);
      handle.dispose();
    });
  }
}
