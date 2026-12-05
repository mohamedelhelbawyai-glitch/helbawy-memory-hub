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

  CertificateFormBloc build(int id) => CertificateFormBloc(
    certificateId: id,
    getCertificate: GetCertificate(certificates),
    attachFile: AttachFile(attachments),
    discardAttachment: DiscardAttachment(attachments),
    saveCertificate: SaveNewCertificate(certificates),
    updateCertificate: UpdateCertificate(certificates),
    validate: const ValidateCertificate(),
    clock: TestClock().call,
  );

  setUp(() {
    certificates = FakeCertificates()
      ..items.add(aCertificate(tags: ['aws'], file: aFile()));
    attachments = FakeAttachments();
    bloc = build(1);
  });
  tearDown(() => bloc.close());

  Future<void> send(CertificateFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> start() => send(const CertificateFormStartedEvent());

  CertificateFormEditingState editing() =>
      bloc.state as CertificateFormEditingState;

  Future<void> title(String value) =>
      send(CertificateFormTextChangedEvent(CertificateTextField.title, value));

  const save = CertificateFormSaveRequestedEvent();

  test('loads, then opens clean with the stored values', () async {
    certificates.holdReads = Completer();
    await start();
    expect(bloc.state, isA<CertificateFormLoadingState>());

    certificates.holdReads!.complete();
    await pumpEventQueue();

    expect(editing().draft.title, 'Cloud practitioner');
    expect(editing().draft.issueDate, DateTime(2025, 3, 14));
    expect(editing().draft.tags, ['aws']);
    expect(editing().draft.attachment, isA<StoredAttachment>());
    expect(editing().isDirty, isFalse);
  });

  test('an absent certificate is not found', () async {
    bloc = build(9);
    await start();

    expect(bloc.state, isA<CertificateFormNotFoundState>());
  });

  test('a failed read can be retried', () async {
    certificates.isUnreadable = true;
    await start();
    expect(bloc.state, isA<CertificateFormLoadErrorState>());

    certificates.isUnreadable = false;
    await start();

    expect(editing().draft.title, 'Cloud practitioner');
  });

  test('changes are compared with the stored values', () async {
    await start();

    await title('Other');
    expect(editing().isDirty, isTrue);
    await title('Cloud practitioner');
    expect(editing().isDirty, isFalse);
  });

  test('validates as a new certificate does', () async {
    await start();
    await title(' ');

    await send(save);

    expect(editing().errors, {CertificateError.titleMissing});
    expect(certificates.updated, isEmpty);
  });

  test('saving updates the certificate it opened', () async {
    await start();
    await title(' Renamed ');

    await send(save);

    expect(bloc.state, isA<CertificateFormSavedState>());
    expect(certificates.updated.single.$1, 1);
    expect(certificates.updated.single.$2.title, 'Renamed');
    expect(certificates.created, isEmpty);
  });

  test('closing discards a staged file and never the stored one', () async {
    await start();
    await send(const CertificateFormFileRemovedEvent());
    expect(attachments.discarded, isEmpty);
    await send(const CertificateFormAttachRequestedEvent(AttachSource.files));

    await bloc.close();

    expect(attachments.discarded, hasLength(1));
    expect(attachments.discarded.single.file.relativePath, contains('staging'));
  });

  test('a failed save keeps the form and the stored certificate', () async {
    await start();
    await send(const CertificateFormAttachRequestedEvent(AttachSource.files));
    certificates.updateFailure = FailureKind.saveFailed;

    await send(save);

    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().draft.attachment, isA<StagedFile>());
    expect(attachments.discarded, isEmpty);
    expect(certificates.items.single.file!.relativePath, aFile().relativePath);
  });

  test('a certificate gone at save time is not found', () async {
    await start();
    await send(const CertificateFormAttachRequestedEvent(AttachSource.files));
    certificates.items.clear();

    await send(save);

    expect(bloc.state, isA<CertificateFormNotFoundState>());
    expect(attachments.discarded, hasLength(1));
  });
}
