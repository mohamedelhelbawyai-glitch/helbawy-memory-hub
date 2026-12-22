import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'backup_cipher.dart';
import 'backup_header.dart';

/// Writes the encrypted file: the header, then chunks of the bytes added, each
/// as `length (u32)` followed by its encrypted record. Memory use stays at one
/// chunk however large the backup is.
final class BackupWriter {
  BackupWriter._(this._sink, this._cipher, this._header, this._key);

  /// Starts a new file at [target]. Derives the key from [password], which
  /// takes a moment on purpose.
  static Future<BackupWriter> create(
    File target,
    String password, {
    BackupCipher cipher = const BackupCipher(),
  }) async {
    final header = cipher.newHeader();
    final key = await cipher.deriveKey(password, header);
    final sink = target.openWrite()..add(header.toBytes());
    return BackupWriter._(sink, cipher, header, key);
  }

  final IOSink _sink;
  final BackupCipher _cipher;
  final BackupHeader _header;
  final SecretKey _key;
  final _buffer = BytesBuilder(copy: false);
  var _index = 0;

  Future<void> add(List<int> bytes) async {
    var offset = 0;
    while (offset < bytes.length) {
      // A full chunk waits until more arrives, so the last one can be marked.
      if (_buffer.length == _header.chunkSize) await _flush(isFinal: false);
      final take = min(
        _header.chunkSize - _buffer.length,
        bytes.length - offset,
      );
      _buffer.add(bytes.sublist(offset, offset + take));
      offset += take;
    }
  }

  /// Writes the last chunk and closes the file.
  Future<void> close() async {
    await _flush(isFinal: true);
    await _sink.flush();
    await _sink.close();
  }

  /// Stops without finishing; the file is incomplete and must be deleted.
  Future<void> abort() async {
    try {
      await _sink.close();
    } on Exception {
      // Closing a sink that already failed only repeats its error.
    }
  }

  Future<void> _flush({required bool isFinal}) async {
    final record = await _cipher.encryptChunk(
      key: _key,
      header: _header,
      index: _index++,
      isFinal: isFinal,
      plain: _buffer.takeBytes(),
    );
    // Let the screen draw between chunks: encrypting is slow in Dart.
    await Future<void>.delayed(Duration.zero);
    final length = ByteData(4)..setUint32(0, record.length);
    _sink
      ..add(length.buffer.asUint8List())
      ..add(record);
  }
}
