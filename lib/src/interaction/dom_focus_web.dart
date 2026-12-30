import 'dart:async';
import 'dart:js_interop';

@JS('document')
external _Document get _document;

extension type _Document(JSObject _) implements JSObject {
  external _Element? get activeElement;
  external void addEventListener(
    String type,
    JSFunction listener,
    bool capture,
  );
}

extension type _Element(JSObject _) implements JSObject {
  external bool hasAttribute(String name);
  external bool dispatchEvent(_Event event);
  external void click();
}

@JS('Event')
extension type _Event._(JSObject _) implements JSObject {
  external _Event(String type);
  external String? get pointerType;
}

/// Whether the last thing pressed was a key; null before anything was.
bool? _keyLast;

/// The control the browser's focus is on, or null.
_Element? get _focused {
  final _Element? element = _document.activeElement;
  return element != null && element.hasAttribute('flt-tappable')
      ? element
      : null;
}

/// Keeps the app's focus with the browser's. Calls [onPointerDown] when the page
/// is pressed, before the browser moves its focus, and [onMouseDown] too when a
/// mouse did it.
///
/// When a page or a dialog opens and nothing in it asks for the focus, Flutter's
/// web engine puts the browser's focus on its first control, for screen
/// readers, and doesn't tell the app. The app then has [nothingFocused]: Enter
/// and Space on that control did nothing, and Tab started from the top of the
/// page (KAN-1140). The control's own `focus` listener tells the app when the
/// event comes from anywhere but the engine, so it is sent again.
///
/// The app isn't told of the control a freshly loaded site starts on, so that
/// the first Tab still goes to the top of the page: see [pressDomFocus].
/// [onKeyboardMoved] is called when a key brought the browser's focus to a
/// control, also one the app has focused already: closing a page with a key puts
/// both back on the control that opened it, and the browser's part hid its ring
/// (KAN-1142).
void listenToDom({
  required void Function() onPointerDown,
  required void Function() onMouseDown,
  required bool Function() nothingFocused,
  required void Function() onKeyboardMoved,
}) {
  void pointerDown(_Event event) {
    _keyLast = false;
    onPointerDown();
    if (event.pointerType == 'mouse') onMouseDown();
  }

  void focusIn(_Event _) {
    if (_keyLast == null) return;
    // The app's own focus settles first.
    Timer.run(() {
      final _Element? element = _focused;
      if (element == null) return;
      if (_keyLast!) onKeyboardMoved();
      if (nothingFocused()) element.dispatchEvent(_Event('focus'));
    });
  }

  _document
    ..addEventListener('pointerdown', pointerDown.toJS, true)
    ..addEventListener('focusin', focusIn.toJS, true);
}

/// A key was pressed.
void domKeyDown() => _keyLast = true;

/// Presses the control the browser's focus is on. Only when the app has nothing
/// focused, or it would be pressed twice.
void pressDomFocus() => _focused?.click();
