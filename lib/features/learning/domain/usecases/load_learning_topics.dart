import '../../../../core/result.dart';
import '../entities/learning_topic.dart';
import '../repositories/learning_topic_repository.dart';

final class LoadLearningTopics {
  const LoadLearningTopics(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<List<LearningTopic>>> call() => _topics.list();
}
