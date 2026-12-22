/// What went wrong, in terms a caller can act on.
enum FailureKind {
  storageUnreadable,
  saveFailed,
  storageFull,
  permissionDenied,
  notFound,
  actionFailed,
  resetFailed,

  /// The password does not open the backup, or the file is damaged.
  backupWrongPasswordOrDamaged,
  backupNotABackup,
  backupFromNewerVersion,
  backupFailed,
}

final class Failure {
  const Failure(this.kind, {this.exception, this.stackTrace});

  final FailureKind kind;
  final Object? exception;
  final StackTrace? stackTrace;
}

/// The only way repositories and use cases report success or failure.
sealed class Result<T> {
  const Result();

  /// Runs [action], turning anything it throws into a failure of [kind].
  static Future<Result<T>> guard<T>(
    FailureKind kind,
    Future<T> Function() action,
  ) async {
    try {
      return Success(await action());
    } catch (exception, stackTrace) {
      return Failed(
        Failure(kind, exception: exception, stackTrace: stackTrace),
      );
    }
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;
}
