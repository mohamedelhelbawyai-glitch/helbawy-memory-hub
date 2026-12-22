import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import 'learning_resource_link_row.dart';

/// All external resource links on the topic detail screen.
class LearningResourceLinksSection extends StatelessWidget {
  const LearningResourceLinksSection({
    super.key,
    required this.links,
    required this.onOpen,
  });

  final List<String> links;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return LabelledSection(
      label: AppLocalizations.of(context).fieldResourceLinks,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final link in links)
            LearningResourceLinkRow(link: link, onOpen: () => onOpen(link)),
        ],
      ),
    );
  }
}
