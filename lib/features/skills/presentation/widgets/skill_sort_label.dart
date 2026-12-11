import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/skill_list_query.dart';

String skillSortLabel(AppLocalizations l10n, SkillSort sort) => switch (sort) {
  SkillSort.nameAToZ => l10n.skillsSortName,
  SkillSort.lastUsed => l10n.fieldLastUsed,
};
