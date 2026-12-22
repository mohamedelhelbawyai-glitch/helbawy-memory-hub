import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/skill_lookup/domain/entities/skill_prefill.dart';
import '../../domain/entities/skill_draft.dart';
import '../../domain/entities/skill_duplicate.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/usecases/find_duplicate_skill.dart';
import '../../domain/usecases/get_skill.dart';
import '../../domain/usecases/save_new_skill.dart';
import '../../domain/usecases/update_skill.dart';
import '../../domain/usecases/validate_skill.dart';

part 'skill_form_event.dart';
part 'skill_form_state.dart';

/// Entering a new skill, or editing the one with [skillId], which starts
/// loading on [SkillFormStartedEvent]. A new or renamed skill whose name is
/// already used stops the save to ask; "Save anyway" saves without asking.
class SkillFormBloc extends Bloc<SkillFormEvent, SkillFormState> {
  SkillFormBloc({
    required this._getSkill,
    required this._saveNewSkill,
    required this._updateSkill,
    required this._validate,
    required this._findDuplicate,
    this.skillId,
    SkillPrefill? prefill,
  }) : _opening = _initialDraft(skillId, prefill),
       super(
         skillId == null
             ? SkillFormEditingState(
                 draft: _initialDraft(skillId, prefill),
                 isNew: true,
               )
             : const SkillFormLoadingState(),
       ) {
    on<SkillFormStartedEvent>(_onStarted);
    on<SkillFormTextChangedEvent>(_onTextChanged);
    on<SkillFormLevelChangedEvent>(
      (event, emit) => _change(emit, (d) => d.copyWith(level: event.level)),
    );
    on<SkillFormYearsIncreasedEvent>(
      (event, emit) => _change(emit, (d) => d.withYearsIncreased()),
    );
    on<SkillFormYearsDecreasedEvent>(
      (event, emit) => _change(emit, (d) => d.withYearsDecreased()),
    );
    on<SkillFormLastUsedChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withLastUsed(event.date)),
    );
    on<SkillFormTagAddedEvent>(
      (event, emit) => _change(emit, (d) => d.withTag(event.tag)),
    );
    on<SkillFormTagRemovedEvent>(
      (event, emit) => _change(emit, (d) => d.withoutTag(event.tag)),
    );
    on<SkillFormCertificatesLinkedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.withLinkedCertificates(event.certificates)),
    );
    on<SkillFormCertificateUnlinkedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.withoutLinkedCertificate(event.certificateId)),
    );
    on<SkillFormSaveRequestedEvent>(_onSaveRequested);
    on<SkillFormSaveConfirmedEvent>(_onSaveConfirmed);
  }

  final int? skillId;
  final GetSkill _getSkill;
  final SaveNewSkill _saveNewSkill;
  final UpdateSkill _updateSkill;
  final ValidateSkill _validate;
  final FindDuplicateSkill _findDuplicate;

  /// What the form opened with; a difference is a change worth keeping.
  SkillDraft _opening;
  bool _hasAttemptedSave = false;

  static SkillDraft _initialDraft(int? skillId, SkillPrefill? prefill) {
    if (skillId != null || prefill == null) return const SkillDraft();
    return SkillDraft(
      name: SkillDraft.limitName(prefill.name),
      notes: prefill.notes,
    );
  }

  bool get _isNew => skillId == null;

  SkillFormEditingState? get _editing => switch (state) {
    final SkillFormEditingState editing => editing,
    _ => null,
  };

  Future<void> _onStarted(
    SkillFormStartedEvent event,
    Emitter<SkillFormState> emit,
  ) async {
    final id = skillId;
    if (id == null || _editing != null) return;
    emit(const SkillFormLoadingState());
    switch (await _getSkill(id)) {
      case Success(value: final detail):
        _opening = SkillDraft.of(detail);
        emit(SkillFormEditingState(draft: _opening, isNew: false));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const SkillFormNotFoundState());
      case Failed(:final failure):
        emit(SkillFormLoadErrorState.from(failure));
    }
  }

  void _onTextChanged(
    SkillFormTextChangedEvent event,
    Emitter<SkillFormState> emit,
  ) {
    final value = event.value;
    _change(
      emit,
      (draft) => switch (event.field) {
        SkillTextField.name => draft.copyWith(
          name: SkillDraft.limitName(value),
        ),
        SkillTextField.category => draft.copyWith(category: value),
        SkillTextField.notes => draft.copyWith(notes: value),
      },
    );
  }

  /// Ignored while saving, so what is stored is what is on screen.
  void _change(
    Emitter<SkillFormState> emit,
    SkillDraft Function(SkillDraft draft) edit,
  ) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return;
    final draft = edit(editing.draft);
    emit(
      editing.copyWith(
        draft: draft,
        errors: _hasAttemptedSave ? _validate(draft) : const {},
        isDirty: draft != _opening,
      ),
    );
  }

  Future<void> _onSaveRequested(
    SkillFormSaveRequestedEvent event,
    Emitter<SkillFormState> emit,
  ) async {
    final editing = _readyToSave(emit);
    if (editing == null) return;
    final id = skillId;
    if (id != null && !editing.isDirty) {
      emit(SkillFormClosedState(skillId: id));
      return;
    }
    if (_isNew || editing.draft.nameChangedSince(_opening)) {
      await _checkDuplicateThenSave(editing, emit);
      return;
    }
    await _save(editing, emit);
  }

  Future<void> _onSaveConfirmed(
    SkillFormSaveConfirmedEvent event,
    Emitter<SkillFormState> emit,
  ) async {
    final editing = _readyToSave(emit);
    if (editing == null) return;
    await _save(editing, emit);
  }

  /// The form when it can be saved now. A refused save shows its errors.
  SkillFormEditingState? _readyToSave(Emitter<SkillFormState> emit) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return null;
    _hasAttemptedSave = true;
    final errors = _validate(editing.draft);
    if (errors.isEmpty) return editing.copyWith(errors: errors);
    emit(
      editing.copyWith(
        errors: errors,
        rejectedSaveCount: editing.rejectedSaveCount + 1,
      ),
    );
    return null;
  }

  /// Runs while saving, so Save and the fields stay disabled meanwhile.
  Future<void> _checkDuplicateThenSave(
    SkillFormEditingState editing,
    Emitter<SkillFormState> emit,
  ) async {
    final checking = editing.copyWith(isSaving: true, saveFailure: () => null);
    emit(checking);
    final check = await _findDuplicate(
      checking.draft.name,
      excludingId: skillId,
    );
    switch (check) {
      case Success(value: DuplicateOf(:final skillId)):
        emit(
          checking.copyWith(
            isSaving: false,
            duplicateSkillId: skillId,
            duplicateQuestionCount: checking.duplicateQuestionCount + 1,
          ),
        );
      case Success(value: NoDuplicate()):
        await _save(checking, emit);
      case Failed():
        emit(_failedSave(checking, FailureKind.saveFailed));
    }
  }

  Future<void> _save(
    SkillFormEditingState editing,
    Emitter<SkillFormState> emit,
  ) async {
    final saving = editing.copyWith(isSaving: true, saveFailure: () => null);
    emit(saving);
    switch (await _store(saving.draft)) {
      case Success(value: final id):
        emit(SkillFormSavedState(skillId: id, isNew: _isNew));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const SkillFormNotFoundState());
      case Failed(:final failure):
        emit(_failedSave(saving, failure.kind));
    }
  }

  SkillFormEditingState _failedSave(
    SkillFormEditingState saving,
    FailureKind kind,
  ) => saving.copyWith(
    isSaving: false,
    saveFailure: () => kind,
    saveFailureCount: saving.saveFailureCount + 1,
  );

  /// Stores the form and completes with the skill's id.
  Future<Result<int>> _store(SkillDraft draft) async {
    final id = skillId;
    if (id == null) return _saveNewSkill(draft);
    return switch (await _updateSkill(id, draft, opening: _opening)) {
      Success() => Success(id),
      Failed(:final failure) => Failed(failure),
    };
  }
}
