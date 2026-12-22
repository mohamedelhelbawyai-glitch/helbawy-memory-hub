import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/entry_catalog/presentation/widgets/entry_search_field.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/search_cubit.dart';
import '../widgets/search_results_view.dart';

/// One search box over every type, with the results grouped by type.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return AppPage(
      appBar: AppBar(title: Text(AppLocalizations.of(context).searchTitle)),
      sectionSpacing: AppSpacing.s16,
      children: [
        EntrySearchField(
          autofocus: true,
          onChanged: cubit.changed,
          onCleared: cubit.cleared,
        ),
        BlocBuilder<SearchCubit, SearchState>(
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
