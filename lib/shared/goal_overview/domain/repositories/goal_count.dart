import '../../../../core/result.dart';

/// How many goals the owner has, for screens outside that feature.
abstract interface class GoalCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means goals cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
