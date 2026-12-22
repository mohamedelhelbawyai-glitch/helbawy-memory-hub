import 'package:equatable/equatable.dart';

/// Text made comparable for matching, with where each character came from.
final class NormalizedText extends Equatable {
  const NormalizedText(this.text, this.offsets);

  final String text;

  /// `offsets[i]` is the index in the original text of `text[i]`.
  final List<int> offsets;

  @override
  List<Object?> get props => [text, offsets];
}

/// Makes Latin and Arabic text comparable: ignores case, removes tashkeel and
/// treats the alef forms as one letter. Nothing else is unified (D2).
final class SearchText {
  const SearchText();

  static const _tashkeelStart = 0x064B;
  static const _tashkeelEnd = 0x0652;
  static const _superscriptAlef = 0x0670;
  static const _alef = 'ا';
  static const _alefForms = {0x0622, 0x0623, 0x0625};

  NormalizedText normalize(String original) {
    final text = StringBuffer();
    final offsets = <int>[];
    for (var index = 0; index < original.length; index++) {
      final unit = original.codeUnitAt(index);
      if (_isTashkeel(unit)) continue;
      final mapped = _alefForms.contains(unit)
          ? _alef
          : String.fromCharCode(unit).toLowerCase();
      text.write(mapped);
      offsets.addAll(List.filled(mapped.length, index));
    }
    return NormalizedText(text.toString(), offsets);
  }

  bool _isTashkeel(int unit) =>
      (unit >= _tashkeelStart && unit <= _tashkeelEnd) ||
      unit == _superscriptAlef;
}
