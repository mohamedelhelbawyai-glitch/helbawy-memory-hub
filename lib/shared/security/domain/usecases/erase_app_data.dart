import '../../../../core/result.dart';
import '../../../preferences/domain/repositories/preferences_repository.dart';
import '../repositories/lock_repository.dart';

/// The only way back in after a forgotten PIN: remove everything.
final class EraseAppData {
  const EraseAppData(this._lock, this._preferences);

  final LockRepository _lock;
  final PreferencesRepository _preferences;

  Future<Result<void>> call() async {
    final erased = await _lock.eraseAll();
    if (erased case Failed()) return erased;
    return _preferences.clear();
  }
}
