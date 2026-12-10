import '../entities/goal_draft.dart';

enum GoalError { titleRequired }

/// Checks that a goal draft can be saved: it needs a title.
final class ValidateGoal {
  const ValidateGoal();

  Set<GoalError> call(GoalDraft draft) => {
    if (draft.title.trim().isEmpty) GoalError.titleRequired,
  };
}
