import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/skills_list_cubit.dart';
import '../widgets/skills_list_view.dart';

class SkillsListPage extends StatelessWidget {
  const SkillsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SkillsListCubit>();
    return BlocListener<SkillsListCubit, SkillsListState>(
      listenWhen: _hasNewFailure,
      listener: _reportFailure,
      child: AppPage(
        appBar: AppBar(title: Text(l10n.skillsTitle)),
        sectionSpacing: AppSpacing.s16,
        children: [
          CommandHeader(
            command: 'ls skills/',
            title: l10n.skillsTitle,
            subtitle: l10n.skillsTagline,
          ),
          BlocBuilder<SkillsListCubit, SkillsListState>(
            builder: (context, state) => SkillsListView(
              state: state,
              onRetry: cubit.load,
              onToggleFavorite: cubit.toggleFavorite,
            ),
          ),
        ],
      ),
    );
  }

  bool _hasNewFailure(SkillsListState before, SkillsListState after) =>
      before is SkillsListLoadedState &&
      after is SkillsListLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, SkillsListState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }
}
