import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../domain/entities/attach_outcome.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/entities/certificate_file.dart';
import '../../domain/repositories/attachment_repository.dart';
import '../datasources/attachment_picker_gateway.dart';

final class AttachmentRepositoryImpl implements AttachmentRepository {
  const AttachmentRepositoryImpl(
    this._picker,
    this._files,
    this._cleanup,
    this._now,
  );

  static const _signatures = {
    CertificateFileKind.pdf: [0x25, 0x50, 0x44, 0x46, 0x2D],
    CertificateFileKind.jpg: [0xFF, 0xD8, 0xFF],
    CertificateFileKind.png: [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
  };
  static const _extensions = {'.pdf', '.jpg', '.jpeg', '.png'};
  static const _signatureLength = 8;

  /// Names pickers invent when the original one is not available.
  static final _generatedName = RegExp(
    r'^(image_picker.*|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-.*)$',
    caseSensitive: false,
  );

  final AttachmentPickerGateway _picker;
  final FileStore _files;
  final StartupCleanup _cleanup;
  final Clock _now;

  @override
  Future<Result<AttachOutcome>> attach(AttachSource source) async {
    try {
      // Before picking, so the cleanup can never remove the new copy.
      await _cleanup.clearLeftovers();
      final picked = await _picker.pick(source);
      if (picked == null) return const Success(AttachCancelled());
      try {
        return Success(await _keep(picked, source));
      } finally {
        await _discardPickerCopy(picked.path);
      }
    } on PickerPermissionDenied catch (exception, stackTrace) {
      return Failed(
        Failure(
          FailureKind.permissionDenied,
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          FailureKind.actionFailed,
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<void> discard(StagedFile file) async {
    try {
      await _files.delete(file.file.relativePath);
    } on FileSystemException {
      // Staging is cleared at the next start.
    }
  }

  Future<AttachOutcome> _keep(PickedFile picked, AttachSource source) async {
    final original = File(picked.path);
    final size = await original.length();
    if (size > CertificateFile.maxSizeBytes) return const AttachTooLarge();
    final kind = await _kindOf(original, picked.name);
    if (kind == null) return const AttachBadType();
    final name = FileStore.safeName(_nameOf(picked.name, source, kind));
    return Attached(
      StagedFile(
        CertificateFile(
          relativePath: await _files.stageCopy(picked.path, name),
          name: name,
          kind: kind,
          sizeBytes: size,
        ),
      ),
    );
  }

  /// The content decides the kind; an extension, if any, must be allowed too.
  Future<CertificateFileKind?> _kindOf(File file, String name) async {
    final extension = p.extension(name).toLowerCase();
    if (extension.isNotEmpty && !_extensions.contains(extension)) return null;
    final header = await file
        .openRead(0, _signatureLength)
        .fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
    for (final MapEntry(key: kind, value: signature) in _signatures.entries) {
      if (_startsWith(header, signature)) return kind;
    }
    return null;
  }

  bool _startsWith(List<int> bytes, List<int> prefix) =>
      bytes.length >= prefix.length &&
      prefix.indexed.every((entry) => bytes[entry.$1] == entry.$2);

  String _nameOf(
    String original,
    AttachSource source,
    CertificateFileKind kind,
  ) {
    final stem = p.basenameWithoutExtension(original);
    final isUnusable = stem.isEmpty || _generatedName.hasMatch(stem);
    if (source == AttachSource.camera) return _datedName('scan', kind);
    if (source == AttachSource.gallery && isUnusable) {
      return _datedName('photo', kind);
    }
    return p.extension(original).isEmpty ? '$original.${kind.name}' : original;
  }

  String _datedName(String prefix, CertificateFileKind kind) {
    final today = _now().toIso8601String().substring(0, 10);
    return '$prefix-$today.${kind.name}';
  }

  Future<void> _discardPickerCopy(String path) async {
    try {
      await _files.deleteTransient(path);
    } on FileSystemException {
      // The transient directory is cleared at the next start.
    }
  }
}
