/// Text direction for user-written content (KAN-1102).
///
/// A post, a venue's name or address, or a game, meetup or class title is
/// written by a person in whatever language they chose, so it takes its
/// direction from its own first strong character (the Unicode
/// "first strong" rule, UAX #9 P2/P3), not from the UI locale. An English
/// post in the Arabic app reads left to right; an Arabic title in the
/// English app reads right to left. Labels the app places next to that text
/// keep the locale's direction: only the content itself is wrapped.
library;

import 'package:flutter/widgets.dart';

/// The direction of user-written text.
abstract final class DabblerBidi {
  /// A letter in any script.
  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  /// True for a code point of a right-to-left script (Hebrew, Arabic,
  /// Syriac, Thaana, NKo, Samaritan, Mandaic, the Arabic presentation forms
  /// and the RTL supplementary blocks).
  static bool _isRtl(int c) =>
      (c >= 0x0590 && c <= 0x08FF) ||
      (c >= 0xFB1D && c <= 0xFDFF) ||
      (c >= 0xFE70 && c <= 0xFEFF) ||
      (c >= 0x10800 && c <= 0x10FFF) ||
      (c >= 0x1E800 && c <= 0x1EFFF);

  /// The direction of [text]'s first strong character; null when it has
  /// none (empty, digits, punctuation, emoji only).
  static TextDirection? firstStrong(String? text) {
    if (text == null) return null;
    for (final int c in text.runes) {
      // An isolate or embedding control starts a nested run: P2 skips it.
      if (c == 0x2066 || c == 0x2067 || c == 0x2068) {
        continue;
      }
      if (c == 0x200F) return TextDirection.rtl; // RLM
      if (c == 0x200E) return TextDirection.ltr; // LRM
      if (_isRtl(c)) {
        // Arabic-Indic digits and the Arabic punctuation are weak.
        if ((c >= 0x0660 && c <= 0x0669) || (c >= 0x06F0 && c <= 0x06F9)) {
          continue;
        }
        if (_letter.hasMatch(String.fromCharCode(c))) return TextDirection.rtl;
        continue;
      }
      if (_letter.hasMatch(String.fromCharCode(c))) return TextDirection.ltr;
    }
    return null;
  }

  /// [text]'s own direction, else [fallback] (the locale's).
  static TextDirection of(String? text, TextDirection fallback) =>
      firstStrong(text) ?? fallback;
}

/// Lays [child] out in [text]'s own direction (see [DabblerBidi]) and puts
/// it at that direction's start. When the text reads the locale's way,
/// [child] is returned untouched.
///
/// Wrap only the widget that draws the user's text, never the labels
/// around it.
class DabblerContentDirection extends StatelessWidget {
  /// Wraps [child], which draws [text].
  const DabblerContentDirection({
    super.key,
    required this.text,
    required this.child,
    this.align = true,
  });

  /// The user-written text [child] draws.
  final String? text;

  final Widget child;

  /// Whether [child] moves to the content direction's start. Off for a text
  /// that shrink-wraps beside an icon in a row, where only the reading
  /// order changes.
  final bool align;

  @override
  Widget build(BuildContext context) {
    final TextDirection ambient = Directionality.of(context);
    final TextDirection own = DabblerBidi.of(text, ambient);
    if (own == ambient) return child;
    if (!align) return Directionality(textDirection: own, child: child);
    return Directionality(
      textDirection: own,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: child,
      ),
    );
  }
}
