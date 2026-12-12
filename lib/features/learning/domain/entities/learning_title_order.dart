import 'learning_text.dart';

/// A to Z for titles and tags that mix English and Arabic, without a collation
/// package.
///
/// Texts starting with a letter of the app language's script come first, then
/// texts in the other of the two scripts, then everything else (digits,
/// punctuation, emoji, other scripts). Inside a group, texts compare by their
/// [keyOf] with Arabic letter variants folded, code point by code point.
enum LearningTitleOrder {
  latinFirst,
  arabicFirst;

  int compare(String a, String b) {
    final first = _foldedKeyOf(a);
    final second = _foldedKeyOf(b);
    final byScript = _rankOf(first).compareTo(_rankOf(second));
    return byScript != 0 ? byScript : _compareCodePoints(first, second);
  }

  int _rankOf(List<int> key) {
    if (key.isEmpty) return _otherRank;
    final first = key.first;
    if (_isLatinLetter(first)) return this == latinFirst ? 0 : 1;
    if (_isArabicLetter(first)) return this == arabicFirst ? 0 : 1;
    return _otherRank;
  }

  static const _otherRank = 2;

  static const _foldedArabic = {
    0x0623: 0x0627, // أ → ا
    0x0625: 0x0627, // إ → ا
    0x0622: 0x0627, // آ → ا
    0x0671: 0x0627, // ٱ → ا
    0x0629: 0x0647, // ة → ه
    0x0649: 0x064A, // ى → ي
  };

  static List<int> _foldedKeyOf(String text) => [
    for (final rune in keyOf(text).runes) _foldedArabic[rune] ?? rune,
  ];

  static int _compareCodePoints(List<int> a, List<int> b) {
    final shared = a.length < b.length ? a.length : b.length;
    for (var index = 0; index < shared; index++) {
      final difference = a[index] - b[index];
      if (difference != 0) return difference.sign;
    }
    return a.length.compareTo(b.length);
  }

  static bool _isLatinLetter(int rune) =>
      _within(rune, 0x41, 0x5A) ||
      _within(rune, 0x61, 0x7A) ||
      (_within(rune, 0xC0, 0x24F) && rune != 0xD7 && rune != 0xF7) ||
      _within(rune, 0x1E00, 0x1EFF);

  static bool _isArabicLetter(int rune) =>
      _within(rune, 0x0620, 0x064A) ||
      _within(rune, 0x066E, 0x06D3) ||
      rune == 0x06D5 ||
      _within(rune, 0x06EE, 0x06EF) ||
      _within(rune, 0x06FA, 0x06FF) ||
      _within(rune, 0x0750, 0x077F) ||
      _within(rune, 0x08A0, 0x08FF) ||
      _within(rune, 0xFB50, 0xFDFF) ||
      _within(rune, 0xFE70, 0xFEFC);

  static bool _within(int rune, int first, int last) =>
      rune >= first && rune <= last;
}
