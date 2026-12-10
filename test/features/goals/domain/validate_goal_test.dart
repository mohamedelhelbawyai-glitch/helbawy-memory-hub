import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/usecases/validate_goal.dart';

void main() {
  const validate = ValidateGoal();

  group('ValidateGoal', () {
    test('an empty or spaces-only title is required', () {
      expect(validate(const GoalDraft()), {GoalError.titleRequired});
      expect(validate(const GoalDraft(title: '   \n\t')), {
        GoalError.titleRequired,
      });
    });

    test('any title passes', () {
      expect(validate(const GoalDraft(title: 'Run')), isEmpty);
    });
  });
}
