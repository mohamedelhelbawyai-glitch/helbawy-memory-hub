import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/entities/attach_outcome.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/usecases/attach_file.dart';
import '../../domain/usecases/discard_attachment.dart';
import '../../domain/usecases/get_certificate.dart';
import '../../domain/usecases/save_new_certificate.dart';
import '../../domain/usecases/update_certificate.dart';
import '../../domain/usecases/validate_certificate.dart';

part 'certificate_form_event.dart';
part 'certificate_form_state.dart';

/// Entering a new certificate, or editing the one with [certificateId], which
/// starts loading on [CertificateFormStartedEvent]. It lives on while the app is
/// locked over the form.
class CertificateFormBloc
    extends Bloc<CertificateFormEvent, CertificateFormState> {
  CertificateFormBloc({
    required this._getCertificate,
    required this._attachFile,
    required this._discardAttachment,
    required this._saveCertificate,
    required this._updateCertificate,
    required this._validate,
    required Clock clock,
    this.certificateId,
  }) : _opening = CertificateDraft(issueDate: _dateOf(clock())),
       super(
         certificateId == null
             ? CertificateFormEditingState(
                 draft: CertificateDraft(issueDate: _dateOf(clock())),
               )
             : const CertificateFormLoadingState(),
       ) {
    on<CertificateFormStartedEvent>(_onStarted);
    on<CertificateFormTextChangedEvent>(_onTextChanged);
    on<CertificateFormIssueDateChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withIssueDate(event.date)),
    );
    on<CertificateFormExpiryDateChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withExpiryDate(event.date)),
    );
    on<CertificateFormTagAddedEvent>(
      (event, emit) => _change(emit, (d) => d.withTag(event.tag)),
    );
    on<CertificateFormTagRemovedEvent>(
      (event, emit) => _change(emit, (d) => d.withoutTag(event.tag)),
    );
    on<CertificateFormAttachRequestedEvent>(_onAttachRequested);
    on<CertificateFormFileRemovedEvent>(_onFileRemoved);
    on<CertificateFormSaveRequestedEvent>(_onSaveRequested);
  }

  final int? certificateId;
  final GetCertificate _getCertificate;
  final UpdateCertificate _updateCertificate;
  final AttachFile _attachFile;
  final DiscardAttachment _discardAttachment;
  final SaveNewCertificate _saveCertificate;
  final ValidateCertificate _validate;

  /// What the form opened with; a difference is a change worth keeping.
  CertificateDraft _opening;
  bool _hasAttemptedSave = false;
  bool _isClosing = false;

  static DateTime _dateOf(DateTime now) =>
      DateTime(now.year, now.month, now.day);

  CertificateFormEditingState? get _editing => switch (state) {
    final CertificateFormEditingState editing => editing,
    _ => null,
  };

  Future<void> _onStarted(
    CertificateFormStartedEvent event,
    Emitter<CertificateFormState> emit,
  ) async {
    final id = certificateId;
    if (id == null || _editing != null) return;
    emit(const CertificateFormLoadingState());
    final result = await _getCertificate(id);
    if (_isClosing) return;
    switch (result) {
      case Success(value: CertificateDetail(:final certificate)):
        _opening = CertificateDraft.of(certificate);
        emit(CertificateFormEditingState(draft: _opening));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const CertificateFormNotFoundState());
      case Failed(:final failure):
        emit(CertificateFormLoadErrorState.from(failure));
    }
  }

  void _onTextChanged(
    CertificateFormTextChangedEvent event,
    Emitter<CertificateFormState> emit,
  ) {
    final value = event.value;
    _change(
      emit,
      (draft) => switch (event.field) {
        CertificateTextField.title => draft.copyWith(
          title: CertificateDraft.limitTitle(value),
        ),
        CertificateTextField.issuer => draft.copyWith(issuer: value),
        CertificateTextField.credentialId => draft.copyWith(
          credentialId: value,
        ),
        CertificateTextField.verificationLink => draft.copyWith(
          verificationLink: value,
        ),
        CertificateTextField.description => draft.copyWith(description: value),
      },
    );
  }

  /// Ignored while saving, so what is stored is what is on screen.
  void _change(
    Emitter<CertificateFormState> emit,
    CertificateDraft Function(CertificateDraft draft) edit,
  ) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return;
    emit(_withDraft(editing, edit(editing.draft)));
  }

  CertificateFormEditingState _withDraft(
    CertificateFormEditingState editing,
    CertificateDraft draft,
  ) => editing.copyWith(
    draft: draft,
    errors: _hasAttemptedSave ? _validate(draft) : const {},
    isDirty: draft != _opening,
  );

  Future<void> _onAttachRequested(
    CertificateFormAttachRequestedEvent event,
    Emitter<CertificateFormState> emit,
  ) async {
    final before = _editing;
    if (before == null || before.isBusy) return;
    emit(before.copyWith(isAttaching: true, attachProblem: () => null));

    final result = await _attachFile(event.source);

    final after = _editing;
    if (_isClosing || after == null) {
      if (result case Success(value: Attached(:final file))) {
        await _discardAttachment(file);
      }
      return;
    }
    final settled = after.copyWith(isAttaching: false);
    switch (result) {
      case Success(value: Attached(:final file)):
        final replaced = settled.draft.attachment;
        emit(_withDraft(settled, settled.draft.copyWith(attachment: file)));
        await _discardIfStaged(replaced);
      case Success(value: AttachCancelled()):
        emit(settled);
      case Success(value: AttachTooLarge()):
        emit(settled.copyWith(attachProblem: () => AttachProblem.tooLarge));
      case Success(value: AttachBadType()):
        emit(settled.copyWith(attachProblem: () => AttachProblem.badType));
      case Failed(:final failure):
        emit(
          settled.copyWith(
            attachProblem: () => failure.kind == FailureKind.permissionDenied
                ? AttachProblem.cameraDenied
                : AttachProblem.failed,
          ),
        );
    }
  }

  Future<void> _onFileRemoved(
    CertificateFormFileRemovedEvent event,
    Emitter<CertificateFormState> emit,
  ) async {
    final editing = _editing;
    if (editing == null || editing.isBusy) return;
    final removed = editing.draft.attachment;
    emit(
      _withDraft(
        editing,
        editing.draft.copyWith(attachment: const NoAttachment()),
      ).copyWith(attachProblem: () => null),
    );
    await _discardIfStaged(removed);
  }

  Future<void> _onSaveRequested(
    CertificateFormSaveRequestedEvent event,
    Emitter<CertificateFormState> emit,
  ) async {
    final editing = _editing;
    if (editing == null || editing.isBusy) return;
    _hasAttemptedSave = true;
    final errors = _validate(editing.draft);
    if (errors.isNotEmpty) {
      emit(
        editing.copyWith(
          errors: errors,
          rejectedSaveCount: editing.rejectedSaveCount + 1,
        ),
      );
      return;
    }
    final saving = editing.copyWith(
      errors: errors,
      isSaving: true,
      saveFailure: () => null,
    );
    emit(saving);

    switch (await _store(saving.draft)) {
      case Success():
        emit(const CertificateFormSavedState());
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        await _discardIfStaged(saving.draft.attachment);
        emit(const CertificateFormNotFoundState());
      case Failed(:final failure):
        // A form closed during the save has no further use for its file.
        if (_isClosing) await _discardIfStaged(saving.draft.attachment);
        emit(
          saving.copyWith(
            isSaving: false,
            saveFailure: () => failure.kind,
            saveFailureCount: saving.saveFailureCount + 1,
          ),
        );
    }
  }

  Future<Result<Object?>> _store(CertificateDraft draft) async =>
      switch (certificateId) {
        final id? => await _updateCertificate(id, draft),
        null => await _saveCertificate(draft),
      };

  Future<void> _discardIfStaged(DraftAttachment attachment) async {
    if (attachment case final StagedFile staged) {
      await _discardAttachment(staged);
    }
  }

  /// Leaving without a save removes the copies the form made. A running save
  /// owns its file until it ends.
  @override
  Future<void> close() async {
    if (!_isClosing) {
      _isClosing = true;
      final editing = _editing;
      if (editing != null && !editing.isSaving) {
        await _discardIfStaged(editing.draft.attachment);
      }
    }
    return super.close();
  }
}
