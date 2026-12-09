import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/entities/note_type.dart';

/// Translates between SQLite rows and [Note] entities.
abstract final class NoteRowModel {
  static Map<String, Object?> newRowOf(NoteDraft draft, int now) => {
    ...rowOf(draft, now),
    'is_favorite': 0,
    'created_at': now,
  };

  /// The values of an edit, keeping `created_at` and `is_favorite`.
  static Map<String, Object?> rowOf(NoteDraft draft, int now) => {
    'title': draft.title,
    'body': draft.body,
    'note_type': draft.type.name,
    'updated_at': now,
  };

  static Note noteOf(Map<String, Object?> row, {required List<String> tags}) =>
      Note(
        id: row['id']! as int,
        title: row['title']! as String,
        body: row['body']! as String,
        type: NoteType.values.byName(row['note_type']! as String),
        tags: tags,
        isFavorite: (row['is_favorite']! as int) == 1,
        createdAt: _decodeTime(row['created_at']! as int),
        updatedAt: _decodeTime(row['updated_at']! as int),
      );

  static DateTime _decodeTime(int epochMilliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
}
