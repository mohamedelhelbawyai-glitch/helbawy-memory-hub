import '../../../../core/result.dart';
import '../entities/learning_stage.dart';
import '../repositories/learning_topic_repository.dart';

final class ChangeLearningStage {
  const ChangeLearningStage(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id, LearningStage stage) =>
      _topics.updateStage(id, stage);
}
