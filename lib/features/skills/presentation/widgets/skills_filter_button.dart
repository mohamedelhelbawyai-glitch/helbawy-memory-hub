import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_list_query.dart';
import '../bloc/skills_list_cubit.dart';
import 'name_order_of.dart';
import 'skills_filter_sheet.dart';

/// Opens the filter and sort sheet and shows how many choices are on.
class SkillsFilterButton extends StatelessWidget {
  const SkillsFilterButton({
    super.key,
    required this.skills,
    required this.query,
  });

  /// Every visible skill, for the tags and the "Show N" count.
  final List<Skill> skills;
  final SkillListQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = query.activeCount;
    return OutlinedButton.icon(
      onPressed: () => _choose(context),
      icon: const AppIcon(AppAssetsIcons.listFilter),
      label: Text(
        count > 0 ? l10n.listFilterSortCount(count) : l10n.listFilterSort,
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final cubit = context.read<SkillsListCubit>();
    final chosen = await showSkillsFilterSheet(
      context,
      skills: skills,
      query: query,
      order: nameOrderOf(context),
    );
    if (chosen != null && context.mounted && !cubit.isClosed) {
      cubit.applyQuery(chosen);
    }
  }
}
