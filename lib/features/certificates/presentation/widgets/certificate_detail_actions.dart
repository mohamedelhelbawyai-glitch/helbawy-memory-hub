import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/certificate_detail_cubit.dart';

/// Favorite, Edit and Delete in the app bar, once there is a certificate to act on.
class CertificateDetailActions extends StatelessWidget {
  const CertificateDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<CertificateDetailCubit, CertificateDetailState>(
      builder: (context, state) {
        if (state is! CertificateDetailLoadedState) {
          return const SizedBox.shrink();
        }
        final certificate = state.detail.certificate;
        final id = certificate.id;
        return Row(
          children: [
            IconButton(
              tooltip: certificate.isFavorite
                  ? l10n.certFavoriteRemove
                  : l10n.certFavoriteAdd,
              onPressed: context.read<CertificateDetailCubit>().toggleFavorite,
              icon: AppIcon(
                certificate.isFavorite
                    ? AppAssetsIcons.starFilled
                    : AppAssetsIcons.star,
              ),
            ),
            IconButton(
              tooltip: l10n.editAction,
              onPressed: () => onEdit(id),
              icon: const AppIcon(AppAssetsIcons.pencil),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: () => onDelete(id),
              icon: const AppIcon(AppAssetsIcons.trash2),
            ),
          ],
        );
      },
    );
  }
}
