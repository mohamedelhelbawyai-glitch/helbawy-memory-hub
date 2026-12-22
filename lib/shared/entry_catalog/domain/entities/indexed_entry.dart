import 'package:equatable/equatable.dart';

import '../usecases/search_text.dart';
import 'entry_ref.dart';

/// What Search knows about one entry: enough to match and to show a row.
final class IndexedEntry extends Equatable {
  IndexedEntry({
    required this.ref,
    required this.title,
    required this.preview,
    required this.tags,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
  });

  final EntryRef ref;
  final String title;

  /// The type's second line: issuer, note body or goal area and reason.
  final String preview;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  late final NormalizedText normalizedTitle = const SearchText().normalize(
    title,
  );
  late final NormalizedText normalizedPreview = const SearchText().normalize(
    preview,
  );
  late final List<NormalizedText> normalizedTags = [
    for (final tag in tags) const SearchText().normalize(tag),
  ];

  @override
  List<Object?> get props => [
    ref,
    title,
    preview,
    tags,
    isFavorite,
    createdAt,
    updatedAt,
  ];
}
