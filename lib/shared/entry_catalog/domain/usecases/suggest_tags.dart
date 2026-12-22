import 'search_text.dart';

/// Tags worth offering while the owner types in a Tags field (D15).
final class SuggestTags {
  const SuggestTags();

  static const limit = 5;
  static const _normalizer = SearchText();

  /// Up to [limit] of [allTags] that contain [typed] and are not yet in
  /// [alreadyOn]; those that start with it come first.
  List<String> call(
    List<String> allTags,
    String typed,
    List<String> alreadyOn,
  ) {
    final wanted = _normalizer.normalize(typed.trim()).text;
    if (wanted.isEmpty) return const [];
    final taken = {for (final tag in alreadyOn) tag.toLowerCase()};
    final starting = <String>[];
    final containing = <String>[];
    for (final tag in allTags) {
      if (taken.contains(tag.toLowerCase())) continue;
      final normalized = _normalizer.normalize(tag).text;
      if (normalized.startsWith(wanted)) {
        starting.add(tag);
      } else if (normalized.contains(wanted)) {
        containing.add(tag);
      }
    }
    return [...starting, ...containing].take(limit).toList();
  }
}
