import 'dart:math';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../entities/attempt_state.dart';
import '../entities/pin_check.dart';
import '../entities/pin_record.dart';
import '../repositories/lock_repository.dart';
import '../repositories/pin_hasher.dart';

/// Checks a PIN and slows down guessing.
final class VerifyPin {
  const VerifyPin(this._repository, this._hasher, this._now);

  static const triesPerWait = 5;
  static const firstWait = Duration(seconds: 30);
  static const longestWait = Duration(minutes: 15);

  final LockRepository _repository;
  final PinHasher _hasher;
  final Clock _now;

  /// The wait after [failedCount] consecutive wrong PINs, if any: 30 seconds
  /// after five, doubling every further five, up to 15 minutes.
  static Duration? waitAfter(int failedCount) {
    if (failedCount == 0 || failedCount % triesPerWait != 0) return null;
    final doublings = failedCount ~/ triesPerWait - 1;
    // Capped before shifting so a long run of failures cannot overflow.
    final wait = firstWait * (1 << min(doublings, 10));
    return wait > longestWait ? longestWait : wait;
  }

  Future<Result<PinCheck>> call(String pin) async {
    final AttemptState before;
    switch (await _repository.readAttempts()) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(:final value):
        before = value;
    }
    final startedAt = _now();
    final remaining = before.remainingAt(startedAt);
    if (remaining > Duration.zero) {
      return Success(PinBlocked(startedAt.add(remaining)));
    }

    final PinRecord record;
    switch (await _repository.readPinRecord()) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(:final value):
        record = value;
    }

    // Counted and saved before comparing, so closing the app cannot undo it.
    final count = before.failedCount + 1;
    final wait = waitAfter(count);
    final waitUntil = wait == null ? null : startedAt.add(wait);
    final saved = await _repository.saveAttempts(
      AttemptState(failedCount: count, waitUntil: waitUntil, waitLength: wait),
    );
    if (saved case Failed(:final failure)) return Failed(failure);

    final compared = await Result.guard(
      FailureKind.storageUnreadable,
      () => _hasher.matches(pin, record),
    );
    switch (compared) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: true):
        final cleared = await _repository.saveAttempts(AttemptState.none);
        return switch (cleared) {
          Failed(:final failure) => Failed(failure),
          Success() => const Success(PinAccepted()),
        };
      case Success(value: false):
        return Success(
          waitUntil == null
              ? PinRejected(triesPerWait - count % triesPerWait)
              : PinBlocked(waitUntil),
        );
    }
  }
}
