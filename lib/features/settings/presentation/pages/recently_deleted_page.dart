import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/recently_deleted_cubit.dart';
import '../widgets/purge_dialog.dart';
import '../widgets/recently_deleted_view.dart';

/// Settings > Recently Deleted: restore an entry or erase it for good.
class RecentlyDeletedPage extends StatelessWidget {
  const RecentlyDeletedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<RecentlyDeletedCubit>();
    return BlocListener<RecentlyDeletedCubit, RecentlyDeletedState>(
      listenWhen: _hasNewOutcome,
      listener: _reportOutcome,
      child: AppPage(
        appBar: AppBar(title: Text(l10n.recentlyDeletedTitle)),
        sectionSpacing: AppSpacing.s16,
        children: [
          CommandHeader(
            command: 'ls trash/',
            title: l10n.recentlyDeletedTitle,
            subtitle: l10n.recentlyDeletedDescription,
          ),
          BlocBuilder<RecentlyDeletedCubit, RecentlyDeletedState>(
            builder: (context, state) => RecentlyDeletedView(
              state: state,
              onRetry: cubit.load,
              onRestore: cubit.restore,
              onDeletePermanently: (ref) async {
                if (await confirmPurge(context)) {
                  await cubit.deletePermanently(ref);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _hasNewOutcome(
    RecentlyDeletedState before,
    RecentlyDeletedState after,
  ) =>
      after is RecentlyDeletedLoadedState &&
      after.outcome != RecentlyDeletedOutcome.none &&
      (before is! RecentlyDeletedLoadedState ||
          after.outcomeCount > before.outcomeCount);

  void _reportOutcome(BuildContext context, RecentlyDeletedState state) {
    final l10n = AppLocalizations.of(context);
    final outcome = (state as RecentlyDeletedLoadedState).outcome;
    final (title, body) = switch (outcome) {
      RecentlyDeletedOutcome.restored => (
        l10n.restoredToastTitle,
        l10n.restoredToastBody,
      ),
      RecentlyDeletedOutcome.purged => (
        l10n.purgedToastTitle,
        l10n.purgedToastBody,
      ),
      _ => (null, null),
    };
    if (title == null || body == null) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title), Text(body)],
          ),
        ),
      );
  }
}
