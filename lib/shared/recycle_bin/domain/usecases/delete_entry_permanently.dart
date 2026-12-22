import '../../../../core/result.dart';
import '../../../entry_catalog/domain/entities/entry_ref.dart';
import '../repositories/recycle_bin.dart';

final class DeleteEntryPermanently {
  const DeleteEntryPermanently(this._bin);

  final RecycleBin _bin;

  Future<Result<void>> call(EntryRef ref) => _bin.deletePermanently(ref);
}
