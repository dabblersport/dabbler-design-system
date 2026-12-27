import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// KAN-1113: the options that draw the parts of `Profiles.dc.html` as its
/// frames do, and the proof that each default stays as it was.
final ThemeData _theme = ThemeData(
  extensions: <ThemeExtension<dynamic>>[
    DabblerColors.resolve(
      theme: DabblerTheme.main,
      brightness: Brightness.light,
    ),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    theme: _theme,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

double _fontSize(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text)).style!.fontSize!;

void main() {
  group('DabblerProfilePill', () {
    testWidgets('place is 30 tall and carries the city', (t) async {
      await _pump(t, const DabblerProfilePill.place(label: 'Dubai'));
      expect(t.getSize(find.byType(DabblerProfilePill)).height, 30);
      expect(find.text('Dubai'), findsOneWidget);
    });

    testWidgets('link is 26 tall, named, tappable, and confirms', (t) async {
      final SemanticsHandle handle = t.ensureSemantics();
      int taps = 0;
      await _pump(
        t,
        DabblerProfilePill.link(
          semanticLabel: 'Copy profile link',
          onTap: () => taps++,
        ),
      );
      expect(t.getSize(find.byType(DabblerSurface)).height, 26);
      expect(find.bySemanticsLabel('Copy profile link'), findsOneWidget);
      await t.tap(find.byType(DabblerProfilePill));
      expect(taps, 1);
      await _pump(
        t,
        DabblerProfilePill.link(
          semanticLabel: 'Copy profile link',
          onTap: () {},
          copied: true,
          copiedLabel: 'Copied',
        ),
      );
      expect(find.text('Copied'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('counter link: drawn is a 16 figure with a muted caption', (
    t,
  ) async {
    for (final DabblerFeedMetrics m in DabblerFeedMetrics.values) {
      await _pump(
        t,
        DabblerCounterLink(
          value: '640',
          label: 'Followers',
          onTap: () {},
          metrics: m,
        ),
      );
      final bool drawn = m == DabblerFeedMetrics.drawn;
      expect(_fontSize(t, '640'), drawn ? 16 : 17);
      final DabblerColors c = DabblerColors.of(
        t.element(find.text('Followers')),
      );
      expect(
        t.widget<Text>(find.text('Followers')).style!.color,
        drawn ? c.textTertiary : c.textSecondary,
      );
      expect(
        t.getSize(find.byType(DabblerCounterLink)).height,
        greaterThanOrEqualTo(DabblerSizing.touchTargetMin),
      );
    }
  });

  testWidgets('button: drawn has a 15 label; icon-only is 56 wide', (t) async {
    await _pump(
      t,
      DabblerButton(
        label: 'Message',
        size: DabblerButtonSize.medium,
        metrics: DabblerFeedMetrics.drawn,
        onPressed: () {},
      ),
    );
    expect(_fontSize(t, 'Message'), DabblerButton.drawnFontSize);
    await _pump(
      t,
      DabblerButton.icon(
        icon: 'calendar-add',
        semanticLabel: 'Invite',
        size: DabblerButtonSize.medium,
        metrics: DabblerFeedMetrics.drawn,
        onPressed: () {},
      ),
    );
    expect(t.getSize(find.byType(DabblerButton)), const Size(56, 45));
  });

  testWidgets('tabs: strong labels are 600 and 500; the feed stays regular', (
    t,
  ) async {
    for (final bool strong in <bool>[true, false]) {
      await _pump(
        t,
        DabblerTabs(
          variant: DabblerTabsVariant.feed,
          strongLabels: strong,
          value: 'a',
          onChanged: (_) {},
          items: const <DabblerTabItem>[
            DabblerTabItem(id: 'a', label: 'Posts'),
            DabblerTabItem(id: 'b', label: 'Replies'),
          ],
        ),
      );
      await t.pumpAndSettle();
      FontWeight? w(String s) => t.widget<Text>(find.text(s)).style!.fontWeight;
      expect(w('Posts'), strong ? DabblerType.semibold : DabblerType.regular);
      expect(w('Replies'), strong ? DabblerType.medium : DabblerType.regular);
      expect(
        t.getSize(find.byType(AnimatedPositionedDirectional)).height,
        strong ? 2 : 3,
      );
    }
  });

  testWidgets('empty state: subtle glyph and the feed copy size', (t) async {
    await _pump(
      t,
      const DabblerEmptyState(
        size: DabblerEmptyStateSize.plain,
        feed: true,
        iconColor: DabblerPalette.subtle,
        icon: 'document-text',
        title: 'No posts yet',
        text: 'Your first post shows up here.',
      ),
    );
    expect(
      t.widget<DabblerIcon>(find.byType(DabblerIcon)).color,
      DabblerPalette.subtle,
    );
    expect(_fontSize(t, 'Your first post shows up here.'), 14);
  });

  testWidgets('empty state: an inline card takes the corner it is given', (
    t,
  ) async {
    for (final double? r in <double?>[null, DabblerRadius.lg]) {
      await _pump(t, DabblerEmptyState(text: 'No games yet.', radius: r));
      expect(t.widget<DabblerCard>(find.byType(DabblerCard)).radius, r);
    }
  });

  testWidgets('stat tile: drawn sets the content one hairline further in', (
    t,
  ) async {
    Future<double> left(DabblerFeedMetrics m) async {
      await _pump(
        t,
        SizedBox(
          width: 113,
          height: 78,
          child: DabblerStatTile(value: '64', label: 'Played', metrics: m),
        ),
      );
      return t.getTopLeft(find.text('64')).dx;
    }

    expect(
      await left(DabblerFeedMetrics.drawn) -
          await left(DabblerFeedMetrics.touch),
      1,
    );
  });

  testWidgets('chip: tight tag is 32 tall, hairlineOutside adds 2 wide', (
    t,
  ) async {
    await _pump(
      t,
      const DabblerChip(label: 'Running', compact: true, tight: true),
    );
    expect(t.getSize(find.byType(DabblerChip)).height, 32);
    final double tight = t.getSize(find.byType(DabblerChip)).width;
    await _pump(t, const DabblerChip(label: 'Running', compact: true));
    expect(t.getSize(find.byType(DabblerChip)).width - tight, 4);

    Future<double> rail(bool outside) async {
      await _pump(
        t,
        DabblerChipRail(
          size: DabblerChipSize.large,
          hairlineOutside: outside,
          items: <DabblerChipRailItem>[DabblerChipRailItem(label: 'Padel')],
        ),
      );
      return t.getSize(find.byType(DabblerChip)).width;
    }

    expect(await rail(true) - await rail(false), 2);
  });

  testWidgets('text link: alignment puts a short label on the page edge', (
    t,
  ) async {
    for (final TextDirection d in TextDirection.values) {
      await _pump(
        t,
        DabblerTextLink(
          label: 'All',
          onPressed: () {},
          alignment: AlignmentDirectional.centerEnd,
        ),
        direction: d,
      );
      final Rect box = t.getRect(find.byType(DabblerTextLink));
      final Rect text = t.getRect(find.text('All'));
      expect(box.width, DabblerSizing.touchTargetMin);
      expect(
        d == TextDirection.ltr ? box.right - text.right : text.left - box.left,
        0,
      );
    }
  });

  testWidgets('titled bar: drawn is 58 plus its hairline, glyphs 20', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: _theme,
        home: Align(
          alignment: Alignment.topCenter,
          child: DabblerNavigationTopBar.titled(
            title: 'Profile',
            onBack: () {},
            metrics: DabblerFeedMetrics.drawn,
          ),
        ),
      ),
    );
    expect(t.widget<DabblerIcon>(find.byType(DabblerIcon).first).size, 20);
    expect(
      t.getSize(find.byType(DabblerNavigationTopBar)).height,
      inInclusiveRange(58, 59),
    );
  });
}
