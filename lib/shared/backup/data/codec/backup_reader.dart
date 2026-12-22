import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'backup_cipher.dart';
import 'backup_exceptions.dart';
import 'backup_header.dart';

/// Reads what [BackupWriter] wrote, one chunk at a time. A wrong password, a
/// changed byte, a dropped, moved or added chunk and a cut file all end in
/// [WrongPasswordOrDamagedException].
final class BackupReader {
  BackupReader._(
    this._file,
    this._length,
    this._cipher,
    this._header,
    this._key,
  );

  /// Opens [file] and derives the key. Throws [NotABackupException] or
  /// [NewerBackupException] before any password work when the header says so.
  static Future<BackupReader> open(
    File file,
    String password, {
    BackupCipher cipher = const BackupCipher(),
  }) async {
    final handle = await file.open();
    try {
      final length = await handle.length();
      final start = await handle.read(BackupHeader.length);
      final header = BackupHeader.parse(Uint8List.fromList(start));
      final key = await cipher.deriveKey(password, header);
      return BackupReader._(handle, length, cipher, header, key);
    } on Object {
      await handle.close();
      rethrow;
    }
  }

  final RandomAccessFile _file;
  final int _length;
  final BackupCipher _cipher;
  final BackupHeader _header;
  final SecretKey _key;

  Uint8List _plain = Uint8List(0);
  var _offset = 0;
  var _index = 0;
  var _hasReadLast = false;

  /// Whether every byte has been read. False until the last chunk has been
  /// read and used up, so a file that stops early is never "complete".
  Future<bool> get isAtEnd async => _offset >= _plain.length && _hasReadLast;

  Future<Uint8List> readExactly(int count) async {
    final result = BytesBuilder(copy: false);
    while (result.length < count) {
      await _ensureBytes();
      final take = min(count - result.length, _plain.length - _offset);
      result.add(Uint8List.sublistView(_plain, _offset, _offset + take));
      _offset += take;
    }
    return result.takeBytes();
  }

  /// Copies the next [count] bytes to [sink] without holding them all.
  Future<void> copyTo(IOSink sink, int count) async {
    var left = count;
    while (left > 0) {
      await _ensureBytes();
      final take = min(left, _plain.length - _offset);
      sink.add(Uint8List.sublistView(_plain, _offset, _offset + take));
      _offset += take;
      left -= take;
    }
  }

  Future<void> close() => _file.close();

  Future<void> _ensureBytes() async {
    while (_offset >= _plain.length) {
      if (_hasReadLast) throw const WrongPasswordOrDamagedException();
      await _readChunk();
    }
  }

  Future<void> _readChunk() async {
    // Let the screen draw between chunks: decrypting is slow in Dart.
    await Future<void>.delayed(Duration.zero);
    final position = await _file.position();
    if (_length - position < 4) throw const WrongPasswordOrDamagedException();
    final prefix = ByteData.sublistView(
      Uint8List.fromList(await _file.read(4)),
    );
    final recordLength = prefix.getUint32(0);
    final end = position + 4 + recordLength;
    if (recordLength > BackupCipher.recordLength(_header.chunkSize) ||
        end > _length) {
      throw const WrongPasswordOrDamagedException();
    }
    final record = await _file.read(recordLength);
    _hasReadLast = end == _length;
    _plain = await _cipher.decryptChunk(
      key: _key,
      header: _header,
      index: _index++,
      isFinal: _hasReadLast,
      record: record,
    );
    _offset = 0;
  }
}
