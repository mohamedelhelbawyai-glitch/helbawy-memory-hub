import 'goal_status.dart';

/// What a goal row shows, for the Goals list and for Home.
final class GoalSummary {
  const GoalSummary({
    required this.id,
    required this.title,
    required this.area,
    required this.targetDate,
    required this.status,
    required this.progress,
    required this.tags,
    required this.isFavorite,
  });

  final int id;
  final String title;

  /// Null when not filled.
  final String? area;

  /// A calendar date; null when there is none.
  final DateTime? targetDate;
  final GoalStatus status;

  /// Whole percent, 0 to 100.
  final int progress;

  final List<String> tags;
  final bool isFavorite;

  GoalSummary copyWith({bool? isFavorite}) => GoalSummary(
    id: id,
    title: title,
    area: area,
    targetDate: targetDate,
    status: status,
    progress: progress,
    tags: tags,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  @override
  bool operator ==(Object other) =>
      other is GoalSummary &&
      other.id == id &&
      other.title == title &&
      other.area == area &&
      other.targetDate == targetDate &&
      other.status == status &&
      other.progress == progress &&
      other.isFavorite == isFavorite &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    area,
    targetDate,
    status,
    progress,
    isFavorite,
    Object.hashAll(tags),
  );
}
