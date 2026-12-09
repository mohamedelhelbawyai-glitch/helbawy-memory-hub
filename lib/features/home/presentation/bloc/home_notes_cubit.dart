import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/note_count/domain/note_count.dart';

part 'home_notes_state.dart';

/// The number of notes shown on Home.
class HomeNotesCubit extends Cubit<HomeNotesState> {
  HomeNotesCubit(this._count) : super(const HomeNotesInitialState());

  final NoteCount _count;
  StreamSubscription<Result<int>>? _subscription;

  /// Follows the count. Also the retry after an error.
  void load() {
    emit(const HomeNotesLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _count.watch().listen((result) => emit(_stateOf(result)));
  }

  HomeNotesState _stateOf(Result<int> result) => switch (result) {
    Success(value: 0) => const HomeNotesEmptyState(),
    Success(:final value) => HomeNotesLoadedState(value),
    Failed(:final failure) => HomeNotesErrorState(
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
