import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/entities/attach_outcome.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/features/certificates/domain/entities/share_origin.dart';
import 'package:my_hub/features/certificates/domain/repositories/attachment_repository.dart';
import 'package:my_hub/features/certificates/domain/repositories/certificate_repository.dart';
import 'package:my_hub/features/certificates/domain/repositories/certificate_sharing.dart';
import 'package:my_hub/shared/certificate_count/domain/certificate_count.dart';
import 'package:my_hub/shared/link_opener/domain/repositories/link_opener.dart';
import 'package:my_hub/shared/local_data/domain/repositories/local_data.dart';

import 'goal_fakes.dart';
import 'learning_fakes.dart';
import 'note_fakes.dart';
import 'skill_fakes.dart';

CertificateFile aFile({
  String name = 'proof.jpg',
  CertificateFileKind kind = CertificateFileKind.jpg,
  String folder = 'attachments',
}) => CertificateFile(
  relativePath: '$folder/t/$name',
  name: name,
  kind: kind,
  sizeBytes: 1258291,
);

Certificate aCertificate({
  int id = 1,
  String title = 'Cloud practitioner',
  String issuer = 'Example Academy',
  DateTime? issueDate,
  DateTime? expiryDate,
  String? credentialId,
  String? link,
  String? description,
  List<String> tags = const [],
  CertificateFile? file,
  bool isFavorite = false,
}) => Certificate(
  id: id,
  title: title,
  issuer: issuer,
  issueDate: issueDate ?? DateTime(2025, 3, 14),
  expiryDate: expiryDate,
  credentialId: credentialId,
  verificationLink: link,
  description: description,
  tags: tags,
  file: file,
  isFavorite: isFavorite,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

/// Certificates in memory, listed in the order given and newly added first.
class FakeCertificates implements CertificateRepository {
  final items = <Certificate>[];
  final created = <CertificateDraft>[];
  final _changes = StreamController<void>.broadcast();

  /// Deleted certificates, kept as the real store keeps them.
  final deleted = <int, Certificate>{};
  final updated = <(int, CertificateDraft)>[];

  bool isUnreadable = false;
  FailureKind? createFailure;
  FailureKind? updateFailure;
  FailureKind? deleteFailure;
  FailureKind? restoreFailure;
  FailureKind? favoriteFailure;
  final favoriteCalls = <(int, bool)>[];

  /// Set them to keep a read or a save running until completed.
  Completer<void>? holdReads;
  Completer<void>? holdSave;

  /// The file condition of a certificate, when not simply whole.
  final conditions = <int, FileCondition>{};
  int listeners = 0;

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes {
    late final StreamController<void> forward;
    StreamSubscription<void>? source;
    forward = StreamController(
      onListen: () {
        listeners++;
        source = _changes.stream.listen(forward.add);
      },
      onCancel: () {
        listeners--;
        return source?.cancel();
      },
    );
    return forward.stream;
  }

  @override
  Future<Result<List<Certificate>>> list() => _read(() => List.of(items));

  @override
  Future<Result<int>> count() => _read(() => items.length);

  @override
  Future<Result<CertificateDetail>> find(int id) async {
    final matches = await _read(
      () => items.where((certificate) => certificate.id == id).toList(),
    );
    switch (matches) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: []):
        return const Failed(Failure(FailureKind.notFound));
      case Success(value: [final certificate, ...]):
        return Success(
          CertificateDetail(certificate, _conditionOf(certificate)),
        );
    }
  }

  @override
  Future<Result<int>> create(CertificateDraft draft) async {
    created.add(draft);
    await holdSave?.future;
    if (createFailure case final kind?) return Failed(Failure(kind));
    final id = items.length + 100;
    items.insert(
      0,
      aCertificate(
        id: id,
        title: draft.title,
        issuer: draft.issuer,
        issueDate: draft.issueDate,
        file: switch (draft.attachment) {
          StagedFile(:final file) => file,
          _ => null,
        },
      ),
    );
    notifyChanged();
    return Success(id);
  }

  @override
  Future<Result<void>> update(int id, CertificateDraft draft) async {
    updated.add((id, draft));
    await holdSave?.future;
    if (updateFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((certificate) => certificate.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = aCertificate(
      id: id,
      title: draft.title,
      issuer: draft.issuer,
      issueDate: draft.issueDate,
      expiryDate: draft.expiryDate,
      tags: draft.tags,
      file: switch (draft.attachment) {
        StagedFile(:final file) || StoredAttachment(:final file) => file,
        NoAttachment() => null,
      },
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(int id) async {
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((certificate) => certificate.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    deleted[id] = items.removeAt(index);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) async {
    favoriteCalls.add((id, isFavorite));
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((certificate) => certificate.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = items[index].copyWith(isFavorite: isFavorite);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> restore(int id) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    final certificate = deleted.remove(id);
    if (certificate == null) {
      return const Failed(Failure(FailureKind.notFound));
    }
    items.insert(0, certificate);
    notifyChanged();
    return const Success(null);
  }

  FileCondition _conditionOf(Certificate certificate) =>
      conditions[certificate.id] ??
      (certificate.file == null
          ? const NoFile()
          : ReadyFile('/nowhere/${certificate.file!.name}'));

  Future<Result<T>> _read<T>(T Function() value) async {
    await holdReads?.future;
    return isUnreadable
        ? const Failed(Failure(FailureKind.storageUnreadable))
        : Success(value());
  }
}

class FakeAttachments implements AttachmentRepository {
  Result<AttachOutcome> next = Success(
    Attached(StagedFile(aFile(folder: 'staging'))),
  );
  Completer<void>? hold;
  final sources = <AttachSource>[];
  final discarded = <StagedFile>[];

  @override
  Future<Result<AttachOutcome>> attach(AttachSource source) async {
    sources.add(source);
    final result = next;
    await hold?.future;
    return result;
  }

  @override
  Future<void> discard(StagedFile file) async => discarded.add(file);
}

class FakeSharing implements CertificateSharing {
  bool fails = false;
  final shared = <(String, CertificateFileKind, ShareOrigin?)>[];

  @override
  Future<Result<void>> share(
    String path,
    CertificateFileKind kind,
    ShareOrigin? origin,
  ) async {
    shared.add((path, kind, origin));
    return fails
        ? const Failed(Failure(FailureKind.actionFailed))
        : const Success(null);
  }
}

class FakeLinks implements LinkOpener {
  bool fails = false;
  final opened = <Uri>[];

  @override
  Future<Result<void>> open(Uri link) async {
    opened.add(link);
    return fails
        ? const Failed(Failure(FailureKind.actionFailed))
        : const Success(null);
  }
}

/// A count the test drives by hand.
class FakeCount implements CertificateCount {
  final watches = <StreamController<Result<int>>>[];

  @override
  Stream<Result<int>> watch() {
    final controller = StreamController<Result<int>>();
    watches.add(controller);
    return controller.stream;
  }
}

class FakeLocalData implements LocalData {
  FakeLocalData([
    this.certificates,
    this.notes,
    this.noteDrafts,
    this.goals,
    this.skills,
    this.learningTopics,
  ]);

  /// Emptied by an erasure, when given.
  final FakeCertificates? certificates;
  final FakeNoteRepository? notes;
  final FakeNoteDraftRepository? noteDrafts;
  final FakeGoalRepository? goals;
  final FakeSkillRepository? skills;
  final FakeLearningTopicRepository? learningTopics;
  int erasures = 0;
  bool fails = false;

  @override
  Future<Result<void>> eraseAll() async {
    if (fails) return const Failed(Failure(FailureKind.resetFailed));
    erasures++;
    certificates?.items.clear();
    certificates?.deleted.clear();
    notes?.items.clear();
    notes?.deleted.clear();
    noteDrafts?.drafts.clear();
    goals?.items.clear();
    goals?.deleted.clear();
    skills?.items.clear();
    skills?.deleted.clear();
    skills?.links.clear();
    learningTopics?.items.clear();
    learningTopics?.deleted.clear();
    learningTopics?.linkedSkills.clear();
    return const Success(null);
  }
}
