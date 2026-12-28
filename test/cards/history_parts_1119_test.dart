import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../forms/_host.dart';

/// KAN-1119: what Games history and Classes history add to the package: a
/// selected stat tile, a status tag under the players bar, and the game card
/// at the frame's own gaps (`Listings.dc.html`, `Classes & Courses.dc.html`).
void main() {
  Widget tile({bool? selected, Widget? trailing}) => SizedBox(
    width: 120,
    height: 78,
    child: DabblerStatTile(
      value: '38',
      label: 'Mine',
      selected: selected,
      trailing: trailing,
      onTap: () {},
    ),
  );

  DabblerFocusRing? ring(WidgetTester tester) => tester
      .widgetList<DabblerFocusRing>(find.byType(DabblerFocusRing))
      .where((DabblerFocusRing r) => r.visible)
      .firstOrNull;

  for (final TextDirection dir in TextDirection.values) {
    testWidgets('a selected tile has the ink ring and the tick (${dir.name})', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(host(tile(selected: true), direction: dir));
      final DabblerColors colors = DabblerColors.of(
        tester.element(find.byType(DabblerStatTile)),
      );
      expect(ring(tester)!.color, colors.textPrimary);
      expect(ring(tester)!.offset, 2);
      expect(ring(tester)!.width, 2);
      final Finder tick = find.byType(DabblerIcon);
      expect(tester.widget<DabblerIcon>(tick).name, 'tick-circle');
      expect(tester.getSize(tick), const Size.square(18));
      final Rect box = tester.getRect(find.byType(DabblerStatTile));
      final Rect at = tester.getRect(tick);
      expect(at.top - box.top, 12);
      expect(
        dir == TextDirection.ltr ? box.right - at.right : at.left - box.left,
        12,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('38, Mine')),
        isSemantics(
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('unselected is announced; no state at all is the old tile', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(host(tile(selected: false)));
    expect(ring(tester), isNull);
    expect(find.byType(DabblerIcon), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('38, Mine')),
      isSemantics(hasSelectedState: true, isSelected: false),
    );
    await tester.pumpWidget(
      host(tile(trailing: const DabblerIcon('arrow-circle-right'))),
    );
    expect(ring(tester), isNull);
    expect(
      tester.widget<DabblerIcon>(find.byType(DabblerIcon)).name,
      'arrow-circle-right',
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('38, Mine')),
      isSemantics(hasSelectedState: false),
    );
    handle.dispose();
  });

  testWidgets('the players block carries a tag under its bar', (tester) async {
    await tester.pumpWidget(
      host(
        const DabblerCardEventPlayers(
          label: '8 of 8',
          joined: 8,
          capacity: 8,
          tone: DabblerProgressBarTone.neutral,
          tag: DabblerListingTag(
            label: 'Played',
            tone: DabblerListingTagTone.success,
          ),
        ),
      ),
    );
    final Rect bar = tester.getRect(find.byType(DabblerProgressBar));
    final Rect tag = tester.getRect(find.byType(DabblerListingTag));
    expect(tag.top - bar.bottom, 6);
    expect(tag.left, bar.left);
    expect(tag.height, 23);
    expect(find.bySemanticsLabel('8 of 8, Played'), findsOneWidget);
  });

  testWidgets('drawn metrics part the game card as the frame does', (
    tester,
  ) async {
    Future<(double, double)> gaps(DabblerFeedMetrics metrics) async {
      await tester.pumpWidget(
        host(
          DabblerCardGame(
            title: 'Game',
            metrics: metrics,
            tags: const <Widget>[DabblerListingTag(label: 'Padel')],
            dayLabel: 'Tue',
            timeLabel: '7 PM',
          ),
        ),
      );
      Rect of(String t) => tester.getRect(find.text(t));
      return (
        tester.getRect(find.byType(DabblerListingTag)).top - of('Game').bottom,
        of('7 PM').top - of('Tue').bottom,
      );
    }

    expect(await gaps(DabblerFeedMetrics.touch), (6, 0));
    expect(await gaps(DabblerFeedMetrics.drawn), (7, 1));
  });

  testWidgets('the header button is 42, or a real button\'s 40', (
    tester,
  ) async {
    Future<Size> size(double? diameter) async {
      await tester.pumpWidget(
        host(
          Center(
            child: diameter == null
                ? const DabblerPageHeaderButton(
                    icon: 'arrow-circle-left',
                    semanticLabel: 'X',
                  )
                : DabblerPageHeaderButton(
                    icon: 'close-circle',
                    semanticLabel: 'X',
                    diameter: diameter,
                    onPressed: () {},
                  ),
          ),
        ),
      );
      return tester.getSize(find.byType(DabblerPageHeaderButton));
    }

    expect(await size(null), const Size.square(42));
    expect(
      await size(DabblerPageHeaderButton.borderBoxDiameter),
      const Size.square(40),
    );
  });

  testWidgets('the grid never cuts the ring of a selected tile, at any phone '
      'width', (tester) async {
    for (double width = 300; width < 440; width += 0.7) {
      await tester.pumpWidget(
        host(
          const DabblerStatGrid(
            children: <DabblerStatTile>[
              DabblerStatTile(
                value: '21',
                label: 'All',
                size: DabblerStatTileSize.hero,
                span: 4,
                rows: 2,
                selected: true,
              ),
              DabblerStatTile(value: '14', label: 'A', span: 2),
              DabblerStatTile(value: '16', label: 'B', span: 2),
            ],
          ),
          width: width,
        ),
      );
      final RenderStack grid = tester
          .renderObjectList<RenderStack>(
            find.descendant(
              of: find.byType(DabblerStatGrid),
              matching: find.byType(Stack),
            ),
          )
          .first;
      expect(
        grid.describeApproximatePaintClip(grid.firstChild!),
        isNull,
        reason: 'width $width',
      );
    }
  });
}
