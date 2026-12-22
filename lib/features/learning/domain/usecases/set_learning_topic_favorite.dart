import '../../../../core/result.dart';
import '../repositories/learning_topic_repository.dart';

final class SetLearningTopicFavorite {
  const SetLearningTopicFavorite(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id, {required bool isFavorite}) =>
      _topics.setFavorite(id, isFavorite: isFavorite);
}
