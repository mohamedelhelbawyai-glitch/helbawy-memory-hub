import 'dart:ui';

import 'package:intl/intl.dart' show Bidi;

/// The direction of what the owner typed, or null to follow the screen.
TextDirection? typedTextDirection(String text) {
  if (Bidi.startsWithRtl(text)) return TextDirection.rtl;
  if (Bidi.startsWithLtr(text)) return TextDirection.ltr;
  return null;
}
