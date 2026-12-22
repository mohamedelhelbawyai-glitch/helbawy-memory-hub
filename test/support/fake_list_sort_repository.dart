import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:my_hub/shared/list_query/domain/repositories/list_sort_repository.dart';

class FakeListSortRepository implements ListSortRepository {
  final saved = <ListId, ListSort>{};
  final saves = <(ListId, ListSort?)>[];

  @override
  Future<ListSort?> load(ListId list) async => saved[list];

  @override
  Future<Result<void>> save(ListId list, ListSort? sort) async {
    saves.add((list, sort));
    if (sort == null) {
      saved.remove(list);
    } else {
      saved[list] = sort;
    }
    return const Success(null);
  }
}
