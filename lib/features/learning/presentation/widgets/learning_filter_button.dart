import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../domain/entities/learning_list_query.dart';
import '../../domain/entities/learning_topic.dart';
import '../bloc/learning_list_cubit.dart';
import 'learning_filter_sheet.dart';
import 'learning_title_order_of.dart';

/// Opens the filter and sort sheet and shows how many choices are on.
class LearningFilterButton extends StatelessWidget {
  const LearningFilterButton({
    super.key,
    required this.topics,
    required this.query,
  });

  /// Every visible topic, for the tags and the "Show N" count.
  final List<LearningTopic> topics;
  final LearningListQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = query.activeCount;
    return OutlinedButton.icon(
      onPressed: () => _choose(context),
      icon: const AppIcon(AppAssetsIcons.listFilter),
      label: Text(
        count > 0 ? l10n.listFilterSortCount(count) : l10n.listFilterSort,
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final cubit = context.read<LearningListCubit>();
    final chosen = await showLearningFilterSheet(
      context,
      topics: topics,
      query: query,
      order: learningTitleOrderOf(context),
    );
    if (chosen != null && context.mounted && !cubit.isClosed) {
      cubit.applyQuery(chosen);
    }
  }
}
