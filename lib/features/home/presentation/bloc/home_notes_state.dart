part of 'home_notes_cubit.dart';

sealed class HomeNotesState extends Equatable {
  const HomeNotesState();

  @override
  List<Object?> get props => [];
}

final class HomeNotesInitialState extends HomeNotesState {
  const HomeNotesInitialState();
}

final class HomeNotesLoadingState extends HomeNotesState {
  const HomeNotesLoadingState();
}

final class HomeNotesEmptyState extends HomeNotesState {
  const HomeNotesEmptyState();
}

final class HomeNotesLoadedState extends HomeNotesState {
  const HomeNotesLoadedState(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class HomeNotesErrorState extends HomeNotesState {
  const HomeNotesErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
