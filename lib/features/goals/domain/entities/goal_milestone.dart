/// One step of a goal, ticked when done.
final class GoalMilestone {
  const GoalMilestone({
    required this.id,
    required this.title,
    required this.isDone,
  });

  final int id;
  final String title;
  final bool isDone;

  GoalMilestone copyWith({bool? isDone}) =>
      GoalMilestone(id: id, title: title, isDone: isDone ?? this.isDone);

  @override
  bool operator ==(Object other) =>
      other is GoalMilestone &&
      other.id == id &&
      other.title == title &&
      other.isDone == isDone;

  @override
  int get hashCode => Object.hash(id, title, isDone);
}
