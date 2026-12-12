part of 'learning_list_cubit.dart';

sealed class LearningListState extends Equatable {
  const LearningListState();

  @override
  List<Object?> get props => [];
}

final class LearningListInitialState extends LearningListState {
  const LearningListInitialState();
}

final class LearningListLoadingState extends LearningListState {
  const LearningListLoadingState();
}

/// Every visible learning topic and what the list shows of them. "No topics",
/// "empty tab", and "no matches" are read from the getters.
final class LearningListLoadedState extends LearningListState {
  const LearningListLoadedState(
    this.topics, {
    this.query = const LearningListQuery(),
    this.actionFailureCount = 0,
  });

  final List<LearningTopic> topics;
  final LearningListQuery query;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  bool get isEmpty => topics.isEmpty;

  Map<LearningStage, int> get counts => LearningListQuery.countByStage(topics);

  bool get isTabEmpty => (counts[query.stage] ?? 0) == 0;

  List<LearningTopic> shownIn(LearningTitleOrder order) =>
      query.select(topics, order);

  List<LearningTagOption> tagOptionsIn(LearningTitleOrder order) =>
      LearningListQuery.tagOptionsOf(topics, order);

  LearningListLoadedState copyWith({
    List<LearningTopic>? topics,
    LearningListQuery? query,
    int? actionFailureCount,
  }) => LearningListLoadedState(
    topics ?? this.topics,
    query: query ?? this.query,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [topics, query, actionFailureCount];
}

final class LearningListErrorState extends LearningListState {
  const LearningListErrorState({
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
