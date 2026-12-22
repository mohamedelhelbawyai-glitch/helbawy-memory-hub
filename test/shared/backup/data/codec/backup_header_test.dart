import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/backup/data/codec/backup_exceptions.dart';
import 'package:my_hub/shared/backup/data/codec/backup_header.dart';

void main() {
  BackupHeader header() => BackupHeader(
    iterations: 200000,
    salt: List.generate(16, (i) => i),
    baseNonce: List.generate(12, (i) => 100 + i),
    chunkSize: 1 << 20,
  );

  test('has a fixed length and starts with MHBK', () {
    final bytes = header().toBytes();

    expect(bytes, hasLength(BackupHeader.length));
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'MHBK');
  });

  test('is read back exactly', () {
    final parsed = BackupHeader.parse(header().toBytes());

    expect(parsed.iterations, 200000);
    expect(parsed.salt, List.generate(16, (i) => i));
    expect(parsed.baseNonce, List.generate(12, (i) => 100 + i));
    expect(parsed.chunkSize, 1 << 20);
    expect(parsed.toBytes(), header().toBytes());
  });

  test('something that does not start with the magic is not a backup', () {
    final bytes = header().toBytes()..[0] = 0x50;

    expect(
      () => BackupHeader.parse(bytes),
      throwsA(isA<NotABackupException>()),
    );
  });

  test('a file shorter than a header is not a backup', () {
    expect(
      () => BackupHeader.parse(Uint8List(10)),
      throwsA(isA<NotABackupException>()),
    );
    expect(
      () => BackupHeader.parse(Uint8List(0)),
      throwsA(isA<NotABackupException>()),
    );
  });

  test('a newer format version is reported as newer', () {
    final bytes = header().toBytes()..[4] = BackupHeader.formatVersion + 1;

    expect(
      () => BackupHeader.parse(bytes),
      throwsA(
        isA<NewerBackupException>().having(
          (error) => error.version,
          'version',
          BackupHeader.formatVersion + 1,
        ),
      ),
    );
  });

  test('version 0 and an unknown key derivation are not a backup', () {
    expect(
      () => BackupHeader.parse(header().toBytes()..[4] = 0),
      throwsA(isA<NotABackupException>()),
    );
    expect(
      () => BackupHeader.parse(header().toBytes()..[5] = 9),
      throwsA(isA<NotABackupException>()),
    );
  });

  test('a zero chunk size or zero iterations is not a backup', () {
    final noChunks = BackupHeader(
      iterations: 1,
      salt: List.filled(16, 0),
      baseNonce: List.filled(12, 0),
      chunkSize: 0,
    );
    final noWork = BackupHeader(
      iterations: 0,
      salt: List.filled(16, 0),
      baseNonce: List.filled(12, 0),
      chunkSize: 64,
    );

    expect(
      () => BackupHeader.parse(noChunks.toBytes()),
      throwsA(isA<NotABackupException>()),
    );
    expect(
      () => BackupHeader.parse(noWork.toBytes()),
      throwsA(isA<NotABackupException>()),
    );
  });

  test(
    'an iteration count or chunk size beyond the limits is not a backup',
    () {
      final tooMuchWork = BackupHeader(
        iterations: BackupHeader.maxIterations + 1,
        salt: List.filled(16, 0),
        baseNonce: List.filled(12, 0),
        chunkSize: 64,
      );
      final tooBigChunks = BackupHeader(
        iterations: 1,
        salt: List.filled(16, 0),
        baseNonce: List.filled(12, 0),
        chunkSize: BackupHeader.maxChunkSize + 1,
      );
      final atTheLimits = BackupHeader(
        iterations: BackupHeader.maxIterations,
        salt: List.filled(16, 0),
        baseNonce: List.filled(12, 0),
        chunkSize: BackupHeader.maxChunkSize,
      );

      expect(
        () => BackupHeader.parse(tooMuchWork.toBytes()),
        throwsA(isA<NotABackupException>()),
      );
      expect(
        () => BackupHeader.parse(tooBigChunks.toBytes()),
        throwsA(isA<NotABackupException>()),
      );
      expect(
        BackupHeader.parse(atTheLimits.toBytes()).iterations,
        BackupHeader.maxIterations,
      );
    },
  );
}
