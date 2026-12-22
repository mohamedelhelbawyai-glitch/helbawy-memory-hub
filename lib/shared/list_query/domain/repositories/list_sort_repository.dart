import '../../../../core/result.dart';
import '../entities/list_sort.dart';

/// The sort the owner chose for each list, kept on the device.
abstract interface class ListSortRepository {
  /// Null when none was chosen or what is stored cannot be read.
  Future<ListSort?> load(ListId list);

  /// A null [sort] forgets the choice.
  Future<Result<void>> save(ListId list, ListSort? sort);
}
