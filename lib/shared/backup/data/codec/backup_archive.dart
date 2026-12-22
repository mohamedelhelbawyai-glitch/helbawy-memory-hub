import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'backup_exceptions.dart';
import 'backup_reader.dart';
import 'backup_writer.dart';

/// What goes inside the encrypted stream: the manifest (JSON), then each
/// attachment as `path length (u16)`, the path, `size (u64)` and its bytes.
final class BackupArchiveWriter {
  const BackupArchiveWriter(this._writer);

  final BackupWriter _writer;

  Future<void> writeManifest(Map<String, Object?> manifest) async {
    final bytes = utf8.encode(jsonEncode(manifest));
    await _writer.add(_u32(bytes.length));
    await _writer.add(bytes);
  }

  /// [content] must hold exactly [size] bytes.
  Future<void> writeFile(
    String path,
    int size,
    Stream<List<int>> content,
  ) async {
    final name = utf8.encode(path);
    await _writer.add(_u16(name.length));
    await _writer.add(name);
    await _writer.add(_u64(size));
    var written = 0;
    await for (final piece in content) {
      await _writer.add(piece);
      written += piece.length;
    }
    if (written != size) throw StateError('$path changed while it was saved');
  }

  static Uint8List _u16(int value) =>
      (ByteData(2)..setUint16(0, value)).buffer.asUint8List();

  static Uint8List _u32(int value) =>
      (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

  static Uint8List _u64(int value) =>
      (ByteData(8)..setUint64(0, value)).buffer.asUint8List();
}

/// One attachment read from a backup.
final class ArchivedFile {
  const ArchivedFile({required this.path, required this.size});

  final String path;
  final int size;
}

final class BackupArchiveReader {
  const BackupArchiveReader(this._reader);

  /// A manifest larger than this is not one (the largest real ones are a few
  /// megabytes).
  static const _maxManifestBytes = 256 << 20;

  final BackupReader _reader;

  /// Throws [NotABackupException] when it authenticates but is not a manifest.
  Future<Map<String, Object?>> readManifest() async {
    final length = ByteData.sublistView(await _reader.readExactly(4))
        .getUint32(0);
    if (length > _maxManifestBytes) throw const NotABackupException();
    final text = utf8.decode(
      await _reader.readExactly(length),
      allowMalformed: true,
    );
    try {
      final manifest = jsonDecode(text);
      if (manifest is Map<String, Object?>) return manifest;
    } on FormatException {
      // Falls through to the exception below.
    }
    throw const NotABackupException();
  }

  Future<bool> get hasMoreFiles async => !await _reader.isAtEnd;

  /// Reads the next attachment's header and writes its bytes to the file
  /// [targetFor] names for it.
  Future<ArchivedFile> readFile(
    Future<File> Function(String path, int size) targetFor,
  ) async {
    final nameLength = ByteData.sublistView(await _reader.readExactly(2))
        .getUint16(0);
    final path = utf8.decode(
      await _reader.readExactly(nameLength),
      allowMalformed: true,
    );
    final size = ByteData.sublistView(await _reader.readExactly(8))
        .getUint64(0);
    final target = await targetFor(path, size);
    final sink = target.openWrite();
    try {
      await _reader.copyTo(sink, size);
      await sink.flush();
    } finally {
      await sink.close();
    }
    return ArchivedFile(path: path, size: size);
  }
}
