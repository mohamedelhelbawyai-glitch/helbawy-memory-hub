import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/linkable_certificates_cubit.dart';
import 'name_order_of.dart';

/// Lets the owner tick the certificates to link, starting from [linked].
/// Completes with the ticked certificates on "Done", or null when dismissed.
Future<List<CertificateReference>?> showCertificatePicker(
  BuildContext context, {
  required Set<int> linked,
}) {
  final certificates = context.read<LinkableCertificatesCubit>()..load();
  return showModalBottomSheet<List<CertificateReference>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: certificates,
      child: _CertificatePickerSheet(linked: linked),
    ),
  );
}

class _CertificatePickerSheet extends StatefulWidget {
  const _CertificatePickerSheet({required this.linked});

  final Set<int> linked;

  @override
  State<_CertificatePickerSheet> createState() =>
      _CertificatePickerSheetState();
}

class _CertificatePickerSheetState extends State<_CertificatePickerSheet> {
  late final Set<int> _ticked = {...widget.linked};
  bool _isDone = false;

  void _toggle(int id) => setState(
    () => _ticked.contains(id) ? _ticked.remove(id) : _ticked.add(id),
  );

  void _finish(List<CertificateReference> certificates) {
    if (_isDone) return;
    _isDone = true;
    Navigator.of(context).pop([
      for (final certificate in certificates)
        if (_ticked.contains(certificate.id)) certificate,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            Text(l10n.skillLinkSheetTitle, style: context.typography.title),
            BlocBuilder<LinkableCertificatesCubit, LinkableCertificatesState>(
              builder: (context, state) => switch (state) {
                LinkableCertificatesInitialState() ||
                LinkableCertificatesLoadingState() => const _PickerSkeleton(),
                LinkableCertificatesErrorState() => _PickerError(
                  onRetry: context.read<LinkableCertificatesCubit>().load,
                ),
                LinkableCertificatesEmptyState() => AppEmptyState(
                  iconPath: AppAssetsIcons.award,
                  title: l10n.certEmptyTitle,
                  description: l10n.skillLinkEmptyBody,
                ),
                LinkableCertificatesLoadedState(:final certificates) =>
                  _PickerList(
                    certificates: certificates,
                    ticked: _ticked,
                    onToggled: _toggle,
                    onDone: _finish,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerList extends StatelessWidget {
  const _PickerList({
    required this.certificates,
    required this.ticked,
    required this.onToggled,
    required this.onDone,
  });

  final List<CertificateReference> certificates;
  final Set<int> ticked;
  final ValueChanged<int> onToggled;
  final ValueChanged<List<CertificateReference>> onDone;

  @override
  Widget build(BuildContext context) {
    final order = nameOrderOf(context);
    final sorted = [...certificates]
      ..sort((a, b) => order.compare(a.title, b.title));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final certificate in sorted)
              CheckboxListTile(
                key: ValueKey(certificate.id),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: ticked.contains(certificate.id),
                onChanged: (_) => onToggled(certificate.id),
                title: Text(
                  certificate.title,
                  textDirection: typedTextDirection(certificate.title),
                  style: context.typography.body,
                ),
                subtitle: certificate.issuer.isEmpty
                    ? null
                    : Text(
                        certificate.issuer,
                        textDirection: typedTextDirection(certificate.issuer),
                        style: context.typography.caption.copyWith(
                          color: context.colors.mutedForeground,
                        ),
                      ),
              ),
          ],
        ),
        FilledButton(
          onPressed: () => onDone(sorted),
          child: Text(AppLocalizations.of(context).skillLinkDone),
        ),
      ],
    );
  }
}

class _PickerSkeleton extends StatelessWidget {
  const _PickerSkeleton();

  static const _rows = 3;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          for (var row = 0; row < _rows; row++)
            const ShimmerContainer(
              height: AppSizes.listRowMinHeight,
              width: double.infinity,
              borderRadius: AppRadius.medium,
            ),
        ],
      ),
    );
  }
}

/// Only Try again: resetting the app does not belong inside a sheet.
class _PickerError extends StatelessWidget {
  const _PickerError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        InlineProblem(l10n.errTitle),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
