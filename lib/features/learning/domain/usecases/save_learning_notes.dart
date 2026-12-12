import '../../../../core/result.dart';
import '../repositories/learning_topic_repository.dart';

final class SaveLearningNotes {
  const SaveLearningNotes(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id, String notes) {
    final trimmed = notes.trim();
    return _topics.updateLearningNotes(id, trimmed.isEmpty ? null : trimmed);
  }
}
