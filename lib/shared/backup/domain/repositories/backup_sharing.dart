import '../../../../core/result.dart';

abstract interface class BackupSharing {
  /// Offers the file, and nothing else, to the system's share sheet.
  Future<Result<void>> share(String path);
}
