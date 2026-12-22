import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'backup_exceptions.dart';
import 'backup_header.dart';

/// Password to key, and authenticated encryption of the chunks of a backup:
/// PBKDF2-HMAC-SHA256 and AES-256-GCM. Every chunk has its own nonce and
/// authenticates the header, its position and whether it is the last, so a
/// changed, moved, dropped or cut chunk fails (research R-5).
final class BackupCipher {
  const BackupCipher({
    this.iterations = defaultIterations,
    this.chunkSize = defaultChunkSize,
  });

  static const defaultIterations = 200000;
  static const defaultChunkSize = 1 << 18;
  static const _keyBits = 256;
  static const _tagLength = 16;

  final int iterations;
  final int chunkSize;

  /// A header with a fresh random salt and nonce.
  BackupHeader newHeader() {
    final random = Random.secure();
    List<int> bytes(int length) =>
        List<int>.generate(length, (_) => random.nextInt(256));
    return BackupHeader(
      iterations: iterations,
      salt: bytes(BackupHeader.saltLength),
      baseNonce: bytes(BackupHeader.nonceLength),
      chunkSize: chunkSize,
    );
  }

  /// Off the UI isolate: it is meant to be slow.
  Future<SecretKey> deriveKey(String password, BackupHeader header) async {
    final salt = header.salt;
    final iterations = header.iterations;
    final bytes = await Isolate.run(() async {
      final algorithm = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: _keyBits,
      );
      final key = await algorithm.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      return key.extractBytes();
    });
    return SecretKey(bytes);
  }

  /// The length of an encrypted chunk of [plainLength] bytes.
  static int recordLength(int plainLength) => plainLength + _tagLength;

  Future<Uint8List> encryptChunk({
    required SecretKey key,
    required BackupHeader header,
    required int index,
    required bool isFinal,
    required List<int> plain,
  }) async {
    final box = await AesGcm.with256bits().encrypt(
      plain,
      secretKey: key,
      nonce: _nonceOf(header, index),
      aad: _aadOf(header, index, isFinal),
    );
    return Uint8List.fromList([...box.cipherText, ...box.mac.bytes]);
  }

  /// Throws [WrongPasswordOrDamagedException] when [record] does not
  /// authenticate.
  Future<Uint8List> decryptChunk({
    required SecretKey key,
    required BackupHeader header,
    required int index,
    required bool isFinal,
    required List<int> record,
  }) async {
    if (record.length < _tagLength) {
      throw const WrongPasswordOrDamagedException();
    }
    final split = record.length - _tagLength;
    try {
      final plain = await AesGcm.with256bits().decrypt(
        SecretBox(
          record.sublist(0, split),
          nonce: _nonceOf(header, index),
          mac: Mac(record.sublist(split)),
        ),
        secretKey: key,
        aad: _aadOf(header, index, isFinal),
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      throw const WrongPasswordOrDamagedException();
    }
  }

  /// The base nonce with the chunk number mixed into its last four bytes.
  List<int> _nonceOf(BackupHeader header, int index) {
    final nonce = Uint8List.fromList(header.baseNonce);
    final tail = ByteData.sublistView(nonce, BackupHeader.nonceLength - 4);
    tail.setUint32(0, tail.getUint32(0) ^ index);
    return nonce;
  }

  List<int> _aadOf(BackupHeader header, int index, bool isFinal) {
    final position = ByteData(5)
      ..setUint32(0, index)
      ..setUint8(4, isFinal ? 1 : 0);
    return [...header.toBytes(), ...position.buffer.asUint8List()];
  }
}
