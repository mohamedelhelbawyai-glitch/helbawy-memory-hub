part of 'pin_entry_bloc.dart';

sealed class PinEntryEvent extends Equatable {
  const PinEntryEvent();

  @override
  List<Object?> get props => [];
}

final class PinEntryStartEvent extends PinEntryEvent {
  const PinEntryStartEvent();
}

final class PinEntryDigitEvent extends PinEntryEvent {
  const PinEntryDigitEvent(this.digit);

  final int digit;

  @override
  List<Object?> get props => [digit];
}

final class PinEntryDeleteEvent extends PinEntryEvent {
  const PinEntryDeleteEvent();
}

final class PinEntryBiometricEvent extends PinEntryEvent {
  const PinEntryBiometricEvent(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

final class PinEntryTickEvent extends PinEntryEvent {
  const PinEntryTickEvent();
}
