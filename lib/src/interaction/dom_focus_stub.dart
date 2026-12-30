/// Nothing to listen to outside a browser. See `dom_focus_web.dart`.
void listenToDom({
  required void Function() onPointerDown,
  required void Function() onMouseDown,
  required bool Function() nothingFocused,
  required void Function() onKeyboardMoved,
}) {}

/// See [listenToDom].
void domKeyDown() {}

/// See [listenToDom].
void pressDomFocus() {}
