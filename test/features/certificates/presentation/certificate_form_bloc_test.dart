import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/entities/attach_outcome.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';
import 'package:my_hub/features/certificates/domain/usecases/attach_file.dart';
import 'package:my_hub/features/certificates/domain/usecases/discard_attachment.dart';
import 'package:my_hub/features/certificates/domain/usecases/get_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/save_new_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/update_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/validate_certificate.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_form_bloc.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';

void main() {
  late FakeCertificates certificates;
  late FakeAttachments attachments;
  late CertificateFormBloc bloc;

  setUp(() {
    certificates = FakeCertificates();
    attachments = FakeAttachments();
    bloc = CertificateFormBloc(
      getCertificate: GetCertificate(certificates),
      updateCertificate: UpdateCertificate(certificates),
      attachFile: AttachFile(attachments),
      discardAttachment: DiscardAttachment(attachments),
      saveCertificate: SaveNewCertificate(certificates),
      validate: const ValidateCertificate(),
      clock: TestClock().call,
    );
  });
  tearDown(() => bloc.close());

  CertificateFormEditingState editing() =>
      bloc.state as CertificateFormEditingState;

  Future<void> send(CertificateFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> type(CertificateTextField field, String value) =>
      send(CertificateFormTextChangedEvent(field, value));

  Future<void> fillRequired() async {
    await type(CertificateTextField.title, 'Cloud');
    await type(CertificateTextField.issuer, 'Academy');
  }

  Future<void> attach() =>
      send(const CertificateFormAttachRequestedEvent(AttachSource.files));

  const save = CertificateFormSaveRequestedEvent();

  StagedFile staged(String name) =>
      StagedFile(aFile(name: name, folder: 'staging'));

  test('opens clean with today as the issue date', () {
    expect(editing().draft.issueDate, DateTime(2026, 12, 5));
    expect(editing().isDirty, isFalse);
    expect(editing().errors, isEmpty);
  });

  test('fields, dates and tags change the draft', () async {
    await fillRequired();
    await type(CertificateTextField.title, 'x' * 90);
    await send(CertificateFormExpiryDateChangedEvent(DateTime(2030)));
    await send(const CertificateFormTagAddedEvent('#aws'));
    await send(const CertificateFormTagAddedEvent('cloud'));
    await send(const CertificateFormTagRemovedEvent('cloud'));

    expect(editing().draft.title, hasLength(80));
    expect(editing().draft.expiryDate, DateTime(2030));
    expect(editing().draft.tags, ['aws']);
    expect(editing().isDirty, isTrue);
  });

  test('undoing a change makes the form clean again', () async {
    await type(CertificateTextField.title, 'a');
    await type(CertificateTextField.title, '');

    expect(editing().isDirty, isFalse);
  });

  test('errors appear on the first save, then follow the fields', () async {
    await send(const CertificateFormIssueDateChangedEvent(null));
    expect(editing().errors, isEmpty);

    await send(save);
    expect(editing().errors, hasLength(3));
    expect(editing().rejectedSaveCount, 1);

    await type(CertificateTextField.title, 'a');
    expect(editing().errors, isNot(contains(CertificateError.titleMissing)));
    expect(certificates.created, isEmpty);
  });

  test('saves a valid draft with its file', () async {
    await fillRequired();
    await attach();

    await send(save);

    expect(bloc.state, isA<CertificateFormSavedState>());
    expect(certificates.created.single.attachment, isA<StagedFile>());
  });

  for (final (outcome, problem) in <(Result<AttachOutcome>, AttachProblem?)>[
    (const Success(AttachTooLarge()), AttachProblem.tooLarge),
    (const Success(AttachBadType()), AttachProblem.badType),
    (const Success(AttachCancelled()), null),
    (
      const Failed(Failure(FailureKind.permissionDenied)),
      AttachProblem.cameraDenied,
    ),
    (const Failed(Failure(FailureKind.actionFailed)), AttachProblem.failed),
  ]) {
    test('a refused replacement keeps the file: $problem', () async {
      attachments.next = Success(Attached(staged('first.jpg')));
      await attach();
      attachments.next = outcome;

      await attach();

      expect(editing().attachProblem, problem);
      expect((editing().draft.attachment as StagedFile).file.name, 'first.jpg');
      expect(editing().isAttaching, isFalse);
      expect(attachments.discarded, isEmpty);
    });
  }

  test('replacing and removing discard the earlier copy', () async {
    final first = staged('first.jpg');
    final second = staged('second.jpg');
    attachments.next = Success(Attached(first));
    await attach();
    attachments.next = Success(Attached(second));
    await attach();
    expect(attachments.discarded, [first]);

    await send(const CertificateFormFileRemovedEvent());

    expect(attachments.discarded, [first, second]);
    expect(editing().draft.attachment, isA<NoAttachment>());
    expect(editing().isDirty, isFalse);
  });

  for (final kind in [FailureKind.storageFull, FailureKind.saveFailed]) {
    test('a $kind save keeps every entry and the file', () async {
      await fillRequired();
      await attach();
      certificates.createFailure = kind;

      await send(save);

      expect(editing().saveFailure, kind);
      expect(editing().saveFailureCount, 1);
      expect(editing().isSaving, isFalse);
      expect(editing().draft.title, 'Cloud');
      expect(editing().draft.attachment, isA<StagedFile>());
      expect(attachments.discarded, isEmpty);
    });
  }

  test('a second save is ignored while one runs', () async {
    await fillRequired();
    certificates.holdSave = Completer();

    await send(save);
    await send(save);
    certificates.holdSave!.complete();
    await pumpEventQueue();

    expect(certificates.created, hasLength(1));
  });

  test('save and a second attach wait for the running attach', () async {
    await fillRequired();
    attachments.hold = Completer();

    await attach();
    expect(editing().isAttaching, isTrue);
    await attach();
    await send(save);
    attachments.hold!.complete();
    await pumpEventQueue();

    expect(attachments.sources, hasLength(1));
    expect(certificates.created, isEmpty);
  });

  test('closing discards the staged file', () async {
    await attach();

    await bloc.close();

    expect(attachments.discarded, hasLength(1));
  });

  test('closing discards a file whose attach ends afterwards', () async {
    attachments.hold = Completer();
    await attach();

    final closing = bloc.close();
    attachments.hold!.complete();
    await closing;
    await pumpEventQueue();

    expect(attachments.discarded, hasLength(1));
  });

  test('a saved file is not discarded', () async {
    await fillRequired();
    await attach();
    await send(save);

    await bloc.close();

    expect(attachments.discarded, isEmpty);
  });

  test('a save failing after the form closed discards the file', () async {
    await fillRequired();
    await attach();
    certificates
      ..holdSave = Completer()
      ..createFailure = FailureKind.saveFailed;
    await send(save);

    final closing = bloc.close();
    certificates.holdSave!.complete();
    await closing;
    await pumpEventQueue();

    expect(attachments.discarded, hasLength(1));
  });
}
