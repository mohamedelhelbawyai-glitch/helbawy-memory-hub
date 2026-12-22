import '../entities/entry_group.dart';
import '../entities/entry_type.dart';
import '../entities/indexed_entry.dart';
import '../entities/search_hit.dart';

/// Every entry carrying [tag], grouped by type, ignoring case (D16).
final class FindEntriesByTag {
  const FindEntriesByTag();

  static const _previewLength = 80;

  List<EntryGroup> call(List<IndexedEntry> index, String tag) {
    final wanted = tag.trim().toLowerCase();
    final tagged = [
      for (final entry in index)
        if (entry.tags.any((tag) => tag.toLowerCase() == wanted)) entry,
    ];
    return [
      for (final type in EntryType.values)
        if (tagged.any((entry) => entry.ref.type == type))
          EntryGroup(
            type: type,
            hits: [
              for (final entry in _newestFirst(
                tagged.where((entry) => entry.ref.type == type).toList(),
              ))
                _hitFor(entry),
            ],
          ),
    ];
  }

  List<IndexedEntry> _newestFirst(List<IndexedEntry> entries) =>
      entries..sort((a, b) {
        final updated = b.updatedAt.compareTo(a.updatedAt);
        return updated != 0 ? updated : b.ref.id.compareTo(a.ref.id);
      });

  SearchHit _hitFor(IndexedEntry entry) {
    final oneLine = entry.preview.replaceAll(RegExp(r'\s+'), ' ').trim();
    return SearchHit(
      entry: entry,
      titleMatches: const [],
      previewText: oneLine.length > _previewLength
          ? oneLine.substring(0, _previewLength)
          : oneLine,
      previewMatches: const [],
    );
  }
}
