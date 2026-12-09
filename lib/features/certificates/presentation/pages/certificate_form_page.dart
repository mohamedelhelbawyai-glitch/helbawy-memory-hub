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
import '../bloc/certificate_form_bloc.dart';
import '../widgets/certificate_form_view.dart';
import '../widgets/certificates_skeleton.dart';

/// A new or edited certificate. Leaving with changes asks first; during a save
/// there is no leaving, since the save would still happen.
///
/// iOS has no back swipe here: the router gives these pages no transition. Were
/// one added, the framework would keep it off while the pop can be refused.
class CertificateFormPage extends StatelessWidget {
  const CertificateFormPage({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CertificateFormBloc, CertificateFormState>(
      listenWhen: _hasNewOutcome,
      listener: _reportOutcome,
      // Once saved, the form stays as it was until it is gone.
      buildWhen: (before, after) => after is! CertificateFormSavedState,
      builder: (context, state) => switch (state) {
        CertificateFormEditingState() => _editing(context, state),
        CertificateFormLoadingState() => const _EditProblem(
          child: CertificatesSkeleton(),
        ),
        CertificateFormNotFoundState() => const _EditProblem(
          child: ItemGone(backRoute: AppRoutes.certificates),
        ),
        CertificateFormLoadErrorState() => _EditProblem(
          child: StoredDataError(
            onRetry: () => context.read<CertificateFormBloc>().add(
              const CertificateFormStartedEvent(),
            ),
          ),
        ),
        CertificateFormSavedState() => const SizedBox.shrink(),
      },
    );
  }

  Widget _editing(BuildContext context, CertificateFormEditingState state) {
    return PopScope(
      canPop: !state.isDirty && !state.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !state.isSaving) _confirmDiscard(context);
      },
      child: CertificateFormView(
        state: state,
        today: clock(),
        certificateId: context.read<CertificateFormBloc>().certificateId,
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final isDiscarding = await showDiscardChangesDialog(context);
    if (isDiscarding && context.mounted) context.pop();
  }

  bool _hasNewOutcome(
    CertificateFormState before,
    CertificateFormState after,
  ) => switch ((before, after)) {
    (_, CertificateFormSavedState()) => true,
    (
      CertificateFormEditingState(:final saveFailureCount),
      CertificateFormEditingState(saveFailureCount: final newCount),
    ) =>
      newCount > saveFailureCount,
    _ => false,
  };

  void _reportOutcome(BuildContext context, CertificateFormState state) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (state) {
      case CertificateFormSavedState():
        messenger
          ..clearSnackBars()
          ..showSnackBar(savedSnackBar(context));
        final id = context.read<CertificateFormBloc>().certificateId;
        context.go(
          id == null ? AppRoutes.certificates : AppRoutes.certificate(id),
        );
      // The out-of-storage cause has its own banner on the form.
      case CertificateFormEditingState(saveFailure: FailureKind.saveFailed):
        messenger
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.couldNotSave)));
      case _:
        break;
    }
  }
}

/// The edit screen while there is nothing to edit.
class _EditProblem extends StatelessWidget {
  const _EditProblem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(title: Text(AppLocalizations.of(context).certEditTitle)),
    children: [child],
  );
}
