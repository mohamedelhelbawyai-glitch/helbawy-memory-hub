import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/entities/note.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';

void main() {
  test('defaults to idea type, new draftKey, and empty content', () {
    const draft = NoteDraft();

    expect(draft.type, NoteType.idea);
    expect(draft.draftKey, 'new');
    expect(draft.noteId, isNull);
    expect(draft.tags, isEmpty);
    expect(draft.hasContent, isFalse);
  });

  test('derives edit draftKey and initial values from a Note', () {
    final note = Note(
      id: 42,
      title: 'Meeting notes',
      body: 'Discussed roadmap',
      type: NoteType.work,
      tags: const ['q1', 'plan'],
      isFavorite: true,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 2),
    );

    final draft = NoteDraft.of(note);

    expect(draft.noteId, 42);
    expect(draft.draftKey, 'edit:42');
    expect(draft.title, 'Meeting notes');
    expect(draft.body, 'Discussed roadmap');
    expect(draft.type, NoteType.work);
    expect(draft.tags, ['q1', 'plan']);
    expect(draft.hasContent, isTrue);
  });

  test('limitTitle caps at 80 runes without splitting emoji', () {
    final eightyOne = '${'a' * 79}😀!';
    final limited = NoteDraft.limitTitle(eightyOne);

    expect(limited.runes.length, 80);
    expect(limited, '${'a' * 79}😀');
  });

  test('hasContent ignores whitespace-only title and body', () {
    expect(const NoteDraft(title: '   \n\t ').hasContent, isFalse);
    expect(const NoteDraft(body: '  \n  ').hasContent, isFalse);
    expect(const NoteDraft(title: ' Hi ').hasContent, isTrue);
    expect(const NoteDraft(body: ' Body ').hasContent, isTrue);
  });

  group('tags', () {
    test(
      'trims, strips one leading #, ignores empty/duplicates, and caps at 8',
      () {
        var draft = const NoteDraft()
            .withTag('  #dart  ')
            .withTag('  ')
            .withTag('#')
            .withTag('dart')
            .withTag('Dart');

        expect(draft.tags, ['dart', 'Dart']);

        for (var i = 0; i < 10; i++) {
          draft = draft.withTag('tag-$i');
        }
        expect(draft.tags.length, 8);

        final removed = draft.withoutTag('dart');
        expect(removed.tags.contains('dart'), isFalse);
        expect(removed.tags.length, 7);
      },
    );
  });

  test(
    'resolvedForSave auto-titles blank title and clears whitespace body',
    () {
      const bodyOnly = NoteDraft(body: '# First line title\nSecond line');
      expect(bodyOnly.resolvedForSave().title, 'First line title');
      expect(
        bodyOnly.resolvedForSave().body,
        '# First line title\nSecond line',
      );

      const titleOnly = NoteDraft(title: '  My Title  ', body: '  \n  ');
      expect(titleOnly.resolvedForSave().title, 'My Title');
      expect(titleOnly.resolvedForSave().body, '');
    },
  );

  test('equality ignores updatedAt timestamp for edit dirty detection', () {
    final a = NoteDraft(
      noteId: 7,
      title: 'Title',
      body: 'Body',
      type: NoteType.personal,
      tags: const ['a'],
      updatedAt: DateTime(2026, 1, 1),
    );
    final b = NoteDraft(
      noteId: 7,
      title: 'Title',
      body: 'Body',
      type: NoteType.personal,
      tags: const ['a'],
      updatedAt: DateTime(2026, 1, 2),
    );

    expect(a, equals(b));
    expect(a.hashCode, b.hashCode);
  });
}
