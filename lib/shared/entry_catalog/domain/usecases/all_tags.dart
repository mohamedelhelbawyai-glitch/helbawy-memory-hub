import '../entities/indexed_entry.dart';

/// Every tag in use across all types. Tags that differ only in case are one
/// tag, written the way most entries write it; most used first (D15).
final class AllTags {
  const AllTags();

  List<String> call(List<IndexedEntry> index) {
    final spellings = <String, Map<String, int>>{};
    for (final entry in index) {
      for (final tag in entry.tags) {
        final byCase = spellings.putIfAbsent(tag.toLowerCase(), () => {});
        byCase[tag] = (byCase[tag] ?? 0) + 1;
      }
    }
    final tags = [
      for (final byCase in spellings.values)
        (spelling: _mostUsed(byCase), uses: byCase.values.fold(0, _sum)),
    ];
    tags.sort((a, b) {
      final uses = b.uses.compareTo(a.uses);
      return uses != 0 ? uses : a.spelling.compareTo(b.spelling);
    });
    return [for (final tag in tags) tag.spelling];
  }

  int _sum(int total, int uses) => total + uses;

  String _mostUsed(Map<String, int> byCase) {
    final spellings = byCase.keys.toList()
      ..sort((a, b) {
        final uses = byCase[b]!.compareTo(byCase[a]!);
        return uses != 0 ? uses : a.compareTo(b);
      });
    return spellings.first;
  }
}
