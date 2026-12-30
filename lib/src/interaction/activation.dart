import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The actions that press a control from the keyboard.
///
/// Space sends an [ActivateIntent] everywhere. Enter sends one too, except in
/// a browser, where it sends a [ButtonActivateIntent]. A control that answers
/// only the first ignores Enter on the web (KAN-1140), so every pressable takes
/// its actions from here.
///
/// Holding the key presses once, unless [repeats].
Map<Type, Action<Intent>> dabblerActivateActions(
  VoidCallback onActivate, {
  bool repeats = false,
}) {
  void press() {
    if (DabblerActivation.claim() || repeats) onActivate();
  }

  return <Type, Action<Intent>>{
    ActivateIntent: _PressAction<ActivateIntent>(press),
    ButtonActivateIntent: _PressAction<ButtonActivateIntent>(press),
  };
}

/// Presses the control, unless the key is for a text field inside it: a card
/// with a field in it is not pressed by a space in the text.
class _PressAction<T extends Intent> extends Action<T> {
  _PressAction(this.press);

  final VoidCallback press;

  @override
  bool isEnabled(T intent) => !DabblerActivation.typing;

  @override
  void invoke(T intent) => press();
}

/// Tells a fresh press of Enter or Space from the repeats of a held one.
abstract final class DabblerActivation {
  static final Set<LogicalKeyboardKey> _keys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  /// Whether [key] presses a control.
  static bool isKey(LogicalKeyboardKey key) => _keys.contains(key);

  /// The keys whose press has been used, until they are let go.
  static Set<LogicalKeyboardKey> _used = <LogicalKeyboardKey>{};

  /// Whether the keyboard is in a text field, which keeps Enter and Space.
  static bool get typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  /// Whether this press has not been used yet; uses it. A press that opens
  /// something calls this too, so that holding the key does not also press what
  /// takes the focus next. True when no activation key is down, as for an
  /// intent sent from code.
  static bool claim() {
    final Set<LogicalKeyboardKey> down = HardwareKeyboard
        .instance
        .logicalKeysPressed
        .intersection(_keys);
    if (down.isEmpty) return true;
    final bool fresh = !_used.containsAll(down);
    _used = down;
    HardwareKeyboard.instance
      ..removeHandler(_onKey)
      ..addHandler(_onKey);
    return fresh;
  }

  static bool _onKey(KeyEvent event) {
    if (event is! KeyRepeatEvent) _used.remove(event.logicalKey);
    if (_used.isEmpty) HardwareKeyboard.instance.removeHandler(_onKey);
    return false;
  }
}
