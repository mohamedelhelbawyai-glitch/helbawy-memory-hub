import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/search_cubit.dart';
import '../bloc/tag_results_cubit.dart';
import '../widgets/search_results_view.dart';

/// Every entry carrying one tag, grouped by type.
class TagResultsPage extends StatelessWidget {
  const TagResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TagResultsCubit>();
    return AppPage(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).tagResultsTitle(cubit.tag)),
      ),
      sectionSpacing: AppSpacing.s16,
      children: [
        BlocBuilder<TagResultsCubit, SearchState>(
          builder: (context, state) => SearchResultsView(
            state: state,
            onRetry: cubit.retry,
            onOpen: (ref) => context.push(AppRoutes.entry(ref.type, ref.id)),
          ),
        ),
      ],
    );
  }
}
