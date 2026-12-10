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
import '../bloc/goal_form_bloc.dart';
import '../widgets/goal_form_view.dart';
import '../widgets/goal_questions.dart';
import '../widgets/goals_skeleton.dart';

/// A new or edited goal. Leaving with changes asks first; during a save there
/// is no leaving, since the save would still happen. Saving can first ask about
/// a past target date, and after a save at 100% whether the goal is done.
class GoalFormPage extends StatelessWidget {
  const GoalFormPage({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return BlocListener<GoalFormBloc, GoalFormState>(
      listenWhen: _hasNewPastDateQuestion,
      listener: _askAboutPastDate,
      child: BlocConsumer<GoalFormBloc, GoalFormState>(
        listenWhen: _hasNewOutcome,
        listener: _reportOutcome,
        // Keeps the form on screen under the questions and while leaving.
        buildWhen: (before, after) => _isShown(after),
        builder: (context, state) => switch (state) {
          final GoalFormEditingState editing => _editing(context, editing),
          GoalFormLoadingState() => const _EditProblem(child: GoalsSkeleton()),
          GoalFormNotFoundState() => const _EditProblem(
            child: ItemGone(backRoute: AppRoutes.goals),
          ),
          GoalFormLoadErrorState() => _EditProblem(
            child: StoredDataError(
              onRetry: () => context.read<GoalFormBloc>().add(
                const GoalFormStartedEvent(),
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _editing(BuildContext context, GoalFormEditingState state) {
    return PopScope(
      canPop: !state.isDirty && !state.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.isSaving) _confirmDiscard(context);
      },
      child: GoalFormView(state: state, today: clock()),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final isDiscarding = await showDiscardChangesDialog(context);
    if (isDiscarding && context.mounted) context.pop();
  }

  bool _hasNewPastDateQuestion(GoalFormState before, GoalFormState after) =>
      before is GoalFormEditingState &&
      after is GoalFormEditingState &&
      after.pastDateQuestionCount > before.pastDateQuestionCount;

  Future<void> _askAboutPastDate(
    BuildContext context,
    GoalFormState state,
  ) async {
    final bloc = context.read<GoalFormBloc>();
    final isConfirmed = await askToSavePastDate(context);
    if (isConfirmed && context.mounted && !bloc.isClosed) {
      bloc.add(const GoalFormSaveConfirmedEvent());
    }
  }

  bool _hasNewOutcome(GoalFormState before, GoalFormState after) =>
      switch ((before, after)) {
        (_, GoalFormSavedState()) ||
        (_, GoalFormDoneQuestionState()) ||
        (_, GoalFormClosedState()) => true,
        (
          GoalFormEditingState(:final saveFailureCount),
          GoalFormEditingState(saveFailureCount: final newCount),
        ) =>
          newCount > saveFailureCount,
        _ => false,
      };

  void _reportOutcome(BuildContext context, GoalFormState state) {
    switch (state) {
      case GoalFormDoneQuestionState():
        _askToMarkDone(context);
      case final GoalFormSavedState saved:
        _leave(context, saved);
      // The out-of-storage cause has its own banner on the form.
      case GoalFormEditingState(saveFailure: FailureKind.saveFailed):
        _showCouldNotSave(context);
      case GoalFormClosedState(:final goalId?):
        context.go(AppRoutes.goal(goalId));
      case _:
        break;
    }
  }

  Future<void> _askToMarkDone(BuildContext context) async {
    final bloc = context.read<GoalFormBloc>();
    final isDone = await askToMarkDone(context);
    if (!context.mounted || bloc.isClosed) return;
    bloc.add(
      isDone
          ? const GoalFormMarkDoneAcceptedEvent()
          : const GoalFormMarkDoneDeclinedEvent(),
    );
  }

  void _leave(BuildContext context, GoalFormSavedState saved) {
    final messenger = ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(savedSnackBar(context));
    if (saved.markDoneFailed) messenger.showSnackBar(_couldNotSave(context));
    context.go(
      saved.isNew
          ? AppRoutes.goalsShowing(saved.status, goalId: saved.goalId)
          : AppRoutes.goal(saved.goalId),
    );
  }

  void _showCouldNotSave(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(_couldNotSave(context));
  }

  SnackBar _couldNotSave(BuildContext context) =>
      SnackBar(content: Text(AppLocalizations.of(context).couldNotSave));

  /// The form stays on screen under the questions and while leaving.
  bool _isShown(GoalFormState state) => switch (state) {
    GoalFormEditingState() ||
    GoalFormLoadingState() ||
    GoalFormNotFoundState() ||
    GoalFormLoadErrorState() => true,
    _ => false,
  };
}

/// The edit screen while there is nothing to edit.
class _EditProblem extends StatelessWidget {
  const _EditProblem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(title: Text(AppLocalizations.of(context).goalsEditTitle)),
    children: [child],
  );
}
