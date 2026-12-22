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
import '../bloc/learning_topic_form_bloc.dart';
import '../widgets/learning_skeleton.dart';
import '../widgets/learning_topic_form_view.dart';

/// A new or edited learning topic. Leaving with unsaved changes asks first;
/// during a save there is no leaving, since the save would still finish.
class LearningTopicFormPage extends StatelessWidget {
  const LearningTopicFormPage({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LearningTopicFormBloc, LearningTopicFormState>(
      listenWhen: _hasNewOutcome,
      listener: _reportOutcome,
      // Keeps the form on screen while leaving.
      buildWhen: (before, after) => _isShown(after),
      builder: (context, state) => switch (state) {
        final LearningTopicFormEditingState editing => _editing(
          context,
          editing,
        ),
        LearningTopicFormLoadingState() => const _EditProblem(
          child: LearningSkeleton(),
        ),
        LearningTopicFormNotFoundState() => const _EditProblem(
          child: ItemGone(backRoute: AppRoutes.learning),
        ),
        LearningTopicFormLoadErrorState() => _EditProblem(
          child: StoredDataError(
            onRetry: () => context.read<LearningTopicFormBloc>().add(
              const LearningTopicFormStartedEvent(),
            ),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }

  Widget _editing(BuildContext context, LearningTopicFormEditingState state) {
    return PopScope(
      canPop: !state.isDirty && !state.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.isSaving) _confirmDiscard(context);
      },
      child: TodayBuilder(
        clock: clock,
        builder: (context, today) =>
            LearningTopicFormView(state: state, today: today),
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final isDiscarding = await showDiscardChangesDialog(context);
    if (isDiscarding && context.mounted) context.pop();
  }

  bool _hasNewOutcome(
    LearningTopicFormState before,
    LearningTopicFormState after,
  ) => switch ((before, after)) {
    (_, LearningTopicFormSavedState()) ||
    (_, LearningTopicFormClosedState()) => true,
    (
      LearningTopicFormEditingState(:final saveFailureCount),
      LearningTopicFormEditingState(saveFailureCount: final newCount),
    ) =>
      newCount > saveFailureCount,
    _ => false,
  };

  void _reportOutcome(BuildContext context, LearningTopicFormState state) {
    switch (state) {
      case final LearningTopicFormSavedState saved:
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(savedSnackBar(context));
        context.go(
          saved.isNew
              ? AppRoutes.learningCreated(saved.topicId)
              : AppRoutes.learningTopic(
                  saved.topicId,
                  offerSkillToken: saved.offerSkillToken,
                ),
        );
      case LearningTopicFormEditingState(saveFailure: FailureKind.saveFailed):
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
          );
      case LearningTopicFormClosedState(:final topicId):
        context.go(AppRoutes.learningTopic(topicId));
      case _:
        break;
    }
  }

  bool _isShown(LearningTopicFormState state) => switch (state) {
    LearningTopicFormEditingState() ||
    LearningTopicFormLoadingState() ||
    LearningTopicFormNotFoundState() ||
    LearningTopicFormLoadErrorState() => true,
    _ => false,
  };
}

class _EditProblem extends StatelessWidget {
  const _EditProblem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(title: Text(AppLocalizations.of(context).learningEditTitle)),
    children: [child],
  );
}
