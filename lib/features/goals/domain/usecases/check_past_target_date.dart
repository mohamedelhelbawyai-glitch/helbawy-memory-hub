import '../../../../core/calendar_date.dart';
import '../entities/goal_draft.dart';

/// Whether saving should first ask about a target date that has passed.
/// On edit it asks only when the date was changed.
final class CheckPastTargetDate {
  const CheckPastTargetDate();

  bool call(
    GoalDraft draft, {
    required GoalDraft? opening,
    required DateTime today,
  }) {
    final targetDate = draft.targetDate;
    if (targetDate == null || daysBetween(today, targetDate) >= 0) {
      return false;
    }
    return opening == null || targetDate != opening.targetDate;
  }
}
