import '../../../../shared/list_query/domain/entities/list_filters.dart';
import '../../../../shared/list_query/domain/entities/list_ordering.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import 'note.dart';

/// What the Notes list shows: narrowed by search and filters, in the order the
/// owner chose. With no sort chosen the list keeps its stored order. Notes have
/// no date of their own, so [SortField.date] is not offered.
final class NoteListQuery {
  const NoteListQuery({this.search = '', this.filters = const ListFilters()});

  final String search;

  /// Favorites, tags, note types (the note's own field) and the sort.
  final ListFilters filters;

  bool get favoritesOnly => filters.favoritesOnly;
  Set<String> get tags => filters.tags;

  /// Names of the chosen note types.
  Set<String> get types => filters.own;
  ListSort? get sort => filters.sort;

  bool matches(Note note) {
    if (favoritesOnly && !note.isFavorite) return false;
    if (tags.isNotEmpty && !note.tags.any(tags.contains)) return false;
    if (types.isNotEmpty && !types.contains(note.type.name)) return false;
    final words = search.trim().toLowerCase();
    return words.isEmpty ||
        note.title.toLowerCase().contains(words) ||
        note.body.toLowerCase().contains(words) ||
        note.tags.any((tag) => tag.toLowerCase().contains(words));
  }

  List<Note> select(List<Note> notes) {
    final shown = [
      for (final note in notes)
        if (matches(note)) note,
    ];
    final order = sort;
    return order == null
        ? shown
        : (shown..sort((a, b) => _compare(order, a, b)));
  }

  int _compare(ListSort order, Note a, Note b) {
    final primary = switch (order.field) {
      SortField.title => ListOrdering.byTitle(
        a.title,
        b.title,
        order.direction,
      ),
      SortField.created => ListOrdering.byTime(
        a.createdAt,
        b.createdAt,
        order.direction,
      ),
      SortField.updated || SortField.date => ListOrdering.byTime(
        a.updatedAt,
        b.updatedAt,
        order.direction,
      ),
    };
    return primary != 0 ? primary : _tieBreak(a, b);
  }

  /// Newest updated, then highest id, whatever the direction.
  static int _tieBreak(Note a, Note b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated != 0 ? updated : b.id.compareTo(a.id);
  }

  /// Every tag used by the notes, once each, alphabetically.
  static List<String> tagsOf(List<Note> notes) =>
      {for (final note in notes) ...note.tags}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  int get activeFilterCount => filters.activeCount;

  /// Drops favorites, tags, types and sort; keeps the search.
  NoteListQuery withoutFilters() => NoteListQuery(search: search);

  NoteListQuery copyWith({String? search, ListFilters? filters}) =>
      NoteListQuery(
        search: search ?? this.search,
        filters: filters ?? this.filters,
      );

  @override
  bool operator ==(Object other) =>
      other is NoteListQuery &&
      search == other.search &&
      filters == other.filters;

  @override
  int get hashCode => Object.hash(search, filters);
}
