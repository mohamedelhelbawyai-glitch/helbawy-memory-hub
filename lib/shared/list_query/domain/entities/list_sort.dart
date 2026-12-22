import 'package:equatable/equatable.dart';

/// What a list can be ordered by. [date] is the type's own date: a
/// certificate's expiry date or a goal's target date.
enum SortField { title, created, updated, date }

enum SortDirection { ascending, descending }

/// How one list is ordered: a field and a direction.
final class ListSort extends Equatable {
  const ListSort(this.field, this.direction);

  /// The order of a list that has not been sorted by the owner.
  static const recentlyUpdated = ListSort(
    SortField.updated,
    SortDirection.descending,
  );

  final SortField field;
  final SortDirection direction;

  bool get isAscending => direction == SortDirection.ascending;

  ListSort withDirection(SortDirection direction) => ListSort(field, direction);

  ListSort withField(SortField field) => ListSort(field, direction);

  /// `field:direction`, as kept on the device.
  String get stored => '${field.name}:${direction.name}';

  /// The sort written by [stored]; null for anything else.
  static ListSort? parse(String? text) {
    final parts = text?.split(':');
    if (parts == null || parts.length != 2) return null;
    final field = SortField.values.asNameMap()[parts[0]];
    final direction = SortDirection.values.asNameMap()[parts[1]];
    if (field == null || direction == null) return null;
    return ListSort(field, direction);
  }

  @override
  List<Object?> get props => [field, direction];
}

/// The lists that remember their sort.
enum ListId { certificates, notes, goals }
