import 'package:equatable/equatable.dart';

/// Consecutive wrong PINs and the wait they caused.
final class AttemptState extends Equatable {
  const AttemptState({this.failedCount = 0, this.waitUntil, this.waitLength});

  static const none = AttemptState();

  final int failedCount;
  final DateTime? waitUntil;
  final Duration? waitLength;

  /// Time left to wait at [now]. A clock moved backwards cannot make the wait
  /// longer than it was set to be.
  Duration remainingAt(DateTime now) {
    final until = waitUntil;
    final length = waitLength;
    if (until == null || length == null) return Duration.zero;
    final remaining = until.difference(now);
    if (remaining.isNegative) return Duration.zero;
    return remaining > length ? length : remaining;
  }

  @override
  List<Object?> get props => [failedCount, waitUntil, waitLength];
}
