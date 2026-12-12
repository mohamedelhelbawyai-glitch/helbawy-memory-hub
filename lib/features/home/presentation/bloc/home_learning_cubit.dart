import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/learning_count/domain/learning_count.dart';

part 'home_learning_state.dart';

/// The number of learning topics shown on Home.
class HomeLearningCubit extends Cubit<HomeLearningState> {
  HomeLearningCubit(this._count) : super(const HomeLearningInitialState());

  final LearningCount _count;
  StreamSubscription<Result<int>>? _subscription;

  /// Follows the count. Also the retry after an error.
  void load() {
    emit(const HomeLearningLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _count.watch().listen((result) => emit(_stateOf(result)));
  }

  HomeLearningState _stateOf(Result<int> result) => switch (result) {
    Success(value: 0) => const HomeLearningEmptyState(),
    Success(:final value) => HomeLearningLoadedState(value),
    Failed(:final failure) => HomeLearningErrorState(
      message: failure.kind.name,
      exception: failure.exception,
      stackTrace: failure.stackTrace,
    ),
  };

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
