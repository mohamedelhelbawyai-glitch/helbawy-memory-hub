import '../../../core/result.dart';

/// How many learning topics the owner has, for screens outside that feature.
abstract interface class LearningCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means learning topics cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
