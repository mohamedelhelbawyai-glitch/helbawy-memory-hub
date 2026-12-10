import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/usecases/check_past_target_date.dart';

void main() {
  const check = CheckPastTargetDate();
  final today = DateTime(2026, 12, 5, 18);

  group('CheckPastTargetDate', () {
    test('a new goal with a past date asks', () {
      expect(
        check(
          GoalDraft(targetDate: DateTime(2026, 12, 4)),
          opening: null,
          today: today,
        ),
        isTrue,
      );
    });

    test('today is not past', () {
      expect(
        check(
          GoalDraft(targetDate: DateTime(2026, 12, 5)),
          opening: null,
          today: today,
        ),
        isFalse,
      );
    });

    test('no date never asks', () {
      expect(check(const GoalDraft(), opening: null, today: today), isFalse);
    });

    test('an unchanged past date on edit does not ask', () {
      final opening = GoalDraft(title: 'Run', targetDate: DateTime(2026, 1, 1));
      expect(
        check(
          GoalDraft(title: 'Run more', targetDate: DateTime(2026, 1, 1)),
          opening: opening,
          today: today,
        ),
        isFalse,
      );
    });

    test('a date changed to the past on edit asks', () {
      final opening = GoalDraft(targetDate: DateTime(2027, 1, 1));
      expect(
        check(
          GoalDraft(targetDate: DateTime(2026, 11, 1)),
          opening: opening,
          today: today,
        ),
        isTrue,
      );
    });
  });
}
