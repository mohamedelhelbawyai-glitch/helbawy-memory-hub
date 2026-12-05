import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/security/domain/usecases/create_pin.dart';
import 'pin_entry_bloc.dart' show pinLength;

part 'pin_setup_event.dart';
part 'pin_setup_state.dart';

/// Choosing a new PIN and entering it a second time.
class PinSetupBloc extends Bloc<PinSetupEvent, PinSetupState> {
  PinSetupBloc({required this._createPin}) : super(const PinSetupState()) {
    on<PinSetupDigitEvent>(_onDigit);
    on<PinSetupDeleteEvent>(_onDelete);
  }

  final CreatePin _createPin;

  Future<void> _onDigit(
    PinSetupDigitEvent event,
    Emitter<PinSetupState> emit,
  ) async {
    if (!state.acceptsInput) return;
    final digits = '${state.digits}${event.digit}';
    final stage = state.stage;
    final chosenPin = state.chosenPin;

    if (digits.length < pinLength) {
      emit(PinSetupState(stage: stage, chosenPin: chosenPin, digits: digits));
    } else if (stage == PinSetupStage.choose) {
      emit(PinSetupState(stage: PinSetupStage.confirm, chosenPin: digits));
    } else if (digits != chosenPin) {
      emit(const PinSetupState(problem: PinSetupProblem.mismatch));
    } else {
      emit(
        PinSetupState(
          stage: stage,
          chosenPin: chosenPin,
          digits: digits,
          isSaving: true,
        ),
      );
      emit(switch (await _createPin(digits)) {
        Success() => PinSetupState(stage: stage, digits: digits, isSaved: true),
        Failed() => const PinSetupState(problem: PinSetupProblem.couldNotSave),
      });
    }
  }

  void _onDelete(PinSetupDeleteEvent event, Emitter<PinSetupState> emit) {
    if (!state.acceptsInput || state.digits.isEmpty) return;
    emit(
      PinSetupState(
        stage: state.stage,
        chosenPin: state.chosenPin,
        digits: state.digits.substring(0, state.digits.length - 1),
      ),
    );
  }
}
