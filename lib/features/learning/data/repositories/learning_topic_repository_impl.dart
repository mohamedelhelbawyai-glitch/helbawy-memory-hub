import 'dart:async';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../../../shared/skill_lookup/domain/repositories/skill_lookup.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_topic.dart';
import '../../domain/entities/learning_topic_detail.dart';
import '../../domain/entities/learning_topic_draft.dart';
import '../../domain/repositories/learning_topic_repository.dart';
import '../datasources/learning_topic_local_datasource.dart';

final class LearningTopicRepositoryImpl implements LearningTopicRepository {
  LearningTopicRepositoryImpl(
    this._records,
    this._skills,
    this._cleanup,
    this._now,
  );

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final LearningTopicLocalDatasource _records;
  final SkillLookup _skills;
  final StartupCleanup _cleanup;
  final Clock _now;
  final _topicChanges = StreamController<void>.broadcast();

  /// Topic writes and skill changes, listened to only while this stream is.
  @override
  Stream<void> get changes {
    late final StreamController<void> merged;
    final sources = <StreamSubscription<void>>[];
    merged = StreamController(
      onListen: () => sources.addAll([
        _topicChanges.stream.listen(merged.add),
        _skills.changes.listen(merged.add),
      ]),
      onCancel: () =>
          Future.wait([for (final source in sources) source.cancel()]),
    );
    return merged.stream;
  }

  @override
  Future<Result<List<LearningTopic>>> list() => _read(_records.readVisible);

  @override
  Future<Result<int>> count() => _read(_records.countVisible);

  /// A linked skill that is soft-deleted is hidden without touching the topic;
  /// it shows again if restored.
  @override
  Future<Result<LearningTopicDetail>> find(int id) async {
    final stored = await _read(() => _records.readVisible(id: id));
    return switch (stored) {
      Failed(:final failure) => Failed(failure),
      Success(value: []) => const Failed(Failure(FailureKind.notFound)),
      Success(value: [final topic, ...]) => _withVisibleSkill(topic),
    };
  }

  /// Resolves the linked skill only when the topic exists and has one.
  Future<Result<LearningTopicDetail>> _withVisibleSkill(
    LearningTopic topic,
  ) async {
    final skillId = topic.linkedSkillId;
    if (skillId == null) return Success(LearningTopicDetail(topic, null));
    return switch (await _skills.findVisible(skillId)) {
      Failed(:final failure) => Failed(
        Failure(
          FailureKind.storageUnreadable,
          exception: failure.exception,
          stackTrace: failure.stackTrace,
        ),
      ),
      Success(:final value) => Success(LearningTopicDetail(topic, value)),
    };
  }

  @override
  Future<Result<int>> create(LearningTopicDraft draft) =>
      _write(() => _records.insert(draft, now: _now()));

  @override
  Future<Result<void>> update(int id, LearningTopicDraft draft) =>
      _write(() => _records.update(id, draft, now: _now()));

  @override
  Future<Result<void>> updateStage(int id, LearningStage stage) async {
    try {
      await _cleanup.run();
      final changed = await _records.updateStage(id, stage, now: _now());
      if (changed) _topicChanges.add(null);
      return const Success(null);
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          _failureKindOf(exception),
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<void>> updateLearningNotes(int id, String? notes) =>
      _write(() => _records.updateLearningNotes(id, notes, now: _now()));

  @override
  Future<Result<void>> setLinkedSkill(int id, {required int skillId}) =>
      _write(() => _records.setLinkedSkill(id, skillId: skillId, now: _now()));

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) =>
      _write(() => _records.setFavorite(id, isFavorite: isFavorite));

  @override
  Future<Result<void>> delete(int id) =>
      _write(() => _records.markDeleted(id, now: _now()));

  @override
  Future<Result<void>> restore(int id) =>
      _write(() => _records.unmarkDeleted(id));

  Future<Result<T>> _write<T>(Future<T> Function() change) async {
    try {
      await _cleanup.run();
      final value = await change();
      _topicChanges.add(null);
      return Success(value);
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          _failureKindOf(exception),
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<Result<T>> _read<T>(Future<T> Function() query) =>
      Result.guard(FailureKind.storageUnreadable, () async {
        await _cleanup.run();
        return query();
      });

  FailureKind _failureKindOf(Object exception) {
    if (exception is MissingLearningTopic) return FailureKind.notFound;
    return _isOutOfStorage(exception)
        ? FailureKind.storageFull
        : FailureKind.saveFailed;
  }

  bool _isOutOfStorage(Object exception) => switch (exception) {
    FileSystemException(:final osError) => osError?.errorCode == _noSpaceError,
    DatabaseException() =>
      ((exception.getResultCode() ?? 0) & 0xff) == _databaseFullError,
    _ => false,
  };
}
