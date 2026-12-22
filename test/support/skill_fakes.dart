import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill.dart';
import 'package:my_hub/features/skills/domain/entities/skill_detail.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/repositories/skill_repository.dart';
import 'package:my_hub/shared/certificate_lookup/domain/entities/certificate_reference.dart';
import 'package:my_hub/shared/certificate_lookup/domain/repositories/certificate_lookup.dart';
import 'package:my_hub/shared/skill_count/domain/skill_count.dart';

Skill aSkill({
  int id = 1,
  String name = 'Dart',
  String? category = 'Programming',
  SkillLevel level = SkillLevel.intermediate,
  int yearsOfExperience = 3,
  DateTime? lastUsed,
  String? notes,
  bool isFavorite = false,
  List<String> tags = const [],
  DateTime? createdAt,
  DateTime? updatedAt,
}) => Skill(
  id: id,
  name: name,
  category: category,
  level: level,
  yearsOfExperience: yearsOfExperience,
  lastUsed: lastUsed,
  notes: notes,
  isFavorite: isFavorite,
  tags: tags,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 5),
);

CertificateReference aCertificateReference({
  int id = 7,
  String title = 'Flutter Certified',
  String issuer = 'Academy',
}) => CertificateReference(id: id, title: title, issuer: issuer);

SkillDetail aSkillDetail({
  Skill? skill,
  List<CertificateReference> linkedCertificates = const [],
}) => SkillDetail(skill ?? aSkill(), linkedCertificates);

/// Skills in memory. Links are kept per skill id and survive delete.
class FakeSkillRepository implements SkillRepository {
  final items = <Skill>[];
  final deleted = <int, Skill>{};
  final links = <int, List<CertificateReference>>{};
  final created = <SkillDraft>[];
  final updated = <(int, SkillDraft, Set<int>)>[];

  final _changes = StreamController<void>.broadcast();

  bool isUnreadable = false;
  FailureKind? createFailure;
  FailureKind? updateFailure;
  FailureKind? favoriteFailure;
  FailureKind? deleteFailure;
  FailureKind? restoreFailure;

  Completer<void>? holdReads;
  Completer<void>? holdSave;
  Completer<void>? holdFavorite;
  Completer<void>? holdDelete;

  int listeners = 0;
  int _nextId = 100;

  /// When set, links to certificates outside this set are hidden, as
  /// `SkillRepositoryImpl` hides links to deleted certificates.
  Set<int> Function()? _visibleCertificateIds;

  /// Mirrors `SkillRepositoryImpl`: links to certificates that are not visible
  /// are hidden but kept, and a certificate change is also a skill change.
  void followCertificates({
    required Set<int> Function() visibleIds,
    required Stream<void> changes,
  }) {
    _visibleCertificateIds = visibleIds;
    changes.listen(_changes.add);
  }

  List<CertificateReference> _visibleLinksOf(int id) {
    final stored = links[id] ?? const <CertificateReference>[];
    final visibleIds = _visibleCertificateIds?.call();
    if (visibleIds == null) return stored;
    return [
      for (final certificate in stored)
        if (visibleIds.contains(certificate.id)) certificate,
    ];
  }

  DateTime now = DateTime(2026, 12, 5, 12);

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

  /// Sorted like SQLite (`updated_at DESC, id DESC`).
  List<Skill> _sorted() => List.of(items)..sort(Skill.newestFirst);

  @override
  Future<Result<List<Skill>>> list() => _read(_sorted);

  @override
  Future<Result<int>> count() => _read(() => items.length);

  @override
  Future<Result<SkillDetail>> find(int id) async {
    final matches = await _read(
      () => items.where((skill) => skill.id == id).toList(),
    );
    return switch (matches) {
      Failed(:final failure) => Failed(failure),
      Success(value: []) => const Failed(Failure(FailureKind.notFound)),
      Success(value: [final skill, ...]) => Success(
        SkillDetail(skill, _visibleLinksOf(id)),
      ),
    };
  }

  @override
  Future<Result<int>> create(SkillDraft draft) async {
    created.add(draft);
    await holdSave?.future;
    if (createFailure case final kind?) return Failed(Failure(kind));
    final id = _nextId++;
    now = now.add(const Duration(seconds: 1));
    items.add(
      Skill(
        id: id,
        name: draft.name,
        category: _optional(draft.category),
        level: draft.level,
        yearsOfExperience: draft.yearsOfExperience,
        lastUsed: draft.lastUsed,
        notes: _optional(draft.notes),
        isFavorite: false,
        tags: List.unmodifiable(draft.tags),
        createdAt: now,
        updatedAt: now,
      ),
    );
    links[id] = List.unmodifiable(draft.linkedCertificates);
    notifyChanged();
    return Success(id);
  }

  @override
  Future<Result<void>> update(
    int id,
    SkillDraft draft, {
    required Set<int> unlinked,
  }) async {
    updated.add((id, draft, unlinked));
    await holdSave?.future;
    if (updateFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((skill) => skill.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    final previous = items[index];
    items[index] = Skill(
      id: id,
      name: draft.name,
      category: _optional(draft.category),
      level: draft.level,
      yearsOfExperience: draft.yearsOfExperience,
      lastUsed: draft.lastUsed,
      notes: _optional(draft.notes),
      isFavorite: previous.isFavorite,
      tags: List.unmodifiable(draft.tags),
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    final kept = [
      for (final certificate in links[id] ?? const <CertificateReference>[])
        if (!unlinked.contains(certificate.id)) certificate,
    ];
    final keptIds = {for (final certificate in kept) certificate.id};
    links[id] = List.unmodifiable([
      ...kept,
      for (final certificate in draft.linkedCertificates)
        if (!keptIds.contains(certificate.id)) certificate,
    ]);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) async {
    await holdFavorite?.future;
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((skill) => skill.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = items[index].copyWith(isFavorite: isFavorite);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(int id) async {
    await holdDelete?.future;
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((skill) => skill.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    deleted[id] = items.removeAt(index);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> restore(int id) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    final skill = deleted[id];
    if (skill == null) return const Failed(Failure(FailureKind.notFound));
    deleted.remove(id);
    items.add(skill);
    notifyChanged();
    return const Success(null);
  }

  Future<Result<T>> _read<T>(T Function() value) async {
    await holdReads?.future;
    return isUnreadable
        ? const Failed(Failure(FailureKind.storageUnreadable))
        : Success(value());
  }

  String? _optional(String value) => value.trim().isEmpty ? null : value;
}

/// A skill count driven directly by a test.
class FakeSkillCount implements SkillCount {
  final watches = <StreamController<Result<int>>>[];

  @override
  Stream<Result<int>> watch() {
    final controller = StreamController<Result<int>>();
    watches.add(controller);
    return controller.stream;
  }
}

/// Visible certificates driven directly by a test.
class FakeCertificateLookup implements CertificateLookup {
  final certificates = <CertificateReference>[];
  bool isUnreadable = false;
  Completer<void>? holdReads;
  int reads = 0;

  final _changes = StreamController<void>.broadcast();

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<CertificateReference>>> listVisible() async {
    reads++;
    await holdReads?.future;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    return Success(List.of(certificates));
  }
}
