import '../../../../core/result.dart';

/// Everything the owner keeps on this device, whichever feature wrote it.
abstract interface class LocalData {
  /// Removes every record and file. Safe to repeat after a failure.
  Future<Result<void>> eraseAll();
}
