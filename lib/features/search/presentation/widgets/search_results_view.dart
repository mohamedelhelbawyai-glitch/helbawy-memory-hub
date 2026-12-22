import 'package:flutter/material.dart';

import '../../../../shared/entry_catalog/domain/entities/entry_ref.dart';
import '../../../../shared/entry_catalog/presentation/widgets/grouped_entry_list.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/search_cubit.dart';
import 'search_hint.dart';
import 'search_no_matches.dart';
import 'search_skeleton.dart';

/// Maps the Search state to what is shown under the field.
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onOpen,
  });

  final SearchState state;
  final VoidCallback onRetry;
  final ValueChanged<EntryRef> onOpen;

  @override
  Widget build(BuildContext context) => switch (state) {
    SearchInitialState() => const SearchHint(),
    SearchLoadingState() => const SearchSkeleton(),
    SearchEmptyState() => const SearchNoMatches(),
    SearchErrorState() => StoredDataError(onRetry: onRetry),
    SearchLoadedState(:final groups) => GroupedEntryList(
      groups: groups,
      onOpen: onOpen,
    ),
  };
}
