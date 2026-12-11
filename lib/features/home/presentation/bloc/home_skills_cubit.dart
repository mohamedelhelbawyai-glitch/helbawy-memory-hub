import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/skill_count/domain/skill_count.dart';

part 'home_skills_state.dart';

/// The number of skills shown on Home.
class HomeSkillsCubit extends Cubit<HomeSkillsState> {
  HomeSkillsCubit(this._count) : super(const HomeSkillsInitialState());

  final SkillCount _count;
  StreamSubscription<Result<int>>? _subscription;

  /// Follows the count. Also the retry after an error.
  void load() {
    emit(const HomeSkillsLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _count.watch().listen((result) => emit(_stateOf(result)));
  }

  HomeSkillsState _stateOf(Result<int> result) => switch (result) {
    Success(value: 0) => const HomeSkillsEmptyState(),
    Success(:final value) => HomeSkillsLoadedState(value),
    Failed(:final failure) => HomeSkillsErrorState(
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
