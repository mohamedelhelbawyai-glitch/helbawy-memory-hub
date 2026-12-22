import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/skill_detail_cubit.dart';
import '../widgets/skill_delete_dialog.dart';
import '../widgets/skill_detail_actions.dart';
import '../widgets/skill_detail_view.dart';
import '../widgets/skills_skeleton.dart';

/// One skill. A failed change says so; a deleted skill leaves for the list.
class SkillDetailPage extends StatelessWidget {
  const SkillDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(
        title: Text(l10n.skillsTitle),
        actions: [
          SkillDetailActions(
            onEdit: (id) => context.go(AppRoutes.skillEdit(id)),
            onDelete: (id) => _delete(context, id),
          ),
        ],
      ),
      children: [
        BlocConsumer<SkillDetailCubit, SkillDetailState>(
          listenWhen: _hasNewFailure,
          listener: _reportFailure,
          builder: (context, state) => switch (state) {
            SkillDetailInitialState() ||
            SkillDetailLoadingState() => const SkillsSkeleton(),
            SkillDetailNotFoundState() => const ItemGone(
              backRoute: AppRoutes.skills,
            ),
            SkillDetailErrorState() => StoredDataError(
              onRetry: context.read<SkillDetailCubit>().load,
            ),
            SkillDetailLoadedState(:final detail) => SkillDetailView(
              detail: detail,
            ),
          },
        ),
      ],
    );
  }

  bool _hasNewFailure(SkillDetailState before, SkillDetailState after) =>
      before is SkillDetailLoadedState &&
      after is SkillDetailLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  Future<void> _delete(BuildContext context, int id) async {
    final isDeleted = await deleteSkillAfterConfirming(context, id);
    if (isDeleted && context.mounted) context.go(AppRoutes.skills);
  }

  void _reportFailure(BuildContext context, SkillDetailState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }
}
