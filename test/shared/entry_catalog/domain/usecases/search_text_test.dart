import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/search_text.dart';

void main() {
  const search = SearchText();

  test('ignores case', () {
    expect(search.normalize('Cloud PRACTITIONER').text, 'cloud practitioner');
  });

  test('removes tashkeel so spellings with and without it are equal', () {
    expect(search.normalize('أَحْمَد').text, search.normalize('احمد').text);
  });

  test('treats every alef form as the plain alef', () {
    for (final alef in ['ا', 'أ', 'إ', 'آ']) {
      expect(search.normalize('$alefبراهيم').text, 'ابراهيم');
    }
  });

  test('does not unify tatweel or teh marbuta with heh', () {
    expect(search.normalize('كـتاب').text, isNot('كتاب'));
    expect(
      search.normalize('مدرسة').text,
      isNot(search.normalize('مدرسه').text),
    );
  });

  test('keeps the original offset of every normalized character', () {
    final normalized = search.normalize('أَحْمَد');

    expect(normalized.text, 'احمد');
    expect(normalized.offsets, [0, 2, 4, 6]);
  });

  test('keeps Latin text and digits as they are apart from case', () {
    expect(search.normalize('ABC-123 é').text, 'abc-123 é');
  });
}
