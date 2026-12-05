import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/file_store_handler.dart';

import '../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  setUp(() => storage = TempStorage());

  Future<String> stage(String name) => storage.files.stageCopy(
    storage.writeTransient('source.bin', 'bytes').path,
    name,
  );

  test('stages a copy under a token that keeps the name', () async {
    final first = await stage('My cert.pdf');
    final second = await stage('My cert.pdf');

    expect(first, matches(r'^staging/[^/]+/My cert\.pdf$'));
    expect(second, isNot(first));
    expect(storage.hubFile(first).readAsStringSync(), 'bytes');
  });

  test('a stored name holds no separators or control characters', () {
    expect(FileStore.safeName('../a/b\\c\u0007.pdf'), '..abc.pdf');
    expect(FileStore.safeName('..'), 'file');
    final long = FileStore.safeName('${'ش' * 300}.jpeg');
    expect(long, endsWith('.jpeg'));
    expect(long.length, lessThan(110));
  });

  test('a failed copy leaves nothing staged', () async {
    await expectLater(
      storage.files.stageCopy('${storage.root.path}/absent', 'a.pdf'),
      throwsA(isA<FileSystemException>()),
    );

    final staging = Directory(storage.hubFile('staging').path);
    expect(staging.existsSync() ? staging.listSync() : const [], isEmpty);
  });

  test('a move succeeds when its empty folder cannot be removed', () async {
    final staged = await stage('a.pdf');
    final stored = FileStore.attachmentPathOf(staged);
    final staging = storage.hubFile('staging').path;
    Process.runSync('chmod', ['555', staging]);
    addTearDown(() => Process.runSync('chmod', ['755', staging]));

    await storage.files.move(staged, stored);

    expect(storage.hubFile(stored).existsSync(), isTrue);
  }, skip: Platform.isWindows);

  test('moves a staged file to attachments and back', () async {
    final staged = await stage('a.pdf');
    final stored = FileStore.attachmentPathOf(staged);
    expect(stored, staged.replaceFirst('staging/', 'attachments/'));

    await storage.files.move(staged, stored);
    expect(storage.hubFile(stored).existsSync(), isTrue);
    expect(await storage.files.hasAttachments(), isTrue);

    await storage.files.move(stored, staged);
    expect(storage.hubFile(staged).existsSync(), isTrue);
    expect(await storage.files.hasAttachments(), isFalse);
  });

  test('reports the size of a file, or nothing when it is gone', () async {
    final staged = await stage('a.pdf');

    expect(await storage.files.sizeOf(staged), 5);
    expect(await storage.files.sizeOf('attachments/x/y.pdf'), isNull);
  });

  test('deletes a file together with its token directory', () async {
    final staged = await stage('a.pdf');

    await storage.files.delete(staged);
    await storage.files.delete(staged);

    expect(storage.hubFile(staged).parent.existsSync(), isFalse);
  });

  test('clears staging and the contents of the transient directory', () async {
    final staged = await stage('a.pdf');
    storage.writeTransient('share_plus/copy.pdf');

    await storage.files.clearStaging();
    await storage.files.clearTransient();

    expect(storage.hubFile(staged).existsSync(), isFalse);
    expect(storage.transient.existsSync(), isTrue);
    expect(storage.transient.listSync(), isEmpty);
  });

  test('deletes a picker copy but never a file elsewhere', () async {
    final copy = storage.writeTransient('picked/a.pdf');
    final original = File('${storage.root.path}/original.pdf')
      ..writeAsStringSync('x');

    await storage.files.deleteTransient(copy.path);
    await storage.files.deleteTransient(original.path);

    expect(copy.existsSync(), isFalse);
    expect(original.existsSync(), isTrue);
  });

  test('erase removes every file and may be repeated', () async {
    final stored = storage.write('attachments/t/a.pdf');
    final staged = storage.write('staging/t/b.pdf');
    final copy = storage.writeTransient('file_picker/c.pdf');

    await storage.files.erase();
    await storage.files.erase();

    expect(stored.existsSync(), isFalse);
    expect(staged.existsSync(), isFalse);
    expect(copy.existsSync(), isFalse);
  });
}
