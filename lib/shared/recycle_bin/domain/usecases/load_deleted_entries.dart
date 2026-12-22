import '../../../../core/result.dart';
import '../entities/deleted_entry.dart';
import '../repositories/recycle_bin.dart';

final class LoadDeletedEntries {
  const LoadDeletedEntries(this._bin);

  final RecycleBin _bin;

  Future<Result<List<DeletedEntry>>> call() => _bin.list();
}
