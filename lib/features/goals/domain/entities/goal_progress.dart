import '../../../../shared/goal_overview/domain/entities/goal_status.dart';

/// How goal progress is worked out: whole percent from 0 to 100.
abstract final class GoalProgress {
  static const step = 5;
  static const full = 100;

  /// Share of done milestones, to the nearest whole percent (halves up).
  static int ofMilestones({required int done, required int total}) {
    assert(total > 0);
    return (done * 200 + total) ~/ (2 * total);
  }

  /// The slider value snapped to the nearest [step], kept within 0 to [full].
  static int snapToStep(double value) =>
      ((value / step).round() * step).clamp(0, full);

  /// A Planned goal moves to In progress once it has progress; nothing else
  /// changes by itself.
  static GoalStatus statusAfterRise(GoalStatus status, int progress) =>
      status == GoalStatus.planned && progress > 0
      ? GoalStatus.inProgress
      : status;
}
