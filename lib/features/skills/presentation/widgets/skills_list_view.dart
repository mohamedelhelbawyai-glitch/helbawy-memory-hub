import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/skills_list_cubit.dart';
import 'add_skill_button.dart';
import 'name_order_of.dart';
import 'skill_group_list.dart';
import 'skills_filter_button.dart';
import 'skills_filter_chips.dart';
import 'skills_skeleton.dart';

/// The body of the Skills list for each of its states.
class SkillsListView extends StatelessWidget {
  const SkillsListView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onToggleFavorite,
  });

  final SkillsListState state;
  final VoidCallback onRetry;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      SkillsListInitialState() ||
      SkillsListLoadingState() => const SkillsSkeleton(),
      SkillsListErrorState() => StoredDataError(onRetry: onRetry),
      final SkillsListLoadedState loaded => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          const AddSkillButton(),
          if (loaded.isEmpty)
            const _NoSkills()
          else
            _FilteredSkills(state: loaded, onToggleFavorite: onToggleFavorite),
        ],
      ),
    };
  }
}

/// The filter button, the active choices, then the groups or "No matches".
class _FilteredSkills extends StatelessWidget {
  const _FilteredSkills({required this.state, required this.onToggleFavorite});

  final SkillsListLoadedState state;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final order = nameOrderOf(context);
    final query = state.query;
    final groups = state.groupsIn(order);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        SkillsFilterButton(skills: state.skills, query: query),
        if (query.activeCount > 0)
          SkillsFilterChips(
            query: query,
            tagOptions: state.tagOptionsIn(order),
          ),
        if (groups.isEmpty)
          const _NoMatches()
        else
          SkillGroupList(groups: groups, onToggleFavorite: onToggleFavorite),
      ],
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.searchX,
      title: l10n.listNoMatchesTitle,
      description: l10n.skillsNoMatchesBody,
      action: OutlinedButton(
        onPressed: context.read<SkillsListCubit>().clearAll,
        child: Text(l10n.listClearAll),
      ),
    );
  }
}

class _NoSkills extends StatelessWidget {
  const _NoSkills();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      command: r'$ ls skills/ → 0',
      title: l10n.skillsEmptyTitle,
      description: l10n.skillsEmptyBody,
    );
  }
}
