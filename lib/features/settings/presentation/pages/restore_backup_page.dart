import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/backup/domain/entities/restore_mode.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/restore_backup_bloc.dart';
import '../widgets/backup_error_view.dart';
import '../widgets/backup_progress.dart';
import '../widgets/replace_confirm_dialog.dart';
import '../widgets/restore_mode_step.dart';
import '../widgets/restore_password_step.dart';
import '../widgets/restore_summary.dart';

/// Pick a backup file, enter its password, choose how to restore, see what
/// was restored. While something runs the page cannot be left.
class RestoreBackupPage extends StatelessWidget {
  const RestoreBackupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<RestoreBackupBloc, RestoreBackupState>(
      listenWhen: (before, after) =>
          after is RestoreBackupConfirmingReplaceState &&
          before is! RestoreBackupConfirmingReplaceState,
      listener: _askBeforeReplacing,
      builder: (context, state) => PopScope(
        canPop: !state.isBusy,
        child: AppPage(
          appBar: AppBar(
            title: Text(l10n.restoreTitle),
            automaticallyImplyLeading: !state.isBusy,
          ),
          sectionSpacing: AppSpacing.s16,
          children: [_body(context, state)],
        ),
      ),
    );
  }

  Future<void> _askBeforeReplacing(
    BuildContext context,
    RestoreBackupState state,
  ) async {
    final bloc = context.read<RestoreBackupBloc>();
    final isConfirmed = await confirmReplace(context);
    bloc.add(
      isConfirmed
          ? const RestoreReplaceConfirmedEvent()
          : const RestoreReplaceDeclinedEvent(),
    );
  }

  Widget _body(BuildContext context, RestoreBackupState state) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<RestoreBackupBloc>();
    return switch (state) {
      RestoreBackupIdleState() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text(l10n.restoreIntro, style: context.typography.body),
          FilledButton(
            onPressed: () => bloc.add(const RestorePickTappedEvent()),
            child: Text(l10n.restorePick),
          ),
        ],
      ),
      final RestoreBackupAskingPasswordState asking => RestorePasswordStep(
        // A fresh field for each file, so an old password is never kept.
        key: ValueKey(asking.path),
        hasWrongPassword: asking.error != null,
        onSubmitted: (password) =>
            bloc.add(RestorePasswordSubmittedEvent(password)),
      ),
      RestoreBackupOpeningState() => BackupProgress(l10n.restoreOpening),
      RestoreBackupChoosingModeState(:final session) ||
      RestoreBackupConfirmingReplaceState(:final session) => RestoreModeStep(
        session: session,
        onChosen: (RestoreMode mode) => bloc.add(RestoreModeChosenEvent(mode)),
      ),
      RestoreBackupRestoringState() => BackupProgress(l10n.restoreWorking),
      RestoreBackupDoneState(:final summary) => RestoreSummary(
        summary: summary,
        onDone: context.pop,
      ),
      final RestoreBackupFailedState failed => BackupErrorView(
        failure: failed.message,
        fallback: l10n.restoreFailed,
        onRetry: () => bloc.add(const RestoreRetryEvent()),
        onClose: context.pop,
      ),
    };
  }
}
