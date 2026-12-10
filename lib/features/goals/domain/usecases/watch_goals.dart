import '../repositories/goal_repository.dart';

final class WatchGoals {
  const WatchGoals(this._goals);

  final GoalRepository _goals;

  Stream<void> call() => _goals.changes;
}
