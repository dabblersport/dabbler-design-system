/// Every control in the gallery answers Enter and Space where the browser
/// sends them (KAN-1140).
///
/// Flutter web sends Enter as a [ButtonActivateIntent] and everything else as
/// an [ActivateIntent]; the tests run with the web's keys, which are the
/// stricter ones. A pressable that has only a [GestureDetector] is caught too:
/// what can be tapped has to be a Tab stop, with a name.
library;

import 'dart:ui' show Tristate;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:dabbler_design_system/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<ShortcutActivator, Intent> _webKeys = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
  SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
};

String _where(BuildContext context) {
  final List<String> above = <String>[];
  context.visitAncestorElements((Element e) {
    final String name = '${e.widget.runtimeType}';
    if (name.startsWith('Dabbler')) above.add(name);
    return above.length < 5;
  });
  return '$above';
}

/// Whether the node's own control answers both intents, and not something
/// focusable around it: a remove button in a card must not press the card.
bool _answers(FocusNode node) {
  bool own = false;
  node.context!.visitAncestorElements((Element e) {
    final Widget w = e.widget;
    if (w is Actions &&
        w.actions.containsKey(ActivateIntent) &&
        w.actions.containsKey(ButtonActivateIntent)) {
      own = true;
      return false;
    }
    return !(w is Focus && w is! FocusScope && w.canRequestFocus);
  });
  return own;
}

/// Controls with keys of their own: a value moved by the arrows, and text.
bool _ownKeys(FocusNode node) {
  bool found = node.context!.widget is EditableText;
  node.context!.visitAncestorElements((Element e) {
    found |= _keyed.contains('${e.widget.runtimeType}'.split('<').first);
    return !found;
  });
  return found;
}

/// Focusable without being a button.
const Set<String> _keyed = <String>{
  'EditableText',
  // One stop whose own keys move or set the value.
  'DabblerRating',
  'DabblerTimeRuler',
  '_ValueColumn',
  // Opens from its own key handler, which also takes the arrows.
  'DabblerSelect',
  // Scrolls: a tab panel is a stop so that the keyboard reaches its text.
  'DabblerTabPanel',
  // A code box: its text field sits in a node that listens to the keys.
  'DabblerCodeInput',
};

/// What the gallery draws that is no control, by page title.
const Map<String, String> _notControls = <String, String>{
  'Interaction — focus ring, press scale, scrim': 'bare rings',
  'Motion — press scale, and the FAB deviation': 'bare press scales',
  'Rating — evaluation': 'one stop for the five stars',
  'PageDots — the position under a carousel':
      'compact dots repeat a swipe or a Next button',
};

/// Whether [n] wraps a text field: tapping it only focuses the field.
bool _holdsText(SemanticsNode n) {
  bool found = n.getSemanticsData().flagsCollection.isTextField;
  n.visitChildren((SemanticsNode c) {
    found |= _holdsText(c);
    return !found;
  });
  return found;
}

void main() {
  for (final GalleryEntry entry in galleryEntries) {
    testWidgets('Enter and Space: ${entry.title}', (WidgetTester t) async {
      t.view
        ..physicalSize = const Size(1440, 6000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      // What a specimen throws is `gallery_test.dart`'s to judge.
      final void Function(FlutterErrorDetails)? previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      final SemanticsHandle handle = t.ensureSemantics();
      final Set<String> deaf = <String>{};
      final Set<String> unreachable = <String>{};
      final Set<String> nameless = <String>{};
      try {
        await t.pumpWidget(
          MaterialApp(
            theme: galleryTheme(DabblerTheme.main, Brightness.light),
            builder: (BuildContext context, Widget? child) =>
                Shortcuts(shortcuts: _webKeys, child: child!),
            home: DabblerToastProvider(child: GalleryEntryScreen(entry: entry)),
          ),
        );
        await t.pump(const Duration(milliseconds: 400));

        bool visit(SemanticsNode n) {
          final SemanticsData d = n.getSemanticsData();
          final bool focusable = d.flagsCollection.isFocused != Tristate.none;
          final String what = '"${d.label}" ${d.tooltip} ${d.rect}';
          if (d.hasAction(SemanticsAction.tap) &&
              !focusable &&
              !_holdsText(n) &&
              !_notControls.containsKey(entry.title)) {
            unreachable.add(what);
          }
          if (focusable &&
              d.hasAction(SemanticsAction.tap) &&
              !d.flagsCollection.isTextField &&
              '${d.label}${d.tooltip}${d.value}${d.hint}'.trim().isEmpty) {
            nameless.add(what);
          }
          n.visitChildren(visit);
          return true;
        }

        visit(
          t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
        );

        final List<FocusNode> nodes = FocusManager
            .instance
            .rootScope
            .descendants
            .where(
              (FocusNode n) =>
                  n is! FocusScopeNode &&
                  n.canRequestFocus &&
                  !n.skipTraversal &&
                  n.context != null &&
                  !_ownKeys(n),
            )
            .toList();
        nodes.removeWhere(
          (FocusNode n) =>
              _notControls.containsKey(entry.title) && !_answers(n),
        );
        for (final FocusNode n in nodes) {
          if (!_answers(n)) deaf.add(_where(n.context!));
        }
        for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
        ]) {
          for (final FocusNode n in nodes) {
            if (n.context == null || !n.canRequestFocus) continue;
            n.requestFocus();
            await t.pump();
            if (!n.hasPrimaryFocus) continue;
            final String where = _where(n.context!);
            if (!await t.sendKeyEvent(key)) deaf.add('${key.keyLabel} $where');
            await t.pump();
          }
        }
      } finally {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 10));
        handle.dispose();
        FlutterError.onError = previous;
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic;
      }
      expect(
        // One line each: the matcher cuts a list short.
        <String>[
          for (final String s in deaf) 'deaf: $s',
          for (final String s in unreachable) 'unreachable: $s',
          for (final String s in nameless) 'nameless: $s',
        ].join('\n'),
        isEmpty,
      );
    });
  }
}
