import 'package:dabbler_design_system/dabbler_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The frame's body width: 393 less the 20 gutters.
const double bodyWidth = 353;

/// The dark active colours the creation body renders under.
DabblerColors darkActive() => DabblerColors.resolve(
  theme: DabblerTheme.active,
  brightness: Brightness.dark,
);

/// [child] in the dark active theme, [width] wide, at [direction].
Widget creationHost(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = bodyWidth,
}) {
  return MaterialApp(
    theme: ThemeData(
      brightness: Brightness.dark,
      extensions: <ThemeExtension<dynamic>>[darkActive()],
    ),
    home: Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

/// A full 393×852 frame for a [DabblerCreationFlowPage].
Widget frameHost(Widget page, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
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
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 393, height: 852, child: page),
      ),
    ),
  );
}

/// The style of the class flow.
final DabblerCreationStyle activeStyle = DabblerCreationStyle.forTheme(
  DabblerTheme.active,
);

/// The resolved style of the [Text] matching [text].
TextStyle textStyle(WidgetTester tester, Finder text) =>
    tester.widget<Text>(text).style!;

/// Sizes the test view to the 393×852 frame.
void useFrame(WidgetTester t) {
  t.view.physicalSize = const Size(393, 852);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}
