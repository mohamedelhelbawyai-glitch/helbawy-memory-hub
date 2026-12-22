import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../domain/entities/skill_level.dart';
import '../bloc/skill_form_bloc.dart';
import 'skill_level_label.dart';

/// The three levels as one segmented choice.
class SkillLevelPicker extends StatelessWidget {
  const SkillLevelPicker({super.key, required this.selected});

  /// Long level names wrap inside their segment at narrow widths.
  static const _labelLines = 2;

  final SkillLevel selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<SkillFormBloc>();
    return FormFieldLabel(
      label: l10n.fieldLevel,
      child: SegmentedButton<SkillLevel>(
        showSelectedIcon: false,
        segments: [
          for (final level in SkillLevel.values)
            ButtonSegment(
              value: level,
              label: Text(
                skillLevelLabel(l10n, level),
                maxLines: _labelLines,
                textAlign: TextAlign.center,
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (levels) =>
            bloc.add(SkillFormLevelChangedEvent(levels.single)),
      ),
    );
  }
}
