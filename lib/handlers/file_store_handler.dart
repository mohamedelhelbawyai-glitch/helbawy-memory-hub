import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef DirectoryProvider = Future<Directory> Function();

/// The app's private files. Paths are relative to `<support>/hub/`, because the
/// container path of an app changes across updates.
class FileStore {
  FileStore({
    required this._supportDirectory,
    required this._transientDirectory,
  });

  /// The directories of the running device.
  factory FileStore.device() => FileStore(
    supportDirectory: getApplicationSupportDirectory,
    // iOS pickers use `tmp/`, which is not what path_provider calls temporary.
    transientDirectory: () async =>
        Platform.isIOS ? Directory.systemTemp : await getTemporaryDirectory(),
  );

  static const _hub = 'hub';
  static const _staging = 'staging';
  static const _attachments = 'attachments';
  static const _maxNameBytes = 200;
  static const _maxNameLength = 100;

  final DirectoryProvider _supportDirectory;

  /// Where pickers and the share sheet leave copies. Nothing durable lives here.
  final DirectoryProvider _transientDirectory;
  final _random = Random();

  Future<Directory> hubDirectory() async =>
      Directory(p.join((await _supportDirectory()).path, _hub));

  Future<File> file(String relativePath) async =>
      File(p.join((await hubDirectory()).path, relativePath));

  /// Copies [sourcePath] into staging and returns the relative path.
  Future<String> stageCopy(String sourcePath, String originalName) async {
    final relativePath = '$_staging/${_newToken()}/${safeName(originalName)}';
    final target = await file(relativePath);
    await target.parent.create(recursive: true);
    try {
      await File(sourcePath).copy(target.path);
    } on FileSystemException {
      await target.parent.delete(recursive: true);
      rethrow;
    }
    return relativePath;
  }

  /// A new, unused path for an attachment named [originalName].
  String newAttachmentPath(String originalName) =>
      '$_attachments/${_newToken()}/${safeName(originalName)}';

  /// A new, unused path in staging, for something that is not an attachment
  /// yet.
  String newStagingPath(String originalName) =>
      '$_staging/${_newToken()}/${safeName(originalName)}';

  /// A new empty file in the transient directory, which the next start clears.
  Future<File> newTransientFile(String originalName) async {
    final directory = await _transientDirectory();
    final target = File(
      p.join(directory.path, _newToken(), safeName(originalName)),
    );
    await target.parent.create(recursive: true);
    return target;
  }

  static String attachmentPathOf(String stagedPath) =>
      stagedPath.replaceFirst('$_staging/', '$_attachments/');

  /// Keeps the original name readable while making it safe to store.
  static String safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[/\\\x00-\x1F\x7F]'), '').trim();
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') return 'file';
    final extension = p.extension(cleaned);
    Iterable<int> stem = cleaned
        .substring(0, cleaned.length - extension.length)
        .runes;
    String join() => '${String.fromCharCodes(stem)}$extension';
    while (stem.isNotEmpty &&
        (join().length > _maxNameLength ||
            utf8.encode(join()).length > _maxNameBytes)) {
      stem = stem.take(stem.length - 1);
    }
    return join();
  }

  /// Moves within the same volume, so it happens completely or not at all.
  Future<void> move(String from, String to) async {
    final source = await file(from);
    final target = await file(to);
    await target.parent.create(recursive: true);
    await source.rename(target.path);
    try {
      await _removeIfEmpty(source.parent);
    } on FileSystemException {
      // The file has moved; an empty folder left behind is only clutter.
    }
  }

  Future<void> delete(String relativePath) async {
    final target = await file(relativePath);
    if (await target.exists()) await target.delete();
    await _removeIfEmpty(target.parent);
  }

  Future<int?> sizeOf(String relativePath) async {
    final target = await file(relativePath);
    return await target.exists() ? target.length() : null;
  }

  Future<bool> hasAttachments() async {
    final directory = await _hubChild(_attachments);
    return await directory.exists() && !await directory.list().isEmpty;
  }

  Future<void> clearStaging() async => _remove(await _hubChild(_staging));

  Future<void> clearTransient() async {
    final directory = await _transientDirectory();
    if (!await directory.exists()) return;
    await for (final entry in directory.list(followLinks: false)) {
      await entry.delete(recursive: true);
    }
  }

  /// Deletes a picker's copy. Anything outside the transient directory may be
  /// the owner's original, and is left alone.
  Future<void> deleteTransient(String path) async {
    final root = await (await _transientDirectory()).resolveSymbolicLinks();
    final target = File(path);
    if (!await target.exists()) return;
    if (p.isWithin(root, await target.resolveSymbolicLinks())) {
      await target.delete();
    }
  }

  /// Removes every attached file and every copy of one.
  Future<void> erase() async {
    await _remove(await _hubChild(_attachments));
    await clearStaging();
    await clearTransient();
  }

  Future<Directory> _hubChild(String name) async =>
      Directory(p.join((await hubDirectory()).path, name));

  Future<void> _remove(Directory directory) async {
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<void> _removeIfEmpty(Directory directory) async {
    if (await directory.exists() && await directory.list().isEmpty) {
      await directory.delete();
    }
  }

  String _newToken() =>
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
      '${_random.nextInt(1 << 32).toRadixString(36)}';
}
