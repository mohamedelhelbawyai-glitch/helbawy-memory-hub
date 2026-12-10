import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/entities/goal_summary.dart';
import '../../../../shared/goal_overview/domain/repositories/goals_in_progress.dart';
import '../../domain/repositories/goal_repository.dart';

final class GoalsInProgressImpl implements GoalsInProgress {
  const GoalsInProgressImpl(this._goals);

  final GoalRepository _goals;

  @override
  Stream<Result<List<GoalSummary>>> watch({required int limit}) {
    StreamSubscription<void>? changes;
    late final StreamController<Result<List<GoalSummary>>> lists;
    var reads = 0;
    Future<void> emit() async {
      final read = ++reads;
      final goals = await _goals.listInProgress(limit: limit);
      if (!lists.isClosed && read == reads) {
        lists.add(switch (goals) {
          Success(:final value) => Success([
            for (final goal in value) goal.summary,
          ]),
          Failed(:final failure) => Failed(failure),
        });
      }
    }

    lists = StreamController(
      onListen: () {
        changes = _goals.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return lists.stream;
  }

  @override
  Future<Result<void>> setFavorite(int goalId, {required bool isFavorite}) =>
      _goals.setFavorite(goalId, isFavorite: isFavorite);
}
