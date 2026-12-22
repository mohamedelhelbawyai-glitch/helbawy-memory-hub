part of 'search_cubit.dart';

sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing typed yet, or fewer than 2 characters: the hint shows.
final class SearchInitialState extends SearchState {
  const SearchInitialState();
}

final class SearchLoadingState extends SearchState {
  const SearchLoadingState();
}

final class SearchLoadedState extends SearchState {
  const SearchLoadedState({required this.query, required this.groups});

  final String query;
  final List<EntryGroup> groups;

  @override
  List<Object?> get props => [query, groups];
}

/// The query matched nothing.
final class SearchEmptyState extends SearchState {
  const SearchEmptyState(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class SearchErrorState extends SearchState {
  const SearchErrorState({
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
