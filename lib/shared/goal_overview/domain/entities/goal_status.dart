/// Where a goal stands. Declaration order is the order of the list tabs.
enum GoalStatus {
  inProgress,
  planned,
  done,
  abandoned;

  /// Planned and In progress goals are still being worked on.
  bool get isOpen => this == planned || this == inProgress;
}
