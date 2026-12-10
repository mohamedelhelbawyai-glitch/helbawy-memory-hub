import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/goal_overview/domain/entities/goal_summary.dart';
import 'goal_milestone.dart';
import 'goal_progress.dart';

/// A goal stored on this device.
final class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.whyItMatters,
    required this.area,
    required this.targetDate,
    required this.status,
    required this.progress,
    required this.completedAt,
    required this.isFavorite,
    required this.milestones,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String? whyItMatters;
  final String? area;
  final DateTime? targetDate;
  final GoalStatus status;
  final int progress;
  final DateTime? completedAt;
  final bool isFavorite;
  final List<GoalMilestone> milestones;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// What the goal's row shows.
  GoalSummary get summary => GoalSummary(
    id: id,
    title: title,
    area: area,
    targetDate: targetDate,
    status: status,
    progress: progress,
    tags: tags,
    isFavorite: isFavorite,
  );

  /// The goal after the progress slider stops at [value].
  Goal withSliderProgress(double value) {
    final snapped = GoalProgress.snapToStep(value);
    return copyWith(
      progress: snapped,
      status: GoalProgress.statusAfterRise(status, snapped),
    );
  }

  /// The goal after one milestone is ticked or unticked; progress follows
  /// the milestones.
  Goal withMilestoneDone(int milestoneId, {required bool isDone}) {
    final ticked = [
      for (final milestone in milestones)
        milestone.id == milestoneId
            ? milestone.copyWith(isDone: isDone)
            : milestone,
    ];
    final done = ticked.where((milestone) => milestone.isDone).length;
    final progress = GoalProgress.ofMilestones(
      done: done,
      total: ticked.length,
    );
    return copyWith(
      milestones: ticked,
      progress: progress,
      status: GoalProgress.statusAfterRise(status, progress),
    );
  }

  /// Reached 100% without being Done, so the owner is asked to mark it Done.
  bool get asksToMarkDone =>
      progress == GoalProgress.full && status != GoalStatus.done;

  Goal copyWith({
    int? id,
    String? title,
    String? whyItMatters,
    String? area,
    DateTime? targetDate,
    GoalStatus? status,
    int? progress,
    DateTime? completedAt,
    bool? isFavorite,
    List<GoalMilestone>? milestones,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Goal(
    id: id ?? this.id,
    title: title ?? this.title,
    whyItMatters: whyItMatters ?? this.whyItMatters,
    area: area ?? this.area,
    targetDate: targetDate ?? this.targetDate,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    completedAt: completedAt ?? this.completedAt,
    isFavorite: isFavorite ?? this.isFavorite,
    milestones: milestones ?? this.milestones,
    tags: tags ?? this.tags,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Goal &&
      other.id == id &&
      other.title == title &&
      other.whyItMatters == whyItMatters &&
      other.area == area &&
      other.targetDate == targetDate &&
      other.status == status &&
      other.progress == progress &&
      other.completedAt == completedAt &&
      other.isFavorite == isFavorite &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.milestones.length == milestones.length &&
      other.milestones.indexed.every(
        (entry) => milestones[entry.$1] == entry.$2,
      ) &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    whyItMatters,
    area,
    targetDate,
    status,
    progress,
    completedAt,
    isFavorite,
    createdAt,
    updatedAt,
    Object.hashAll(milestones),
    Object.hashAll(tags),
  );
}
