import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/security/domain/entities/lock_after.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/preference_labels.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/theme_context.dart';
import 'lock_after_dialog.dart';

class LockAfterRow extends StatelessWidget {
  const LockAfterRow({super.key, required this.state});

  final AppLockLoadedState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: state.isEnabled,
      title: Text(l10n.lockAfter),
      subtitle: Text(
        state.isEnabled
            ? '${l10n.lockAfterName(state.settings.lockAfter)}\n'
                  '${l10n.lockAfterHelp}'
            : l10n.lockAfterNeedsPin,
        style: context.typography.bodySmall.copyWith(
          color: context.colors.mutedForeground,
        ),
      ),
      trailing: const AppIcon(AppAssetsIcons.chevronRight),
      onTap: () => _choose(context),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final bloc = context.read<AppLockBloc>();
    final chosen = await showDialog<LockAfter>(
      context: context,
      builder: (context) => LockAfterDialog(
        selected: state.settings.lockAfter,
        onSelected: context.pop,
      ),
    );
    if (chosen == null) return;
    bloc.add(AppLockLockAfterChangeEvent(chosen));
  }
}
