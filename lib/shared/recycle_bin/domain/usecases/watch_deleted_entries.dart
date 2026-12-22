import '../repositories/recycle_bin.dart';

final class WatchDeletedEntries {
  const WatchDeletedEntries(this._bin);

  final RecycleBin _bin;

  Stream<void> call() => _bin.changes;
}
