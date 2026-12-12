import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage_change.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_detail.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_draft.dart';
import 'package:my_hub/features/learning/domain/repositories/learning_topic_repository.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/learning_count/domain/learning_count.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_reference.dart';
import 'package:my_hub/shared/skill_lookup/domain/repositories/skill_lookup.dart';

import 'skill_fakes.dart';

LearningTopic aLearningTopic({
  int id = 1,
  String title = 'Dart isolates',
  String? source = 'Official docs',
  String? whatToCover = 'Isolates and SendPort',
  List<String> resourceLinks = const ['https://dart.dev/language/concurrency'],
  LearningPriority priority = LearningPriority.medium,
  DateTime? reviewOn,
  LearningStage stage = LearningStage.toLearn,
  DateTime? stageChangedAt,
  String? learningNotes,
  int? linkedSkillId,
  bool isFavorite = false,
  List<String> tags = const [],
  DateTime? createdAt,
  DateTime? updatedAt,
}) => LearningTopic(
  id: id,
  title: title,
  source: source,
  whatToCover: whatToCover,
  resourceLinks: resourceLinks,
  priority: priority,
  reviewOn: reviewOn,
  stage: stage,
  stageChangedAt: stageChangedAt,
  learningNotes: learningNotes,
  linkedSkillId: linkedSkillId,
  isFavorite: isFavorite,
  tags: tags,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 5),
);

SkillReference aSkillReference({
  int id = 7,
  String name = 'Dart',
  SkillReferenceLevel level = SkillReferenceLevel.beginner,
}) => SkillReference(id: id, name: name, level: level);

LearningTopicDetail aLearningTopicDetail({
  LearningTopic? topic,
  SkillReference? linkedSkill,
}) => LearningTopicDetail(topic ?? aLearningTopic(), linkedSkill);

/// Learning topics in memory. Links, tags, notes and skill references survive
/// soft delete.
class FakeLearningTopicRepository implements LearningTopicRepository {
  final items = <LearningTopic>[];
  final deleted = <int, LearningTopic>{};
  final linkedSkills = <int, SkillReference>{};
  final created = <LearningTopicDraft>[];
  final updated = <(int, LearningTopicDraft)>[];

  final _changes = StreamController<void>.broadcast();

  bool isUnreadable = false;
  FailureKind? createFailure;
  FailureKind? updateFailure;
  FailureKind? stageFailure;
  FailureKind? notesFailure;
  FailureKind? linkSkillFailure;
  FailureKind? favoriteFailure;
  FailureKind? deleteFailure;
  FailureKind? restoreFailure;

  Completer<void>? holdReads;
  Completer<void>? holdSave;
  Completer<void>? holdStage;
  Completer<void>? holdNotes;
  Completer<void>? holdLinkSkill;
  Completer<void>? holdFavorite;
  Completer<void>? holdDelete;

  int listeners = 0;
  int _nextId = 100;
  DateTime now = DateTime(2026, 12, 12, 12);

  FakeSkillRepository? _skills;

  /// Mirrors `LearningTopicRepositoryImpl`: resolves `linkedSkillId` live from
  /// [skills] (hiding soft-deleted skills) and forwards skill changes.
  void followSkills(FakeSkillRepository skills) {
    _skills = skills;
    skills.changes.listen(_changes.add);
  }

  SkillReference? _resolveSkill(int? skillId) {
    if (skillId == null) return null;
    final followed = _skills;
    if (followed != null) {
      for (final skill in followed.items) {
        if (skill.id == skillId) {
          return SkillReference(
            id: skill.id,
            name: skill.name,
            level: switch (skill.level) {
              SkillLevel.beginner => SkillReferenceLevel.beginner,
              SkillLevel.intermediate => SkillReferenceLevel.intermediate,
              SkillLevel.advanced => SkillReferenceLevel.advanced,
            },
          );
        }
      }
      return null;
    }
    return linkedSkills[skillId];
  }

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
  List<LearningTopic> _sorted() => List.of(items)
    ..sort((a, b) {
      final byUpdate = b.updatedAt.compareTo(a.updatedAt);
      return byUpdate != 0 ? byUpdate : b.id.compareTo(a.id);
    });

  @override
  Future<Result<List<LearningTopic>>> list() => _read(_sorted);

  @override
  Future<Result<int>> count() => _read(() => items.length);

  @override
  Future<Result<LearningTopicDetail>> find(int id) async {
    final matches = await _read(
      () => items.where((topic) => topic.id == id).toList(),
    );
    return switch (matches) {
      Failed(:final failure) => Failed(failure),
      Success(value: []) => const Failed(Failure(FailureKind.notFound)),
      Success(value: [final topic, ...]) => Success(
        LearningTopicDetail(topic, _resolveSkill(topic.linkedSkillId)),
      ),
    };
  }

  @override
  Future<Result<int>> create(LearningTopicDraft draft) async {
    created.add(draft);
    await holdSave?.future;
    if (createFailure case final kind?) return Failed(Failure(kind));
    final id = _nextId++;
    now = now.add(const Duration(seconds: 1));
    items.add(
      LearningTopic(
        id: id,
        title: draft.title,
        source: _optional(draft.source),
        whatToCover: _optional(draft.whatToCover),
        resourceLinks: List.unmodifiable(draft.resolvedLinks),
        priority: draft.priority,
        reviewOn: draft.reviewOn,
        stage: LearningStage.toLearn,
        stageChangedAt: null,
        learningNotes: null,
        linkedSkillId: null,
        isFavorite: false,
        tags: List.unmodifiable(draft.tags),
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyChanged();
    return Success(id);
  }

  @override
  Future<Result<void>> update(int id, LearningTopicDraft draft) async {
    updated.add((id, draft));
    await holdSave?.future;
    if (updateFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    final previous = items[index];
    items[index] = LearningTopic(
      id: id,
      title: draft.title,
      source: _optional(draft.source),
      whatToCover: _optional(draft.whatToCover),
      resourceLinks: List.unmodifiable(draft.resolvedLinks),
      priority: draft.priority,
      reviewOn: draft.reviewOn,
      stage: draft.stage,
      stageChangedAt: LearningStageChange.dateFor(
        newStage: draft.stage,
        previousStage: previous.stage,
        previousDate: previous.stageChangedAt,
        now: now,
      ),
      learningNotes: previous.learningNotes,
      linkedSkillId: previous.linkedSkillId,
      isFavorite: previous.isFavorite,
      tags: List.unmodifiable(draft.tags),
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> updateStage(int id, LearningStage stage) async {
    await holdStage?.future;
    if (stageFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    final previous = items[index];
    if (previous.stage == stage) return const Success(null);
    now = now.add(const Duration(seconds: 1));
    items[index] = LearningTopic(
      id: previous.id,
      title: previous.title,
      source: previous.source,
      whatToCover: previous.whatToCover,
      resourceLinks: previous.resourceLinks,
      priority: previous.priority,
      reviewOn: previous.reviewOn,
      stage: stage,
      stageChangedAt: now,
      learningNotes: previous.learningNotes,
      linkedSkillId: previous.linkedSkillId,
      isFavorite: previous.isFavorite,
      tags: previous.tags,
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> updateLearningNotes(int id, String? notes) async {
    await holdNotes?.future;
    if (notesFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    final previous = items[index];
    items[index] = LearningTopic(
      id: previous.id,
      title: previous.title,
      source: previous.source,
      whatToCover: previous.whatToCover,
      resourceLinks: previous.resourceLinks,
      priority: previous.priority,
      reviewOn: previous.reviewOn,
      stage: previous.stage,
      stageChangedAt: previous.stageChangedAt,
      learningNotes: _optional(notes ?? ''),
      linkedSkillId: previous.linkedSkillId,
      isFavorite: previous.isFavorite,
      tags: previous.tags,
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> setLinkedSkill(int id, {required int skillId}) async {
    await holdLinkSkill?.future;
    if (linkSkillFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    final previous = items[index];
    items[index] = LearningTopic(
      id: previous.id,
      title: previous.title,
      source: previous.source,
      whatToCover: previous.whatToCover,
      resourceLinks: previous.resourceLinks,
      priority: previous.priority,
      reviewOn: previous.reviewOn,
      stage: previous.stage,
      stageChangedAt: previous.stageChangedAt,
      learningNotes: previous.learningNotes,
      linkedSkillId: skillId,
      isFavorite: previous.isFavorite,
      tags: previous.tags,
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) async {
    await holdFavorite?.future;
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = items[index].copyWith(isFavorite: isFavorite);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(int id) async {
    await holdDelete?.future;
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((topic) => topic.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    deleted[id] = items.removeAt(index);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> restore(int id) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    final topic = deleted[id];
    if (topic == null) return const Failed(Failure(FailureKind.notFound));
    deleted.remove(id);
    items.add(topic);
    notifyChanged();
    return const Success(null);
  }

  Future<Result<T>> _read<T>(T Function() value) async {
    await holdReads?.future;
    return isUnreadable
        ? const Failed(Failure(FailureKind.storageUnreadable))
        : Success(value());
  }

  String? _optional(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// A learning count driven directly by a test.
class FakeLearningCount implements LearningCount {
  final watches = <StreamController<Result<int>>>[];

  @override
  Stream<Result<int>> watch() {
    final controller = StreamController<Result<int>>();
    watches.add(controller);
    return controller.stream;
  }
}

/// Visible skills driven directly by a test.
class FakeSkillLookup implements SkillLookup {
  final skills = <SkillReference>[];
  bool isUnreadable = false;
  Completer<void>? holdReads;
  int reads = 0;

  final _changes = StreamController<void>.broadcast();

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<SkillReference?>> findVisible(int id) async {
    reads++;
    await holdReads?.future;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    for (final skill in skills) {
      if (skill.id == id) return Success(skill);
    }
    return const Success(null);
  }
}
