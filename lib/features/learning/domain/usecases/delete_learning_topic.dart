import '../../../../core/result.dart';
import '../repositories/learning_topic_repository.dart';

final class DeleteLearningTopic {
  const DeleteLearningTopic(this._topics);

  /// How long a delete can be undone.
  static const undoWindow = Duration(seconds: 5);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id) => _topics.delete(id);
}
