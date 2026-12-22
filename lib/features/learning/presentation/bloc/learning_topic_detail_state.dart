part of 'learning_topic_detail_cubit.dart';

sealed class LearningTopicDetailState extends Equatable {
  const LearningTopicDetailState();

  @override
  List<Object?> get props => [];
}

final class LearningTopicDetailInitialState extends LearningTopicDetailState {
  const LearningTopicDetailInitialState();
}

final class LearningTopicDetailLoadingState extends LearningTopicDetailState {
  const LearningTopicDetailLoadingState();
}

final class LearningTopicDetailLoadedState extends LearningTopicDetailState {
  const LearningTopicDetailLoadedState(
    this.detail, {
    required this.notesDraft,
    this.notesSyncVersion = 0,
    this.isSavingStage = false,
    this.isSavingNotes = false,
    this.isLinkingSkill = false,
    this.notesSaveFailure,
    this.notesSavedCount = 0,
    this.addSkillPromptCount = 0,
    this.actionFailureCount = 0,
    this.linkFailureCount = 0,
  });

  static const _unset = Object();

  final LearningTopicDetail detail;
  final String notesDraft;

  /// Bumped only when the notes input controller should sync its text from
  /// [notesDraft] (initial load, clean external reload, discard, or post-save
  /// trim), preventing cursor jumps while typing.
  final int notesSyncVersion;
  final bool isSavingStage;
  final bool isSavingNotes;
  final bool isLinkingSkill;
  final FailureKind? notesSaveFailure;

  /// Monotonic counters so UI listeners fire once per event.
  final int notesSavedCount;
  final int addSkillPromptCount;
  final int actionFailureCount;
  final int linkFailureCount;

  bool get hasUnsavedNotes => notesDraft != (detail.topic.learningNotes ?? '');

  LearningTopicDetailLoadedState copyWith({
    LearningTopicDetail? detail,
    String? notesDraft,
    int? notesSyncVersion,
    bool? isSavingStage,
    bool? isSavingNotes,
    bool? isLinkingSkill,
    Object? notesSaveFailure = _unset,
    int? notesSavedCount,
    int? addSkillPromptCount,
    int? actionFailureCount,
    int? linkFailureCount,
  }) => LearningTopicDetailLoadedState(
    detail ?? this.detail,
    notesDraft: notesDraft ?? this.notesDraft,
    notesSyncVersion: notesSyncVersion ?? this.notesSyncVersion,
    isSavingStage: isSavingStage ?? this.isSavingStage,
    isSavingNotes: isSavingNotes ?? this.isSavingNotes,
    isLinkingSkill: isLinkingSkill ?? this.isLinkingSkill,
    notesSaveFailure: identical(notesSaveFailure, _unset)
        ? this.notesSaveFailure
        : notesSaveFailure as FailureKind?,
    notesSavedCount: notesSavedCount ?? this.notesSavedCount,
    addSkillPromptCount: addSkillPromptCount ?? this.addSkillPromptCount,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
    linkFailureCount: linkFailureCount ?? this.linkFailureCount,
  );

  @override
  List<Object?> get props => [
    detail,
    notesDraft,
    notesSyncVersion,
    isSavingStage,
    isSavingNotes,
    isLinkingSkill,
    notesSaveFailure,
    notesSavedCount,
    addSkillPromptCount,
    actionFailureCount,
    linkFailureCount,
  ];
}

final class LearningTopicDetailNotFoundState extends LearningTopicDetailState {
  const LearningTopicDetailNotFoundState();
}

final class LearningTopicDetailErrorState extends LearningTopicDetailState {
  const LearningTopicDetailErrorState({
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
