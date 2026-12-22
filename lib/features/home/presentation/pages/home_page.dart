import 'package:flutter/material.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_areas_section.dart';
import '../widgets/home_favorites_section.dart';
import '../widgets/home_goals_in_progress_section.dart';
import '../widgets/home_search_row.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: const HomeAppBar(),
      children: [
        CommandHeader(
          command: 'ls ~/memory',
          title: l10n.homeTitle,
          subtitle: l10n.tagline,
        ),
        const HomeSearchRow(),
        const HomeFavoritesSection(),
        const HomeAreasSection(),
        HomeGoalsInProgressSection(clock: clock),
      ],
    );
  }
}
