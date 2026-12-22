import '../entities/list_sort.dart';
import '../repositories/list_sort_repository.dart';

final class LoadListSort {
  const LoadListSort(this._sorts);

  final ListSortRepository _sorts;

  Future<ListSort?> call(ListId list) => _sorts.load(list);
}
