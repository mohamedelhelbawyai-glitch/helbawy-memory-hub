import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/datasources/attachment_picker_gateway.dart';
import 'package:my_hub/features/certificates/data/repositories/attachment_repository_impl.dart';
import 'package:my_hub/features/certificates/domain/entities/attach_outcome.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

class _Picker implements AttachmentPickerGateway {
  Future<PickedFile?> Function() onPick = () async => null;

  @override
  Future<PickedFile?> pick(AttachSource source) => onPick();
}

const _pdf = [0x25, 0x50, 0x44, 0x46, 0x2D, 0x31];
const _jpg = [0xFF, 0xD8, 0xFF, 0xE0];
const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

void main() {
  late TempStorage storage;
  late _Picker picker;
  late AttachmentRepositoryImpl repository;

  setUp(() {
    storage = TempStorage();
    picker = _Picker();
    repository = AttachmentRepositoryImpl(
      picker,
      storage.files,
      StartupCleanup(storage.files, storage.database()),
      TestClock().call,
    );
  });

  late File copy;

  void choose(String name, List<int> bytes, {int? size}) {
    picker.onPick = () async {
      copy = storage.writeTransient('picked/$name')..writeAsBytesSync(bytes);
      if (size != null) {
        copy.openSync(mode: FileMode.append)
          ..truncateSync(size)
          ..closeSync();
      }
      return PickedFile(path: copy.path, name: name);
    };
  }

  Future<AttachOutcome> attach([
    AttachSource source = AttachSource.files,
  ]) async => switch (await repository.attach(source)) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.exception}'),
  };

  Future<CertificateFile> attached([
    AttachSource source = AttachSource.files,
  ]) async => (await attach(source) as Attached).file.file;

  test('keeps its own copy and deletes the picker copy', () async {
    choose('Proof.pdf', _pdf);

    final file = await attached();

    expect(file.name, 'Proof.pdf');
    expect(file.kind, CertificateFileKind.pdf);
    expect(file.sizeBytes, _pdf.length);
    expect(file.relativePath, startsWith('staging/'));
    expect(storage.hubFile(file.relativePath).readAsBytesSync(), _pdf);
    expect(copy.existsSync(), isFalse);
  });

  test('never deletes a source outside the transient directory', () async {
    final original = File('${storage.root.path}/own.pdf')
      ..writeAsBytesSync(_pdf);
    picker.onPick = () async =>
        PickedFile(path: original.path, name: 'own.pdf');

    final file = await attached();
    original.writeAsStringSync('changed');

    expect(storage.hubFile(file.relativePath).readAsBytesSync(), _pdf);
  });

  test('accepts exactly 20 MB and refuses one byte more', () async {
    choose('a.pdf', _pdf, size: CertificateFile.maxSizeBytes);
    expect(await attach(), isA<Attached>());

    choose('a.pdf', _pdf, size: CertificateFile.maxSizeBytes + 1);
    expect(await attach(), isA<AttachTooLarge>());
    expect(copy.existsSync(), isFalse);
  });

  for (final (name, bytes) in [
    ('a.gif', _png),
    ('a.pdf', [1, 2, 3, 4, 5, 6]),
    ('a.heic', _jpg),
    ('noextension', [0, 0]),
    ('empty.png', <int>[]),
  ]) {
    test('refuses $name with bytes $bytes', () async {
      choose(name, bytes);

      expect(await attach(), isA<AttachBadType>());
    });
  }

  test('a .jpeg file and an unnamed one are recognised', () async {
    choose('photo.JPEG', _jpg);
    expect((await attached()).kind, CertificateFileKind.jpg);

    choose('scan', _png);
    expect((await attached()).name, 'scan.png');
  });

  test('a camera photo is named after the day', () async {
    choose('4f1c.jpg', _jpg);

    expect((await attached(AttachSource.camera)).name, 'scan-2026-12-05.jpg');
  });

  test('a gallery image keeps a usable name', () async {
    choose('holiday.png', _png);

    expect((await attached(AttachSource.gallery)).name, 'holiday.png');
  });

  for (final generated in [
    'image_picker_9A1B-22.jpg',
    'image_picker4471.jpg',
    '1c0a9d3e-77aa-4b0e-9c1d-0123456789ab.jpg',
  ]) {
    test('a gallery image named $generated gets a dated name', () async {
      choose(generated, _jpg);

      expect(
        (await attached(AttachSource.gallery)).name,
        'photo-2026-12-05.jpg',
      );
    });
  }

  test('leaving the picker is not a failure', () async {
    expect(await attach(), isA<AttachCancelled>());
  });

  Matcher failsWith(FailureKind kind) => isA<Failed<AttachOutcome>>().having(
    (failed) => failed.failure.kind,
    'kind',
    kind,
  );

  test('a refused camera is reported as permission denied', () async {
    picker.onPick = () => throw const PickerPermissionDenied();

    expect(
      await repository.attach(AttachSource.camera),
      failsWith(FailureKind.permissionDenied),
    );
  });

  test('a picker or copy failure is reported', () async {
    picker.onPick = () => throw Exception('picker');
    expect(
      await repository.attach(AttachSource.files),
      failsWith(FailureKind.actionFailed),
    );

    picker.onPick = () async =>
        const PickedFile(path: '/nowhere/a.pdf', name: 'a.pdf');
    expect(
      await repository.attach(AttachSource.files),
      failsWith(FailureKind.actionFailed),
    );
  });

  test('discarding removes the staged copy', () async {
    choose('a.pdf', _pdf);
    final outcome = await attach() as Attached;

    await repository.discard(outcome.file);

    expect(
      storage.hubFile(outcome.file.file.relativePath).existsSync(),
      isFalse,
    );
  });
}
