import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/entities/learning_priority.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_topic_draft.dart';
import '../../domain/usecases/get_learning_topic.dart';
import '../../domain/usecases/save_new_learning_topic.dart';
import '../../domain/usecases/update_learning_topic.dart';
import '../../domain/usecases/validate_learning_topic.dart';

part 'learning_topic_form_event.dart';
part 'learning_topic_form_state.dart';

/// Entering a new learning topic, or editing the one with [topicId], which
/// loads on [LearningTopicFormStartedEvent].
class LearningTopicFormBloc
    extends Bloc<LearningTopicFormEvent, LearningTopicFormState> {
  LearningTopicFormBloc({
    required this._getTopic,
    required this._saveNewTopic,
    required this._updateTopic,
    required this._validate,
    required this._clock,
    this.topicId,
  }) : super(
         topicId == null
             ? const LearningTopicFormEditingState(
                 draft: LearningTopicDraft(),
                 isNew: true,
               )
             : const LearningTopicFormLoadingState(),
       ) {
    on<LearningTopicFormStartedEvent>(_onStarted);
    on<LearningTopicFormTextChangedEvent>(_onTextChanged);
    on<LearningTopicFormPriorityChangedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.copyWith(priority: event.priority)),
    );
    on<LearningTopicFormReviewOnChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withReviewOn(event.date)),
    );
    on<LearningTopicFormStageChangedEvent>(
      (event, emit) => _change(emit, (d) => d.copyWith(stage: event.stage)),
    );
    on<LearningTopicFormLinkAddedEvent>(
      (event, emit) => _change(emit, (d) => d.withLinkAdded(_nextLinkKey++)),
    );
    on<LearningTopicFormLinkChangedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.withLinkChanged(event.key, event.url)),
    );
    on<LearningTopicFormLinkRemovedEvent>(
      (event, emit) => _change(
        emit,
        (d) => d.withLinkRemoved(event.key, replacementKey: _nextLinkKey++),
      ),
    );
    on<LearningTopicFormTagAddedEvent>(
      (event, emit) => _change(emit, (d) => d.withTag(event.tag)),
    );
    on<LearningTopicFormTagRemovedEvent>(
      (event, emit) => _change(emit, (d) => d.withoutTag(event.tag)),
    );
    on<LearningTopicFormSaveRequestedEvent>(_onSaveRequested);
  }

  final int? topicId;
  final GetLearningTopic _getTopic;
  final SaveNewLearningTopic _saveNewTopic;
  final UpdateLearningTopic _updateTopic;
  final ValidateLearningTopic _validate;
  final Clock _clock;

  /// What the form opened with; a difference is a change worth keeping.
  LearningTopicDraft _opening = const LearningTopicDraft();
  bool _openingHasVisibleLinkedSkill = false;
  bool _hasAttemptedSave = false;
  int _nextLinkKey = 1;

  bool get _isNew => topicId == null;

  LearningTopicFormEditingState? get _editing => switch (state) {
    final LearningTopicFormEditingState editing => editing,
    _ => null,
  };

  Future<void> _onStarted(
    LearningTopicFormStartedEvent event,
    Emitter<LearningTopicFormState> emit,
  ) async {
    final id = topicId;
    if (id == null || _editing != null) return;
    emit(const LearningTopicFormLoadingState());
    switch (await _getTopic(id)) {
      case Success(value: final detail):
        _opening = LearningTopicDraft.of(detail.topic);
        _openingHasVisibleLinkedSkill = detail.hasVisibleLinkedSkill;
        _nextLinkKey = _opening.links.length;
        emit(LearningTopicFormEditingState(draft: _opening, isNew: false));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const LearningTopicFormNotFoundState());
      case Failed(:final failure):
        emit(LearningTopicFormLoadErrorState.from(failure));
    }
  }

  void _onTextChanged(
    LearningTopicFormTextChangedEvent event,
    Emitter<LearningTopicFormState> emit,
  ) {
    final value = event.value;
    _change(
      emit,
      (draft) => switch (event.field) {
        LearningTextField.title => draft.copyWith(
          title: LearningTopicDraft.limitTitle(value),
        ),
        LearningTextField.source => draft.copyWith(source: value),
        LearningTextField.whatToCover => draft.copyWith(whatToCover: value),
      },
    );
  }

  /// Ignored while saving, so what is stored is what is on screen.
  void _change(
    Emitter<LearningTopicFormState> emit,
    LearningTopicDraft Function(LearningTopicDraft draft) edit,
  ) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return;
    final draft = edit(editing.draft);
    emit(
      editing.copyWith(
        draft: draft,
        validation: _hasAttemptedSave
            ? _validate(draft)
            : const LearningValidation(),
        isDirty: draft != _opening,
      ),
    );
  }

  Future<void> _onSaveRequested(
    LearningTopicFormSaveRequestedEvent event,
    Emitter<LearningTopicFormState> emit,
  ) async {
    final editing = _editing;
    if (editing == null || editing.isSaving) return;
    _hasAttemptedSave = true;
    final validation = _validate(editing.draft);
    if (!validation.isValid) {
      emit(
        editing.copyWith(
          validation: validation,
          rejectedSaveCount: editing.rejectedSaveCount + 1,
        ),
      );
      return;
    }

    final id = topicId;
    if (id != null && !editing.isDirty) {
      emit(LearningTopicFormClosedState(topicId: id));
      return;
    }

    final saving = editing.copyWith(
      validation: validation,
      isSaving: true,
      saveFailure: null,
    );
    emit(saving);

    switch (await _store(saving.draft)) {
      case Success(value: final savedId):
        final shouldOfferSkill =
            !_isNew &&
            _opening.stage != LearningStage.learned &&
            saving.draft.stage == LearningStage.learned &&
            !_openingHasVisibleLinkedSkill;
        emit(
          LearningTopicFormSavedState(
            topicId: savedId,
            isNew: _isNew,
            offerSkillToken: shouldOfferSkill
                ? _clock().millisecondsSinceEpoch
                : null,
          ),
        );
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const LearningTopicFormNotFoundState());
      case Failed(:final failure):
        emit(
          saving.copyWith(
            isSaving: false,
            saveFailure: failure.kind,
            saveFailureCount: saving.saveFailureCount + 1,
          ),
        );
    }
  }

  Future<Result<int>> _store(LearningTopicDraft draft) async {
    final id = topicId;
    if (id == null) return _saveNewTopic(draft);
    return switch (await _updateTopic(id, draft)) {
      Success() => Success(id),
      Failed(:final failure) => Failed(failure),
    };
  }
}
