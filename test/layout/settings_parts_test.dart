import 'dart:ui' as ui;

import 'package:dabbler_design_system/src/cards/stat_tile.dart';
import 'package:dabbler_design_system/src/forms/input_row.dart';
import 'package:dabbler_design_system/src/layout/settings_parts.dart';
import 'package:dabbler_design_system/src/tokens/dabbler_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, TextDirection dir) => MaterialApp(
  theme: ThemeData(
    extensions: <ThemeExtension<dynamic>>[
      DabblerColors.resolve(
        theme: DabblerTheme.main,
        brightness: Brightness.light,
      ),
    ],
  ),
  home: Directionality(
    textDirection: dir,
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  for (final TextDirection dir in TextDirection.values) {
    testWidgets('header and group render — $dir', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              DabblerSettingsHeader(
                versionLabel: 'Version 1.7.8',
                title: 'Settings',
                subtitle: 'Manage everything',
                identity: DabblerInputRow(
                  flat: true,
                  showDivider: false,
                  title: 'me@example.com',
                  onTap: () => taps++,
                ),
              ),
              DabblerRowGroup(
                header: 'Account',
                note: 'Note',
                children: <Widget>[
                  DabblerInputRow(
                    flat: true,
                    showDivider: false,
                    title: 'One',
                    onTap: () => taps++,
                  ),
                  const DabblerInputRow(
                    flat: true,
                    showDivider: false,
                    title: 'Two',
                  ),
                ],
              ),
            ],
          ),
          dir,
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('One'));
      await tester.tap(find.text('me@example.com'));
      expect(taps, 2);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('colour dots render — $dir', (tester) async {
      await tester.pumpWidget(
        _host(
          const DabblerColorDots(
            colors: <Color>[Color(0xFF111111), Color(0xFF222222)],
          ),
          dir,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('setting stat tile renders — $dir', (tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 170,
            height: 100,
            child: DabblerStatTile(
              value: '4/8',
              label: 'Shown on your profile',
              size: DabblerStatTileSize.setting,
            ),
          ),
          dir,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('4/8'), findsOneWidget);
    });
  }

  for (final TextDirection dir in TextDirection.values) {
    testWidgets('hint and action — $dir', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              const DabblerRowHint(text: 'Nothing here'),
              DabblerRowAction(label: 'Unblock', onPressed: () => taps++),
            ],
          ),
          dir,
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      await tester.tap(find.text('Unblock'));
      expect(taps, 1);
    });
  }

  // KAN-1137: the header and the group clip, and cut the ring's top and bottom.
  testWidgets('the focus ring of a flat row shows on all four sides', (
    tester,
  ) async {
    const Key shot = Key('shot');
    for (final Widget Function(Widget) card in <Widget Function(Widget)>[
      (row) => DabblerSettingsHeader(title: 'Settings', identity: row),
      (row) => DabblerRowGroup(header: 'Account', children: <Widget>[row]),
    ]) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: _host(
            card(
              DabblerInputRow(
                flat: true,
                showDivider: false,
                title: 'One',
                onTap: () {},
              ),
            ),
            TextDirection.ltr,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final Rect row = tester.getRect(find.byType(DabblerInputRow));
      final Color ring = DabblerColors.of(
        tester.element(find.byType(DabblerInputRow)),
      ).focusRing;
      final (ByteData, int) image = (await tester.runAsync(() async {
        final ui.Image i = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(shot))
            .toImage();
        return ((await i.toByteData())!, i.width);
      }))!;
      Color at(double x, double y) {
        final int o = (y.floor() * image.$2 + x.floor()) * 4;
        return Color.fromARGB(
          image.$1.getUint8(o + 3),
          image.$1.getUint8(o),
          image.$1.getUint8(o + 1),
          image.$1.getUint8(o + 2),
        );
      }

      expect(at(row.center.dx, row.top + 1), ring, reason: 'top');
      expect(at(row.center.dx, row.bottom - 1), ring, reason: 'bottom');
      expect(at(row.left - 3, row.center.dy), ring, reason: 'left');
      expect(at(row.right + 3, row.center.dy), ring, reason: 'right');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
