// KAN-1093: the dark creation flow page (`Creation.dc.html`, class flow).
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_creation_host.dart';

DabblerCreationFlowPage _page({
  VoidCallback? onContinue,
  String? hint = 'Next: place and level',
  String? reason,
  DabblerCreationNavKind nav = DabblerCreationNavKind.back,
  int step = 1,
  String? stepLabel,
  List<Widget> children = const <Widget>[SizedBox(height: 40)],
}) => DabblerCreationFlowPage(
  stepCount: 7,
  stepIndex: step,
  stepLabel: stepLabel,
  label: 'Padel',
  title: 'Choose type',
  navLabel: 'Back',
  navKind: nav,
  onNav: () {},
  nextHint: hint,
  disabledReason: reason,
  continueLabel: 'Continue',
  onContinue: onContinue,
  children: children,
);

void main() {
  group('DabblerCreationFlowPage', () {
    testWidgets('the step bar reads the label the app passes', (
      WidgetTester t,
    ) async {
      useFrame(t);
      await t.pumpWidget(frameHost(_page(stepLabel: 'الخطوة 2 من 7')));
      expect(find.bySemanticsLabel('الخطوة 2 من 7'), findsOneWidget);
      expect(find.bySemanticsLabel('Step 2 of 7'), findsNothing);
    });

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('header, body and footer bands sit where the frame draws '
          'them (${dir.name})', (WidgetTester t) async {
        useFrame(t);
        await t.pumpWidget(
          frameHost(
            _page(
              onContinue: () {},
              children: const <Widget>[
                SizedBox(key: ValueKey<String>('first'), height: 40),
              ],
            ),
            direction: dir,
          ),
        );
        // Header block at top 60, 20 from each side.
        final Rect bar = t.getRect(find.byType(DabblerStepProgress));
        expect(bar.top, 60);
        expect(bar.left, 20);
        expect(bar.right, 373);
        // Round button: 44, 16 under the 4 bar.
        final Rect nav = t.getRect(find.byType(DabblerCreationNavButton));
        expect(nav.size, const Size(44, 44));
        // The row is the 18 label over the 35 title, 53 tall, centred.
        expect(nav.center.dy, 60 + 4 + 16 + 53 / 2);
        if (dir == TextDirection.ltr) {
          expect(nav.left, 20);
        } else {
          expect(nav.right, 373);
        }
        // Body: inset 146 top, padding 8 → first child at 154, 20 in.
        final Rect first = t.getRect(
          find.byKey(const ValueKey<String>('first')),
        );
        expect(first.top, 146 + 8);
        expect(first.width, 353);
        // Footer: button bottom 34 above the frame bottom, hint 10 above.
        final Rect button = t.getRect(find.byType(DabblerButton));
        expect(button.bottom, 852 - 34);
        expect(button.width, 353);
        final Rect hint = t.getRect(find.text('Next: place and level'));
        expect(button.top - hint.bottom, 10);
      });
    }

    testWidgets('title 29/35 display white; label 13/18 600 p-300', (
      WidgetTester t,
    ) async {
      useFrame(t);
      await t.pumpWidget(frameHost(_page(onContinue: () {})));
      final TextStyle title = textStyle(t, find.text('Choose type'));
      expect(title.fontSize, 29);
      expect(title.height! * title.fontSize!, closeTo(35, 1e-6));
      expect(title.color, DabblerPalette.paper);
      expect(
        title.fontFamily,
        DabblerType.displayFlowTitle.resolve().fontFamily,
      );
      final TextStyle label = textStyle(t, find.text('Padel'));
      expect(label.fontSize, 13);
      expect(label.fontWeight, FontWeight.w600);
      expect(label.color, DabblerPalette.activeP300);
      final TextStyle hint = textStyle(t, find.text('Next: place and level'));
      expect(hint.fontSize, 12);
      expect(hint.height! * hint.fontSize!, closeTo(17, 1e-6));
      expect(hint.color, DabblerPalette.paper.withValues(alpha: 0.7));
    });

    testWidgets('page is rgb(20,20,20); progress paints p-600 and white 20%', (
      WidgetTester t,
    ) async {
      useFrame(t);
      await t.pumpWidget(frameHost(_page(onContinue: () {}, step: 1)));
      final ColoredBox page = t.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(DabblerCreationFlowPage),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(page.color, DabblerPalette.ink);
      final DabblerStepProgress bar = t.widget(
        find.byType(DabblerStepProgress),
      );
      expect(bar.count, 7);
      expect(bar.current, 1);
      expect(bar.activeColor, DabblerPalette.activeP600);
      expect(bar.trackColor, DabblerPalette.paper.withValues(alpha: 0.2));
      final List<Color?> fills = t
          .widgetList<AnimatedContainer>(
            find.descendant(
              of: find.byType(DabblerStepProgress),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .map((AnimatedContainer c) => (c.decoration as BoxDecoration?)?.color)
          .toList();
      expect(
        fills.where((Color? c) => c == DabblerPalette.activeP600).length,
        2,
      );
      expect(fills.length, 7);
    });

    testWidgets('Continue is the light active brand, --active-p-600', (
      WidgetTester t,
    ) async {
      useFrame(t);
      await t.pumpWidget(frameHost(_page(onContinue: () {})));
      final BuildContext ctx = t.element(find.byType(DabblerButton));
      expect(DabblerColors.of(ctx).brandPrimary, DabblerPalette.activeP600);
      expect(DabblerColors.of(ctx).brightness, Brightness.light);
      // The body is dark.
      final BuildContext body = t.element(find.byType(SingleChildScrollView));
      expect(DabblerColors.of(body).brightness, Brightness.dark);
    });

    testWidgets('disabled: button 45%, reason replaces the hint', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(frameHost(_page(reason: 'Enter a price to continue')));
      expect(find.text('Enter a price to continue'), findsOneWidget);
      expect(find.text('Next: place and level'), findsNothing);
      final DabblerButton b = t.widget(find.byType(DabblerButton));
      expect(b.disabled, isTrue);
      expect(
        find.descendant(
          of: find.byType(DabblerButton),
          matching: find.byWidgetPredicate(
            (Widget w) =>
                w is Opacity && w.opacity == DabblerButton.disabledOpacity,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('no hint draws only the button (review)', (
      WidgetTester t,
    ) async {
      useFrame(t);
      await t.pumpWidget(frameHost(_page(onContinue: () {}, hint: null)));
      expect(t.getRect(find.byType(DabblerButton)).bottom, 852 - 34);
      expect(find.textContaining('Next'), findsNothing);
    });

    testWidgets('Continue fires', (WidgetTester t) async {
      useFrame(t);
      int taps = 0;
      await t.pumpWidget(frameHost(_page(onContinue: () => taps++)));
      await t.tap(find.text('Continue'));
      expect(taps, 1);
    });

    testWidgets('Continue has a stable key and semantics identifier', (
      WidgetTester t,
    ) async {
      useFrame(t);
      int taps = 0;
      await t.pumpWidget(frameHost(_page(onContinue: () => taps++)));
      await t.tap(find.byKey(DabblerCreationFlowPage.continueKey));
      expect(taps, 1);
      final Semantics s = t.widget(
        find.ancestor(
          of: find.byKey(DabblerCreationFlowPage.continueKey),
          matching: find.byWidgetPredicate(
            (Widget w) =>
                w is Semantics &&
                w.properties.identifier ==
                    DabblerCreationFlowPage.continueIdentifier,
          ),
        ),
      );
      expect(s.properties.identifier, 'dabbler-creation-continue');
    });

    for (final double height in <double>[852, 844]) {
      testWidgets('step 0 carousel fits a $height-tall screen; its top '
          'padding gives way first', (WidgetTester t) async {
        t.view.physicalSize = Size(390, height);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            home: DabblerCreationFlowPage(
              stepCount: 1,
              stepIndex: 0,
              label: '',
              title: 'Choose sport',
              navLabel: 'Close',
              continueLabel: 'Continue with Padel',
              onContinue: () {},
              nextHint: 'Next: class or course',
              bodyPadding: const EdgeInsetsDirectional.only(
                top: DabblerCreationFlowPage.sportCarouselTop,
              ),
              body: const DabblerSportCarousel(
                hint: 'Swipe to change sport',
                items: <DabblerSportCarouselItem>[
                  DabblerSportCarouselItem(
                    name: 'Padel',
                    background: DabblerSportGround.padel,
                  ),
                ],
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
        final Rect carousel = t.getRect(find.byType(DabblerSportCarousel));
        // 60 status band + 86 header; the frame puts the cards 32 lower.
        const double bodyTop = 60 + 86;
        final double bodyBottom = height - 34 - 84;
        expect(carousel.bottom, lessThanOrEqualTo(bodyBottom));
        expect(
          carousel.top - bodyTop,
          height == 852
              ? 32
              : 32 - (32 + carousel.height - (bodyBottom - bodyTop)),
        );
      });
    }
  });

  group('DabblerCreationNavButton', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('back: 44 circle, white 10% / 16% stroke, 22 glyph, '
          'mirrors (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            const Center(
              child: DabblerCreationNavButton(semanticLabel: 'Back'),
            ),
            direction: dir,
          ),
        );
        final Container c = t.widget(
          find.descendant(
            of: find.byType(DabblerCreationNavButton),
            matching: find.byType(Container),
          ),
        );
        final BoxDecoration d = c.decoration! as BoxDecoration;
        expect(d.color, DabblerPalette.paper.withValues(alpha: 0.1));
        expect(
          (d.border! as Border).top.color,
          DabblerPalette.paper.withValues(alpha: 0.16),
        );
        expect((d.border! as Border).top.width, 1);
        expect(
          t.getSize(find.byType(DabblerCreationNavButton)),
          const Size(44, 44),
        );
        final DabblerIcon icon = t.widget(find.byType(DabblerIcon));
        expect(icon.name, 'arrow-circle-left');
        expect(icon.size, 22);
        expect(icon.mirrorInRtl, isTrue);
      });
    }

    testWidgets('close: close-circle, never mirrored', (WidgetTester t) async {
      await t.pumpWidget(
        creationHost(
          const Center(
            child: DabblerCreationNavButton(
              kind: DabblerCreationNavKind.close,
              semanticLabel: 'Close',
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      final DabblerIcon icon = t.widget(find.byType(DabblerIcon));
      expect(icon.name, 'close-circle');
      expect(icon.mirrorInRtl, isFalse);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
    });
  });

  group('DabblerStepProgress colours', () {
    testWidgets('defaults unchanged: brand and bgTertiary', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(const DabblerStepProgress(count: 3, current: 0)),
      );
      final List<Color?> fills = t
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((AnimatedContainer c) => (c.decoration as BoxDecoration?)?.color)
          .toList();
      expect(fills, <Color?>[
        darkActive().brandPrimary,
        darkActive().bgTertiary,
        darkActive().bgTertiary,
      ]);
    });
  });
}
