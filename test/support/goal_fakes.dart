import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_completion.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/domain/repositories/goal_repository.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_summary.dart';
import 'package:my_hub/shared/goal_overview/domain/repositories/goal_count.dart';
import 'package:my_hub/shared/goal_overview/domain/repositories/goals_in_progress.dart';

Goal aGoal({
  int id = 1,
  String title = 'Read 24 books',
  String? whyItMatters,
  String? area = 'Personal',
  DateTime? targetDate,
  GoalStatus status = GoalStatus.inProgress,
  int progress = 40,
  DateTime? completedAt,
  bool isFavorite = false,
  List<GoalMilestone> milestones = const [],
  List<String> tags = const [],
  DateTime? createdAt,
  DateTime? updatedAt,
}) => Goal(
  id: id,
  title: title,
  whyItMatters: whyItMatters,
  area: area,
  targetDate: targetDate,
  status: status,
  progress: progress,
  completedAt:
      completedAt ?? (status == GoalStatus.done ? DateTime(2026, 12, 4) : null),
  isFavorite: isFavorite,
  milestones: milestones,
  tags: tags,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 5),
);

/// Goals in memory, sorted like SQLite
/// (`updatedAt DESC, createdAt DESC, id DESC`).
class FakeGoalRepository implements GoalRepository {
  final items = <Goal>[];
  final deleted = <int, Goal>{};
  final created = <GoalDraft>[];
  final updated = <(int, GoalDraft)>[];
  final tracked = <Goal>[];
  final markedDone = <int>[];

  final _changes = StreamController<void>.broadcast();

  bool isUnreadable = false;
  FailureKind? createFailure;
  FailureKind? updateFailure;
  FailureKind? trackingFailure;
  FailureKind? markDoneFailure;
  FailureKind? favoriteFailure;
  FailureKind? deleteFailure;
  FailureKind? restoreFailure;

  Completer<void>? holdReads;
  Completer<void>? holdSave;
  Completer<void>? holdTracking;
  Completer<void>? holdMarkDone;
  Completer<void>? holdFavorite;
  Completer<void>? holdDelete;

  int listeners = 0;
  int _nextId = 100;
  int _nextMilestoneId = 1000;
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

  List<Goal> _sorted() {
    final copy = List.of(items);
    copy.sort((a, b) {
      final byUpdated = b.updatedAt.compareTo(a.updatedAt);
      if (byUpdated != 0) return byUpdated;
      final byCreated = b.createdAt.compareTo(a.createdAt);
      if (byCreated != 0) return byCreated;
      return b.id.compareTo(a.id);
    });
    return copy;
  }

  @override
  Future<Result<List<Goal>>> list() => _read(_sorted);

  @override
  Future<Result<int>> count() => _read(() => items.length);

  @override
  Future<Result<Goal>> find(int id) async {
    final matches = await _read(
      () => items.where((goal) => goal.id == id).toList(),
    );
    return switch (matches) {
      Failed(:final failure) => Failed(failure),
      Success(value: []) => const Failed(Failure(FailureKind.notFound)),
      Success(value: [final goal, ...]) => Success(goal),
    };
  }

  @override
  Future<Result<int>> create(GoalDraft draft) async {
    created.add(draft);
    await holdSave?.future;
    if (createFailure case final kind?) return Failed(Failure(kind));
    final id = _nextId++;
    now = now.add(const Duration(seconds: 1));
    items.add(
      Goal(
        id: id,
        title: draft.title,
        whyItMatters: _optional(draft.whyItMatters),
        area: _optional(draft.area),
        targetDate: draft.targetDate,
        status: draft.status,
        progress: draft.progress,
        completedAt: draft.status == GoalStatus.done ? now : null,
        isFavorite: false,
        milestones: _milestonesOf(draft),
        tags: List.unmodifiable(draft.tags),
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyChanged();
    return Success(id);
  }

  @override
  Future<Result<void>> update(int id, GoalDraft draft) async {
    updated.add((id, draft));
    await holdSave?.future;
    if (updateFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((goal) => goal.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    final previous = items[index];
    items[index] = Goal(
      id: id,
      title: draft.title,
      whyItMatters: _optional(draft.whyItMatters),
      area: _optional(draft.area),
      targetDate: draft.targetDate,
      status: draft.status,
      progress: draft.progress,
      completedAt: GoalCompletion.dateFor(
        newStatus: draft.status,
        previousStatus: previous.status,
        previousDate: previous.completedAt,
        now: now,
      ),
      isFavorite: previous.isFavorite,
      milestones: _milestonesOf(draft),
      tags: List.unmodifiable(draft.tags),
      createdAt: previous.createdAt,
      updatedAt: now,
    );
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> saveTracking(Goal goal) async {
    tracked.add(goal);
    await holdTracking?.future;
    if (trackingFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((g) => g.id == goal.id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    now = now.add(const Duration(seconds: 1));
    items[index] = goal.copyWith(updatedAt: now);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> markDone(int id) async {
    markedDone.add(id);
    await holdMarkDone?.future;
    if (markDoneFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((goal) => goal.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    if (items[index].status != GoalStatus.done) {
      now = now.add(const Duration(seconds: 1));
      items[index] = items[index].copyWith(
        status: GoalStatus.done,
        completedAt: now,
        updatedAt: now,
      );
      notifyChanged();
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) async {
    await holdFavorite?.future;
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((goal) => goal.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = items[index].copyWith(isFavorite: isFavorite);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(int id) async {
    await holdDelete?.future;
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((goal) => goal.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    deleted[id] = items.removeAt(index);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> restore(int id) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    final goal = deleted[id];
    if (goal == null) return const Failed(Failure(FailureKind.notFound));
    deleted.remove(id);
    items.add(goal);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<List<Goal>>> listInProgress({required int limit}) => _read(
    () => _sorted()
        .where((goal) => goal.status == GoalStatus.inProgress)
        .take(limit)
        .toList(),
  );

  Future<Result<T>> _read<T>(T Function() value) async {
    await holdReads?.future;
    return isUnreadable
        ? const Failed(Failure(FailureKind.storageUnreadable))
        : Success(value());
  }

  String? _optional(String value) => value.trim().isEmpty ? null : value;

  List<GoalMilestone> _milestonesOf(GoalDraft draft) {
    return List.unmodifiable([
      for (final milestone in draft.milestones)
        GoalMilestone(
          id: _nextMilestoneId++,
          title: milestone.title,
          isDone: milestone.isDone,
        ),
    ]);
  }
}

/// A goal count driven directly by a test.
class FakeGoalCount implements GoalCount {
  final watches = <StreamController<Result<int>>>[];

  @override
  Stream<Result<int>> watch() {
    final controller = StreamController<Result<int>>();
    watches.add(controller);
    return controller.stream;
  }
}

/// Goals in progress driven directly by a test.
class FakeGoalsInProgress implements GoalsInProgress {
  final watches = <StreamController<Result<List<GoalSummary>>>>[];
  final limits = <int>[];
  final favorites = <(int, bool)>[];
  FailureKind? favoriteFailure;
  Completer<void>? holdFavorite;

  @override
  Stream<Result<List<GoalSummary>>> watch({required int limit}) {
    limits.add(limit);
    final controller = StreamController<Result<List<GoalSummary>>>();
    watches.add(controller);
    return controller.stream;
  }

  @override
  Future<Result<void>> setFavorite(
    int goalId, {
    required bool isFavorite,
  }) async {
    favorites.add((goalId, isFavorite));
    await holdFavorite?.future;
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    return const Success(null);
  }
}
