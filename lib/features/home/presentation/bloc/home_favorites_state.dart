part of 'home_favorites_cubit.dart';

sealed class HomeFavoritesState extends Equatable {
  const HomeFavoritesState();

  @override
  List<Object?> get props => [];
}

final class HomeFavoritesInitialState extends HomeFavoritesState {
  const HomeFavoritesInitialState();
}

final class HomeFavoritesLoadingState extends HomeFavoritesState {
  const HomeFavoritesLoadingState();
}

final class HomeFavoritesEmptyState extends HomeFavoritesState {
  const HomeFavoritesEmptyState();
}

/// Up to four starred entries of any type, newest updated first.
final class HomeFavoritesLoadedState extends HomeFavoritesState {
  const HomeFavoritesLoadedState(this.entries);

  final List<IndexedEntry> entries;

  @override
  List<Object?> get props => [entries];
}

final class HomeFavoritesErrorState extends HomeFavoritesState {
  const HomeFavoritesErrorState({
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
