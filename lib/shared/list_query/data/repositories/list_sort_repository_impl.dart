import '../../../../core/result.dart';
import '../../../../handlers/preferences_handler.dart';
import '../../domain/entities/list_sort.dart';
import '../../domain/repositories/list_sort_repository.dart';

final class ListSortRepositoryImpl implements ListSortRepository {
  const ListSortRepositoryImpl(this._preferences);

  final PreferencesHandler _preferences;

  @override
  Future<ListSort?> load(ListId list) async {
    try {
      return ListSort.parse(await _preferences.readString(_keyOf(list)));
    } on Exception {
      // A sort that cannot be read only means the default order.
      return null;
    }
  }

  @override
  Future<Result<void>> save(ListId list, ListSort? sort) =>
      Result.guard(FailureKind.saveFailed, () async {
        if (sort == null) {
          await _preferences.remove(_keyOf(list));
        } else {
          await _preferences.writeString(_keyOf(list), sort.stored);
        }
      });

  String _keyOf(ListId list) => 'list_sort.${list.name}';
}
