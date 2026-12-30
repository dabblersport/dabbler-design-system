import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'activation.dart';
import 'dom_focus_stub.dart' if (dart.library.js_interop) 'dom_focus_web.dart';

/// Whether the person is using the keyboard, which is when a focus ring shows
/// (CSS `:focus-visible`).
///
/// Flutter's own [FocusHighlightMode] can't say: it counts a mouse as a
/// keyboard, so the ring stayed round a tab that was clicked (KAN-1138). A
/// finger changes nothing here: that mode already hides the ring for it.
abstract final class DabblerKeyboardFocus {
  static final ValueNotifier<bool> _inUse = ValueNotifier<bool>(true);
  static bool _started = false;

  /// True until a mouse presses something, and again from the next key.
  static ValueListenable<bool> get inUse {
    if (!_started) {
      _started = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
      // With a screen reader's tree in the page, a browser's click comes to the
      // app as an action and not as a pointer, after the focus has moved.
      listenToDom(
        onPointerDown: () => _keepRing(false),
        onMouseDown: _onMouse,
        nothingFocused: () => nothingFocused,
        onKeyboardMoved: () => _keepRing(true),
      );
      if (kIsWeb) HardwareKeyboard.instance.addHandler(_onBrowserKey);
    }
    return _inUse;
  }

  /// As before any press. A test drops the key handlers when it ends, so the next
  /// one would never hear that the keyboard is back.
  @visibleForTesting
  static void reset() => _inUse.value = true;

  /// Whether no control has the focus, only the page around them.
  @visibleForTesting
  static bool get nothingFocused {
    final FocusNode? node = FocusManager.instance.primaryFocus;
    return node == null || node is FocusScopeNode;
  }

  /// Flutter takes a focus that comes from the browser for a finger's and hides
  /// the rings. After a key opened a page it is the keyboard's: they stay until
  /// the next press.
  static void _keepRing(bool keep) {
    FocusManager.instance.highlightStrategy = keep
        ? FocusHighlightStrategy.alwaysTraditional
        : FocusHighlightStrategy.automatic;
  }

  /// Heard before the focused control gets the key.
  static bool _onBrowserKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    domKeyDown();
    _keepRing(false);
    if (DabblerActivation.isKey(event.logicalKey) &&
        nothingFocused &&
        DabblerActivation.claim()) {
      pressDomFocus();
    }
    return false;
  }

  static final Set<LogicalKeyboardKey> _modifiers = <LogicalKeyboardKey>{
    LogicalKeyboardKey.shiftLeft,
    LogicalKeyboardKey.shiftRight,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  static void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent &&
        (event.kind == PointerDeviceKind.mouse ||
            event.kind == PointerDeviceKind.trackpad)) {
      _onMouse();
    }
  }

  static void _onMouse() {
    HardwareKeyboard.instance
      ..removeHandler(_onKey)
      ..addHandler(_onKey);
    _inUse.value = false;
  }

  static bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent && !_modifiers.contains(event.logicalKey)) {
      HardwareKeyboard.instance.removeHandler(_onKey);
      _inUse.value = true;
    }
    return false;
  }
}
