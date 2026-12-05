import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// The label above a form control, marked when the field may be left empty.
class FormFieldLabel extends StatelessWidget {
  const FormFieldLabel({
    super.key,
    required this.label,
    required this.child,
    this.isOptional = false,
  });

  final String label;
  final Widget child;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final optional = AppLocalizations.of(context).fieldOptional;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Text(
          isOptional ? '$label ($optional)' : label,
          style: context.typography.label,
        ),
        Semantics(label: label, child: child),
      ],
    );
  }
}
