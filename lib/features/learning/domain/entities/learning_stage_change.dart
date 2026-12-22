import 'learning_stage.dart';

/// When a topic's stage last changed: kept unchanged if the stage stays the
/// same (including null if never changed), updated to [now] on any change.
abstract final class LearningStageChange {
  static DateTime? dateFor({
    required LearningStage newStage,
    required LearningStage previousStage,
    required DateTime? previousDate,
    required DateTime now,
  }) => newStage == previousStage ? previousDate : now;
}
