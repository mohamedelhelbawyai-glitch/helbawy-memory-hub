import '../../../../shared/skill_lookup/domain/entities/skill_reference.dart';
import 'learning_stage.dart';
import 'learning_topic.dart';

/// A learning topic with its visible linked skill (null when unlinked or when
/// the linked skill is soft-deleted).
final class LearningTopicDetail {
  const LearningTopicDetail(this.topic, this.linkedSkill);

  final LearningTopic topic;
  final SkillReference? linkedSkill;

  bool get hasVisibleLinkedSkill => linkedSkill != null;

  bool get canAddAsSkill =>
      topic.stage == LearningStage.learned && linkedSkill == null;

  @override
  bool operator ==(Object other) =>
      other is LearningTopicDetail &&
      other.topic == topic &&
      other.linkedSkill == linkedSkill;

  @override
  int get hashCode => Object.hash(topic, linkedSkill);
}
