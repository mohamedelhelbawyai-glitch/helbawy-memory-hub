import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/validate_note.dart';
import 'package:my_hub/features/notes/domain/usecases/validate_note_link.dart';

void main() {
  const validateNote = ValidateNote();
  const validateLink = ValidateNoteLink();

  group('ValidateNote', () {
    test('returns contentRequired when both title and body are empty or whitespace', () {
      expect(validateNote(const NoteDraft()), {NoteError.contentRequired});
      expect(validateNote(const NoteDraft(title: '   ', body: '\n\t ')), {
        NoteError.contentRequired,
      });
    });

    test('passes when either title or body has non-whitespace content', () {
      expect(validateNote(const NoteDraft(title: 'Title')), isEmpty);
      expect(validateNote(const NoteDraft(body: 'Body')), isEmpty);
    });
  });

  group('ValidateNoteLink', () {
    test(
      'accepts http and https links with host containing dot and no spaces',
      () {
        expect(validateLink('https://example.com'), isTrue);
        expect(validateLink('HTTP://sub.example.org/path?q=1'), isTrue);
      },
    );

    test('rejects missing scheme, non-http scheme, whitespace, or host without dot', () {
      expect(validateLink(''), isFalse);
      expect(validateLink('example.com'), isFalse);
      expect(validateLink('ftp://example.com'), isFalse);
      expect(validateLink('javascript:alert(1)'), isFalse);
      expect(validateLink('https://localhost'), isFalse);
      expect(validateLink('https://example.com/with space'), isFalse);
    });
  });
}
