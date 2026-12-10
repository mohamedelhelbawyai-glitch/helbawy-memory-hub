/// A milestone as edited in the goal form. [key] identifies it within one
/// form; for a saved milestone it is the milestone id.
final class GoalMilestoneDraft {
  const GoalMilestoneDraft({
    required this.key,
    this.title = '',
    this.isDone = false,
  });

  final int key;
  final String title;
  final bool isDone;

  GoalMilestoneDraft copyWith({String? title, bool? isDone}) =>
      GoalMilestoneDraft(
        key: key,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );

  @override
  bool operator ==(Object other) =>
      other is GoalMilestoneDraft &&
      other.key == key &&
      other.title == title &&
      other.isDone == isDone;

  @override
  int get hashCode => Object.hash(key, title, isDone);
}
