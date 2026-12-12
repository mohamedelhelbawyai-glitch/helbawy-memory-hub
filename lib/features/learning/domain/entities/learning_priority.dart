/// How urgent a learning topic is. Declaration order is picker and chip order.
enum LearningPriority {
  low,
  medium,
  high;

  /// Rank for High-first sorting (High → 0, Medium → 1, Low → 2).
  int get sortRank => switch (this) {
    LearningPriority.high => 0,
    LearningPriority.medium => 1,
    LearningPriority.low => 2,
  };
}
