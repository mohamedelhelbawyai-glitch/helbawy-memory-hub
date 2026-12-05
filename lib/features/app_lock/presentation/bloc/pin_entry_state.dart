part of 'pin_entry_bloc.dart';

enum PinEntryProblem { wrongPin, biometricFailed, couldNotCheck }

final class PinEntryState extends Equatable {
  const PinEntryState({
    this.isReady = false,
    this.digits = '',
    this.remainingWait = Duration.zero,
    this.problem,
    this.triesLeft = 0,
    this.isBiometricOffered = false,
    this.isBusy = false,
    this.isVerified = false,
  });

  /// False until the stored attempts have been read.
  final bool isReady;
  final String digits;
  final Duration remainingWait;
  final PinEntryProblem? problem;
  final int triesLeft;
  final bool isBiometricOffered;
  final bool isBusy;
  final bool isVerified;

  bool get isWaiting => remainingWait > Duration.zero;

  bool get acceptsInput => isReady && !isWaiting && !isBusy && !isVerified;

  /// [problem] is cleared unless it is passed again.
  PinEntryState copyWith({
    bool? isReady,
    String? digits,
    Duration? remainingWait,
    PinEntryProblem? problem,
    int? triesLeft,
    bool? isBiometricOffered,
    bool? isBusy,
    bool? isVerified,
  }) {
    return PinEntryState(
      isReady: isReady ?? this.isReady,
      digits: digits ?? this.digits,
      remainingWait: remainingWait ?? this.remainingWait,
      problem: problem,
      triesLeft: triesLeft ?? this.triesLeft,
      isBiometricOffered: isBiometricOffered ?? this.isBiometricOffered,
      isBusy: isBusy ?? this.isBusy,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  @override
  List<Object?> get props => [
    isReady,
    digits,
    remainingWait,
    problem,
    triesLeft,
    isBiometricOffered,
    isBusy,
    isVerified,
  ];
}
