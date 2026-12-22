import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/list_query/presentation/widgets/active_filter_chips.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_button.dart';
import '../../../../shared/list_query/presentation/widgets/list_no_matches.dart';
import '../../../../shared/list_query/presentation/widgets/list_search_field.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../shared/widgets/swipe_to_delete.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/certificates_list_cubit.dart';
import 'add_certificate_button.dart';
import 'certificate_delete_dialog.dart';
import 'certificate_filter_sort_config.dart';
import 'certificate_row.dart';
import 'certificates_skeleton.dart';

/// The body of the list for each of its states.
class CertificatesListView extends StatelessWidget {
  const CertificatesListView({
    super.key,
    required this.state,
    required this.clock,
    required this.onRetry,
  });

  final CertificatesListState state;
  final Clock clock;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      CertificatesListInitialState() ||
      CertificatesListLoadingState() => const CertificatesSkeleton(),
      CertificatesListEmptyState() => const _Empty(),
      final CertificatesListLoadedState loaded => TodayBuilder(
        clock: clock,
        builder: (context, today) => _loaded(context, loaded, today),
      ),
      CertificatesListErrorState() => StoredDataError(onRetry: onRetry),
    };
  }
}

Widget _loaded(
  BuildContext context,
  CertificatesListLoadedState loaded,
  DateTime today,
) {
  final cubit = context.read<CertificatesListCubit>();
  final config = certificateFilterSortConfig(AppLocalizations.of(context));
  final query = loaded.query;
  final shown = query.select(loaded.certificates, today: today);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s8,
    children: [
      const AddCertificateButton(),
      ListSearchField(text: query.search, onChanged: cubit.search),
      FilterSortButton(
        config: config,
        filters: query.filters,
        tags: loaded.allTags,
        countFor: (filters) => query
            .copyWith(filters: filters)
            .select(loaded.certificates, today: today)
            .length,
        onApplied: cubit.applyFilters,
      ),
      if (query.activeFilterCount > 0)
        ActiveFilterChips(
          config: config,
          filters: query.filters,
          onChanged: cubit.applyFilters,
          onClearAll: cubit.clearFilters,
        ),
      if (shown.isEmpty)
        ListNoMatches(onClearAll: cubit.clearAll)
      else
        for (final certificate in shown)
          SwipeToDelete(
            key: ValueKey(certificate.id),
            onDelete: () => deleteAfterConfirming(context, certificate.id),
            child: CertificateRow(
              certificate: certificate,
              today: today,
              onTap: () => context.go(AppRoutes.certificate(certificate.id)),
            ),
          ),
    ],
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        const AddCertificateButton(),
        AppEmptyState(
          iconPath: AppAssetsIcons.award,
          command: r'$ ls certificates/ → 0',
          title: l10n.certEmptyTitle,
          description: l10n.certEmptyBody,
        ),
      ],
    );
  }
}
