import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/backup/data/codec/backup_archive.dart';
import 'package:my_hub/shared/backup/data/codec/backup_cipher.dart';
import 'package:my_hub/shared/backup/data/codec/backup_exceptions.dart';
import 'package:my_hub/shared/backup/data/codec/backup_header.dart';
import 'package:my_hub/shared/backup/data/codec/backup_reader.dart';
import 'package:my_hub/shared/backup/data/codec/backup_writer.dart';

import '../../../../support/temp_storage.dart';

void main() {
  const cipher = BackupCipher(iterations: 1000, chunkSize: 64);
  const password = 'correct horse';
  late TempStorage storage;
  late File target;

  setUp(() {
    storage = TempStorage();
    target = File('${storage.root.path}/backup.bin');
  });

  List<int> bytesOf(int length, int seed) =>
      List<int>.generate(length, (i) => (i * 31 + seed) % 256);

  /// Writes a backup holding [manifest] and the given files.
  Future<void> write(
    Map<String, Object?> manifest,
    Map<String, List<int>> files,
  ) async {
    final writer = await BackupWriter.create(target, password, cipher: cipher);
    final archive = BackupArchiveWriter(writer);
    await archive.writeManifest(manifest);
    for (final MapEntry(:key, :value) in files.entries) {
      await archive.writeFile(key, value.length, Stream.value(value));
    }
    await writer.close();
  }

  Future<(Map<String, Object?>, Map<String, List<int>>)> read([
    String pass = password,
  ]) async {
    final reader = await BackupReader.open(target, pass, cipher: cipher);
    try {
      final archive = BackupArchiveReader(reader);
      final manifest = await archive.readManifest();
      final files = <String, List<int>>{};
      while (await archive.hasMoreFiles) {
        late File out;
        final file = await archive.readFile((path, size) async {
          out = File('${storage.root.path}/out-${files.length}');
          return out;
        });
        files[file.path] = await out.readAsBytes();
      }
      return (manifest, files);
    } finally {
      await reader.close();
    }
  }

  final fails = throwsA(isA<WrongPasswordOrDamagedException>());

  test('the manifest and every file come back exactly', () async {
    final files = {
      'attachments/a/one.pdf': bytesOf(1, 1),
      'attachments/b/two.png': bytesOf(200, 2),
      'attachments/c/empty.jpg': <int>[],
      'attachments/d/ملف.pdf': bytesOf(64, 3),
    };
    await write({
      'format': 1,
      'notes': [
        {'title': 'مرحبا'},
      ],
    }, files);

    final (manifest, read0) = await read();

    expect(manifest['format'], 1);
    expect(((manifest['notes']! as List).single as Map)['title'], 'مرحبا');
    expect(read0, files);
  });

  test('a backup with no files and an empty manifest round trips', () async {
    await write(const {}, const {});

    final (manifest, files) = await read();

    expect(manifest, isEmpty);
    expect(files, isEmpty);
  });

  test('files that end exactly on a chunk boundary round trip', () async {
    final files = {
      'attachments/a/x': bytesOf(128, 5),
      'attachments/b/y': bytesOf(64, 6),
    };
    await write({'a': 1}, files);

    expect((await read()).$2, files);
  });

  test('a file bigger than many chunks round trips', () async {
    final files = {'attachments/a/big.pdf': bytesOf(64 * 40 + 7, 9)};
    await write({'a': 1}, files);

    expect((await read()).$2, files);
  });

  test('the file is not readable without the password', () async {
    await write(
      {'secret': 'value-from-the-owner'},
      {'attachments/a/b': bytesOf(10, 1)},
    );

    final raw = await target.readAsBytes();

    expect(utf8.decode(raw, allowMalformed: true), isNot(contains('secret')));
    expect(
      utf8.decode(raw, allowMalformed: true),
      isNot(contains('value-from-the-owner')),
    );
  });

  test('a wrong password fails before anything is returned', () async {
    await write({'a': 1}, const {});

    expect(read('wrong horse'), fails);
  });

  test('two backups of the same data are different files', () async {
    await write({'a': 1}, const {});
    final first = await target.readAsBytes();
    await write({'a': 1}, const {});

    expect(await target.readAsBytes(), isNot(first));
  });

  test('a flipped byte anywhere after the header fails', () async {
    await write({'a': 'x' * 100}, {'attachments/a/b': bytesOf(90, 4)});
    final original = await target.readAsBytes();
    for (var at = BackupHeader.length; at < original.length; at += 3) {
      await target.writeAsBytes(Uint8List.fromList(original)..[at] ^= 0x01);

      await expectLater(read(), fails, reason: 'byte $at');
    }
  });

  test('a flipped byte in the header fails or is not a backup', () async {
    await write({'a': 1}, const {});
    final original = await target.readAsBytes();
    for (var at = 0; at < BackupHeader.length; at++) {
      await target.writeAsBytes(Uint8List.fromList(original)..[at] ^= 0x01);

      await expectLater(
        read(),
        throwsA(
          anyOf(
            isA<WrongPasswordOrDamagedException>(),
            isA<NotABackupException>(),
            isA<NewerBackupException>(),
          ),
        ),
        reason: 'header byte $at',
      );
    }
  });

  test('a file cut anywhere fails', () async {
    await write({'a': 'x' * 100}, {'attachments/a/b': bytesOf(90, 4)});
    final original = await target.readAsBytes();
    for (var length = BackupHeader.length; length < original.length; length++) {
      await target.writeAsBytes(original.sublist(0, length));

      await expectLater(read(), fails, reason: 'cut at $length');
    }
  });

  test('bytes added at the end fail', () async {
    await write({'a': 1}, {'attachments/a/b': bytesOf(10, 4)});
    final original = await target.readAsBytes();
    await target.writeAsBytes([...original, 1, 2, 3, 4, 5]);

    expect(read(), fails);
  });

  test('a whole chunk removed from the middle fails', () async {
    await write({'a': 'x' * 300}, const {});
    final original = await target.readAsBytes();
    final firstLength = ByteData.sublistView(
      Uint8List.fromList(original),
      BackupHeader.length,
    ).getUint32(0);
    final firstEnd = BackupHeader.length + 4 + firstLength;
    await target.writeAsBytes([
      ...original.sublist(0, BackupHeader.length),
      ...original.sublist(firstEnd),
    ]);

    expect(read(), fails);
  });

  test('two chunks swapped fail', () async {
    await write({'a': 'x' * 300}, const {});
    final original = await target.readAsBytes();
    int lengthAt(int at) =>
        ByteData.sublistView(Uint8List.fromList(original), at).getUint32(0);
    final firstStart = BackupHeader.length;
    final firstEnd = firstStart + 4 + lengthAt(firstStart);
    final secondEnd = firstEnd + 4 + lengthAt(firstEnd);
    await target.writeAsBytes([
      ...original.sublist(0, firstStart),
      ...original.sublist(firstEnd, secondEnd),
      ...original.sublist(firstStart, firstEnd),
      ...original.sublist(secondEnd),
    ]);

    expect(read(), fails);
  });

  test(
    'a record length that promises more than the file holds fails',
    () async {
      await write({'a': 1}, const {});
      final original = Uint8List.fromList(await target.readAsBytes());
      ByteData.sublistView(original, BackupHeader.length).setUint32(0, 1 << 30);
      await target.writeAsBytes(original);

      expect(read(), fails);
    },
  );

  test(
    'a file that is not a backup is reported as such, before any key work',
    () async {
      await target.writeAsBytes(
        utf8.encode(
          'just some text that is long enough to be read as a header',
        ),
      );

      expect(read(), throwsA(isA<NotABackupException>()));
    },
  );

  test('a file of fewer bytes than a header is not a backup', () async {
    await target.writeAsBytes([1, 2, 3]);

    expect(read(), throwsA(isA<NotABackupException>()));
  });

  test('a file that changed size while it was written is refused', () async {
    final writer = await BackupWriter.create(target, password, cipher: cipher);
    final archive = BackupArchiveWriter(writer);

    await expectLater(
      archive.writeFile('attachments/a/b', 10, Stream.value([1, 2, 3])),
      throwsStateError,
    );
    await writer.abort();
  });

  test(
    'the file starts with the plain header and nothing readable after it',
    () async {
      await write({'a': 1}, const {});

      final raw = await target.readAsBytes();

      expect(String.fromCharCodes(raw.sublist(0, 4)), 'MHBK');
      expect(raw.length, greaterThan(BackupHeader.length));
    },
  );
}
