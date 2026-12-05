part of 'pin_setup_bloc.dart';

sealed class PinSetupEvent extends Equatable {
  const PinSetupEvent();

  @override
  List<Object?> get props => [];
}

final class PinSetupDigitEvent extends PinSetupEvent {
  const PinSetupDigitEvent(this.digit);

  final int digit;

  @override
  List<Object?> get props => [digit];
}

final class PinSetupDeleteEvent extends PinSetupEvent {
  const PinSetupDeleteEvent();
}
