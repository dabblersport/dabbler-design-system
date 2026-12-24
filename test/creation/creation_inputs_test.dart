// KAN-1093: display input, session price row, price and name cards, text
// area, add chips.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_creation_host.dart';

BoxDecoration _box(WidgetTester t, Type of) =>
    t
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(of),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  group('DabblerDisplayInput', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('price: 68 box, 2px white border, 45% shade, AED before a '
          '42/50 amount in LTR, after it in RTL (${dir.name})', (
        WidgetTester t,
      ) async {
        final TextEditingController c = TextEditingController(text: '60');
        addTearDown(c.dispose);
        await t.pumpWidget(
          creationHost(
            DabblerDisplayInput(
              controller: c,
              prefix: 'AED',
              placeholder: '0',
              semanticLabel: 'Enter your price',
            ),
            direction: dir,
          ),
        );
        final Rect box = t.getRect(find.byType(DabblerDisplayInput));
        expect(box.height, 68);
        final BoxDecoration d = _box(t, DabblerDisplayInput);
        expect((d.border! as Border).top.width, 2);
        expect((d.border! as Border).top.color, DabblerPalette.paper);
        expect(
          d.color,
          DabblerProvisionalDark.artworkShade.withValues(alpha: 0.45),
        );
        expect(d.borderRadius, DabblerRadius.lgAll);
        final Rect aed = t.getRect(find.text('AED'));
        final Rect amount = t.getRect(find.byType(EditableText));
        // border-box: the 2px border, then the padding. LTR starts with the
        // currency ("AED 60|"); RTL with the amount ("60| درهم").
        expect(
          dir == TextDirection.ltr
              ? aed.left - box.left
              : box.right - amount.right,
          2 + 14,
        );
        final EditableText e = t.widget(find.byType(EditableText));
        expect(e.style.fontSize, dir == TextDirection.ltr ? 42 : 41.1);
        expect(e.style.height! * e.style.fontSize!, closeTo(50, 1e-6));
        expect(e.cursorWidth, 2);
        expect(e.cursorHeight, 34);
        expect(e.cursorColor, DabblerPalette.paper);
        expect(find.text('0'), findsNothing);
        // `gap:7px` between them: AED left of the amount in LTR, the
        // currency left of the amount in RTL too (it follows it, RTL).
        expect(amount.left - aed.right, 7);
        if (dir == TextDirection.rtl) {
          // The currency hugs the amount; the row's end stays empty.
          expect(aed.left - box.left, greaterThan(100));
        }
      });
    }

    testWidgets('empty: placeholder 0 at white 55% after the caret', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerDisplayInput(
            prefix: 'AED',
            placeholder: '0',
            semanticLabel: 'Enter your price',
          ),
        ),
      );
      final TextStyle s = textStyle(t, find.text('0'));
      expect(s.color, DabblerPalette.paper.withValues(alpha: 0.55));
      final Rect zero = t.getRect(find.text('0'));
      final Rect field = t.getRect(find.byType(EditableText));
      expect(zero.left - field.left, 2 + 7);
      await t.enterText(find.byType(EditableText), '75');
      await t.pump();
      expect(find.text('0'), findsNothing);
    });

    testWidgets('compact: 56, Full course label fills, 28/34, caret 22', (
      WidgetTester t,
    ) async {
      final TextEditingController c = TextEditingController(text: '400');
      addTearDown(c.dispose);
      await t.pumpWidget(
        creationHost(
          DabblerDisplayInput(
            controller: c,
            size: DabblerDisplayInputSize.priceCompact,
            leadingLabel: 'Full course',
            prefix: 'AED',
            semanticLabel: 'Full course',
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerDisplayInput)).height, 56);
      final EditableText e = t.widget(find.byType(EditableText));
      expect(e.style.fontSize, 28);
      expect(e.cursorHeight, 22);
      final Rect label = t.getRect(find.text('Full course'));
      final Rect aed = t.getRect(find.text('AED'));
      expect(label.left, lessThan(aed.left));
      final Rect box = t.getRect(find.byType(DabblerDisplayInput));
      expect(
        t.getRect(find.byType(EditableText)).right,
        lessThanOrEqualTo(box.right - 14),
      );
    });

    testWidgets('compact RTL: label, then the amount, then the currency '
        '(400 | درهم)', (WidgetTester t) async {
      final TextEditingController c = TextEditingController(text: '400');
      addTearDown(c.dispose);
      await t.pumpWidget(
        creationHost(
          DabblerDisplayInput(
            controller: c,
            size: DabblerDisplayInputSize.priceCompact,
            leadingLabel: 'الدورة كاملة',
            prefix: 'درهم',
            semanticLabel: 'الدورة كاملة',
          ),
          direction: TextDirection.rtl,
        ),
      );
      final Rect box = t.getRect(find.byType(DabblerDisplayInput));
      final Rect label = t.getRect(find.text('الدورة كاملة'));
      final Rect amount = t.getRect(find.byType(EditableText));
      final Rect aed = t.getRect(find.text('درهم'));
      expect(box.right - label.right, 2 + 14);
      expect(label.left, greaterThan(amount.right));
      expect(amount.left, greaterThan(aed.right));
      expect(amount.left - aed.right, 7);
      expect(aed.left - box.left, 2 + 14);
    });

    testWidgets('name: 58, 23/30, caret 24, edits report', (
      WidgetTester t,
    ) async {
      final List<String> got = <String>[];
      await t.pumpWidget(
        creationHost(
          DabblerDisplayInput(
            size: DabblerDisplayInputSize.name,
            semanticLabel: 'Name',
            onChanged: got.add,
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerDisplayInput)).height, 58);
      final EditableText e = t.widget(find.byType(EditableText));
      expect(e.style.fontSize, 23);
      expect(e.style.height! * 23, closeTo(30, 1e-6));
      expect(e.cursorHeight, 24);
      expect(e.keyboardType, TextInputType.text);
      await t.enterText(find.byType(EditableText), 'Padel class');
      expect(got.last, 'Padel class');
    });
  });

  group('DabblerSessionPriceRow', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('60 min, 1px white 30%, title over 12/16 helper, stepper '
          'at the end (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            const DabblerSessionPriceRow(
              title: 'One session',
              helper: DabblerSessionPriceHelper('AED 400 ÷ 8 sessions'),
              stepper: DabblerCountStepper(
                value: '50',
                decrementLabel: 'minus',
                incrementLabel: 'add',
              ),
            ),
            direction: dir,
          ),
        );
        final Rect row = t.getRect(find.byType(DabblerSessionPriceRow));
        expect(row.height, greaterThanOrEqualTo(60));
        final BoxDecoration d = _box(t, DabblerSessionPriceRow);
        expect((d.border! as Border).top.width, 1);
        expect(
          (d.border! as Border).top.color,
          DabblerPalette.paper.withValues(alpha: 0.3),
        );
        final TextStyle helper = textStyle(
          t,
          find.text('AED 400 ÷ 8 sessions'),
        );
        expect(helper.height! * helper.fontSize!, closeTo(16, 1e-6));
        final Rect title = t.getRect(find.text('One session'));
        expect(
          dir == TextDirection.ltr
              ? title.left - row.left
              : row.right - title.right,
          1 + 14,
        );
        final Rect plus = t.getRect(find.bySemanticsLabel('add'));
        expect(
          dir == TextDirection.ltr
              ? row.right - plus.right
              : plus.left - row.left,
          1 + 7,
        );
      });
    }

    testWidgets('changed: "Was AED 50." then a bold underlined Reset', (
      WidgetTester t,
    ) async {
      int resets = 0;
      await t.pumpWidget(
        creationHost(
          DabblerSessionPriceRow(
            title: 'One session',
            helper: DabblerSessionPriceHelper.changed(
              'Was AED 50.',
              resetLabel: 'Reset',
              onReset: () => resets++,
            ),
            stepper: const DabblerCountStepper(
              value: '60',
              decrementLabel: 'minus',
              incrementLabel: 'add',
            ),
          ),
        ),
      );
      final TextStyle r = textStyle(t, find.text('Reset'));
      expect(r.fontWeight, FontWeight.w700);
      expect(r.decoration, TextDecoration.underline);
      await t.tap(find.text('Reset'));
      expect(resets, 1);
    });
  });

  group('DabblerPriceEntryCard and DabblerNameEntryCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('class price: 240, label gap 6, note 8 under (${dir.name})', (
        WidgetTester t,
      ) async {
        await t.pumpWidget(
          creationHost(
            const DabblerPriceEntryCard(
              background: DabblerPalette.socialP700,
              label: 'Enter your price',
              note: 'Paid at the venue',
              fields: <Widget>[
                DabblerDisplayInput(
                  prefix: 'AED',
                  placeholder: '0',
                  semanticLabel: 'Enter your price',
                ),
              ],
            ),
            direction: dir,
          ),
        );
        final Rect card = t.getRect(find.byType(DabblerPriceEntryCard));
        expect(card.height, 240);
        final Rect label = t.getRect(find.text('Enter your price'));
        final Rect field = t.getRect(find.byType(DabblerDisplayInput));
        final Rect note = t.getRect(find.text('Paid at the venue'));
        expect(field.top - label.bottom, 6);
        expect(note.top - field.bottom, 8);
        expect(note.bottom, card.bottom - 16);
        expect(field.width, 353 - 40);
      });
    }

    testWidgets('course price: 232, fields 8 apart', (WidgetTester t) async {
      await t.pumpWidget(
        creationHost(
          const DabblerPriceEntryCard(
            height: DabblerArtworkHeroCard.priceCourseHeight,
            background: DabblerPalette.activeP600,
            fields: <Widget>[
              DabblerDisplayInput(
                size: DabblerDisplayInputSize.priceCompact,
                leadingLabel: 'Full course',
                prefix: 'AED',
                semanticLabel: 'Full course',
              ),
              DabblerSessionPriceRow(
                title: 'One session',
                helper: DabblerSessionPriceHelper('From the course price'),
                stepper: DabblerCountStepper(
                  value: '0',
                  decrementLabel: 'minus',
                  incrementLabel: 'add',
                  dimmed: true,
                ),
              ),
            ],
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerPriceEntryCard)).height, 232);
      final Rect a = t.getRect(find.byType(DabblerDisplayInput));
      final Rect b = t.getRect(find.byType(DabblerSessionPriceRow));
      expect(b.top - a.bottom, 8);
    });

    testWidgets('name card: 226 with Name over the field', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerNameEntryCard(
            background: DabblerPalette.socialP700,
            label: 'Name',
            field: DabblerDisplayInput(
              size: DabblerDisplayInputSize.name,
              semanticLabel: 'Name field',
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerNameEntryCard)).height, 226);
      final Rect label = t.getRect(find.text('Name'));
      final Rect field = t.getRect(find.byType(DabblerDisplayInput));
      expect(field.top - label.bottom, 6);
    });
  });

  group('DabblerCreationTextArea and DabblerAddChip', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets(
        'text area: card, xl, 14/16 padding, 15/22 ink (${dir.name})',
        (WidgetTester t) async {
          final TextEditingController c = TextEditingController(
            text: 'One 60-minute padel class.',
          );
          addTearDown(c.dispose);
          await t.pumpWidget(
            creationHost(
              DabblerCreationTextArea(
                controller: c,
                semanticLabel: 'Description',
              ),
              direction: dir,
            ),
          );
          final BoxDecoration d = _box(t, DabblerCreationTextArea);
          expect(d.color, darkActive().surfaceCard);
          expect(d.borderRadius, DabblerRadius.xlAll);
          final EditableText e = t.widget(find.byType(EditableText));
          expect(e.style.color, darkActive().textPrimary);
          expect(
            e.style.height! * e.style.fontSize!,
            closeTo(dir == TextDirection.ltr ? 22 : 24, 1e-6),
          );
          expect(e.maxLines, isNull);
          final Rect box = t.getRect(find.byType(DabblerCreationTextArea));
          final Rect text = t.getRect(find.byType(EditableText));
          expect(text.top - box.top, 1 + 14);
          expect(text.left - box.left, 1 + 16);
        },
      );
    }

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('add chip: 44 pill, + 16 then label, gap 5 (${dir.name})', (
        WidgetTester t,
      ) async {
        int taps = 0;
        await t.pumpWidget(
          creationHost(
            Wrap(
              spacing: DabblerAddChip.spacing,
              children: <Widget>[
                DabblerAddChip(label: 'Ages', onTap: () => taps++),
                const DabblerAddChip(label: 'Coach bio'),
              ],
            ),
            direction: dir,
          ),
        );
        final Rect chip = t.getRect(find.byType(DabblerAddChip).first);
        expect(chip.height, 44);
        final BoxDecoration d =
            t
                    .widget<Container>(
                      find.descendant(
                        of: find.byType(DabblerAddChip).first,
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration;
        expect(d.borderRadius, DabblerRadius.pillAll);
        expect(d.color, darkActive().surfaceCard);
        final Rect plus = t.getRect(find.byType(DabblerIcon).first);
        expect(plus.size, const Size(16, 16));
        final Rect label = t.getRect(find.text('Ages'));
        expect(
          dir == TextDirection.ltr
              ? label.left - plus.right
              : plus.left - label.right,
          5,
        );
        expect(
          dir == TextDirection.ltr
              ? plus.left - chip.left
              : chip.right - plus.right,
          1 + 14,
        );
        await t.tap(find.text('Ages'));
        expect(taps, 1);
      });
    }
  });
}
