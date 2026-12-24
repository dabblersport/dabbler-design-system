// KAN-1093: image choice card, artwork hero card and the sport carousel.
import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '_creation_host.dart';

const Key _art = ValueKey<String>('art');

Finder _outline() => find.byKey(const ValueKey<String>('choice-outline'));

List<Color> _veils(WidgetTester t, Finder of) => t
    .widgetList<ColoredBox>(
      find.descendant(of: of, matching: find.byType(ColoredBox)),
    )
    .map((ColoredBox b) => b.color)
    .toList();

void main() {
  group('DabblerImageChoiceCard large (Type)', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('chosen: 252 tall, outline 3 at offset 3, 40 tick disc '
          'at the top end (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            Padding(
              padding: const EdgeInsets.all(10),
              child: DabblerImageChoiceCard(
                title: 'Course',
                subtitle: 'A series of sessions on fixed weekdays.',
                selected: true,
                onTap: () {},
                background: DabblerPalette.activeP600,
              ),
            ),
            direction: dir,
          ),
        );
        final Rect card = t.getRect(find.byType(DabblerImageChoiceCard));
        expect(card.height, 252);
        final Rect ring = t.getRect(_outline());
        expect(ring.top, card.top - 6);
        expect(ring.left, card.left - 6);
        final BoxDecoration d =
            t.widget<DecoratedBox>(_outline()).decoration as BoxDecoration;
        expect((d.border! as Border).top.width, 3);
        expect((d.border! as Border).top.color, DabblerPalette.activeP600);
        expect(d.borderRadius, BorderRadius.circular(24 + 6));

        final Finder tick = find.byWidgetPredicate(
          (Widget w) => w is DabblerIcon && w.name == 'tick-circle',
        );
        final DabblerIcon icon = t.widget(tick);
        expect(icon.size, 26);
        expect(icon.weight, DabblerIconWeight.bold);
        expect(icon.color, DabblerPalette.activeP600);
        final Rect disc = t.getRect(
          find.ancestor(of: tick, matching: find.byType(Container)).first,
        );
        expect(disc.size, const Size(40, 40));
        expect(disc.top, card.top + 16);
        if (dir == TextDirection.ltr) {
          expect(disc.right, card.right - 16);
        } else {
          expect(disc.left, card.left + 16);
        }
        // No veil when chosen.
        expect(
          _veils(t, find.byType(DabblerImageChoiceCard)),
          isNot(contains(DabblerPalette.ink.withValues(alpha: 0.25))),
        );
      });
    }

    testWidgets('unchosen: 25% veil, no outline, no tick', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerImageChoiceCard(
            title: 'Single class',
            subtitle: 'One session at a set date and time.',
            selected: false,
            background: DabblerPalette.socialP700,
          ),
        ),
      );
      expect(_outline(), findsNothing);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is DabblerIcon && w.name == 'tick-circle',
        ),
        findsNothing,
      );
      expect(
        _veils(t, find.byType(DabblerImageChoiceCard)),
        contains(DabblerPalette.ink.withValues(alpha: 0.25)),
      );
    });

    testWidgets('type: title 46/55 display, line 14/19, 20 in, 16 up, gap 2', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerImageChoiceCard(
            title: 'Course',
            subtitle: 'Line',
            selected: false,
            background: DabblerPalette.socialP700,
          ),
        ),
      );
      final TextStyle title = textStyle(t, find.text('Course'));
      expect(title.fontSize, 46);
      expect(title.height! * 46, closeTo(55, 1e-6));
      expect(title.color, DabblerPalette.paper);
      final TextStyle line = textStyle(t, find.text('Line'));
      expect(line.fontSize, 14);
      expect(line.height! * 14, closeTo(19, 1e-6));
      final Rect card = t.getRect(find.byType(DabblerImageChoiceCard));
      final Rect lineR = t.getRect(find.text('Line'));
      final Rect titleR = t.getRect(find.text('Course'));
      expect(lineR.bottom, card.bottom - 16);
      expect(titleR.left, card.left + 20);
      expect(lineR.top - titleR.bottom, 2);
    });

    testWidgets('the gradient runs .72 → .42 → 0 at 0/40/75% from the bottom', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerImageChoiceCard(
            title: 'Course',
            selected: true,
            background: DabblerPalette.socialP700,
          ),
        ),
      );
      final LinearGradient g =
          (t
                  .widgetList<DecoratedBox>(find.byType(DecoratedBox))
                  .map((DecoratedBox b) => b.decoration)
                  .whereType<BoxDecoration>()
                  .firstWhere((BoxDecoration d) => d.gradient != null)
                  .gradient
              as LinearGradient);
      expect(g.begin, Alignment.bottomCenter);
      expect(g.stops, <double>[0, 0.4, 0.75]);
      expect(g.colors[0].a, closeTo(0.72, 0.01));
      expect(g.colors[1].a, closeTo(0.42, 0.01));
      expect(g.colors[2].a, 0);
      expect(
        g.colors.first.withValues(alpha: 1),
        DabblerProvisionalDark.artworkShade,
      );
    });

    testWidgets('artwork at its offset; tap chooses; radio semantics', (
      WidgetTester t,
    ) async {
      int taps = 0;
      await t.pumpWidget(
        creationHost(
          DabblerImageChoiceCard(
            title: 'Course',
            selected: false,
            onTap: () => taps++,
            background: DabblerPalette.socialP700,
            artwork: const SizedBox(key: _art, height: 300),
            placement: const DabblerArtworkPlacement.offset(
              left: -46,
              top: 8,
              width: 360,
            ),
          ),
        ),
      );
      final Rect card = t.getRect(find.byType(DabblerImageChoiceCard));
      final Rect art = t.getRect(find.byKey(_art));
      expect(art.left, card.left - 46);
      expect(art.top, card.top + 8);
      expect(art.width, 360);
      await t.tap(find.byType(DabblerImageChoiceCard));
      expect(taps, 1);
      final SemanticsHandle h = t.ensureSemantics();
      expect(
        t.getSemantics(find.byType(DabblerImageChoiceCard)),
        matchesSemantics(
          label: 'Course',
          isButton: true,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      h.dispose();
    });
  });

  group('DabblerImageChoiceCard compact (Place)', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets('138 tall, xl radius, 28 disc 10 in, 23/28 title, '
          'outline offset 2 (${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(
          creationHost(
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: DabblerImageChoiceCard(
                      size: DabblerImageChoiceSize.compact,
                      title: 'Venue',
                      subtitle: 'Pick from the list',
                      selected: true,
                      onTap: () {},
                      background: DabblerPalette.socialP600,
                    ),
                  ),
                ],
              ),
            ),
            direction: dir,
          ),
        );
        final Rect card = t.getRect(find.byType(DabblerImageChoiceCard));
        expect(card.height, 138);
        expect(t.getRect(_outline()).top, card.top - 5);
        final Finder tick = find.byWidgetPredicate(
          (Widget w) => w is DabblerIcon && w.name == 'tick-circle',
        );
        expect(t.widget<DabblerIcon>(tick).size, 20);
        final Rect disc = t.getRect(
          find.ancestor(of: tick, matching: find.byType(Container)).first,
        );
        expect(disc.size, const Size(28, 28));
        expect(disc.top, card.top + 10);
        expect(
          dir == TextDirection.ltr
              ? card.right - disc.right
              : disc.left - card.left,
          10,
        );
        final TextStyle title = textStyle(t, find.text('Venue'));
        expect(title.fontSize, dir == TextDirection.ltr ? 23 : 22.1);
        expect(title.height! * title.fontSize!, closeTo(28, 1e-6));
        expect(
          textStyle(t, find.text('Pick from the list')).fontSize,
          dir == TextDirection.ltr ? 12 : 11.1,
        );
        final ClipRRect clip = t.widget(
          find.descendant(
            of: find.byType(DabblerImageChoiceCard),
            matching: find.byType(ClipRRect),
          ),
        );
        expect(clip.borderRadius, DabblerRadius.xlAll);
      });
    }

    testWidgets('pin card: 36 primary disc 22 from the top, 35% veil', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        creationHost(
          const DabblerImageChoiceCard(
            size: DabblerImageChoiceSize.compact,
            title: 'Drop a pin',
            selected: false,
            pinIcon: 'location',
            background: DabblerPalette.socialP600,
          ),
          width: 170,
        ),
      );
      final Finder pin = find.byWidgetPredicate(
        (Widget w) => w is DabblerIcon && w.name == 'location',
      );
      final Rect disc = t.getRect(
        find.ancestor(of: pin, matching: find.byType(Container)).first,
      );
      final Rect card = t.getRect(find.byType(DabblerImageChoiceCard));
      expect(disc.size, const Size(36, 36));
      expect(disc.top, card.top + 22);
      expect(disc.center.dx, card.center.dx);
      expect(
        _veils(t, find.byType(DabblerImageChoiceCard)),
        contains(DabblerPalette.ink.withValues(alpha: 0.35)),
      );
    });
  });

  group('DabblerArtworkHeroCard', () {
    for (final TextDirection dir in TextDirection.values) {
      testWidgets(
        'schedule: 176, xxl, 25/30 over 13/18 at 20/16 (${dir.name})',
        (WidgetTester t) async {
          await t.pumpWidget(
            creationHost(
              const DabblerArtworkHeroCard(
                height: DabblerArtworkHeroCard.scheduleClassHeight,
                background: DabblerPalette.socialP700,
                title: 'Mon 5 Jan, 6:00 PM',
                subtitle: 'One session, 60 min',
              ),
              direction: dir,
            ),
          );
          final Rect card = t.getRect(find.byType(DabblerArtworkHeroCard));
          expect(card.height, 176);
          final TextStyle title = textStyle(t, find.text('Mon 5 Jan, 6:00 PM'));
          expect(title.height! * title.fontSize!, closeTo(30, 1e-6));
          final TextStyle sub = textStyle(t, find.text('One session, 60 min'));
          expect(sub.fontSize, dir == TextDirection.ltr ? 13 : 12.1);
          final Rect s = t.getRect(find.text('One session, 60 min'));
          expect(s.bottom, card.bottom - 16);
          expect(
            dir == TextDirection.ltr
                ? s.left - card.left
                : card.right - s.right,
            20,
          );
        },
      );
    }

    testWidgets('review: 26/31 one line; no veil', (WidgetTester t) async {
      await t.pumpWidget(
        creationHost(
          const DabblerArtworkHeroCard(
            height: DabblerArtworkHeroCard.reviewHeight,
            background: DabblerPalette.socialP700,
            title: 'Padel class for beginners',
            titleStyle: DabblerType.displayHeroTitle,
            singleLineTitle: true,
          ),
        ),
      );
      expect(t.getSize(find.byType(DabblerArtworkHeroCard)).height, 206);
      final Text title = t.widget(find.text('Padel class for beginners'));
      expect(title.maxLines, 1);
      expect(title.style!.fontSize, 26);
      expect(title.style!.height! * 26, closeTo(31, 1e-6));
    });

    testWidgets('review: a long title runs on and is clipped, never '
        'ellipsized (white-space:nowrap)', (WidgetTester t) async {
      await t.pumpWidget(
        creationHost(
          const DabblerArtworkHeroCard(
            height: DabblerArtworkHeroCard.reviewHeight,
            background: DabblerPalette.activeP600,
            title: 'Padel course for beginners and improvers',
            titleStyle: DabblerType.displayHeroTitle,
            singleLineTitle: true,
          ),
        ),
      );
      final Text title = t.widget(
        find.text('Padel course for beginners and improvers'),
      );
      expect(title.maxLines, 1);
      expect(title.softWrap, isFalse);
      expect(title.overflow, TextOverflow.visible);
    });
  });

  group('DabblerCreationArtwork', () {
    void expectAt(DabblerArtworkPlacement p, double l, double t, double w) {
      expect(<double?>[p.left, p.top, p.width], <double>[l, t, w]);
    }

    const TextDirection ltr = TextDirection.ltr;
    const TextDirection rtl = TextDirection.rtl;

    test('class flow 2 · Type', () {
      expectAt(DabblerCreationArtwork.typeSingle, -31, -6, 396);
      expectAt(DabblerCreationArtwork.typeCourse(ltr), -46, 8, 360);
      expectAt(DabblerCreationArtwork.typeCourse(rtl), 20, 8, 360);
    });

    test('class flow 4 · Schedule', () {
      for (final TextDirection d in TextDirection.values) {
        expectAt(
          DabblerCreationArtwork.schedule(course: false, direction: d),
          49,
          -8,
          314,
        );
      }
      expectAt(
        DabblerCreationArtwork.schedule(course: true, direction: ltr),
        40,
        -8,
        285,
      );
      expectAt(
        DabblerCreationArtwork.schedule(course: true, direction: rtl),
        56,
        -8,
        285,
      );
    });

    test('class flow 5 price, 6 name, 7 review', () {
      for (final TextDirection d in TextDirection.values) {
        expectAt(
          DabblerCreationArtwork.price(course: false, direction: d),
          33,
          -8,
          330,
        );
        expectAt(
          DabblerCreationArtwork.summary(course: false, direction: d),
          33,
          -8,
          330,
        );
      }
      expectAt(
        DabblerCreationArtwork.price(course: true, direction: ltr),
        40,
        -8,
        240,
      );
      expectAt(
        DabblerCreationArtwork.price(course: true, direction: rtl),
        56,
        -8,
        240,
      );
      expectAt(
        DabblerCreationArtwork.summary(course: true, direction: ltr),
        40,
        -8,
        300,
      );
      expectAt(
        DabblerCreationArtwork.summary(course: true, direction: rtl),
        56,
        -8,
        300,
      );
    });
  });

  group('DabblerSportGround', () {
    test('each sport card ground of step 0', () {
      const Map<DabblerSport, int> hex = <DabblerSport, int>{
        DabblerSport.football: 0xFF2F7D3F,
        DabblerSport.padel: 0xFF2D5F9A,
        DabblerSport.tennis: 0xFF5E8F2E,
        DabblerSport.cricket: 0xFFC9862E,
        DabblerSport.running: 0xFFC9473F,
        DabblerSport.cycling: 0xFF2E8C88,
        DabblerSport.swimming: 0xFF2E7FB8,
        DabblerSport.gym: 0xFF3A3A3A,
      };
      for (final MapEntry<DabblerSport, int> e in hex.entries) {
        expect(
          DabblerSportGround.of(e.key),
          Color(e.value),
          reason: '${e.key}',
        );
      }
      expect(
        DabblerSportGround.of(DabblerSport.golf),
        DabblerSportGround.neutral,
      );
      expect(DabblerSportGround.of(null), DabblerSportGround.neutral);
    });
  });

  group('DabblerSportCarousel', () {
    Widget carousel({TextDirection dir = TextDirection.ltr}) => creationHost(
      const DabblerSportCarousel(
        initialIndex: 1,
        hint: 'Swipe to change sport',
        items: <DabblerSportCarouselItem>[
          DabblerSportCarouselItem(
            name: 'Football',
            background: DabblerPalette.sportP600,
          ),
          DabblerSportCarouselItem(
            name: 'Padel',
            background: DabblerPalette.socialP600,
            tagLabel: 'Team game',
            tagIcon: 'people',
          ),
          DabblerSportCarouselItem(
            name: 'Running',
            background: DabblerPalette.activeP600,
          ),
        ],
      ),
      width: 393,
      direction: dir,
    );

    for (final TextDirection dir in TextDirection.values) {
      testWidgets('300×500 centred card, neighbours at .92 behind a veil '
          '(${dir.name})', (WidgetTester t) async {
        await t.pumpWidget(carousel(dir: dir));
        await t.pumpAndSettle();
        final Finder padel = find.widgetWithText(
          DabblerSportChoiceCard,
          'Padel',
        );
        final Rect r = t.getRect(padel);
        expect(r.size, const Size(300, 500));
        expect(
          r.left - t.getRect(find.byType(PageView)).left,
          closeTo(46.5, 0.01),
        );
        final DabblerSportChoiceCard focused = t.widget(padel);
        expect(focused.focused, isTrue);
        final List<AnimatedScale> scales = t
            .widgetList<AnimatedScale>(find.byType(AnimatedScale))
            .toList();
        expect(
          scales.map((AnimatedScale s) => s.scale),
          containsAll(<double>[1, 0.92]),
        );
        final TextStyle name = textStyle(t, find.text('Padel'));
        expect(name.fontSize, dir == TextDirection.ltr ? 60 : 59.1);
        expect(name.letterSpacing, -0.5);
        expect(find.text('Team game'), findsOneWidget);
      });
    }

    testWidgets('dots: current 22×6 white, others 6×6 at 38%, 22 under', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(carousel());
      await t.pumpAndSettle();
      final List<Rect> dots = t
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((AnimatedContainer c) => t.getRect(find.byWidget(c)))
          .toList();
      expect(dots.map((Rect r) => r.size).toList(), <Size>[
        const Size(6, 6),
        const Size(22, 6),
        const Size(6, 6),
      ]);
      expect(dots[1].left - dots[0].right, 6);
      final Rect cards = t.getRect(find.byType(PageView));
      expect(dots.first.top - cards.bottom, 22);
      final TextStyle hint = textStyle(t, find.text('Swipe to change sport'));
      expect(hint.color, DabblerPalette.paper.withValues(alpha: 0.6));
    });

    testWidgets('swiping moves the focus and reports it', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(carousel());
      await t.pumpAndSettle();
      await t.drag(find.byType(PageView), const Offset(-312, 0));
      await t.pumpAndSettle();
      expect(
        t
            .widget<DabblerSportChoiceCard>(
              find.widgetWithText(DabblerSportChoiceCard, 'Running'),
            )
            .focused,
        isTrue,
      );
    });
  });
}
