import 'package:equatable/equatable.dart';

import 'list_sort.dart';

/// What the owner chose in "Filter and sort", the same shape for every list.
/// [own] holds the type's own field (certificate status, note type, goal
/// area); [sort] is null while the list is in its default order.
final class ListFilters extends Equatable {
  const ListFilters({
    this.favoritesOnly = false,
    this.tags = const {},
    this.own = const {},
    this.sort,
  });

  final bool favoritesOnly;
  final Set<String> tags;
  final Set<String> own;
  final ListSort? sort;

  /// Favorites, each tag, each own option, and the sort.
  int get activeCount =>
      (favoritesOnly ? 1 : 0) +
      tags.length +
      own.length +
      (sort == null ? 0 : 1);

  bool get isEmpty => activeCount == 0;

  ListFilters copyWith({
    bool? favoritesOnly,
    Set<String>? tags,
    Set<String>? own,
  }) => ListFilters(
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    tags: tags ?? this.tags,
    own: own ?? this.own,
    sort: sort,
  );

  ListFilters withSort(ListSort? sort) => ListFilters(
    favoritesOnly: favoritesOnly,
    tags: tags,
    own: own,
    sort: sort,
  );

  @override
  List<Object?> get props => [
    favoritesOnly,
    // Sets compare by what they hold, not by identity.
    ([...tags]..sort()),
    ([...own]..sort()),
    sort,
  ];
}
