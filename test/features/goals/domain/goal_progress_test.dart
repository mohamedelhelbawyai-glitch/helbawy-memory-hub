import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal_progress.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

void main() {
  group('ofMilestones', () {
    test('rounds to the nearest whole percent, halves up', () {
      expect(GoalProgress.ofMilestones(done: 1, total: 8), 13);
      expect(GoalProgress.ofMilestones(done: 1, total: 3), 33);
      expect(GoalProgress.ofMilestones(done: 2, total: 3), 67);
    });

    test('none done is 0 and all done is 100', () {
      expect(GoalProgress.ofMilestones(done: 0, total: 4), 0);
      expect(GoalProgress.ofMilestones(done: 4, total: 4), 100);
    });
  });

  group('snapToStep', () {
    test('snaps to the nearest 5', () {
      expect(GoalProgress.snapToStep(0.0), 0);
      expect(GoalProgress.snapToStep(2.4), 0);
      expect(GoalProgress.snapToStep(2.5), 5);
      expect(GoalProgress.snapToStep(97.6), 100);
      expect(GoalProgress.snapToStep(42.0), 40);
    });

    test('clamps to 0..100', () {
      expect(GoalProgress.snapToStep(-7.0), 0);
      expect(GoalProgress.snapToStep(130.0), 100);
    });
  });

  group('statusAfterRise', () {
    test('Planned with progress becomes In progress', () {
      expect(
        GoalProgress.statusAfterRise(GoalStatus.planned, 5),
        GoalStatus.inProgress,
      );
    });

    test('Planned at 0 stays Planned', () {
      expect(
        GoalProgress.statusAfterRise(GoalStatus.planned, 0),
        GoalStatus.planned,
      );
    });

    test('other statuses never change', () {
      for (final status in [
        GoalStatus.inProgress,
        GoalStatus.done,
        GoalStatus.abandoned,
      ]) {
        expect(GoalProgress.statusAfterRise(status, 0), status);
        expect(GoalProgress.statusAfterRise(status, 100), status);
      }
    });
  });
}
