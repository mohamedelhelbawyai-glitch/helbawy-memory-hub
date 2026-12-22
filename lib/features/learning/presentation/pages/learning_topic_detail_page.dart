import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/skill_lookup/domain/entities/skill_prefill.dart';
import '../../../../shared/widgets/discard_changes_dialog.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/saved_snack_bar.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/learning_topic_detail_cubit.dart';
import '../widgets/learning_add_as_skill_dialog.dart';
import '../widgets/learning_delete_dialog.dart';
import '../widgets/learning_skeleton.dart';
import '../widgets/learning_topic_detail_actions.dart';
import '../widgets/learning_topic_detail_view.dart';
import '../widgets/skill_prompt_request_listener.dart';

/// One learning topic: immediate stage changes, learning notes with discard
/// guard, external links, star, edit, and turning a learned topic into a skill.
class LearningTopicDetailPage extends StatefulWidget {
  const LearningTopicDetailPage({super.key, this.offerSkillToken});

  /// Non-null when Edit transitioned this topic to `Learned` while unlinked.
  final int? offerSkillToken;

  @override
  State<LearningTopicDetailPage> createState() =>
      _LearningTopicDetailPageState();
}

class _LearningTopicDetailPageState extends State<LearningTopicDetailPage> {
  bool _isStartingAddAsSkill = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LearningTopicDetailCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<LearningTopicDetailCubit, LearningTopicDetailState>(
          listenWhen: _hasNewActionFailure,
          listener: (context, _) =>
              _showSnackBar(context, AppLocalizations.of(context).couldNotSave),
        ),
        BlocListener<LearningTopicDetailCubit, LearningTopicDetailState>(
          listenWhen: _hasNewLinkFailure,
          listener: (context, _) =>
              _showSnackBar(context, AppLocalizations.of(context).linkFailed),
        ),
        BlocListener<LearningTopicDetailCubit, LearningTopicDetailState>(
          listenWhen: _hasNewNotesSave,
          listener: (context, _) => _showSavedSnackBar(context),
        ),
        BlocListener<LearningTopicDetailCubit, LearningTopicDetailState>(
          listenWhen: _hasNewAddSkillPrompt,
          listener: (context, _) => _offerAddAsSkill(context),
        ),
      ],
      child: SkillPromptRequestListener(
        offerSkillToken: widget.offerSkillToken,
        onPrompt: () => _offerAddAsSkill(context),
        child: BlocBuilder<LearningTopicDetailCubit, LearningTopicDetailState>(
          builder: (context, state) {
            final hasUnsaved =
                state is LearningTopicDetailLoadedState &&
                state.hasUnsavedNotes;
            final isSavingNotes =
                state is LearningTopicDetailLoadedState && state.isSavingNotes;
            return PopScope(
              canPop: !hasUnsaved && !isSavingNotes,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && !isSavingNotes) _confirmDiscard(context);
              },
              child: AppPage(
                appBar: AppBar(
                  title: Text(l10n.learningTitle),
                  actions: [
                    LearningTopicDetailActions(
                      onEdit: (id) => _edit(context, id),
                      onDelete: (id) => _delete(context, id),
                    ),
                  ],
                ),
                children: [
                  switch (state) {
                    LearningTopicDetailInitialState() ||
                    LearningTopicDetailLoadingState() =>
                      const LearningSkeleton(),
                    LearningTopicDetailNotFoundState() => const ItemGone(
                      backRoute: AppRoutes.learning,
                    ),
                    LearningTopicDetailErrorState() => StoredDataError(
                      onRetry: cubit.load,
                    ),
                    final LearningTopicDetailLoadedState loaded =>
                      LearningTopicDetailView(
                        state: loaded,
                        onStageSelected: cubit.changeStage,
                        onNotesChanged: cubit.updateNotesDraft,
                        onSaveNotes: cubit.saveNotes,
                        onOpenLink: cubit.openLink,
                        onAddAsSkill: () => _startAddAsSkill(context),
                      ),
                  },
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final isDiscarding = await showDiscardChangesDialog(context);
    if (isDiscarding && context.mounted) context.pop();
  }

  Future<void> _edit(BuildContext context, int id) async {
    final cubit = context.read<LearningTopicDetailCubit>();
    final current = cubit.state;
    if (current is LearningTopicDetailLoadedState && current.hasUnsavedNotes) {
      final isDiscarding = await showDiscardChangesDialog(context);
      if (!isDiscarding || !context.mounted || cubit.isClosed) return;
      cubit.discardNotesDraft();
    }
    if (context.mounted) context.go(AppRoutes.learningTopicEdit(id));
  }

  Future<void> _delete(BuildContext context, int id) async {
    final isDeleted = await deleteLearningTopicAfterConfirming(context, id);
    if (isDeleted && context.mounted) context.go(AppRoutes.learning);
  }

  Future<void> _offerAddAsSkill(BuildContext context) async {
    if (_isStartingAddAsSkill) return;
    final cubit = context.read<LearningTopicDetailCubit>();
    final current = cubit.state;
    if (current is! LearningTopicDetailLoadedState ||
        !current.detail.canAddAsSkill) {
      return;
    }
    final shouldAdd = await askToAddAsSkill(
      context,
      current.detail.topic.title,
    );
    if (shouldAdd && context.mounted && !cubit.isClosed) {
      await _startAddAsSkill(context);
    }
  }

  Future<void> _startAddAsSkill(BuildContext context) async {
    if (_isStartingAddAsSkill) return;
    final cubit = context.read<LearningTopicDetailCubit>();
    final current = cubit.state;
    if (current is! LearningTopicDetailLoadedState || current.isLinkingSkill) {
      return;
    }
    _isStartingAddAsSkill = true;
    try {
      if (current.hasUnsavedNotes) {
        final isDiscarding = await showDiscardChangesDialog(context);
        if (!isDiscarding || !context.mounted || cubit.isClosed) return;
        cubit.discardNotesDraft();
      }
      final latest = cubit.state;
      if (latest is! LearningTopicDetailLoadedState) return;
      final topic = latest.detail.topic;
      final createdSkillId = await context.push<int>(
        AppRoutes.skillNew,
        extra: SkillPrefill(name: topic.title, notes: topic.savedNotesForSkill),
      );
      if (createdSkillId != null && context.mounted && !cubit.isClosed) {
        await cubit.linkSkill(createdSkillId);
      }
    } finally {
      _isStartingAddAsSkill = false;
    }
  }

  bool _hasNewActionFailure(
    LearningTopicDetailState before,
    LearningTopicDetailState after,
  ) =>
      before is LearningTopicDetailLoadedState &&
      after is LearningTopicDetailLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  bool _hasNewLinkFailure(
    LearningTopicDetailState before,
    LearningTopicDetailState after,
  ) =>
      before is LearningTopicDetailLoadedState &&
      after is LearningTopicDetailLoadedState &&
      after.linkFailureCount > before.linkFailureCount;

  bool _hasNewNotesSave(
    LearningTopicDetailState before,
    LearningTopicDetailState after,
  ) =>
      before is LearningTopicDetailLoadedState &&
      after is LearningTopicDetailLoadedState &&
      after.notesSavedCount > before.notesSavedCount;

  bool _hasNewAddSkillPrompt(
    LearningTopicDetailState before,
    LearningTopicDetailState after,
  ) =>
      before is LearningTopicDetailLoadedState &&
      after is LearningTopicDetailLoadedState &&
      after.addSkillPromptCount > before.addSkillPromptCount;

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSavedSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(savedSnackBar(context));
  }
}
