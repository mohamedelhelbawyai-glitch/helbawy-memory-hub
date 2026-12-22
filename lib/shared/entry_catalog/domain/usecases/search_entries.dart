import '../entities/entry_group.dart';
import '../entities/entry_type.dart';
import '../entities/indexed_entry.dart';
import '../entities/match_range.dart';
import '../entities/search_hit.dart';
import 'search_text.dart';

/// Finds the entries that contain every typed word (D1, D2) and groups them by
/// type (D3).
final class SearchEntries {
  const SearchEntries();

  static const minimumLength = 2;
  static const _previewLength = 80;
  static const _previewLead = 20;
  static const _ellipsis = '…';
  static const _normalizer = SearchText();

  List<EntryGroup> call(List<IndexedEntry> index, String query) {
    final words = _wordsOf(query);
    if (query.trim().length < minimumLength || words.isEmpty) return const [];
    final hits = [
      for (final entry in index)
        if (_matchesEveryWord(entry, words)) _hitFor(entry, words),
    ];
    return [
      for (final type in EntryType.values)
        if (hits.any((hit) => hit.entry.ref.type == type))
          EntryGroup(
            type: type,
            hits: _newestFirst(
              hits.where((hit) => hit.entry.ref.type == type).toList(),
            ),
          ),
    ];
  }

  List<String> _wordsOf(String query) => _normalizer
      .normalize(query.trim())
      .text
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  bool _matchesEveryWord(IndexedEntry entry, List<String> words) => words.every(
    (word) =>
        entry.normalizedTitle.text.contains(word) ||
        entry.normalizedPreview.text.contains(word) ||
        entry.normalizedTags.any((tag) => tag.text.contains(word)),
  );

  List<SearchHit> _newestFirst(List<SearchHit> hits) => hits
    ..sort((a, b) {
      final updated = b.entry.updatedAt.compareTo(a.entry.updatedAt);
      return updated != 0 ? updated : b.entry.ref.id.compareTo(a.entry.ref.id);
    });

  SearchHit _hitFor(IndexedEntry entry, List<String> words) {
    final preview = _previewOf(entry, words);
    return SearchHit(
      entry: entry,
      titleMatches: _rangesOf(entry.normalizedTitle, words),
      previewText: preview.text,
      previewMatches: preview.matches,
    );
  }

  ({String text, List<MatchRange> matches}) _previewOf(
    IndexedEntry entry,
    List<String> words,
  ) {
    final oneLine = entry.preview.replaceAll(RegExp(r'\s+'), ' ').trim();
    final matches = _rangesOf(_normalizer.normalize(oneLine), words);
    final start = matches.isEmpty
        ? 0
        : (matches.first.start - _previewLead).clamp(0, oneLine.length);
    final end = (start + _previewLength).clamp(0, oneLine.length);
    final lead = start > 0 ? _ellipsis : '';
    final tail = end < oneLine.length ? _ellipsis : '';
    final shift = lead.length - start;
    return (
      text: '$lead${oneLine.substring(start, end)}$tail',
      matches: [
        for (final match in matches)
          if (match.start >= start && match.end <= end)
            MatchRange(match.start + shift, match.end + shift),
      ],
    );
  }

  /// Every place a word occurs, as spans of the original text, merged when
  /// they touch.
  List<MatchRange> _rangesOf(NormalizedText text, List<String> words) {
    final found = <MatchRange>[];
    for (final word in words) {
      var from = 0;
      while (true) {
        final at = text.text.indexOf(word, from);
        if (at < 0) break;
        found.add(
          MatchRange(text.offsets[at], text.offsets[at + word.length - 1] + 1),
        );
        from = at + word.length;
      }
    }
    found.sort((a, b) => a.start.compareTo(b.start));
    final merged = <MatchRange>[];
    for (final range in found) {
      if (merged.isNotEmpty && range.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add(
          MatchRange(last.start, range.end > last.end ? range.end : last.end),
        );
      } else {
        merged.add(range);
      }
    }
    return merged;
  }
}
