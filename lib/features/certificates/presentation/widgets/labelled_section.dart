import 'package:flutter/material.dart';

import '../../../../shared/widgets/section_caption.dart';
import '../../../../utils/style/app_dimensions.dart';

/// Content under a muted `// label` heading.
class LabelledSection extends StatelessWidget {
  const LabelledSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [SectionCaption('// $label'), child],
    );
  }
}
