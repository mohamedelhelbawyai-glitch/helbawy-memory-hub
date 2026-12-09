import 'dart:convert';

import '../../domain/entities/note_draft.dart';
import '../../domain/entities/note_type.dart';

/// Translates between SQLite `note_drafts` rows and [NoteDraft] entities.
abstract final class NoteDraftRowModel {
  static Map<String, Object?> rowOf(NoteDraft draft, int now) => {
    'draft_key': draft.draftKey,
    'note_id': draft.noteId,
    'title': draft.title,
    'body': draft.body,
    'note_type': draft.type.name,
    'tags_json': jsonEncode(draft.tags),
    'updated_at': now,
  };

  static NoteDraft draftOf(Map<String, Object?> row) {
    final rawTags = jsonDecode(row['tags_json']! as String) as List<Object?>;
    return NoteDraft(
      noteId: row['note_id'] as int?,
      title: row['title']! as String,
      body: row['body']! as String,
      type: NoteType.values.byName(row['note_type']! as String),
      tags: List.unmodifiable([for (final tag in rawTags) tag! as String]),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    );
  }
}
