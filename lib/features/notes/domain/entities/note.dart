import 'note_type.dart';

/// A permanent note stored on this device.
final class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.tags,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String body;
  final NoteType type;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({
    int? id,
    String? title,
    String? body,
    NoteType? type,
    List<String>? tags,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    type: type ?? this.type,
    tags: tags ?? this.tags,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Note &&
      other.id == id &&
      other.title == title &&
      other.body == body &&
      other.type == type &&
      other.isFavorite == isFavorite &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    body,
    type,
    isFavorite,
    createdAt,
    updatedAt,
    Object.hashAll(tags),
  );
}
