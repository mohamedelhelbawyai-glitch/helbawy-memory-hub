import '../../../../core/result.dart';
import '../repositories/learning_topic_repository.dart';

final class LinkSkillToTopic {
  const LinkSkillToTopic(this._topics);

  final LearningTopicRepository _topics;

  Future<Result<void>> call(int id, {required int skillId}) =>
      _topics.setLinkedSkill(id, skillId: skillId);
}
