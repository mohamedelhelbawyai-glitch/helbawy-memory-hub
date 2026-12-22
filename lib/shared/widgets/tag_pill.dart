import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';

/// A tag. Tappable when [onTap] is set, to show everything with that tag.
class TagPill extends StatelessWidget {
  const TagPill(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pill = _pill(context);
    final onTap = this.onTap;
    if (onTap == null) return pill;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).tagOpenLabel(label),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smallAll,
        child: pill,
      ),
    );
  }

  Widget _pill(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: AppRadius.smallAll,
      ),
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: context.typography.caption,
      ),
    );
  }
}
