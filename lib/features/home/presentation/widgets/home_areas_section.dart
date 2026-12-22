import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/home_certificates_cubit.dart';
import '../bloc/home_goals_cubit.dart';
import '../bloc/home_goals_in_progress_cubit.dart';
import '../bloc/home_learning_cubit.dart';
import '../bloc/home_notes_cubit.dart';
import '../bloc/home_skills_cubit.dart';
import 'home_certificates_row.dart';
import 'home_goals_row.dart';
import 'home_learning_row.dart';
import 'home_notes_row.dart';
import 'home_skills_row.dart';

/// What Home shows of the owner's areas, from all five counts together.
/// Its retry also reads the goals in progress again after the same error.
class HomeAreasSection extends StatelessWidget {
  const HomeAreasSection({super.key});

  @override
  Widget build(BuildContext context) {
    final certificates = context.watch<HomeCertificatesCubit>().state;
    final notes = context.watch<HomeNotesCubit>().state;
    final skills = context.watch<HomeSkillsCubit>().state;
    final goals = context.watch<HomeGoalsCubit>().state;
    final learning = context.watch<HomeLearningCubit>().state;
    if (certificates is HomeCertificatesErrorState ||
        notes is HomeNotesErrorState ||
        skills is HomeSkillsErrorState ||
        goals is HomeGoalsErrorState ||
        learning is HomeLearningErrorState) {
      return StoredDataError(onRetry: () => _retryAll(context));
    }
    if (_isReading(certificates, notes, skills, goals, learning)) {
      return const _AreaPlaceholders();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s24,
      children: [
        if (certificates is HomeCertificatesEmptyState &&
            notes is HomeNotesEmptyState &&
            skills is HomeSkillsEmptyState &&
            goals is HomeGoalsEmptyState &&
            learning is HomeLearningEmptyState)
          const _NothingYetBanner(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            HomeCertificatesRow(count: _certificateCount(certificates)),
            HomeNotesRow(count: _noteCount(notes)),
            HomeSkillsRow(count: _skillCount(skills)),
            HomeGoalsRow(count: _goalCount(goals)),
            HomeLearningRow(count: _learningCount(learning)),
          ],
        ),
      ],
    );
  }

  bool _isReading(
    HomeCertificatesState certificates,
    HomeNotesState notes,
    HomeSkillsState skills,
    HomeGoalsState goals,
    HomeLearningState learning,
  ) =>
      certificates is HomeCertificatesInitialState ||
      certificates is HomeCertificatesLoadingState ||
      notes is HomeNotesInitialState ||
      notes is HomeNotesLoadingState ||
      skills is HomeSkillsInitialState ||
      skills is HomeSkillsLoadingState ||
      goals is HomeGoalsInitialState ||
      goals is HomeGoalsLoadingState ||
      learning is HomeLearningInitialState ||
      learning is HomeLearningLoadingState;

  int _certificateCount(HomeCertificatesState state) =>
      state is HomeCertificatesLoadedState ? state.count : 0;

  int _noteCount(HomeNotesState state) =>
      state is HomeNotesLoadedState ? state.count : 0;

  int _skillCount(HomeSkillsState state) =>
      state is HomeSkillsLoadedState ? state.count : 0;

  int _goalCount(HomeGoalsState state) =>
      state is HomeGoalsLoadedState ? state.count : 0;

  int _learningCount(HomeLearningState state) =>
      state is HomeLearningLoadedState ? state.count : 0;

  void _retryAll(BuildContext context) {
    context.read<HomeCertificatesCubit>().load();
    context.read<HomeNotesCubit>().load();
    context.read<HomeSkillsCubit>().load();
    context.read<HomeGoalsCubit>().load();
    context.read<HomeLearningCubit>().load();
    // The same read error keeps Goals in progress hidden until it reads again.
    final inProgress = context.read<HomeGoalsInProgressCubit>();
    if (inProgress.state is HomeGoalsInProgressErrorState) inProgress.load();
  }
}

class _AreaPlaceholders extends StatelessWidget {
  const _AreaPlaceholders();

  /// One per area row.
  static const _rows = 5;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          for (var row = 0; row < _rows; row++)
            const ShimmerContainer(
              height: AppSizes.listRowMinHeight,
              width: double.infinity,
              borderRadius: AppRadius.medium,
            ),
        ],
      ),
    );
  }
}

class _NothingYetBanner extends StatelessWidget {
  const _NothingYetBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      command: r'$ ls ~/memory → 0',
      title: l10n.homeEmptyTitle,
      description: l10n.homeEmptyBody,
    );
  }
}
