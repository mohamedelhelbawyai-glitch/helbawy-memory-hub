import 'dart:typed_data';

import 'backup_exceptions.dart';

/// The plain start of a backup file: what is needed to derive the key and to
/// read the chunks. Everything in it is also authenticated with each chunk.
final class BackupHeader {
  BackupHeader({
    required this.iterations,
    required this.salt,
    required this.baseNonce,
    required this.chunkSize,
  });

  static const magic = [0x4D, 0x48, 0x42, 0x4B]; // "MHBK"
  static const formatVersion = 1;
  static const _kdfPbkdf2Sha256 = 1;
  static const saltLength = 16;
  static const nonceLength = 12;
  static const length = 4 + 1 + 1 + 4 + saltLength + nonceLength + 4;

  /// Limits a real backup never reaches. A damaged or hostile header must not
  /// be able to make a restore run for minutes or allocate gigabytes.
  static const maxIterations = 5000000;
  static const maxChunkSize = 64 << 20;

  final int iterations;
  final List<int> salt;
  final List<int> baseNonce;

  /// Bytes of plain text in each chunk but the last, which may be shorter.
  final int chunkSize;

  Uint8List toBytes() {
    final bytes = Uint8List(length);
    final data = ByteData.sublistView(bytes);
    bytes.setRange(0, 4, magic);
    data.setUint8(4, formatVersion);
    data.setUint8(5, _kdfPbkdf2Sha256);
    data.setUint32(6, iterations);
    bytes.setRange(10, 10 + saltLength, salt);
    bytes.setRange(10 + saltLength, 10 + saltLength + nonceLength, baseNonce);
    data.setUint32(10 + saltLength + nonceLength, chunkSize);
    return bytes;
  }

  /// Reads [bytes] as a header. Anything that is not a header of this app is
  /// [NotABackupException]; a newer format is [NewerBackupException].
  static BackupHeader parse(Uint8List bytes) {
    if (bytes.length < length) throw const NotABackupException();
    for (var index = 0; index < magic.length; index++) {
      if (bytes[index] != magic[index]) throw const NotABackupException();
    }
    final data = ByteData.sublistView(bytes);
    final version = data.getUint8(4);
    if (version > formatVersion) throw NewerBackupException(version);
    if (version != formatVersion || data.getUint8(5) != _kdfPbkdf2Sha256) {
      throw const NotABackupException();
    }
    final chunkSize = data.getUint32(10 + saltLength + nonceLength);
    final iterations = data.getUint32(6);
    if (chunkSize == 0 ||
        chunkSize > maxChunkSize ||
        iterations == 0 ||
        iterations > maxIterations) {
      throw const NotABackupException();
    }
    return BackupHeader(
      iterations: iterations,
      salt: bytes.sublist(10, 10 + saltLength),
      baseNonce: bytes.sublist(10 + saltLength, 10 + saltLength + nonceLength),
      chunkSize: chunkSize,
    );
  }
}
