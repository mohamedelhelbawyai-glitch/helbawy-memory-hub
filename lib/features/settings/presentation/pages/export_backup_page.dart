import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/export_backup_bloc.dart';
import '../widgets/backup_error_view.dart';
import '../widgets/backup_password_fields.dart';
import '../widgets/backup_progress.dart';

/// Choose a password, create the file and offer it to the share sheet.
class ExportBackupPage extends StatelessWidget {
  const ExportBackupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ExportBackupBloc, ExportBackupState>(
      builder: (context, state) => PopScope(
        canPop: state is! ExportBackupCreatingState,
        child: AppPage(
          appBar: AppBar(title: Text(l10n.exportTitle)),
          sectionSpacing: AppSpacing.s16,
          children: [_body(context, state)],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ExportBackupState state) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ExportBackupBloc>();
    return switch (state) {
      final ExportBackupEditingState editing => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          BackupPasswordFields(
            problem: editing.shownProblem,
            onPasswordChanged: (text) =>
                bloc.add(ExportPasswordChangedEvent(text)),
            onConfirmationChanged: (text) =>
                bloc.add(ExportConfirmationChangedEvent(text)),
          ),
          FilledButton(
            onPressed: editing.canCreate
                ? () => bloc.add(const ExportCreateTappedEvent())
                : null,
            child: Text(l10n.exportCreate),
          ),
        ],
      ),
      ExportBackupCreatingState() => BackupProgress(l10n.exportCreating),
      ExportBackupSharedState() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text(l10n.exportDoneTitle, style: context.typography.title),
          Text(l10n.exportDoneBody, style: context.typography.body),
          FilledButton(onPressed: context.pop, child: Text(l10n.restoreDone)),
        ],
      ),
      final ExportBackupFailedState failed => BackupErrorView(
        failure: failed.message,
        fallback: l10n.exportFailed,
        onRetry: () => bloc.add(const ExportRetryEvent()),
        onClose: context.pop,
      ),
    };
  }
}
