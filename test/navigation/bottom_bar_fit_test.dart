import 'package:dabbler_design_system/src/layout/page.dart';
import 'package:dabbler_design_system/src/navigation/bottom_bar.dart';
import 'package:dabbler_design_system/src/tokens/dabbler_colors.dart';
import 'package:dabbler_design_system/src/tokens/dabbler_geometry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/png_harness.dart';

/// KAN-1108: on a 360 phone the four-destination bar cut the active name
/// ("F...", "Pl...", "Cl..."). The spacing gives up the missing pixels; from
/// 393 up the bar is as drawn. Real faces, the app's own names.

const List<String> _icons = <String>['home-2', 'location', 'game', 'calendar'];
const List<String> _en = <String>['Feeds', 'Venues', 'Play', 'Classes'];
const List<String> _ar = <String>['الرئيسية', 'ملاعب', 'العب', 'الحصص'];

/// The 44 hit box, less float noise in the rects.
const double _floor = DabblerSizing.navItem - 0.01;

Widget _app(
  List<String> labels, {
  required double width,
  required int active,
  double scale = 1,
  bool still = true,
}) => MaterialApp(
  theme: ThemeData(
    extensions: <ThemeExtension<dynamic>>[
      DabblerColors.resolve(
        theme: DabblerTheme.main,
        brightness: Brightness.light,
      ),
    ],
  ),
  home: MediaQuery(
    data: MediaQueryData(
      size: Size(width, 800),
      disableAnimations: still,
      textScaler: TextScaler.linear(scale),
    ),
    child: Directionality(
      textDirection: identical(labels, _ar)
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: DabblerPage(
        body: const SizedBox.expand(),
        bottomOverlay: DabblerNavigationBottomBar(
          mirrorInRtl: false,
          active: '$active',
          items: <DabblerNavigationItem>[
            for (int i = 0; i < 4; i++)
              DabblerNavigationItem(
                id: '$i',
                icon: _icons[i],
                label: labels[i],
              ),
          ],
        ),
      ),
    ),
  ),
);

Future<void> _pump(
  WidgetTester t,
  List<String> labels, {
  required double width,
  required int active,
  double scale = 1,
}) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app(labels, width: width, active: active, scale: scale));
  await t.pumpAndSettle();
}

/// The four destinations' hit boxes, then the action's.
List<Rect> _hits(WidgetTester t) => t
    .elementList(
      find.descendant(
        of: find.byType(DabblerNavigationBottomBar),
        matching: find.byWidgetPredicate(
          (Widget w) =>
              w is GestureDetector && w.behavior == HitTestBehavior.opaque,
        ),
      ),
    )
    .map((Element e) => t.getRect(find.byElementPredicate((x) => x == e)))
    .toList();

bool _whole(WidgetTester t, String label) {
  final RenderParagraph p = t.renderObject<RenderParagraph>(find.text(label));
  return !p.didExceedMaxLines &&
      p.size.width >= p.getMaxIntrinsicWidth(double.infinity) - 0.01;
}

void main() {
  setUpAll(loadDesignSystemFonts);

  for (final List<String> labels in <List<String>>[_en, _ar]) {
    final String lang = identical(labels, _en) ? 'EN' : 'AR';
    for (final double width in <double>[344, 360, 375, 384, 393, 430]) {
      testWidgets('$lang, ${width.toInt()} wide: every name is whole', (
        WidgetTester t,
      ) async {
        for (int active = 0; active < 4; active++) {
          await _pump(t, labels, width: width, active: active);
          expect(t.takeException(), isNull);
          expect(_whole(t, labels[active]), isTrue, reason: labels[active]);
          final List<Rect> hits = _hits(t);
          for (final Rect r in hits) {
            expect(r.width, greaterThan(_floor));
            expect(r.height, greaterThan(_floor));
          }
          expect(hits.last.right, width - DabblerSpacing.space6);
        }
      });
    }

    testWidgets('$lang, 393 wide: the drawn spacing, to the pixel', (
      WidgetTester t,
    ) async {
      for (int active = 0; active < 4; active++) {
        await _pump(t, labels, width: 393, active: active);
        final Rect name = t.getRect(find.text(labels[active]));
        final List<Rect> hits = _hits(t);
        // Outer margin 18 + the pill's 9.
        double x = 18 + 9;
        for (int i = 0; i < 4; i++) {
          final double w = i == active ? 18 + 24 + 8 + name.width + 18 : 44;
          expect(hits[i].left, closeTo(x, 0.01), reason: 'item $i');
          expect(hits[i].width, closeTo(w, 0.01), reason: 'item $i');
          x += w + 6;
        }
        expect(name.left, closeTo(hits[active].left + 18 + 24 + 8, 0.01));
      }
    });

    for (final (double, double) c in <(double, double)>[
      (320, 1),
      (320, 1.3),
      (320, 2),
      (344, 1.3),
      (344, 2),
      (360, 1.3),
      (360, 2),
      (393, 1.3),
      (393, 2),
    ]) {
      testWidgets('$lang, ${c.$1.toInt()} at ${c.$2}x: no overflow, 44 kept', (
        WidgetTester t,
      ) async {
        for (int active = 0; active < 4; active++) {
          await _pump(t, labels, width: c.$1, active: active, scale: c.$2);
          expect(t.takeException(), isNull);
          for (final Rect r in _hits(t)) {
            expect(r.width, greaterThan(_floor));
          }
        }
      });
    }
  }

  testWidgets('the spacing tightens smoothly and is the same on every tab', (
    WidgetTester t,
  ) async {
    double? before;
    for (double width = 393; width >= 344; width--) {
      double? gap;
      for (int active = 0; active < 4; active++) {
        await _pump(t, _ar, width: width, active: active);
        final List<Rect> hits = _hits(t);
        final double g = hits[1].left - hits[0].right;
        expect(g, closeTo(gap ?? g, 0.01), reason: '$width, tab $active');
        gap = g;
      }
      if (before != null) {
        // Never wider on a narrower screen, never a step of a whole pixel.
        expect(before - gap!, inInclusiveRange(-0.01, 0.5));
      }
      before = gap;
    }
  });

  testWidgets('360: switching animates, no overflow on any frame, and the '
      'squares never move under a finger', (WidgetTester t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (int to = 0; to < 4; to++) {
      for (int from = 0; from < 4; from++) {
        if (from == to) continue;
        await t.pumpWidget(_app(_en, width: 360, active: from, still: false));
        await t.pumpAndSettle();
        await t.pumpWidget(_app(_en, width: 360, active: to, still: false));
        double? last;
        for (int f = 0; f < 20; f++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(t.takeException(), isNull, reason: '$from to $to, frame $f');
          final double w = _hits(t)[to].width;
          if (last != null) {
            expect(w, greaterThanOrEqualTo(last - 0.01), reason: 'no bounce');
            expect(w - last, lessThan(8), reason: 'no jump');
          }
          last = w;
        }
        expect(_whole(t, _en[to]), isTrue);
      }
    }
  });
}
