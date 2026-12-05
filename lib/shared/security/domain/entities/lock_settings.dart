import 'package:equatable/equatable.dart';

import 'attempt_state.dart';
import 'lock_after.dart';

final class LockSettings extends Equatable {
  const LockSettings({
    this.isEnabled = false,
    this.isBiometricEnabled = false,
    this.lockAfter = LockAfter.oneMinute,
    this.attempts = AttemptState.none,
  });

  final bool isEnabled;
  final bool isBiometricEnabled;
  final LockAfter lockAfter;
  final AttemptState attempts;

  @override
  List<Object?> get props => [
    isEnabled,
    isBiometricEnabled,
    lockAfter,
    attempts,
  ];
}
