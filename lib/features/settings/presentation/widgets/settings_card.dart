import 'package:flutter/material.dart';

import '../../../../shared/widgets/section_caption.dart';
import '../../../../utils/style/app_dimensions.dart';

/// A captioned group of settings.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.caption,
    required this.children,
  });

  final String caption;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        SectionCaption(caption),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}
