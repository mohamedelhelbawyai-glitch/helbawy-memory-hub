import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/backup/data/codec/backup_cipher.dart';
import 'package:my_hub/shared/backup/data/codec/backup_exceptions.dart';
import 'package:my_hub/shared/backup/data/codec/backup_header.dart';

void main() {
  const cipher = BackupCipher(iterations: 1000, chunkSize: 64);
  late BackupHeader header;
  late SecretKey key;

  setUp(() async {
    header = cipher.newHeader();
    key = await cipher.deriveKey('correct horse', header);
  });

  Future<Uint8List> encrypt(
    List<int> plain, {
    int index = 0,
    bool isFinal = true,
  }) => cipher.encryptChunk(
    key: key,
    header: header,
    index: index,
    isFinal: isFinal,
    plain: plain,
  );

  Future<Uint8List> decrypt(
    List<int> record, {
    int index = 0,
    bool isFinal = true,
    SecretKey? withKey,
    BackupHeader? withHeader,
  }) => cipher.decryptChunk(
    key: withKey ?? key,
    header: withHeader ?? header,
    index: index,
    isFinal: isFinal,
    record: record,
  );

  final fails = throwsA(isA<WrongPasswordOrDamagedException>());

  test('a chunk decrypts to what was encrypted, whatever its length', () async {
    for (final length in [0, 1, 63, 64]) {
      final plain = List<int>.generate(length, (i) => i * 7 % 256);

      final record = await encrypt(plain);

      expect(record.length, BackupCipher.recordLength(length));
      expect(await decrypt(record), plain);
    }
  });

  test('the same text encrypts differently with another header', () async {
    final other = cipher.newHeader();
    final otherKey = await cipher.deriveKey('correct horse', other);

    final first = await encrypt([1, 2, 3]);
    final second = await cipher.encryptChunk(
      key: otherKey,
      header: other,
      index: 0,
      isFinal: true,
      plain: [1, 2, 3],
    );

    expect(first, isNot(second));
  });

  test('the key depends on the password and on the salt', () async {
    final sameSame = await cipher.deriveKey('correct horse', header);
    final otherPassword = await cipher.deriveKey('wrong horse', header);
    final otherSalt = await cipher.deriveKey(
      'correct horse',
      cipher.newHeader(),
    );

    expect(await sameSame.extractBytes(), await key.extractBytes());
    expect(await otherPassword.extractBytes(), isNot(await key.extractBytes()));
    expect(await otherSalt.extractBytes(), isNot(await key.extractBytes()));
  });

  test('a wrong password does not authenticate', () async {
    final record = await encrypt([1, 2, 3]);
    final wrong = await cipher.deriveKey('wrong horse', header);

    expect(decrypt(record, withKey: wrong), fails);
  });

  test('a flipped bit anywhere in a chunk fails', () async {
    final record = await encrypt(List.filled(40, 9));
    for (var at = 0; at < record.length; at++) {
      final changed = Uint8List.fromList(record)..[at] ^= 1;

      await expectLater(decrypt(changed), fails, reason: 'byte $at');
    }
  });

  test('a changed header fails', () async {
    final record = await encrypt([1, 2, 3]);
    final changed = BackupHeader(
      iterations: header.iterations + 1,
      salt: header.salt,
      baseNonce: header.baseNonce,
      chunkSize: header.chunkSize,
    );

    expect(decrypt(record, withHeader: changed), fails);
  });

  test('a chunk moved to another position fails', () async {
    final record = await encrypt([1, 2, 3], index: 1, isFinal: false);

    expect(decrypt(record, index: 2, isFinal: false), fails);
    expect(decrypt(record, index: 0, isFinal: false), fails);
  });

  test(
    'a chunk read as final when it was not, or the reverse, fails',
    () async {
      final middle = await encrypt([1, 2, 3], index: 3, isFinal: false);
      final last = await encrypt([1, 2, 3], index: 3);

      expect(decrypt(middle, index: 3), fails);
      expect(decrypt(last, index: 3, isFinal: false), fails);
    },
  );

  test('a record shorter than the tag fails', () {
    expect(decrypt([1, 2, 3]), fails);
    expect(decrypt(const []), fails);
  });

  test('the chunk number changes the nonce, so every chunk differs', () async {
    final first = await encrypt([5, 5, 5], index: 0, isFinal: false);
    final second = await encrypt([5, 5, 5], index: 1, isFinal: false);

    expect(first, isNot(second));
  });

  test('new headers have random salts and nonces', () {
    final a = cipher.newHeader();
    final b = cipher.newHeader();

    expect(a.salt, isNot(b.salt));
    expect(a.baseNonce, isNot(b.baseNonce));
    expect(a.salt, hasLength(BackupHeader.saltLength));
    expect(a.baseNonce, hasLength(BackupHeader.nonceLength));
  });
}
