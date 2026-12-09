import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/entities/note_markdown.dart';

void main() {
  group('parse', () {
    test(
      'parses headings, paragraphs, lists, bold, italic, nested, and links',
      () {
        const source = '''
# Main Heading
## Sub Heading
### Small Heading

Paragraph with **bold**, *italic*, ***both***, **bold *and italic***, and [Docs](https://example.com/docs).

- Dash bullet
* Star bullet
+ Plus bullet

1. First item
2. Second item
''';

        final blocks = NoteMarkdown.parse(source);

        expect(blocks, hasLength(9));
        expect(
          blocks[0],
          isA<NoteHeadingBlock>()
              .having((b) => b.level, 'level', 1)
              .having(
                (b) => b.spans.single,
                'span',
                const NotePlainSpan('Main Heading'),
              ),
        );
        expect(
          blocks[1],
          isA<NoteHeadingBlock>().having((b) => b.level, 'level', 2),
        );
        expect(
          blocks[2],
          isA<NoteHeadingBlock>().having((b) => b.level, 'level', 3),
        );

        final paragraph = blocks[3] as NoteParagraphBlock;
        expect(
          paragraph.spans,
          contains(const NoteBoldSpan([NotePlainSpan('bold')])),
        );
        expect(
          paragraph.spans,
          contains(const NoteItalicSpan([NotePlainSpan('italic')])),
        );
        expect(
          paragraph.spans,
          contains(
            const NoteBoldSpan([
              NotePlainSpan('bold '),
              NoteItalicSpan([NotePlainSpan('and italic')]),
            ]),
          ),
        );
        expect(
          paragraph.spans,
          contains(
            const NoteLinkSpan(label: 'Docs', url: 'https://example.com/docs'),
          ),
        );

        expect(blocks[4], isA<NoteBulletItemBlock>());
        expect(blocks[5], isA<NoteBulletItemBlock>());
        expect(blocks[6], isA<NoteBulletItemBlock>());
        expect(
          blocks[7],
          isA<NoteNumberedItemBlock>().having((b) => b.number, 'number', 1),
        );
        expect(
          blocks[8],
          isA<NoteNumberedItemBlock>().having((b) => b.number, 'number', 2),
        );
      },
    );

    test('treats unmatched markers and non-http(s) links as plain text', () {
      const source =
          'Keep *unclosed and **unmatched and [bad](javascript:alert(1)) and [ok](http://a.b)';

      final blocks = NoteMarkdown.parse(source);
      final paragraph = blocks.single as NoteParagraphBlock;

      expect(paragraph.spans, [
        const NotePlainSpan(
          'Keep *unclosed and **unmatched and [bad](javascript:alert(1)) and ',
        ),
        const NoteLinkSpan(label: 'ok', url: 'http://a.b'),
      ]);
    });
  });

  group('plainTextPreview', () {
    test('returns empty string for empty or whitespace body', () {
      expect(NoteMarkdown.plainTextPreview(''), '');
      expect(NoteMarkdown.plainTextPreview('  \n\t '), '');
    });

    test('strips markdown markers and unwraps links', () {
      const body = '''
## Weekly **Plan**
- *Buy* [groceries](https://shop.example.com)
1. Call home
''';

      expect(
        NoteMarkdown.plainTextPreview(body),
        'Weekly Plan\nBuy groceries\nCall home',
      );
    });
  });

  group('autoTitleOf', () {
    test('extracts first non-whitespace line stripped of markers and capped at 60 runes without ellipsis', () {
      expect(
        NoteMarkdown.autoTitleOf(
          '\n  \n## **Hello** [World](https://example.com)\nSecond',
        ),
        'Hello World',
      );
      expect(NoteMarkdown.autoTitleOf('- *Bullet* item'), 'Bullet item');
      expect(NoteMarkdown.autoTitleOf('1. Numbered item'), 'Numbered item');

      final longLine = '${'x' * 59}😀rest';
      final title = NoteMarkdown.autoTitleOf(longLine);
      expect(title.runes.length, 60);
      expect(title, '${'x' * 59}😀');
      expect(title.endsWith('...'), isFalse);

      final arabic =
          'ملاحظة مهمة جدًا عن مشروع التطوير الجديد لهذا الأسبوع والقادم أيضًا';
      final arabicTitle = NoteMarkdown.autoTitleOf(arabic);
      expect(arabicTitle.runes.length, 60);
    });
  });

  group('toolbar transforms', () {
    test('heading toggles # prefix on current line and updates cursor', () {
      final added = NoteMarkdown.applyFormat(
        text: 'Hello\nWorld',
        selectionStart: 7,
        selectionEnd: 7,
        action: NoteFormatAction.heading,
      );
      expect(added.text, 'Hello\n# World');
      expect(added.selectionStart, 9);
      expect(added.selectionEnd, 9);

      final removed = NoteMarkdown.applyFormat(
        text: added.text,
        selectionStart: added.selectionStart,
        selectionEnd: added.selectionEnd,
        action: NoteFormatAction.heading,
      );
      expect(removed.text, 'Hello\nWorld');
      expect(removed.selectionStart, 7);
      expect(removed.selectionEnd, 7);
    });

    test('bold wraps/unwraps selection and handles collapsed cursor', () {
      final wrapped = NoteMarkdown.applyFormat(
        text: 'hello world',
        selectionStart: 6,
        selectionEnd: 11,
        action: NoteFormatAction.bold,
      );
      expect(wrapped.text, 'hello **world**');
      expect(wrapped.selectionStart, 8);
      expect(wrapped.selectionEnd, 13);

      final unwrapped = NoteMarkdown.applyFormat(
        text: wrapped.text,
        selectionStart: wrapped.selectionStart,
        selectionEnd: wrapped.selectionEnd,
        action: NoteFormatAction.bold,
      );
      expect(unwrapped.text, 'hello world');
      expect(unwrapped.selectionStart, 6);
      expect(unwrapped.selectionEnd, 11);

      final collapsed = NoteMarkdown.applyFormat(
        text: 'ab',
        selectionStart: 1,
        selectionEnd: 1,
        action: NoteFormatAction.bold,
      );
      expect(collapsed.text, 'a****b');
      expect(collapsed.selectionStart, 3);
      expect(collapsed.selectionEnd, 3);
    });

    test('italic wraps/unwraps selection and handles collapsed cursor', () {
      final wrapped = NoteMarkdown.applyFormat(
        text: 'hello world',
        selectionStart: 0,
        selectionEnd: 5,
        action: NoteFormatAction.italic,
      );
      expect(wrapped.text, '*hello* world');
      expect(wrapped.selectionStart, 1);
      expect(wrapped.selectionEnd, 6);

      final unwrapped = NoteMarkdown.applyFormat(
        text: wrapped.text,
        selectionStart: wrapped.selectionStart,
        selectionEnd: wrapped.selectionEnd,
        action: NoteFormatAction.italic,
      );
      expect(unwrapped.text, 'hello world');
      expect(unwrapped.selectionStart, 0);
      expect(unwrapped.selectionEnd, 5);
    });

    test('bulleted and numbered lists toggle across selected lines', () {
      final bulleted = NoteMarkdown.applyFormat(
        text: 'One\nTwo',
        selectionStart: 0,
        selectionEnd: 7,
        action: NoteFormatAction.bulletList,
      );
      expect(bulleted.text, '- One\n- Two');

      final unbulleted = NoteMarkdown.applyFormat(
        text: bulleted.text,
        selectionStart: 0,
        selectionEnd: bulleted.text.length,
        action: NoteFormatAction.bulletList,
      );
      expect(unbulleted.text, 'One\nTwo');

      final numbered = NoteMarkdown.applyFormat(
        text: 'One\nTwo',
        selectionStart: 0,
        selectionEnd: 7,
        action: NoteFormatAction.numberedList,
      );
      expect(numbered.text, '1. One\n2. Two');

      final unnumbered = NoteMarkdown.applyFormat(
        text: numbered.text,
        selectionStart: 0,
        selectionEnd: numbered.text.length,
        action: NoteFormatAction.numberedList,
      );
      expect(unnumbered.text, 'One\nTwo');
    });

    test('insertLink inserts [label](url) and places cursor after link', () {
      final result = NoteMarkdown.insertLink(
        text: 'Check docs here',
        selectionStart: 6,
        selectionEnd: 10,
        url: 'https://example.com',
        label: 'guide',
      );
      expect(result.text, 'Check [guide](https://example.com) here');
      expect(result.selectionStart, 34);
      expect(result.selectionEnd, 34);
    });
  });
}
