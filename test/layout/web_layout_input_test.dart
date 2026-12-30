/// Web layout 1's quality fixes (KAN-1128): the wheel, the keyboard, the
/// navigation's semantics and ink, whole tips, faded rails and level cards.
library;

import 'dart:math' as math;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:dabbler_design_system/src/controls/edge_fade.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);
const Size _medium = Size(768, 1024);
const Size _wide = Size(1440, 900);

Future<void> _pump(
  WidgetTester t,
  Size size,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  DabblerTheme theme = DabblerTheme.main,
  Brightness brightness = Brightness.light,
}) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        extensions: <ThemeExtension<dynamic>>[
          DabblerColors.resolve(theme: theme, brightness: brightness),
        ],
      ),
      home: Directionality(
        textDirection: direction,
        child: Material(child: child),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Widget _framed(Widget page) => Builder(
  builder: (BuildContext context) => DabblerAppFrame(
    navigation: DabblerSideNavigation(
      extended: DabblerWindowSize.of(context).isWide,
      items: DabblerNavigationBottomBar.defaultItems,
      active: 'home',
      onSelect: (_) {},
    ),
    child: page,
  ),
);

ListView _list(ScrollController c, {int rows = 60}) => ListView(
  controller: c,
  children: <Widget>[
    for (int i = 0; i < rows; i++) SizedBox(height: 50, child: Text('row $i')),
  ],
);

Future<void> _wheel(WidgetTester t, Offset at, double by) async {
  final TestPointer mouse = TestPointer(1, PointerDeviceKind.mouse);
  mouse.hover(at);
  await t.sendEventToBinding(mouse.scroll(Offset(0, by)));
  await t.pumpAndSettle();
}

double _contrast(Color a, Color b) {
  final double x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  group('the wheel', () {
    late ScrollController main;
    late ScrollController side;
    setUp(() {
      main = ScrollController();
      side = ScrollController();
    });
    tearDown(() {
      main.dispose();
      side.dispose();
    });

    Widget feed({int sideRows = 60}) => DabblerPageLayout(
      type: DabblerPageType.feed,
      topBar: const SizedBox(height: 60),
      side: _list(side, rows: sideRows),
      child: _list(main),
    );

    testWidgets('scrolls the main list from the margins and the header, once', (
      WidgetTester t,
    ) async {
      await _pump(t, _wide, _framed(feed()));
      double at = 0;
      final Rect column = t.getRect(find.byWidget(_mainList(t, main)));
      for (final Offset p in <Offset>[
        const Offset(260, 500),
        Offset(column.right + 10, 500),
        const Offset(1430, 500),
        const Offset(800, 30),
        column.center,
      ]) {
        await _wheel(t, p, 100);
        expect(main.offset, at += 100, reason: '$p');
      }
      expect(side.offset, 0);
      await _wheel(t, const Offset(260, 500), -10000);
      expect(main.offset, 0);
    });

    testWidgets('a pane scrolls itself, and stops at its end', (
      WidgetTester t,
    ) async {
      await _pump(t, _wide, _framed(feed()));
      final Offset pane = t.getCenter(find.byWidget(_mainList(t, side)));
      await _wheel(t, pane, 100);
      expect((main.offset, side.offset), (0, 100));
      side.jumpTo(side.position.maxScrollExtent);
      await _wheel(t, pane, 100);
      expect(main.offset, 0);
    });

    testWidgets('a pane with nothing to scroll gives the wheel to the page', (
      WidgetTester t,
    ) async {
      await _pump(t, _wide, _framed(feed(sideRows: 2)));
      await _wheel(t, t.getCenter(find.byWidget(_mainList(t, side))), 100);
      expect(main.offset, 100);
    });

    testWidgets('a page with no layout of its own answers too', (
      WidgetTester t,
    ) async {
      await _pump(
        t,
        _wide,
        _framed(Center(child: SizedBox(width: 500, child: _list(main)))),
      );
      await _wheel(t, const Offset(300, 500), 100);
      expect(main.offset, 100);
      // Over the navigation too (KAN-1127).
      await _wheel(t, const Offset(100, 700), 100);
      expect(main.offset, 200);
    });

    testWidgets('not a hidden page, not under a dialog, not on a phone', (
      WidgetTester t,
    ) async {
      Widget page() => Center(child: SizedBox(width: 300, child: _list(main)));
      await _pump(t, _wide, _framed(Offstage(child: page())));
      await _wheel(t, const Offset(300, 500), 100);
      expect(main.offset, 0);

      final GlobalKey<NavigatorState> nav = GlobalKey<NavigatorState>();
      await _pump(
        t,
        _wide,
        _framed(
          Navigator(
            key: nav,
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => page()),
          ),
        ),
      );
      showDialog<void>(
        context: nav.currentContext!,
        useRootNavigator: false,
        builder: (_) => const SizedBox.shrink(),
      );
      await t.pumpAndSettle();
      await _wheel(t, const Offset(300, 500), 100);
      expect(main.offset, 0);

      await _pump(t, _phone, _framed(page()));
      await _wheel(t, const Offset(10, 500), 100);
      expect(main.offset, 0);
    });
  });

  group('the navigation', () {
    testWidgets('keeps its semantics beside a route', (WidgetTester t) async {
      final SemanticsHandle handle = t.ensureSemantics();
      await _pump(
        t,
        _wide,
        _framed(
          Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const Text('page')),
          ),
        ),
      );
      expect(find.semantics.byLabel('Games'), findsOne);
      expect(find.semantics.byLabel('page'), findsOne);
      handle.dispose();
    });

    testWidgets('has the first Tab of an opened page, and only that one', (
      WidgetTester t,
    ) async {
      final FocusNode inPage = FocusNode();
      addTearDown(inPage.dispose);
      await _pump(
        t,
        _wide,
        _framed(
          TextButton(
            focusNode: inPage,
            onPressed: () {},
            child: const Text('x'),
          ),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<DabblerSideNavigation>(),
        isNotNull,
      );
      expect(inPage.hasFocus, isFalse);
      // From the page, Tab goes on as before.
      inPage.requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(FocusManager.instance.primaryFocus, isNot(isA<FocusScopeNode>()));
    });

    testWidgets('opens with Enter in a browser too', (WidgetTester t) async {
      final List<String> got = <String>[];
      await _pump(
        t,
        _wide,
        Row(
          children: <Widget>[
            DabblerSideNavigation(
              extended: true,
              items: DabblerNavigationBottomBar.defaultItems,
              active: 'home',
              onSelect: got.add,
            ),
          ],
        ),
      );
      // A browser's Enter is this intent, not the ActivateIntent of the apps.
      Actions.maybeInvoke(
        t.element(find.text('Games')),
        const ButtonActivateIntent(),
      );
      expect(got, <String>['games']);
    });

    for (final Brightness b in Brightness.values) {
      for (final DabblerTheme theme in <DabblerTheme>[
        DabblerTheme.main,
        DabblerTheme.social,
        DabblerTheme.sport,
        DabblerTheme.active,
      ]) {
        testWidgets('names at 4.5:1 and a ring at 3:1 (${theme.name}, '
            '${b.name})', (WidgetTester t) async {
          await _pump(
            t,
            _wide,
            _framed(const SizedBox.expand()),
            theme: theme,
            brightness: b,
          );
          final DabblerColors c = DabblerColors.resolve(
            theme: theme,
            brightness: b,
          );
          final Color ink = t
              .renderObject<RenderParagraph>(
                find
                    .descendant(
                      of: find.byKey(DabblerSideNavigation.itemKeyFor('games')),
                      matching: find.byType(RichText),
                    )
                    .last,
              )
              .text
              .style!
              .color!;
          expect(_contrast(ink, c.brandPrimary), greaterThanOrEqualTo(4.5));
          final Iterable<Color?> rings = t
              .widgetList<DabblerFocusRing>(
                find.descendant(
                  of: find.byKey(DabblerSideNavigation.itemKeyFor('games')),
                  matching: find.byType(DabblerFocusRing),
                  matchRoot: true,
                ),
              )
              .map((DabblerFocusRing r) => r.color);
          expect(rings, isNotEmpty);
          for (final Color? ring in rings) {
            expect(_contrast(ring!, c.brandPrimary), greaterThanOrEqualTo(3));
          }
        });
      }
    }

    testWidgets('Esc closes the bottom bar\'s create menu', (
      WidgetTester t,
    ) async {
      final List<bool> said = <bool>[];
      bool open = false;
      await _pump(
        t,
        _phone,
        StatefulBuilder(
          builder: (BuildContext context, StateSetter set) => Align(
            alignment: Alignment.bottomCenter,
            child: DabblerNavigationBottomBar(
              active: 'home',
              menuOpen: open,
              onAction: (bool o) {
                said.add(o);
                set(() => open = o);
              },
            ),
          ),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(said, isEmpty);
      await t.tap(find.bySemanticsLabel('Create'));
      await t.pumpAndSettle();
      expect(find.byType(DabblerNavigationCreateMenu), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(said, <bool>[true, false]);
      expect(find.byType(DabblerNavigationCreateMenu), findsNothing);
    });
  });

  group('tips', () {
    final List<DabblerTip> tips = <DabblerTip>[
      for (int i = 0; i < 4; i++)
        DabblerTip(icon: 'book', title: 'Tip $i', text: 'Words of tip $i.'),
    ];
    Widget rail(double width) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: DabblerTipRail(tips: tips),
      ),
    );
    final Finder forward = find.byKey(DabblerRailArrows.forwardKey);
    final Finder back = find.byKey(DabblerRailArrows.backKey);
    int dot(WidgetTester t) =>
        t.widget<DabblerPageDots>(find.byType(DabblerPageDots)).index;

    for (final TextDirection d in TextDirection.values) {
      for (final (double width, int shown) in <(double, int)>[
        (300, 1),
        (480, 1),
        (688, 2),
      ]) {
        testWidgets(
          'whole cards, clear arrows, true dots ($width, ${d.name})',
          (WidgetTester t) async {
            await _pump(t, _wide, rail(width), direction: d);
            final Rect row = t.getRect(find.byType(DabblerTipRail)).deflate(18);
            void check(int first) {
              for (int i = 0; i < tips.length; i++) {
                final Rect c = t.getRect(
                  find.ancestor(
                    of: find.text('Tip $i'),
                    matching: find.byType(DabblerCard),
                  ),
                );
                final bool whole = i >= first && i < first + shown;
                expect(
                  c.left >= row.left - 0.5 && c.right <= row.right + 0.5,
                  whole,
                  reason: 'card $i from $first',
                );
                if (!whole) continue;
                for (final Finder arrow in <Finder>[back, forward]) {
                  if (arrow.evaluate().isNotEmpty) {
                    expect(t.getRect(arrow).overlaps(c), isFalse);
                  }
                }
              }
            }

            check(0);
            expect(dot(t), 0);
            expect(back, findsNothing);
            await t.tap(forward);
            await t.pumpAndSettle();
            check(shown);
            expect(dot(t), shown == 1 ? 1 : 3);
            while (forward.evaluate().isNotEmpty) {
              await t.tap(forward);
              await t.pumpAndSettle();
            }
            check(tips.length - shown);
            expect(dot(t), 3);
            await t.tap(back);
            await t.pumpAndSettle();
            check(tips.length - shown * 2);
          },
        );
      }
    }

    testWidgets('a resize keeps the card in view', (WidgetTester t) async {
      await _pump(t, _wide, rail(480));
      await t.tap(forward);
      await t.pumpAndSettle();
      await _pump(t, _wide, rail(420));
      expect(dot(t), 1);
      expect(find.text('Tip 1').hitTestable(), findsOneWidget);
      await _pump(t, _phone, rail(390));
      expect(dot(t), 1);
      expect(t.getSize(find.byType(DabblerCard).first).width, 292);
      expect(forward, findsNothing);
    });
  });

  testWidgets('a rail fades out under its arrow, and only there', (
    WidgetTester t,
  ) async {
    Widget row() => const Column(
      children: <Widget>[
        DabblerRailArrows(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: 3000, height: 50),
          ),
        ),
      ],
    );
    (bool, bool) ends() {
      final DabblerEdgeFade f = t.widget(find.byType(DabblerEdgeFade));
      return (f.start, f.end);
    }

    await _pump(t, _phone, row());
    expect(ends(), (false, false));
    await _pump(t, _medium, row());
    expect(ends(), (false, true));
    await t.tap(find.byKey(DabblerRailArrows.forwardKey));
    await t.pumpAndSettle();
    expect(ends(), (true, true));
    final DabblerEdgeFade f = t.widget(find.byType(DabblerEdgeFade));
    final Rect arrow = t.getRect(find.byKey(DabblerRailArrows.backKey));
    expect(f.clear, greaterThanOrEqualTo(arrow.right));
  });

  group('cards of one row', () {
    Widget button(String id) =>
        SizedBox(key: ValueKey<String>('button-$id'), width: 60, height: 40);
    final Map<String, List<Widget>> kinds = <String, List<Widget>>{
      'venue': <Widget>[
        for (final (String id, int facts) in <(String, int)>[
          ('a', 12),
          ('b', 0),
        ])
          DabblerCardVenue(
            name: 'Court $id',
            cover: const SizedBox(height: 120),
            facilities: <Widget>[
              for (int i = 0; i < facts; i++)
                const SizedBox(width: 120, height: 20),
            ],
            price: '100',
            trailing: button(id),
          ),
      ],
      'game': <Widget>[
        for (final (String id, int tags) in <(String, int)>[('a', 9), ('b', 0)])
          DabblerCardGame(
            title: 'Game $id',
            tags: <Widget>[
              for (int i = 0; i < tags; i++)
                const SizedBox(width: 120, height: 20),
            ],
            price: const Text('100'),
            action: button(id),
          ),
      ],
    };
    kinds.forEach((String kind, List<Widget> cards) {
      testWidgets('the last part stands at the bottom of each ($kind)', (
        WidgetTester t,
      ) async {
        final Finder card = find.byType(DabblerCard);
        double foot(String id) =>
            t.getRect(find.byKey(ValueKey<String>('button-$id'))).bottom;
        Widget row(int columns) => SingleChildScrollView(
          child: Column(
            children: DabblerCardGrid.rows(columns: columns, cards: cards),
          ),
        );
        await _pump(t, _wide, row(2));
        expect(t.getRect(card.at(0)).bottom, t.getRect(card.at(1)).bottom);
        expect(foot('b'), foot('a'));
        // One a row, each keeps its own height.
        await _pump(t, _wide, row(1));
        expect(
          t.getSize(card.at(1)).height,
          lessThan(t.getSize(card.at(0)).height),
        );
      });
    });
  });

  testWidgets('a news picture keeps the phone\'s shape', (
    WidgetTester t,
  ) async {
    Widget news(double width) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: const DabblerNewsCard(
          media: SizedBox.expand(key: Key('media')),
          title: 'Title',
          excerpt: 'Text',
          time: '3h',
        ),
      ),
    );
    final Finder media = find.byKey(const Key('media'));
    await _pump(t, _phone, news(354));
    expect(t.getSize(media), const Size(354, 210));
    for (final Size size in <Size>[_medium, _wide]) {
      await _pump(t, size, news(552));
      expect(t.getSize(media).aspectRatio, closeTo(354 / 210, 0.001));
    }
  });
}

ListView _mainList(WidgetTester t, ScrollController c) => t.widget<ListView>(
  find.byWidgetPredicate((Widget w) => w is ListView && w.controller == c),
);
