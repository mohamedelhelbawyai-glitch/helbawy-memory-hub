import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal_completion.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

void main() {
  final now = DateTime(2026, 12, 5, 10);
  final earlier = DateTime(2026, 11, 1, 9);

  group('GoalCompletion.dateFor', () {
    test('becoming Done records now', () {
      expect(
        GoalCompletion.dateFor(
          newStatus: GoalStatus.done,
          previousStatus: GoalStatus.inProgress,
          previousDate: null,
          now: now,
        ),
        equals(now),
      );
    });

    test('a new goal saved as Done records now', () {
      expect(
        GoalCompletion.dateFor(
          newStatus: GoalStatus.done,
          previousStatus: null,
          previousDate: null,
          now: now,
        ),
        equals(now),
      );
    });

    test('staying Done keeps the earlier date', () {
      expect(
        GoalCompletion.dateFor(
          newStatus: GoalStatus.done,
          previousStatus: GoalStatus.done,
          previousDate: earlier,
          now: now,
        ),
        equals(earlier),
      );
    });

    test('leaving Done clears the date', () {
      expect(
        GoalCompletion.dateFor(
          newStatus: GoalStatus.abandoned,
          previousStatus: GoalStatus.done,
          previousDate: earlier,
          now: now,
        ),
        isNull,
      );
    });

    test('a goal that is not Done has no date', () {
      expect(
        GoalCompletion.dateFor(
          newStatus: GoalStatus.planned,
          previousStatus: GoalStatus.planned,
          previousDate: null,
          now: now,
        ),
        isNull,
      );
    });
  });
}
