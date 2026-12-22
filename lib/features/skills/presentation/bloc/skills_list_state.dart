part of 'skills_list_cubit.dart';

sealed class SkillsListState extends Equatable {
  const SkillsListState();

  @override
  List<Object?> get props => [];
}

final class SkillsListInitialState extends SkillsListState {
  const SkillsListInitialState();
}

final class SkillsListLoadingState extends SkillsListState {
  const SkillsListLoadingState();
}

/// Every visible skill and what the list shows of them. "No skills" and
/// "no matches" are read from [isEmpty] and [groupsIn].
final class SkillsListLoadedState extends SkillsListState {
  const SkillsListLoadedState(
    this.skills, {
    this.query = const SkillListQuery(),
    this.actionFailureCount = 0,
  });

  final List<Skill> skills;
  final SkillListQuery query;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  bool get isEmpty => skills.isEmpty;

  List<SkillGroup> groupsIn(NameOrder order) => query.groupsOf(skills, order);

  List<SkillTagOption> tagOptionsIn(NameOrder order) =>
      SkillListQuery.tagOptionsOf(skills, order);

  SkillsListLoadedState copyWith({
    List<Skill>? skills,
    SkillListQuery? query,
    int? actionFailureCount,
  }) => SkillsListLoadedState(
    skills ?? this.skills,
    query: query ?? this.query,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [skills, query, actionFailureCount];
}

final class SkillsListErrorState extends SkillsListState {
  const SkillsListErrorState({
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
