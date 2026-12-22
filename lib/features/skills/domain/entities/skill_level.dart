/// How well the owner knows a skill. Declaration order is the order shown.
enum SkillLevel {
  beginner,
  intermediate,
  advanced;

  /// Segments of the level indicator, one per level.
  static const segments = 3;

  /// How many indicator segments this level fills.
  int get filledSegments => index + 1;
}
