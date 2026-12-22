import '../../../../core/result.dart';
import '../entities/learning_topic_draft.dart';
import '../repositories/learning_topic_repository.dart';

final class SaveNewLearningTopic {
  const SaveNewLearningTopic(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<int>> call(LearningTopicDraft draft) =>
      _topics.create(draft.resolvedForSave());
}
