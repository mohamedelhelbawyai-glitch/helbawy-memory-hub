import '../../../../core/result.dart';
import '../entities/learning_topic_draft.dart';
import '../repositories/learning_topic_repository.dart';

final class UpdateLearningTopic {
  const UpdateLearningTopic(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id, LearningTopicDraft draft) =>
      _topics.update(id, draft.resolvedForSave());
}
