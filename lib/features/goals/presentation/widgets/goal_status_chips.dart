import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_status_label.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/goal_form_bloc.dart';

/// The four statuses as exclusive chips; the one picked wins over the slider.
class GoalStatusChips extends StatelessWidget {
  const GoalStatusChips({super.key, required this.selected});
  final GoalStatus selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GoalFormBloc>();
    return FormFieldLabel(
      label: l10n.fieldStatus,
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: [
          for (final status in GoalStatus.values)
            ChoiceChip(
              label: Text(goalStatusLabel(l10n, status)),
              selected: status == selected,
              onSelected: (_) => bloc.add(GoalFormStatusChangedEvent(status)),
            ),
        ],
      ),
    );
  }
}
