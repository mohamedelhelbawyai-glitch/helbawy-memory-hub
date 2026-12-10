import '../../../../core/calendar_date.dart';
import 'goal_status.dart';

/// How a goal's target date stands today. Only open goals with a date have one.
sealed class GoalDue {
  const GoalDue();

  static const soonDays = 14;

  static GoalDue? of({
    required GoalStatus status,
    required DateTime? targetDate,
    required DateTime today,
  }) {
    if (!status.isOpen || targetDate == null) return null;
    final days = daysBetween(today, targetDate);
    if (days == 0) return const GoalDueToday();
    return days > 0 ? GoalDaysLeft(days) : GoalOverdue(-days);
  }
}

/// The target date is today.
final class GoalDueToday extends GoalDue {
  const GoalDueToday();
}

/// [days] whole days remain.
final class GoalDaysLeft extends GoalDue {
  const GoalDaysLeft(this.days);

  final int days;

  /// Within [GoalDue.soonDays] days.
  bool get isSoon => days <= GoalDue.soonDays;
}

/// The target date passed [days] whole days ago.
final class GoalOverdue extends GoalDue {
  const GoalOverdue(this.days);

  final int days;
}
