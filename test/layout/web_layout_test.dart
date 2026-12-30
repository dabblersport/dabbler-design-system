/// Web layout 1 (KAN-1127): the window sizes, the frame, the eight page types,
/// the card rows and the rail arrows.
library;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);
const Size _medium = Size(768, 1024);
const Size _wide = Size(1440, 900);

const Key _main = ValueKey<String>('main');
const Key _side = ValueKey<String>('side');

Future<void> _pump(
  WidgetTester t,
  Size size,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) async {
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
      home: Directionality(textDirection: direction, child: child),
    ),
  );
  await t.pumpAndSettle();
}

Widget _nav({
  required bool extended,
  bool open = false,
  String active = 'home',
  ValueChanged<String>? onSelect,
  ValueChanged<bool>? onAction,
  ValueChanged<String>? onCreate,
}) => DabblerSideNavigation(
  extended: extended,
  items: DabblerNavigationBottomBar.defaultItems,
  active: active,
  onSelect: onSelect ?? (_) {},
  menuOpen: open,
  onAction: onAction,
  onCreate: onCreate,
);

Widget _framed({Widget? child}) => Builder(
  builder: (BuildContext context) => DabblerAppFrame(
    navigation: _nav(extended: DabblerWindowSize.of(context).isWide),
    child: child ?? const SizedBox.expand(key: _main),
  ),
);

void main() {
  group('DabblerWindowSize', () {
    test('600 and 1024 are the first medium and wide widths', () {
      for (final (Size size, DabblerWindowSize want)
          in <(Size, DabblerWindowSize)>[
            (const Size(599, 900), DabblerWindowSize.phone),
            (const Size(600, 900), DabblerWindowSize.medium),
            (const Size(1023, 900), DabblerWindowSize.medium),
            (const Size(1024, 900), DabblerWindowSize.wide),
            // A phone on its side stays a phone.
            (const Size(844, 390), DabblerWindowSize.phone),
            (const Size(1440, 479), DabblerWindowSize.phone),
            (const Size(1440, 480), DabblerWindowSize.wide),
          ]) {
        expect(DabblerWindowSize.fromSize(size), want, reason: '$size');
      }
    });
  });

  group('DabblerAppFrame', () {
    testWidgets('nothing beside the page on a phone, 80 then 240 after', (
      WidgetTester t,
    ) async {
      for (final (Size size, double nav) in <(Size, double)>[
        (_phone, 0),
        (_medium, 80),
        (_wide, 240),
      ]) {
        await _pump(t, size, _framed());
        expect(
          t.getRect(find.byKey(_main)),
          Rect.fromLTRB(nav, 0, size.width, size.height),
        );
      }
    });

    testWidgets('the navigation is on the right in Arabic', (
      WidgetTester t,
    ) async {
      await _pump(t, _wide, _framed(), direction: TextDirection.rtl);
      expect(t.getRect(find.byType(DabblerSideNavigation)).right, 1440);
      expect(t.getRect(find.byKey(_main)).right, 1200);
    });

    testWidgets('a resize keeps the page, its scroll and its text', (
      WidgetTester t,
    ) async {
      final ScrollController list = ScrollController();
      addTearDown(list.dispose);
      final Widget app = _framed(
        child: Material(
          child: Column(
            children: <Widget>[
              const TextField(),
              Expanded(
                child: ListView(
                  controller: list,
                  children: <Widget>[
                    for (int i = 0; i < 60; i++)
                      SizedBox(height: 50, child: Text('$i')),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await _pump(t, _phone, app);
      await t.enterText(find.byType(TextField), 'padel');
      list.jumpTo(700);
      await t.pumpAndSettle();
      final State<StatefulWidget> field = t.state(find.byType(TextField));
      for (final Size size in <Size>[_medium, _wide, _phone]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        expect(t.state(find.byType(TextField)), same(field));
        expect(find.text('padel'), findsOneWidget);
        expect(list.offset, 700);
      }
    });
  });

  group('DabblerSideNavigation', () {
    testWidgets('icons only on the rail, names in the menu', (
      WidgetTester t,
    ) async {
      await _pump(t, _medium, Row(children: <Widget>[_nav(extended: false)]));
      expect(find.text('Home'), findsNothing);
      expect(find.byType(DabblerWordmark), findsNothing);
      await _pump(t, _wide, Row(children: <Widget>[_nav(extended: true)]));
      for (final String label in <String>['Home', 'Explore', 'Create']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byType(DabblerWordmark), findsOneWidget);
    });

    testWidgets('a click, and Tab then Enter, open a destination', (
      WidgetTester t,
    ) async {
      final List<String> got = <String>[];
      await _pump(
        t,
        _wide,
        Row(children: <Widget>[_nav(extended: true, onSelect: got.add)]),
      );
      await t.tap(find.text('Games'));
      expect(got, <String>['games']);
      // Create, then Home; Down is Explore.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(got, <String>['games', 'home', 'explore', 'you']);
    });

    testWidgets('a destination answers the pointer', (WidgetTester t) async {
      await _pump(t, _wide, Row(children: <Widget>[_nav(extended: true)]));
      Color? fill() =>
          (t
                      .widget<AnimatedContainer>(
                        find
                            .ancestor(
                              of: find.text('Games'),
                              matching: find.byType(AnimatedContainer),
                            )
                            .first,
                      )
                      .decoration!
                  as BoxDecoration)
              .color;
      expect(fill()!.a, 0);
      final TestGesture mouse = await t.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: t.getCenter(find.text('Games')));
      await t.pumpAndSettle();
      expect(fill()!.a, greaterThan(0));
    });

    for (final TextDirection direction in TextDirection.values) {
      testWidgets('the create menu opens beside the action, and Esc or a '
          'press outside closes it (${direction.name})', (
        WidgetTester t,
      ) async {
        bool open = false;
        final List<String> made = <String>[];
        await _pump(
          t,
          _medium,
          StatefulBuilder(
            builder: (BuildContext context, StateSetter set) => Row(
              children: <Widget>[
                _nav(
                  extended: false,
                  open: open,
                  onAction: (bool o) => set(() => open = o),
                  onCreate: made.add,
                ),
              ],
            ),
          ),
          direction: direction,
        );
        final Finder menu = find.byType(DabblerNavigationCreateMenu);
        final Finder action = find.byKey(DabblerSideNavigation.actionKey);
        expect(menu, findsNothing);
        await t.tap(action);
        await t.pumpAndSettle();
        final Rect card = t.getRect(menu);
        final Rect button = t.getRect(action);
        expect(card.top, button.top);
        direction == TextDirection.ltr
            ? expect(card.left, button.right + DabblerSpacing.space4)
            : expect(card.right, button.left - DabblerSpacing.space4);
        await t.tap(find.text('Create post'));
        expect(made, <String>['post']);

        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(menu, findsNothing);

        await t.tap(action);
        await t.pumpAndSettle();
        await t.tapAt(const Offset(400, 900));
        await t.pumpAndSettle();
        expect(menu, findsNothing);
      });
    }
  });

  group('DabblerDetailPage', () {
    const Key action = ValueKey<String>('action');
    Widget page({bool bar = true}) => DabblerDetailPage(
      header: const SizedBox(key: _side, height: 100),
      cardFacts: const <DabblerDetailFact>[
        DabblerDetailFact(icon: 'clock', text: '7 PM'),
      ],
      bottomBar: bar
          ? const DabblerActionBar(
              price: 'AED 40',
              primary: SizedBox(key: action, height: 45),
            )
          : null,
      children: const <Widget>[SizedBox(key: _main, height: 3000)],
    );

    testWidgets('bar, a bar as wide as the column, then the card', (
      WidgetTester t,
    ) async {
      await _pump(t, _phone, page());
      expect(t.getRect(find.byType(DabblerActionBar)).bottom, 844);
      expect(find.text('7 PM'), findsNothing);

      await _pump(t, _medium, page());
      final Rect bar = t.getRect(find.byType(DabblerActionBar));
      expect((bar.width, bar.center.dx, bar.bottom), (640, 384, 1024));
      expect(t.getSize(find.byKey(_side)).width, 640);
      expect(find.text('7 PM'), findsNothing);

      await t.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await t.pumpAndSettle();
      final double scrolled = t.getTopLeft(find.byKey(_main)).dy;
      t.view.physicalSize = _wide;
      await t.pumpAndSettle();
      expect(find.text('AED 40'), findsOneWidget);
      expect(find.text('7 PM'), findsOneWidget);
      expect(t.getSize(find.byType(CustomScrollView)).width, 640);
      expect(t.getSize(find.byType(DabblerCard)).width, 360);
      // The resize kept the scroll, and the card stays while the page moves.
      expect(t.getTopLeft(find.byKey(_main)).dy, scrolled);
      final Rect card = t.getRect(find.byType(DabblerCard));
      expect(card.contains(t.getCenter(find.byKey(action))), isTrue);
      await t.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(DabblerCard)), card);
    });

    testWidgets('no action: no card, and the column is centred', (
      WidgetTester t,
    ) async {
      await _pump(t, _wide, page(bar: false));
      expect(find.byType(DabblerCard), findsNothing);
      final Rect r = t.getRect(find.byKey(_side));
      expect((r.width, r.center.dx), (640, 720));
    });
  });

  testWidgets('the tab underline follows a resize', (WidgetTester t) async {
    await _pump(
      t,
      _phone,
      Column(
        children: <Widget>[
          DabblerTabs(
            variant: DabblerTabsVariant.listing,
            fullWidth: true,
            value: 'b',
            onChanged: (_) {},
            items: const <DabblerTabItem>[
              DabblerTabItem(id: 'a', label: 'Hosting'),
              DabblerTabItem(id: 'b', label: 'Booked'),
            ],
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    double start() => t
        .widget<AnimatedPositionedDirectional>(
          find.byType(AnimatedPositionedDirectional),
        )
        .start!;
    final double before = start();
    t.view.physicalSize = _medium;
    await t.pumpAndSettle();
    expect(start(), greaterThan(before + 100));
  });

  testWidgets('a phone page keeps its own cap', (WidgetTester t) async {
    const Widget page = DabblerPageLayout(
      type: DabblerPageType.details,
      phoneColumn: true,
      child: SizedBox.expand(key: _main),
    );
    await _pump(t, const Size(590, 844), page);
    expect(t.getSize(find.byKey(_main)).width, 480);
    await _pump(t, _medium, page);
    expect(t.getSize(find.byKey(_main)).width, 640);
  });

  group('DabblerPageLayout', () {
    // Type, medium column, wide column, wide pane (null: no second pane).
    for (final (DabblerPageType type, double medium, double wide, double? side)
        in <(DabblerPageType, double, double, double?)>[
          (DabblerPageType.feed, 600, 600, 320),
          (DabblerPageType.cards, 768, 1120, null),
          (DabblerPageType.details, 640, 640, 360),
          (DabblerPageType.form, 560, 560, null),
          (DabblerPageType.profile, 640, 736, 360),
          (DabblerPageType.reading, 680, 680, null),
          (DabblerPageType.focus, 480, 480, null),
        ]) {
      testWidgets('${type.name} at the three sizes', (WidgetTester t) async {
        Widget page({Widget? pane}) => DabblerPageLayout(
          type: type,
          side: pane,
          child: const SizedBox.expand(key: _main),
        );
        const Widget pane = SizedBox.expand(key: _side);
        await _pump(t, _phone, page(pane: pane));
        expect(t.getSize(find.byKey(_main)).width, 390);
        expect(find.byKey(_side), findsNothing);

        await _pump(t, _medium, page(pane: pane));
        final Rect column = t.getRect(find.byKey(_main));
        expect(column.width, medium);
        expect(column.center.dx, 384);
        expect(find.byKey(_side), findsNothing);

        await _pump(t, _wide, page(pane: side == null ? null : pane));
        expect(t.getSize(find.byKey(_main)).width, wide);
        if (side == null) return;
        final Rect main = t.getRect(find.byKey(_main));
        final Rect beside = t.getRect(find.byKey(_side));
        expect(beside.width, side);
        // The two are centred together, a gap apart.
        final Rect both = main.expandToInclude(beside);
        expect(both.center.dx, 720);
        expect(both.width, main.width + side + DabblerPageLayout.paneGap);
        expect(beside.left < main.left, type.sideFirst);
      });
    }

    testWidgets('with nothing to show the feed stays centred', (
      WidgetTester t,
    ) async {
      await _pump(
        t,
        _wide,
        const DabblerPageLayout(
          type: DabblerPageType.feed,
          child: SizedBox.expand(key: _main),
        ),
      );
      final Rect r = t.getRect(find.byKey(_main));
      expect((r.width, r.center.dx), (600, 720));
    });

    testWidgets('the header is as wide as both panes', (WidgetTester t) async {
      await _pump(
        t,
        _wide,
        const DabblerPageLayout(
          type: DabblerPageType.feed,
          topBar: SizedBox(key: ValueKey<String>('bar'), height: 40),
          side: SizedBox.expand(),
          child: SizedBox.expand(),
        ),
      );
      expect(t.getSize(find.byKey(const ValueKey<String>('bar'))).width, 944);
    });

    testWidgets('a details page drops its bar only beside its card', (
      WidgetTester t,
    ) async {
      Widget page({Widget? side}) => DabblerPageLayout(
        type: DabblerPageType.details,
        bottomBar: const SizedBox(height: 60, child: Text('Join')),
        side: side,
        child: const SizedBox.expand(),
      );
      await _pump(t, _medium, page(side: const Text('card')));
      expect(find.text('Join'), findsOneWidget);
      await _pump(t, _wide, page(side: const Text('card')));
      expect(find.text('Join'), findsNothing);
      await _pump(t, _wide, page());
      expect(find.text('Join'), findsOneWidget);
    });

    testWidgets('a narrow wide window gives the column what is left', (
      WidgetTester t,
    ) async {
      await _pump(
        t,
        const Size(1024, 768),
        _framed(
          child: const DabblerPageLayout(
            type: DabblerPageType.feed,
            side: SizedBox.expand(key: _side),
            child: SizedBox.expand(key: _main),
          ),
        ),
      );
      expect(t.getSize(find.byKey(_side)).width, 320);
      expect(t.getSize(find.byKey(_main)).width, 1024 - 240 - 320 - 24);
    });

    testWidgets('the pane is on the left in Arabic', (WidgetTester t) async {
      await _pump(
        t,
        _wide,
        const DabblerPageLayout(
          type: DabblerPageType.feed,
          side: SizedBox.expand(key: _side),
          child: SizedBox.expand(key: _main),
        ),
        direction: TextDirection.rtl,
      );
      expect(
        t.getRect(find.byKey(_side)).right,
        lessThan(t.getRect(find.byKey(_main)).left),
      );
    });

    testWidgets('list and detail: one at a time, then side by side, and the '
        'list keeps its scroll', (WidgetTester t) async {
      Widget page({String? open}) => DabblerPageLayout.listAndDetail(
        list: ListView(
          children: <Widget>[
            for (int i = 0; i < 80; i++)
              SizedBox(height: 50, child: Text('$i')),
          ],
        ),
        detail: open == null ? null : SizedBox.expand(child: Text(open)),
        emptyDetail: const Text('Nothing open'),
      );
      double scroll() => t
          .state<ScrollableState>(
            find.byType(Scrollable, skipOffstage: false).first,
          )
          .position
          .pixels;

      await _pump(t, _medium, page());
      expect(find.text('Nothing open'), findsNothing);
      expect(t.getSize(find.byType(ListView)).width, 640);
      await t.drag(find.byType(ListView), const Offset(0, -500));
      await t.pumpAndSettle();
      final double at = scroll();
      expect(at, greaterThan(0));

      await _pump(t, _medium, page(open: 'Chat'));
      expect(find.byType(ListView), findsNothing);
      expect(find.text('Chat'), findsOneWidget);

      await _pump(t, _wide, page(open: 'Chat'));
      expect(t.getSize(find.byType(ListView)).width, 360);
      expect(find.text('Chat'), findsOneWidget);
      expect(scroll(), at);

      await _pump(t, _wide, page());
      expect(find.text('Nothing open'), findsOneWidget);
    });
  });

  group('DabblerCardGrid', () {
    test('1, 2 and 3 a row, never under 300', () {
      int of(DabblerWindowSize s, double w) => DabblerCardGrid.columnsFor(s, w);
      expect(of(DabblerWindowSize.phone, 2000), 1);
      expect(of(DabblerWindowSize.medium, 652), 2);
      expect(of(DabblerWindowSize.medium, 611), 1);
      expect(of(DabblerWindowSize.medium, 2000), 2);
      expect(of(DabblerWindowSize.wide, 1084), 3);
      expect(of(DabblerWindowSize.wide, 748), 2);
      expect(of(DabblerWindowSize.wide, 100), 1);
    });

    testWidgets('a short last row keeps its columns, a row its height', (
      WidgetTester t,
    ) async {
      await _pump(
        t,
        _wide,
        Column(
          children: DabblerCardGrid.rows(
            columns: 3,
            cards: <Widget>[
              for (int i = 0; i < 4; i++)
                // Laid out by its width, as the game card's fact row is.
                LayoutBuilder(
                  key: ValueKey<int>(i),
                  builder: (_, _) => ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 50.0 + i * 10),
                  ),
                ),
            ],
          ),
        ),
      );
      Size of(int i) => t.getSize(find.byKey(ValueKey<int>(i)));
      expect(of(0).height, 70);
      expect(of(2).height, 70);
      expect(of(3).width, of(0).width);
    });
  });

  group('DabblerRailArrows', () {
    Widget rail() => DabblerRailArrows(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (int i = 0; i < 30; i++)
              SizedBox(width: 100, height: 60, child: Text('$i')),
          ],
        ),
      ),
    );
    final Finder back = find.byKey(DabblerRailArrows.backKey);
    final Finder forward = find.byKey(DabblerRailArrows.forwardKey);

    testWidgets('none on a phone', (WidgetTester t) async {
      await _pump(t, _phone, Column(children: <Widget>[rail()]));
      expect(forward, findsNothing);
    });

    for (final TextDirection direction in TextDirection.values) {
      testWidgets('at the end with more to show (${direction.name})', (
        WidgetTester t,
      ) async {
        await _pump(
          t,
          _medium,
          Column(children: <Widget>[rail()]),
          direction: direction,
        );
        expect(back, findsNothing);
        final bool ltr = direction == TextDirection.ltr;
        expect(t.getCenter(forward).dx > 384, ltr);
        await t.tap(forward);
        await t.pumpAndSettle();
        expect(back, findsOneWidget);
        while (forward.evaluate().isNotEmpty) {
          await t.tap(forward);
          await t.pumpAndSettle();
        }
        expect(find.text('29').hitTestable(), findsOneWidget);
        await t.tap(back);
        await t.pumpAndSettle();
        expect(forward, findsOneWidget);
      });
    }

    testWidgets('none when it all fits', (WidgetTester t) async {
      await _pump(
        t,
        _wide,
        const Column(
          children: <Widget>[
            DabblerRailArrows(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 200, height: 40),
              ),
            ),
          ],
        ),
      );
      expect(forward, findsNothing);
    });
  });

  testWidgets('an Action Area without its bar takes no room until it speaks', (
    WidgetTester t,
  ) async {
    Widget area(DabblerNavigationStatusPayload? payload) => Column(
      children: <Widget>[
        DabblerNavigationStatus(showBar: false, payload: payload),
      ],
    );
    await _pump(t, _wide, area(null));
    expect(t.getSize(find.byType(DabblerNavigationStatus)).height, 0);
    await _pump(
      t,
      _wide,
      area(
        const DabblerNavigationStatusActivity(
          presentation: DabblerNavigationActivityPresentation.progress,
          label: 'Uploading',
          value: 0.4,
        ),
      ),
    );
    expect(
      t.getSize(find.byType(DabblerNavigationStatus)).height,
      DabblerSizing.actionAreaSize,
    );
    expect(find.text('Uploading'), findsOneWidget);
  });
}
