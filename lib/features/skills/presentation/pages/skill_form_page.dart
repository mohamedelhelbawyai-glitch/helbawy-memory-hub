import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/discard_changes_dialog.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/saved_snack_bar.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../bloc/skill_form_bloc.dart';
import '../widgets/skill_duplicate_dialog.dart';
import '../widgets/skill_form_view.dart';
import '../widgets/skills_skeleton.dart';

/// How [SkillFormPage] leaves after a skill is saved.
enum SkillFormCompletion { navigate, returnId }

/// A new or edited skill. Leaving with changes asks first; during a save there
/// is no leaving, since the save would still happen. A name already used asks
/// whether to save anyway or open the existing skill.
class SkillFormPage extends StatelessWidget {
  const SkillFormPage({
    super.key,
    required this.clock,
    this.onSaved = SkillFormCompletion.navigate,
  });

  final Clock clock;
  final SkillFormCompletion onSaved;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SkillFormBloc, SkillFormState>(
      listenWhen: _hasNewDuplicateQuestion,
      listener: _askAboutDuplicate,
      child: BlocConsumer<SkillFormBloc, SkillFormState>(
        listenWhen: _hasNewOutcome,
        listener: _reportOutcome,
        // Keeps the form on screen while leaving.
        buildWhen: (before, after) => _isShown(after),
        builder: (context, state) => switch (state) {
          final SkillFormEditingState editing => _editing(context, editing),
          SkillFormLoadingState() => const _EditProblem(
            child: SkillsSkeleton(),
          ),
          SkillFormNotFoundState() => const _EditProblem(
            child: ItemGone(backRoute: AppRoutes.skills),
          ),
          SkillFormLoadErrorState() => _EditProblem(
            child: StoredDataError(
              onRetry: () => context.read<SkillFormBloc>().add(
                const SkillFormStartedEvent(),
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _editing(BuildContext context, SkillFormEditingState state) {
    return PopScope(
      canPop: !state.isDirty && !state.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.isSaving) _confirmDiscard(context);
      },
      child: TodayBuilder(
        clock: clock,
        builder: (context, today) => SkillFormView(state: state, today: today),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final isDiscarding = await showDiscardChangesDialog(context);
    if (isDiscarding && context.mounted) context.pop();
  }

  bool _hasNewDuplicateQuestion(SkillFormState before, SkillFormState after) =>
      before is SkillFormEditingState &&
      after is SkillFormEditingState &&
      after.duplicateQuestionCount > before.duplicateQuestionCount;

  Future<void> _askAboutDuplicate(
    BuildContext context,
    SkillFormState state,
  ) async {
    if (state is! SkillFormEditingState) return;
    final existingId = state.duplicateSkillId;
    final bloc = context.read<SkillFormBloc>();
    final choice = await askAboutDuplicate(context, state.draft.name.trim());
    if (!context.mounted || bloc.isClosed) return;
    switch (choice) {
      case SkillDuplicateChoice.saveAnyway:
        bloc.add(const SkillFormSaveConfirmedEvent());
      case SkillDuplicateChoice.openExisting when existingId != null:
        await _openExisting(context, existingId, isDirty: state.isDirty);
      case _:
        break;
    }
  }

  /// Closes the form to where it was opened, then opens the existing skill on
  /// top, so Back returns there.
  Future<void> _openExisting(
    BuildContext context,
    int existingId, {
    required bool isDirty,
  }) async {
    if (isDirty) {
      final isDiscarding = await showDiscardChangesDialog(context);
      if (!isDiscarding || !context.mounted) return;
    }
    final router = GoRouter.of(context);
    context.pop();
    router.push(AppRoutes.skill(existingId));
  }

  bool _hasNewOutcome(SkillFormState before, SkillFormState after) =>
      switch ((before, after)) {
        (_, SkillFormSavedState()) || (_, SkillFormClosedState()) => true,
        (
          SkillFormEditingState(:final saveFailureCount),
          SkillFormEditingState(saveFailureCount: final newCount),
        ) =>
          newCount > saveFailureCount,
        _ => false,
      };

  void _reportOutcome(BuildContext context, SkillFormState state) {
    switch (state) {
      case final SkillFormSavedState saved:
        _leave(context, saved);
      // The out-of-storage cause has its own banner on the form.
      case SkillFormEditingState(saveFailure: FailureKind.saveFailed):
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
          );
      case SkillFormClosedState(:final skillId):
        context.go(AppRoutes.skill(skillId));
      case _:
        break;
    }
  }

  void _leave(BuildContext context, SkillFormSavedState saved) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(savedSnackBar(context));
    switch (onSaved) {
      case SkillFormCompletion.navigate:
        context.go(
          saved.isNew ? AppRoutes.skills : AppRoutes.skill(saved.skillId),
        );
      case SkillFormCompletion.returnId:
        context.pop(saved.skillId);
    }
  }

  /// The form stays on screen while leaving.
  bool _isShown(SkillFormState state) => switch (state) {
    SkillFormEditingState() ||
    SkillFormLoadingState() ||
    SkillFormNotFoundState() ||
    SkillFormLoadErrorState() => true,
    _ => false,
  };
}

/// The edit screen while there is nothing to edit.
class _EditProblem extends StatelessWidget {
  const _EditProblem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(title: Text(AppLocalizations.of(context).skillsEditTitle)),
    children: [child],
  );
}
