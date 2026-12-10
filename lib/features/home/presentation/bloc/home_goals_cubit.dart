import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/repositories/goal_count.dart';

part 'home_goals_state.dart';

/// The number of goals shown on Home.
class HomeGoalsCubit extends Cubit<HomeGoalsState> {
  HomeGoalsCubit(this._count) : super(const HomeGoalsInitialState());

  final GoalCount _count;
  StreamSubscription<Result<int>>? _subscription;

  /// Follows the count. Also the retry after an error.
  void load() {
    emit(const HomeGoalsLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _count.watch().listen((result) => emit(_stateOf(result)));
  }

  HomeGoalsState _stateOf(Result<int> result) => switch (result) {
    Success(value: 0) => const HomeGoalsEmptyState(),
    Success(:final value) => HomeGoalsLoadedState(value),
    Failed(:final failure) => HomeGoalsErrorState(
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
