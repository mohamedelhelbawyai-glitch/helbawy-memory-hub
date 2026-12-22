import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/skill_level.dart';

/// The name of [level] as the owner reads it.
String skillLevelLabel(AppLocalizations l10n, SkillLevel level) =>
    switch (level) {
      SkillLevel.beginner => l10n.skillLevelBeginner,
      SkillLevel.intermediate => l10n.skillLevelIntermediate,
      SkillLevel.advanced => l10n.skillLevelAdvanced,
    };
