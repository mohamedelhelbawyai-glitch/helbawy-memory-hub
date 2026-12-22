import '../repositories/learning_topic_repository.dart';

final class WatchLearningTopics {
  const WatchLearningTopics(this._topics);

  final LearningTopicRepository _topics;

  Stream<void> call() => _topics.changes;
}
