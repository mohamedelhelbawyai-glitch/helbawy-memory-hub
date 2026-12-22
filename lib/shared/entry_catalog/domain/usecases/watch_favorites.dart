import '../../../../core/result.dart';
import '../entities/indexed_entry.dart';
import 'watch_entry_index.dart';

/// The starred entries of every type, newest updated first, at most [limit].
final class WatchFavorites {
  const WatchFavorites(this._watchIndex);

  static const homeLimit = 4;

  final WatchEntryIndex _watchIndex;

  Stream<Result<List<IndexedEntry>>> call({int limit = homeLimit}) =>
      _watchIndex().map(
        (result) => switch (result) {
          Success(:final value) => Success(_favoritesOf(value, limit)),
          Failed(:final failure) => Failed(failure),
        },
      );

  List<IndexedEntry> _favoritesOf(List<IndexedEntry> index, int limit) {
    final favorites = [
      for (final entry in index)
        if (entry.isFavorite) entry,
    ]..sort(_newestFirst);
    return favorites.take(limit).toList();
  }

  int _newestFirst(IndexedEntry a, IndexedEntry b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated != 0 ? updated : b.ref.id.compareTo(a.ref.id);
  }
}
