import '../../../../core/clock.dart';
import '../entities/lock_after.dart';

final class ShouldLockAfterBackground {
  const ShouldLockAfterBackground(this._now);

  final Clock _now;

  bool call({required DateTime hiddenAt, required LockAfter lockAfter}) {
    final elapsed = _now().difference(hiddenAt);
    // A negative time means the clock was changed: lock to be safe.
    return elapsed.isNegative || elapsed >= lockAfter.duration;
  }
}
