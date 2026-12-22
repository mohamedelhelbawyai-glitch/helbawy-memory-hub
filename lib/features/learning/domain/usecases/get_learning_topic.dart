import '../../../../core/result.dart';
import '../entities/learning_topic_detail.dart';
import '../repositories/learning_topic_repository.dart';

final class GetLearningTopic {
  const GetLearningTopic(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<LearningTopicDetail>> call(int id) => _topics.find(id);
}
