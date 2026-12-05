import '../../../../core/result.dart';
import '../../../../handlers/database/app_database.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../domain/repositories/local_data.dart';
import 'startup_cleanup.dart';

final class LocalDataRepositoryImpl implements LocalData {
  const LocalDataRepositoryImpl(this._files, this._database, this._cleanup);

  final FileStore _files;
  final AppDatabase _database;
  final StartupCleanup _cleanup;

  @override
  Future<Result<void>> eraseAll() =>
      Result.guard(FailureKind.resetFailed, () async {
        // Files go first: while the records remain, a retry still finds them.
        await _files.erase();
        await _database.delete();
        _cleanup.reset();
      });
}
