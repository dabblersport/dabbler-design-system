import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../feed/thread_host.dart';

/// KAN-1119: the circled chevron of a stat tile that opens something, and the
/// Sport profiles sheet's row.
void main() {
  for (final TextDirection d in TextDirection.values) {
    final bool rtl = d == TextDirection.rtl;
    final String glyph = rtl
        ? DabblerChevron.circledBackwardIconName
        : DabblerChevron.circledForwardIconName;

    testWidgets('stat tile chevron: big 18 subtle, small 14 ink (${d.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        threadHost(
          DabblerStatGrid(
            children: <DabblerStatTile>[
              DabblerStatTile(
                key: const Key('big'),
                size: DabblerStatTileSize.hero,
                value: '89',
                label: 'Games',
                chevron: true,
                onTap: () {},
              ),
              DabblerStatTile(
                key: const Key('small'),
                value: '64',
                label: 'Played',
                chevron: true,
                onTap: () {},
              ),
              const DabblerStatTile(
                key: Key('none'),
                value: '38',
                label: 'Organised',
              ),
            ],
          ),
          direction: d,
        ),
      );
      Finder icon(String key) => find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(DabblerIcon),
      );
      final DabblerIcon big = tester.widget(icon('big'));
      expect((big.name, big.size), (glyph, DabblerChevron.size));
      expect(big.color, DabblerPalette.subtle);
      final DabblerIcon small = tester.widget(icon('small'));
      expect(
        (small.name, small.size),
        (glyph, DabblerStatTile.smallChevronSize),
      );
      expect(small.color, isNot(DabblerPalette.subtle));
      expect(icon('none'), findsNothing);
      final double at = tester.getCenter(icon('small')).dx;
      final double mid = tester.getCenter(find.byKey(const Key('small'))).dx;
      expect(rtl ? at < mid : at > mid, isTrue);
    });

    testWidgets('profile row: picture and chevron (${d.name})', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        threadHost(
          DabblerProfileRow(
            title: 'Padel',
            subtitle: 'Level 3.2',
            tone: DabblerProfileRowTone.page,
            picture: const SizedBox(key: Key('pic')),
            chevron: true,
            onTap: () => taps++,
          ),
          direction: d,
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('pic'))),
        const Size.square(DabblerProfileRow.pictureSize),
      );
      final double pic = tester.getCenter(find.byKey(const Key('pic'))).dx;
      final double go = tester.getCenter(find.byType(DabblerChevron)).dx;
      expect(rtl ? go < pic : go > pic, isTrue);
      await tester.tap(find.byType(DabblerProfileRow));
      expect(taps, 1);
    });
  }
}
