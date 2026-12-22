import '../../../core/result.dart';

/// How many skills the owner has, for screens outside that feature.
abstract interface class SkillCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means skills cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
