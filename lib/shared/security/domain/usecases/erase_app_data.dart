import '../../../../core/result.dart';
import '../../../local_data/domain/repositories/local_data.dart';
import '../../../preferences/domain/repositories/preferences_repository.dart';
import '../repositories/lock_repository.dart';

/// The only way back in after a forgotten PIN: remove everything.
final class EraseAppData {
  const EraseAppData(this._data, this._lock, this._preferences);

  final LocalData _data;
  final LockRepository _lock;
  final PreferencesRepository _preferences;

  Future<Result<void>> call() async {
    // The lock goes after the records, so a failed erase leaves them protected.
    final records = await _data.eraseAll();
    if (records case Failed()) return records;
    final lock = await _lock.eraseAll();
    if (lock case Failed()) return lock;
    return _preferences.clear();
  }
}
