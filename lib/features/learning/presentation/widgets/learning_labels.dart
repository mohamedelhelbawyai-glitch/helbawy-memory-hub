import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/skill_lookup/domain/entities/skill_reference.dart';
import '../../domain/entities/learning_list_query.dart';
import '../../domain/entities/learning_priority.dart';
import '../../domain/entities/learning_stage.dart';

String learningStageLabel(AppLocalizations l10n, LearningStage stage) =>
    switch (stage) {
      LearningStage.toLearn => l10n.learningStageToLearn,
      LearningStage.learning => l10n.learningStageLearning,
      LearningStage.learned => l10n.learningStageLearned,
    };

String learningPriorityLabel(
  AppLocalizations l10n,
  LearningPriority priority,
) => switch (priority) {
  LearningPriority.low => l10n.learningPriorityLow,
  LearningPriority.medium => l10n.learningPriorityMedium,
  LearningPriority.high => l10n.learningPriorityHigh,
};

String learningSortLabel(AppLocalizations l10n, LearningSort sort) =>
    switch (sort) {
      LearningSort.priorityThenReviewDate => l10n.learningSortDefault,
      LearningSort.reviewDate => l10n.learningSortReviewDate,
      LearningSort.titleAToZ => l10n.listSortTitle,
      LearningSort.recentlyUpdated => l10n.listSortUpdated,
    };

String linkedSkillLevelLabel(
  AppLocalizations l10n,
  SkillReferenceLevel level,
) => switch (level) {
  SkillReferenceLevel.beginner => l10n.skillLevelBeginner,
  SkillReferenceLevel.intermediate => l10n.skillLevelIntermediate,
  SkillReferenceLevel.advanced => l10n.skillLevelAdvanced,
};
