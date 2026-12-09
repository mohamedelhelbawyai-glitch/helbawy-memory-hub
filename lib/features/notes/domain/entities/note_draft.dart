import 'note.dart';
import 'note_markdown.dart';
import 'note_type.dart';

/// The editable values of a new or existing note.
final class NoteDraft {
  const NoteDraft({
    this.noteId,
    this.title = '',
    this.body = '',
    this.type = NoteType.idea,
    this.tags = const [],
    this.updatedAt,
  });

  /// The values of a saved note, ready to edit.
  factory NoteDraft.of(Note note) => NoteDraft(
    noteId: note.id,
    title: note.title,
    body: note.body,
    type: note.type,
    tags: List.unmodifiable(note.tags),
  );

  static const maxTitleLength = 80;
  static const maxTags = 8;
  static const newDraftKey = 'new';

  static String editDraftKey(int noteId) => 'edit:$noteId';

  final int? noteId;
  final String title;
  final String body;
  final NoteType type;
  final List<String> tags;
  final DateTime? updatedAt;

  String get draftKey => noteId == null ? newDraftKey : editDraftKey(noteId!);

  bool get hasContent => title.trim().isNotEmpty || body.trim().isNotEmpty;

  static String limitTitle(String title) => title.runes.length <= maxTitleLength
      ? title
      : String.fromCharCodes(title.runes.take(maxTitleLength));

  /// Adds a tag unless it is empty, already there, or one too many.
  NoteDraft withTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1).trim();
    if (tag.isEmpty || tags.contains(tag) || tags.length >= maxTags) {
      return this;
    }
    return copyWith(tags: [...tags, tag]);
  }

  NoteDraft withoutTag(String tag) =>
      copyWith(tags: tags.where((other) => other != tag).toList());

  /// Trims the title, drops whitespace-only body, and fills an empty title
  /// from the body's first line when saving.
  NoteDraft resolvedForSave() {
    final trimmedTitle = limitTitle(title.trim());
    final resolvedBody = body.trim().isEmpty ? '' : body;
    final resolvedTitle = trimmedTitle.isEmpty && resolvedBody.isNotEmpty
        ? NoteMarkdown.autoTitleOf(resolvedBody)
        : trimmedTitle;
    return copyWith(title: resolvedTitle, body: resolvedBody);
  }

  NoteDraft copyWith({
    int? noteId,
    String? title,
    String? body,
    NoteType? type,
    List<String>? tags,
    DateTime? updatedAt,
  }) => NoteDraft(
    noteId: noteId ?? this.noteId,
    title: title ?? this.title,
    body: body ?? this.body,
    type: type ?? this.type,
    tags: tags ?? this.tags,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is NoteDraft &&
      other.noteId == noteId &&
      other.title == title &&
      other.body == body &&
      other.type == type &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode =>
      Object.hash(noteId, title, body, type, Object.hashAll(tags));
}
