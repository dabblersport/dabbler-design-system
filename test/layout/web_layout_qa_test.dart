/// What a real browser showed of the large-screen layouts (KAN-1127): a details
/// page near 1024, the X of a form panel, a low window, labels in a narrow
/// column, sideways rows, and where the keyboard is said to be.
library;

import 'dart:ui' show Tristate;

import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);
const Size _low = Size(1366, 620);
const Size _wide = Size(1440, 900);

const Key _main = ValueKey<String>('main');
const Key _side = ValueKey<String>('side');
const Key _field = ValueKey<String>('field');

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
      home: Directionality(
        textDirection: direction,
        child: Material(child: child),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Widget _details() => Builder(
  builder: (BuildContext context) => DabblerAppFrame(
    navigation: DabblerSideNavigation(
      extended: DabblerWindowSize.of(context).isWide,
      items: DabblerNavigationBottomBar.defaultItems,
      active: 'home',
      onSelect: (_) {},
    ),
    child: const DabblerPageLayout(
      type: DabblerPageType.details,
      side: SizedBox(key: _side, height: 200),
      bottomBar: SizedBox(key: ValueKey<String>('bar'), height: 60),
      child: SizedBox.expand(key: _main),
    ),
  ),
);

Widget _flow({bool centered = false}) => DabblerFlowPage(
  title: 'Log in',
  centered: centered,
  content: const <Widget>[
    SizedBox(height: 80),
    SizedBox(key: _field, height: 80),
  ],
  primaryLabel: 'Go',
  onPrimary: () {},
  secondary: const SizedBox(height: 340),
);

void main() {
  for (final TextDirection dir in TextDirection.values) {
    testWidgets('details at 1024: one column with its bar (${dir.name})', (
      WidgetTester t,
    ) async {
      await _pump(t, const Size(1024, 768), _details(), direction: dir);
      expect(find.byKey(_side), findsNothing);
      expect(find.byKey(const ValueKey<String>('bar')), findsOneWidget);
      expect(t.getSize(find.byKey(_main)).width, 640);
    });

    testWidgets('details keeps a margin around both panes (${dir.name})', (
      WidgetTester t,
    ) async {
      for (final double width in <double>[1152, 1280, 1366]) {
        await _pump(t, Size(width, 768), _details(), direction: dir);
        final Rect side = t.getRect(find.byKey(_side));
        final Rect main = t.getRect(find.byKey(_main));
        expect(side.width, 360);
        expect(main.width, greaterThanOrEqualTo(480));
        final bool ltr = dir == TextDirection.ltr;
        expect(
          ltr ? width - side.right : side.left,
          greaterThanOrEqualTo(24),
          reason: '$width: the window edge',
        );
        expect(
          ltr ? main.left - 240 : width - 240 - main.right,
          greaterThanOrEqualTo(24),
          reason: '$width: the menu',
        );
      }
    });
  }

  testWidgets('details at 1440 is 640 and 360', (WidgetTester t) async {
    await _pump(t, _wide, _details());
    expect(t.getSize(find.byKey(_main)).width, 640);
    expect(t.getSize(find.byKey(_side)).width, 360);
  });

  testWidgets('a low window shows the fields first, then the buttons', (
    WidgetTester t,
  ) async {
    await _pump(t, _low, _flow());
    final Rect field = t.getRect(find.byKey(_field));
    expect(field.bottom, lessThanOrEqualTo(_low.height));
    expect(field.height, 80);
    // Nothing is over the field, and the rest is a scroll away.
    expect(
      t.getRect(find.byType(DabblerButton)).top,
      greaterThanOrEqualTo(field.bottom),
    );
    await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await t.pumpAndSettle();
    expect(t.getRect(find.byType(DabblerButton)).bottom, lessThan(_low.height));
  });

  testWidgets('a flow page with room is laid out as on a phone', (
    WidgetTester t,
  ) async {
    for (final bool centered in <bool>[false, true]) {
      await _pump(t, _phone, _flow(centered: centered));
      final double phoneButton =
          _phone.height - t.getRect(find.byType(DabblerButton)).bottom;
      final double phoneField = t.getRect(find.byKey(_field)).top;
      await _pump(t, Size(1440, _phone.height), _flow(centered: centered));
      expect(
        _phone.height - t.getRect(find.byType(DabblerButton)).bottom,
        closeTo(phoneButton, 0.5),
      );
      expect(t.getRect(find.byKey(_field)).top, closeTo(phoneField, 0.5));
    }
  });

  testWidgets('a stat label gets smaller before it is cut, off a phone', (
    WidgetTester t,
  ) async {
    const Widget tile = Center(
      child: SizedBox(
        width: 102,
        height: 78,
        child: DabblerStatTile(value: '1,590', label: 'Minutes play'),
      ),
    );
    double size() => t.widget<Text>(find.text('Minutes play')).style!.fontSize!;
    await _pump(t, _phone, tile);
    final double full = size();
    await _pump(t, _wide, tile);
    expect(size(), lessThan(full));
    expect(size(), greaterThanOrEqualTo(full * DabblerStatTile.labelMinScale));
  });

  testWidgets('a panel closes with an X, a page goes back', (
    WidgetTester t,
  ) async {
    Widget bar() => DabblerNavigationTopBar.titled(
      title: 'New',
      backLabel: 'Back',
      onBack: () {},
    );
    await _pump(t, _wide, DabblerFormPanel(child: bar()));
    expect(find.bySemanticsLabel('Close'), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsNothing);
    await _pump(t, _phone, DabblerFormPanel(child: bar()));
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await _pump(t, _wide, bar());
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
  });

  testWidgets('a strip of chips that does not fit gets an arrow', (
    WidgetTester t,
  ) async {
    final Widget strip = Center(
      child: SizedBox(
        width: 200,
        child: DabblerInputRowChipStrip(
          chips: <Widget>[
            for (int i = 0; i < 6; i++) DabblerChip(label: 'Chip number $i'),
          ],
        ),
      ),
    );
    await _pump(t, _wide, strip);
    expect(find.byKey(DabblerRailArrows.forwardKey), findsOneWidget);
    await _pump(t, _phone, strip);
    expect(find.byKey(DabblerRailArrows.forwardKey), findsNothing);
  });

  testWidgets('the control the keyboard is on says so', (WidgetTester t) async {
    final SemanticsHandle handle = t.ensureSemantics();

    Widget row() => Column(
      children: <Widget>[
        DabblerButton(label: 'One', onPressed: () {}),
        DabblerChip(label: 'Two', onTap: () {}),
        DabblerRailArrow(
          icon: 'arrow-right-3',
          label: 'Three',
          onPressed: () {},
        ),
      ],
    );
    await _pump(t, _wide, row());
    bool focused(String label) =>
        t
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData()
            .flagsCollection
            .isFocused ==
        Tristate.isTrue;
    for (final String label in <String>['One', 'Two', 'Three']) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(focused(label), isTrue, reason: label);
    }
    expect(focused('One'), isFalse);
    // And a screen reader can put it back.
    t.semantics.performAction(
      find.semantics.byLabel('One'),
      SemanticsAction.focus,
    );
    await t.pumpAndSettle();
    expect(focused('One'), isTrue);
    handle.dispose();
  });

  // Each of these painted the ring while the browser's focus stayed behind.
  final Map<String, Widget Function()> pressables = <String, Widget Function()>{
    'page header action': () => DabblerPageHeader(
      title: 'Play',
      actions: <DabblerPageHeaderAction>[
        DabblerPageHeaderAction(
          icon: 'heart',
          semanticLabel: 'It',
          onPressed: () {},
        ),
      ],
    ),
    'round icon button': () => DabblerRoundIconButton(
      icon: 'heart',
      semanticLabel: 'It',
      onPressed: () {},
    ),
    'on-colour icon button': () => DabblerOnColorIconButton(
      icon: 'heart',
      semanticLabel: 'It',
      onPressed: () {},
    ),
    'favourite button': () => DabblerFavouriteButton(
      selected: false,
      semanticLabel: 'It',
      onPressed: () {},
    ),
    'text link': () => DabblerTextLink(label: 'It', onPressed: () {}),
    'checkbox': () =>
        DabblerCheckbox(checked: false, semanticLabel: 'It', onChanged: (_) {}),
    'radio': () =>
        DabblerRadio(selected: false, semanticLabel: 'It', onChanged: (_) {}),
    'slider': () =>
        DabblerSlider(value: 5, semanticLabel: 'It', onChanged: (_) {}),
    'stepper': () => DabblerStepper(
      value: 5,
      decreaseSemanticLabel: 'It',
      onChanged: (_) {},
    ),
    'avatar': () => DabblerAvatar(seed: 'a', semanticLabel: 'It', onTap: () {}),
    'row action': () => DabblerRowAction(label: 'It', onPressed: () {}),
    'icon tile': () =>
        DabblerIconTile.named('heart', semanticLabel: 'It', onTap: () {}),
    'stat tile': () => DabblerStatGrid(
      children: <DabblerStatTile>[
        DabblerStatTile(
          value: '1',
          label: 'One',
          semanticLabel: 'It',
          onTap: () {},
        ),
      ],
    ),
    'feed action': () =>
        DabblerFeedAction(icon: 'heart', semanticLabel: 'It', onTap: () {}),
  };
  for (final MapEntry<String, Widget Function()> e in pressables.entries) {
    testWidgets('Tab puts the browser on a ${e.key} too', (
      WidgetTester t,
    ) async {
      final SemanticsHandle handle = t.ensureSemantics();
      await _pump(t, _wide, e.value());
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        t
            .getSemantics(find.bySemanticsLabel('It'))
            .getSemanticsData()
            .flagsCollection
            .isFocused,
        Tristate.isTrue,
      );
      handle.dispose();
    });
  }

  testWidgets('a row shows no ring while an action inside it has one', (
    WidgetTester t,
  ) async {
    Widget row() => DabblerFeedTappable(
      onTap: () {},
      child: DabblerFeedAction(
        icon: 'heart',
        semanticLabel: 'Like',
        onTap: () {},
      ),
    );
    List<bool> rings() => <bool>[
      for (final CustomPaint p in t.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(DabblerFocusRing),
          matching: find.byWidgetPredicate(
            (Widget w) => w is CustomPaint && w.child != null,
          ),
        ),
      ))
        p.foregroundPainter != null,
    ];
    await _pump(t, _wide, row());
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(rings(), <bool>[true, false]);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(rings(), <bool>[false, true]);
  });

  testWidgets('a detail title is whole off a phone, two lines on one', (
    WidgetTester t,
  ) async {
    const String title =
        'Dubai Football, the Wednesday Evening Kickabout for everybody who '
        'likes to play late in the week and wants a very long title';
    bool cut() => t
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(title),
            matching: find.byType(RichText),
          ),
        )
        .didExceedMaxLines;
    for (final (Size size, bool expected) in <(Size, bool)>[
      (_phone, true),
      (const Size(600, 900), false),
      (_wide, false),
    ]) {
      await _pump(
        t,
        size,
        const SizedBox(width: 380, child: DabblerDetailHeader(title: title)),
      );
      expect(cut(), expected, reason: '$size');
    }
  });
}
