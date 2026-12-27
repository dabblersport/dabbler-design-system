// KAN-1093: the last pieces the Classes & Courses frames use that the package
// lacked — dimmed card (6A/6B), strikethrough text (6A/6B), boxed field
// (4B/4C/4D), the `timer` stopwatch glyph (4C) and the strong error bar (2B).
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:dabbler_design_system/src/forms/field_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

DabblerColors _colors() => DabblerColors.resolve(
  theme: DabblerTheme.main,
  brightness: Brightness.light,
);

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    theme: ThemeData(extensions: <ThemeExtension<dynamic>>[_colors()]),
    home: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 357, child: child),
      ),
    ),
  );
}

DabblerSurface _fieldBox(WidgetTester tester) => tester.widget<DabblerSurface>(
  find
      .descendant(
        of: find.byType(DabblerFieldShell),
        matching: find.byType(DabblerSurface),
      )
      .first,
);

Finder _fieldBoxFinder() => find
    .descendant(
      of: find.byType(DabblerFieldShell),
      matching: find.byType(DabblerSurface),
    )
    .first;

void main() {
  group('DabblerCard.dimmed', () {
    testWidgets('default draws no Opacity', (WidgetTester tester) async {
      await tester.pumpWidget(_host(const DabblerCard(child: Text('row'))));
      expect(
        find.ancestor(of: find.text('row'), matching: find.byType(Opacity)),
        findsNothing,
      );
    });

    testWidgets('dimmed fades the whole card to 62%', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const DabblerCard(dimmed: true, child: Text('row'))),
      );
      expect(DabblerCard.dimmedOpacity, 0.62);
      final Opacity o = tester.widget<Opacity>(
        find.ancestor(
          of: find.byType(DabblerSurface),
          matching: find.byType(Opacity),
        ),
      );
      expect(o.opacity, 0.62);
    });

    testWidgets('a dimmed tappable card still taps', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          DabblerCard(
            dimmed: true,
            onTap: () => taps++,
            child: const Text('row'),
          ),
        ),
      );
      await tester.tap(find.text('row'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('DabblerText.strikethrough', () {
    testWidgets('default has no decoration', (WidgetTester tester) async {
      await tester.pumpWidget(_host(const DabblerText('Tennis Match Play')));
      final Text t = tester.widget<Text>(find.byType(Text));
      expect(t.style!.decoration, isNot(TextDecoration.lineThrough));
    });

    testWidgets('strikes through in the text colour, default thickness', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const DabblerText('Tennis Match Play', strikethrough: true)),
      );
      final Text t = tester.widget<Text>(find.byType(Text));
      expect(t.style!.decoration, TextDecoration.lineThrough);
      // CSS `currentColor` / `auto`: no colour or thickness of its own.
      expect(t.style!.decorationColor, isNull);
      expect(t.style!.decorationThickness, isNull);
      expect(t.style!.color, _colors().textPrimary);
    });

    testWidgets('applies to the runs of a rich text', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const DabblerText.rich(<DabblerTextSpan>[
            DabblerTextSpan('a'),
            DabblerTextSpan('b', tone: DabblerTextTone.error),
          ], strikethrough: true),
        ),
      );
      final Text t = tester.widget<Text>(find.byType(Text));
      final TextSpan root = t.textSpan! as TextSpan;
      expect(root.style!.decoration, TextDecoration.lineThrough);
      // Each run keeps it, in its own tone's colour.
      final TextSpan error = root.children![1] as TextSpan;
      expect(error.style!.decoration, TextDecoration.lineThrough);
      expect(error.style!.color, _colors().error.strong);
    });
  });

  group('DabblerTextField boxed', () {
    testWidgets('standard is unchanged by default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const DabblerTextField(label: 'Title')));
      final DabblerSurface box = _fieldBox(tester);
      expect(box.radius, DabblerRadius.xxl);
      expect(box.borderOutside, isFalse);
      expect(
        tester.getSize(_fieldBoxFinder()).height,
        DabblerSizing.touchTargetMin,
      );
    });

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('4B Title box geometry (${dir.name})', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const DabblerTextField(
              fieldStyle: DabblerTextFieldStyle.boxed,
              label: 'Title',
              initialValue: 'Kids football, ages 10–14',
            ),
            direction: dir,
          ),
        );
        final DabblerSurface box = _fieldBox(tester);
        expect(box.radius, DabblerRadius.md);
        expect(box.borderOutside, isTrue);
        // 48 content + the 1px hairline outside on each side = 50, as the
        // 4B render measures.
        expect(tester.getSize(_fieldBoxFinder()).height, 50);

        final TextField field = tester.widget<TextField>(
          find.byType(TextField),
        );
        expect(
          field.style!.fontSize,
          DabblerType.smallTight.resolveForDirection(dir).fontSize,
        );
        expect(field.style!.color, _colors().textPrimary);

        final Text label = tester.widget<Text>(find.text('Title'));
        expect(
          label.style!.fontSize,
          DabblerType.captionNotif.resolveForDirection(dir).fontSize,
        );
        expect(label.style!.fontWeight, FontWeight.w600);
        expect(label.style!.color, _colors().textSecondary);

        // Text starts 14 + 1 (hairline) in from the box's inline-start edge.
        final Rect boxRect = tester.getRect(_fieldBoxFinder());
        final Rect text = tester.getRect(find.byType(EditableText));
        if (dir == TextDirection.ltr) {
          expect(text.left - boxRect.left, 15);
        } else {
          // The editable's own 3 caret margin puts the words at 15.
          expect(boxRect.right - text.right, 12);
        }
      });
    }

    testWidgets('label hint draws the Optional note', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const DabblerTextField(
            fieldStyle: DabblerTextFieldStyle.boxed,
            label: 'Description',
            labelHint: 'Optional',
          ),
        ),
      );
      final Text hint = tester.widget<Text>(find.text('Optional'));
      expect(hint.style!.fontSize, 11);
      expect(hint.style!.fontWeight, FontWeight.w400);
      expect(hint.style!.color, _colors().textTertiary);
      final double gap =
          tester.getRect(find.text('Optional')).left -
          tester.getRect(find.text('Description')).right;
      expect(gap, DabblerSpacing.iconGap);
    });

    testWidgets('prefix icon is 18 and muted (4D price)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const DabblerTextField(
            fieldStyle: DabblerTextFieldStyle.boxed,
            label: 'Course price',
            prefixIcon: DabblerIcon('money'),
            initialValue: 'AED 400',
          ),
        ),
      );
      final Finder slot = find
          .ancestor(
            of: find.byType(DabblerIcon),
            matching: find.byType(SizedBox),
          )
          .first;
      expect(tester.getSize(slot), const Size(18, 18));
      final IconTheme theme = tester.widget<IconTheme>(
        find
            .ancestor(
              of: find.byType(DabblerIcon),
              matching: find.byType(IconTheme),
            )
            .first,
      );
      expect(theme.data.color, _colors().textTertiary);
    });

    testWidgets('multiline boxed starts at the 48 box and grows', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const DabblerTextField(
            fieldStyle: DabblerTextFieldStyle.boxed,
            variant: DabblerTextFieldVariant.multiline,
            label: 'Description',
          ),
        ),
      );
      expect(_fieldBox(tester).radius, DabblerRadius.md);
      expect(tester.getSize(_fieldBoxFinder()).height, 50);
      final TextField field = tester.widget<TextField>(find.byType(TextField));
      expect(field.minLines, 1);
      expect(field.maxLines, DabblerTextField.defaultRows);
    });

    testWidgets('boxed select draws no chevron (4C)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          DabblerTextField(
            fieldStyle: DabblerTextFieldStyle.boxed,
            variant: DabblerTextFieldVariant.select,
            label: 'Duration',
            prefixIcon: const DabblerIcon('timer'),
            value: '60 min',
            onPressed: () {},
          ),
        ),
      );
      expect(find.byType(DabblerIcon), findsOneWidget);
      expect(tester.getSize(_fieldBoxFinder()).height, 50);
      final Text value = tester.widget<Text>(find.text('60 min'));
      expect(value.style!.fontSize, DabblerType.smallTight.fontSize);
    });
  });

  group('timer glyph (4C duration)', () {
    test('resolves in both weights', () {
      for (final DabblerIconWeight w in DabblerIconWeight.values) {
        expect(
          DabblerIconRegistry.resolve('timer', weight: w).outcome,
          DabblerIconOutcome.resolved,
        );
      }
    });
  });

  group('DabblerProgressBarTone.errorStrong (2B)', () {
    test('fills with error.strong; error keeps base', () {
      final DabblerColors c = _colors();
      expect(
        DabblerProgressBar.fillFor(DabblerProgressBarTone.errorStrong, c),
        c.error.strong,
      );
      expect(
        DabblerProgressBar.fillFor(DabblerProgressBarTone.error, c),
        c.error.base,
      );
      expect(
        DabblerProgressBar.trackFor(DabblerProgressBarTone.errorStrong, c),
        c.bgTertiary,
      );
    });

    testWidgets('paints the strong red fill', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const DabblerProgressBar(
            value: 1,
            tone: DabblerProgressBarTone.errorStrong,
          ),
        ),
      );
      // The fill is a pill DecoratedBox (rounded end, KAN-1093 Q9).
      final List<Color> painted = <Color>[
        ...tester
            .widgetList<ColoredBox>(find.byType(ColoredBox))
            .map((ColoredBox b) => b.color),
        ...tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((DecoratedBox b) => b.decoration)
            .whereType<BoxDecoration>()
            .map((BoxDecoration d) => d.color)
            .whereType<Color>(),
      ];
      expect(painted, contains(_colors().error.strong));
      expect(painted, isNot(contains(_colors().error.base)));
    });
  });
}
