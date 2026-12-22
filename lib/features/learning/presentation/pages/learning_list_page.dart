import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/learning_list_cubit.dart';
import '../widgets/learning_list_view.dart';
import '../widgets/learning_tab_request_listener.dart';

class LearningListPage extends StatelessWidget {
  const LearningListPage({super.key, this.createdTopicId});

  /// The newly created topic id passed by the route so `To learn` is selected.
  final int? createdTopicId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LearningListCubit>();
    return BlocListener<LearningListCubit, LearningListState>(
      listenWhen: _hasNewFailure,
      listener: _reportFailure,
      child: AppPage(
        appBar: AppBar(title: Text(l10n.learningTitle)),
        sectionSpacing: AppSpacing.s16,
        children: [
          CommandHeader(
            command: 'ls learning/',
            title: l10n.learningTitle,
            subtitle: l10n.learningTagline,
          ),
          LearningTabRequestListener(
            createdTopicId: createdTopicId,
            child: BlocBuilder<LearningListCubit, LearningListState>(
              builder: (context, state) => LearningListView(
                state: state,
                onRetry: cubit.load,
                onSelectStage: cubit.selectStage,
                onToggleFavorite: cubit.toggleFavorite,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasNewFailure(LearningListState before, LearningListState after) =>
      before is LearningListLoadedState &&
      after is LearningListLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, LearningListState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }
}
