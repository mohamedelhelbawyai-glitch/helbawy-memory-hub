part of 'pin_setup_bloc.dart';

enum PinSetupStage { choose, confirm }

enum PinSetupProblem { mismatch, couldNotSave }

final class PinSetupState extends Equatable {
  const PinSetupState({
    this.stage = PinSetupStage.choose,
    this.digits = '',
    this.chosenPin = '',
    this.problem,
    this.isSaving = false,
    this.isSaved = false,
  });

  final PinSetupStage stage;
  final String digits;
  final String chosenPin;
  final PinSetupProblem? problem;
  final bool isSaving;
  final bool isSaved;

  bool get acceptsInput => !isSaving && !isSaved;

  @override
  List<Object?> get props => [
    stage,
    digits,
    chosenPin,
    problem,
    isSaving,
    isSaved,
  ];
}
