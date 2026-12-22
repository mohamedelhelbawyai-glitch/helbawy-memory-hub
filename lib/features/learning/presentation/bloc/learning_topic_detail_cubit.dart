import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_topic.dart';
import '../../domain/entities/learning_topic_detail.dart';
import '../../domain/usecases/change_learning_stage.dart';
import '../../domain/usecases/get_learning_topic.dart';
import '../../domain/usecases/link_skill_to_topic.dart';
import '../../domain/usecases/open_learning_link.dart';
import '../../domain/usecases/save_learning_notes.dart';
import '../../domain/usecases/set_learning_topic_favorite.dart';
import '../../domain/usecases/watch_learning_topics.dart';

part 'learning_topic_detail_state.dart';

/// One learning topic: immediate stage changes, learning notes, external links,
/// favorite star, and skill linking.
class LearningTopicDetailCubit extends Cubit<LearningTopicDetailState> {
  LearningTopicDetailCubit(
    this._id, {
    required this._getTopic,
    required this._watchTopics,
    required this._setFavorite,
    required this._changeStage,
    required this._saveNotes,
    required this._linkSkill,
    required this._openLink,
    required this._clock,
  }) : super(const LearningTopicDetailInitialState());

  final int _id;
  final GetLearningTopic _getTopic;
  final WatchLearningTopics _watchTopics;
  final SetLearningTopicFavorite _setFavorite;
  final ChangeLearningStage _changeStage;
  final SaveLearningNotes _saveNotes;
  final LinkSkillToTopic _linkSkill;
  final OpenLearningLink _openLink;
  final Clock _clock;

  StreamSubscription<void>? _changes;
  bool _isTogglingFavorite = false;
  bool _isOpeningLink = false;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchTopics().listen((_) => _read());
    if (state is! LearningTopicDetailLoadedState) {
      emit(const LearningTopicDetailLoadingState());
    }
    await _read();
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! LearningTopicDetailLoadedState || _isTogglingFavorite) {
      return;
    }
    _isTogglingFavorite = true;
    final isFavorite = !current.detail.topic.isFavorite;
    emit(
      current.copyWith(
        detail: LearningTopicDetail(
          current.detail.topic.copyWith(isFavorite: isFavorite),
          current.detail.linkedSkill,
        ),
      ),
    );
    final result = await _setFavorite(_id, isFavorite: isFavorite);
    _isTogglingFavorite = false;
    final latest = state;
    if (result is! Failed ||
        isClosed ||
        latest is! LearningTopicDetailLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        detail: LearningTopicDetail(
          latest.detail.topic.copyWith(isFavorite: !isFavorite),
          latest.detail.linkedSkill,
        ),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  /// Saves a stage change immediately; no-op when already in [stage].
  Future<void> changeStage(LearningStage stage) async {
    final current = state;
    if (current is! LearningTopicDetailLoadedState ||
        current.isSavingStage ||
        current.detail.topic.stage == stage) {
      return;
    }
    final previousStage = current.detail.topic.stage;
    final previousDate = current.detail.topic.stageChangedAt;
    emit(
      current.copyWith(
        detail: LearningTopicDetail(
          _withStage(current.detail.topic, stage, _clock()),
          current.detail.linkedSkill,
        ),
        isSavingStage: true,
      ),
    );

    final result = await _changeStage(_id, stage);
    if (isClosed) return;
    final latest = state;
    if (latest is! LearningTopicDetailLoadedState) return;
    switch (result) {
      case Success():
        final shouldPrompt =
            stage == LearningStage.learned && latest.detail.linkedSkill == null;
        emit(
          latest.copyWith(
            isSavingStage: false,
            addSkillPromptCount: shouldPrompt
                ? latest.addSkillPromptCount + 1
                : latest.addSkillPromptCount,
          ),
        );
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const LearningTopicDetailNotFoundState());
      case Failed():
        emit(
          latest.copyWith(
            detail: LearningTopicDetail(
              _withStage(latest.detail.topic, previousStage, previousDate),
              latest.detail.linkedSkill,
            ),
            isSavingStage: false,
            actionFailureCount: latest.actionFailureCount + 1,
          ),
        );
    }
  }

  void updateNotesDraft(String text) {
    final current = state;
    if (current is! LearningTopicDetailLoadedState || current.isSavingNotes) {
      return;
    }
    emit(current.copyWith(notesDraft: text, notesSaveFailure: null));
  }

  void discardNotesDraft() {
    final current = state;
    if (current is! LearningTopicDetailLoadedState) return;
    emit(
      current.copyWith(
        notesDraft: current.detail.topic.learningNotes ?? '',
        notesSyncVersion: current.notesSyncVersion + 1,
        notesSaveFailure: null,
      ),
    );
  }

  Future<void> saveNotes() async {
    final current = state;
    if (current is! LearningTopicDetailLoadedState ||
        !current.hasUnsavedNotes ||
        current.isSavingNotes) {
      return;
    }
    final rawDraft = current.notesDraft;
    final trimmed = rawDraft.trim();
    emit(current.copyWith(isSavingNotes: true, notesSaveFailure: null));

    final result = await _saveNotes(_id, rawDraft);
    if (isClosed) return;
    final latest = state;
    if (latest is! LearningTopicDetailLoadedState) return;
    switch (result) {
      case Success():
        final shouldSync = latest.notesDraft != trimmed;
        emit(
          latest.copyWith(
            detail: LearningTopicDetail(
              _withLearningNotes(
                latest.detail.topic,
                trimmed.isEmpty ? null : trimmed,
              ),
              latest.detail.linkedSkill,
            ),
            notesDraft: trimmed,
            notesSyncVersion: shouldSync
                ? latest.notesSyncVersion + 1
                : latest.notesSyncVersion,
            isSavingNotes: false,
            notesSaveFailure: null,
            notesSavedCount: latest.notesSavedCount + 1,
          ),
        );
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const LearningTopicDetailNotFoundState());
      case Failed(failure: Failure(kind: FailureKind.storageFull)):
        emit(
          latest.copyWith(
            isSavingNotes: false,
            notesSaveFailure: FailureKind.storageFull,
          ),
        );
      case Failed():
        emit(
          latest.copyWith(
            isSavingNotes: false,
            actionFailureCount: latest.actionFailureCount + 1,
          ),
        );
    }
  }

  Future<void> linkSkill(int skillId) async {
    final current = state;
    if (current is! LearningTopicDetailLoadedState || current.isLinkingSkill) {
      return;
    }
    emit(current.copyWith(isLinkingSkill: true));
    final result = await _linkSkill(_id, skillId: skillId);
    if (isClosed) return;
    final latest = state;
    if (latest is! LearningTopicDetailLoadedState) return;
    switch (result) {
      case Success():
        emit(latest.copyWith(isLinkingSkill: false));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const LearningTopicDetailNotFoundState());
      case Failed():
        emit(
          latest.copyWith(
            isLinkingSkill: false,
            actionFailureCount: latest.actionFailureCount + 1,
          ),
        );
    }
  }

  Future<void> openLink(String url) async {
    if (state is! LearningTopicDetailLoadedState || _isOpeningLink) return;
    _isOpeningLink = true;
    final result = await _openLink(url);
    _isOpeningLink = false;
    final latest = state;
    if (isClosed ||
        result is! Failed ||
        latest is! LearningTopicDetailLoadedState) {
      return;
    }
    emit(latest.copyWith(linkFailureCount: latest.linkFailureCount + 1));
  }

  /// Preserves unsaved notes across background reloads; updates clean drafts.
  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getTopic(_id);
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (result) {
      Success(:final value) => _loadedFrom(current, value),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const LearningTopicDetailNotFoundState(),
      Failed(:final failure) => LearningTopicDetailErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  LearningTopicDetailLoadedState _loadedFrom(
    LearningTopicDetailState current,
    LearningTopicDetail detail,
  ) {
    final savedNotes = detail.topic.learningNotes ?? '';
    if (current is! LearningTopicDetailLoadedState) {
      return LearningTopicDetailLoadedState(detail, notesDraft: savedNotes);
    }
    if (current.hasUnsavedNotes) {
      return current.copyWith(detail: detail);
    }
    final changed = savedNotes != current.notesDraft;
    return current.copyWith(
      detail: detail,
      notesDraft: savedNotes,
      notesSyncVersion: changed
          ? current.notesSyncVersion + 1
          : current.notesSyncVersion,
    );
  }

  static LearningTopic _withStage(
    LearningTopic topic,
    LearningStage stage,
    DateTime? stageChangedAt,
  ) => LearningTopic(
    id: topic.id,
    title: topic.title,
    source: topic.source,
    whatToCover: topic.whatToCover,
    resourceLinks: topic.resourceLinks,
    priority: topic.priority,
    reviewOn: topic.reviewOn,
    stage: stage,
    stageChangedAt: stageChangedAt,
    learningNotes: topic.learningNotes,
    linkedSkillId: topic.linkedSkillId,
    isFavorite: topic.isFavorite,
    tags: topic.tags,
    createdAt: topic.createdAt,
    updatedAt: topic.updatedAt,
  );

  static LearningTopic _withLearningNotes(
    LearningTopic topic,
    String? learningNotes,
  ) => LearningTopic(
    id: topic.id,
    title: topic.title,
    source: topic.source,
    whatToCover: topic.whatToCover,
    resourceLinks: topic.resourceLinks,
    priority: topic.priority,
    reviewOn: topic.reviewOn,
    stage: topic.stage,
    stageChangedAt: topic.stageChangedAt,
    learningNotes: learningNotes,
    linkedSkillId: topic.linkedSkillId,
    isFavorite: topic.isFavorite,
    tags: topic.tags,
    createdAt: topic.createdAt,
    updatedAt: topic.updatedAt,
  );

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
