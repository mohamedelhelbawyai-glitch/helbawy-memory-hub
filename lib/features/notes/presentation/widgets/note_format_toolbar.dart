import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/note_markdown.dart';

/// The six ways to format the selected text.
class NoteFormatToolbar extends StatelessWidget {
  const NoteFormatToolbar({super.key, required this.onAction});

  final ValueChanged<NoteFormatAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.s4,
      children: [
        for (final item in _items(l10n))
          IconButton(
            tooltip: item.label,
            onPressed: () => onAction(item.action),
            constraints: const BoxConstraints(
              minWidth: AppSizes.touchTarget,
              minHeight: AppSizes.touchTarget,
            ),
            icon: AppIcon(item.icon),
          ),
      ],
    );
  }

  List<_Item> _items(AppLocalizations l10n) {
    return [
      _Item(
        action: NoteFormatAction.heading,
        icon: AppAssetsIcons.heading,
        label: l10n.noteFormatHeading,
      ),
      _Item(
        action: NoteFormatAction.bold,
        icon: AppAssetsIcons.bold,
        label: l10n.noteFormatBold,
      ),
      _Item(
        action: NoteFormatAction.italic,
        icon: AppAssetsIcons.italic,
        label: l10n.noteFormatItalic,
      ),
      _Item(
        action: NoteFormatAction.bulletList,
        icon: AppAssetsIcons.list,
        label: l10n.noteFormatBulletList,
      ),
      _Item(
        action: NoteFormatAction.numberedList,
        icon: AppAssetsIcons.listOrdered,
        label: l10n.noteFormatNumberedList,
      ),
      _Item(
        action: NoteFormatAction.link,
        icon: AppAssetsIcons.link2,
        label: l10n.noteFormatLink,
      ),
    ];
  }
}

class _Item {
  const _Item({required this.action, required this.icon, required this.label});

  final NoteFormatAction action;
  final String icon;
  final String label;
}
