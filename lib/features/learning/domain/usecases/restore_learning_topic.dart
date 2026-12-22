import '../../../../core/result.dart';
import '../repositories/learning_topic_repository.dart';

final class RestoreLearningTopic {
  const RestoreLearningTopic(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id) => _topics.restore(id);
}
