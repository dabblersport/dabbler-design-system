/// The browser's focus and the app's (KAN-1140). Runs in a browser only:
/// `flutter test --platform chrome test/interaction/dom_focus_web_test.dart`.
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:dabbler_design_system/src/interaction/dom_focus_web.dart';
import 'package:flutter_test/flutter_test.dart';

JSObject get _document => globalContext['document']! as JSObject;

/// A control as Flutter's web engine puts it in the page for screen readers.
JSObject _control(void Function(String event) heard) {
  final JSObject e = _document.callMethod(
    'createElement'.toJS,
    'flt-semantics'.toJS,
  );
  e.callMethod('setAttribute'.toJS, 'flt-tappable'.toJS, ''.toJS);
  e.callMethod('setAttribute'.toJS, 'tabindex'.toJS, '0'.toJS);
  for (final String type in <String>['focus', 'click']) {
    e.callMethod(
      'addEventListener'.toJS,
      type.toJS,
      ((JSObject _) => heard(type)).toJS,
    );
  }
  (_document['body']! as JSObject).callMethod('appendChild'.toJS, e);
  addTearDown(() => e.callMethod('remove'.toJS));
  return e;
}

void main() {
  test('the control the engine focuses in a page that opened is told to the '
      'app, unless the app has a control of its own', () async {
    bool nothing = true;
    int moved = 0;
    listenToDom(
      onPointerDown: () {},
      onMouseDown: () {},
      nothingFocused: () => nothing,
      onKeyboardMoved: () => moved++,
    );
    final List<String> heard = <String>[];
    Future<void> open() async {
      heard.clear();
      _control(heard.add).callMethod('focus'.toJS);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    // A site that just loaded: told by the key that presses it.
    await open();
    expect(heard, <String>['focus']);
    pressDomFocus();
    expect(heard, <String>['focus', 'click']);

    domKeyDown();
    await open();
    expect(heard, <String>['focus', 'focus']);
    expect(moved, 1);

    nothing = false;
    await open();
    expect(heard, <String>['focus']);
    // The app has the control already, and its ring stays (KAN-1142): a key
    // closed the page over the control, and the engine focused it again.
    expect(moved, 2);
  });
}
