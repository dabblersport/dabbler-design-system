/// Whatever holds the keyboard says so to a screen reader and to the browser
/// (KAN-1138).
///
/// Every gallery page is walked, so a control with a specimen is covered
/// without an entry here. A control that draws its own label and drops what
/// its focus node says needs a `DabblerFocusSemantics`.
library;

import 'dart:ui' show Tristate;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:dabbler_design_system/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether a semantics node says it has the focus.
bool _said(WidgetTester t) {
  bool found = false;
  bool visit(SemanticsNode n) {
    found |= n.getSemanticsData().flagsCollection.isFocused == Tristate.isTrue;
    n.visitChildren(visit);
    return true;
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return found;
}

void main() {
  for (final GalleryEntry entry in galleryEntries) {
    testWidgets('focus is reported: ${entry.title}', (WidgetTester t) async {
      t.view
        ..physicalSize = const Size(1440, 6000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // What a specimen throws is `gallery_test.dart`'s to judge.
      final void Function(FlutterErrorDetails)? previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      final SemanticsHandle handle = t.ensureSemantics();
      final Set<String> silent = <String>{};
      try {
        await t.pumpWidget(
          MaterialApp(
            theme: galleryTheme(DabblerTheme.main, Brightness.light),
            home: DabblerToastProvider(child: GalleryEntryScreen(entry: entry)),
          ),
        );
        await t.pump(const Duration(milliseconds: 400));
        final List<FocusNode> nodes = FocusManager
            .instance
            .rootScope
            .descendants
            .where(
              (FocusNode n) =>
                  n is! FocusScopeNode &&
                  n.canRequestFocus &&
                  !n.skipTraversal &&
                  n.context != null,
            )
            .toList();
        for (final FocusNode n in nodes) {
          if (n.context == null) continue;
          n.requestFocus();
          await t.pump();
          await t.pump();
          if (!n.hasPrimaryFocus) continue;
          // Something still fading in isn't said yet.
          for (int i = 0; i < 5 && !_said(t); i++) {
            await t.pump(const Duration(milliseconds: 200));
          }
          if (n.hasPrimaryFocus && !_said(t)) {
            final List<String> above = <String>[];
            n.context!.visitAncestorElements((Element e) {
              final String name = '${e.widget.runtimeType}';
              if (RegExp(r'^_?[A-Z]\w*$').hasMatch(name) &&
                  (name.startsWith('Dabbler') || name.startsWith('_'))) {
                above.add(name);
              }
              return above.length < 6;
            });
            silent.add('$above');
          }
        }
      } finally {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 10));
        handle.dispose();
        FlutterError.onError = previous;
      }
      expect(silent, isEmpty, reason: silent.join('\n'));
    });
  }
}
