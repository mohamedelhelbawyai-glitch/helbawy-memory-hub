import 'package:equatable/equatable.dart';

import 'indexed_entry.dart';
import 'match_range.dart';

/// One matching entry with the spans to highlight in what is shown.
final class SearchHit extends Equatable {
  const SearchHit({
    required this.entry,
    required this.titleMatches,
    required this.previewText,
    required this.previewMatches,
  });

  final IndexedEntry entry;
  final List<MatchRange> titleMatches;

  /// One line taken from the entry's preview, with the first match in view.
  final String previewText;
  final List<MatchRange> previewMatches;

  @override
  List<Object?> get props => [entry, titleMatches, previewText, previewMatches];
}
