import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_due.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

void main() {
  final today = DateTime(2026, 12, 5, 23, 59);

  GoalDue? dueIn(int days, {GoalStatus status = GoalStatus.inProgress}) =>
      GoalDue.of(
        status: status,
        targetDate: DateTime(2026, 12, 5 + days),
        today: today,
      );

  test('no target date has no due badge', () {
    expect(
      GoalDue.of(status: GoalStatus.inProgress, targetDate: null, today: today),
      isNull,
    );
  });

  test('Done and Abandoned goals have no due badge', () {
    expect(dueIn(-3, status: GoalStatus.done), isNull);
    expect(dueIn(-3, status: GoalStatus.abandoned), isNull);
    expect(dueIn(3, status: GoalStatus.done), isNull);
  });

  test('today is due today', () {
    expect(dueIn(0), isA<GoalDueToday>());
    expect(dueIn(0, status: GoalStatus.planned), isA<GoalDueToday>());
  });

  test('tomorrow is one day left and soon', () {
    final due = dueIn(1) as GoalDaysLeft;
    expect(due.days, 1);
    expect(due.isSoon, isTrue);
  });

  test('14 days left is soon, 15 is not', () {
    expect((dueIn(14) as GoalDaysLeft).isSoon, isTrue);
    expect((dueIn(15) as GoalDaysLeft).isSoon, isFalse);
    expect((dueIn(15) as GoalDaysLeft).days, 15);
  });

  test('yesterday is overdue by one day', () {
    final due = dueIn(-1) as GoalOverdue;
    expect(due.days, 1);
  });

  test('isOpen is true only for Planned and In progress', () {
    expect(GoalStatus.planned.isOpen, isTrue);
    expect(GoalStatus.inProgress.isOpen, isTrue);
    expect(GoalStatus.done.isOpen, isFalse);
    expect(GoalStatus.abandoned.isOpen, isFalse);
  });
}
