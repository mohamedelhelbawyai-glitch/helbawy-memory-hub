import '../../../../core/result.dart';
import '../entities/list_sort.dart';
import '../repositories/list_sort_repository.dart';

final class SaveListSort {
  const SaveListSort(this._sorts);

  final ListSortRepository _sorts;

  Future<Result<void>> call(ListId list, ListSort? sort) =>
      _sorts.save(list, sort);
}
