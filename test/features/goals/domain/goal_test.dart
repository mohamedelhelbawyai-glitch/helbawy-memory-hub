import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_summary.dart';

Goal aGoal({
  GoalStatus status = GoalStatus.planned,
  int progress = 0,
  List<GoalMilestone> milestones = const [],
}) => Goal(
  id: 7,
  title: 'Read 24 books',
  whyItMatters: 'Focus',
  area: 'Personal',
  targetDate: DateTime(2026, 12, 31),
  status: status,
  progress: progress,
  completedAt: status == GoalStatus.done ? DateTime(2026, 12, 1) : null,
  isFavorite: true,
  milestones: milestones,
  tags: const ['books', 'habits'],
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 2, 1),
);

const threeMilestones = [
  GoalMilestone(id: 1, title: 'One', isDone: false),
  GoalMilestone(id: 2, title: 'Two', isDone: false),
  GoalMilestone(id: 3, title: 'Three', isDone: true),
];

void main() {
  test('summary carries the row fields', () {
    expect(
      aGoal(status: GoalStatus.inProgress, progress: 40).summary,
      GoalSummary(
        id: 7,
        title: 'Read 24 books',
        area: 'Personal',
        targetDate: DateTime(2026, 12, 31),
        status: GoalStatus.inProgress,
        progress: 40,
        tags: const ['books', 'habits'],
        isFavorite: true,
      ),
    );
  });

  group('withSliderProgress', () {
    test('snaps to steps of 5', () {
      expect(
        aGoal(status: GoalStatus.inProgress).withSliderProgress(42.6).progress,
        45,
      );
    });

    test('raises Planned to In progress', () {
      expect(aGoal().withSliderProgress(10).status, GoalStatus.inProgress);
    });

    test('Planned at 0 stays Planned', () {
      final goal = aGoal().withSliderProgress(1);

      expect(goal.status, GoalStatus.planned);
      expect(goal.progress, 0);
    });
  });

  group('withMilestoneDone', () {
    test('recomputes progress from the milestones', () {
      final goal = aGoal(
        status: GoalStatus.inProgress,
        milestones: threeMilestones,
      ).withMilestoneDone(1, isDone: true);

      expect(goal.progress, 67);
      expect(goal.milestones.first.isDone, isTrue);
    });

    test('un-ticking lowers progress', () {
      final goal = aGoal(
        status: GoalStatus.inProgress,
        progress: 33,
        milestones: threeMilestones,
      ).withMilestoneDone(3, isDone: false);

      expect(goal.progress, 0);
    });

    test('raises Planned to In progress', () {
      final goal = aGoal(milestones: threeMilestones)
          .withMilestoneDone(2, isDone: true);

      expect(goal.status, GoalStatus.inProgress);
    });

    test('never lowers or changes Done, Abandoned or In progress', () {
      for (final status in [
        GoalStatus.done,
        GoalStatus.abandoned,
        GoalStatus.inProgress,
      ]) {
        final goal = aGoal(
          status: status,
          progress: 33,
          milestones: threeMilestones,
        ).withMilestoneDone(3, isDone: false);

        expect(goal.status, status);
      }
    });
  });

  group('asksToMarkDone', () {
    test('true at 100% when not Done', () {
      expect(
        aGoal(status: GoalStatus.inProgress, progress: 100).asksToMarkDone,
        isTrue,
      );
      expect(
        aGoal(status: GoalStatus.abandoned, progress: 100).asksToMarkDone,
        isTrue,
      );
    });

    test('false below 100%', () {
      expect(
        aGoal(status: GoalStatus.inProgress, progress: 95).asksToMarkDone,
        isFalse,
      );
    });

    test('false when already Done', () {
      expect(
        aGoal(status: GoalStatus.done, progress: 100).asksToMarkDone,
        isFalse,
      );
    });
  });
}
