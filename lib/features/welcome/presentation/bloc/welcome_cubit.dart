import 'package:flutter_bloc/flutter_bloc.dart';

enum WelcomeStep {
  language,
  theme,
  appLock;

  bool get isFirst => this == values.first;

  bool get isLast => this == values.last;
}

class WelcomeCubit extends Cubit<WelcomeStep> {
  WelcomeCubit() : super(WelcomeStep.language);

  void next() {
    if (!state.isLast) emit(WelcomeStep.values[state.index + 1]);
  }

  void restart() => emit(WelcomeStep.language);

  void back() {
    if (!state.isFirst) emit(WelcomeStep.values[state.index - 1]);
  }
}
