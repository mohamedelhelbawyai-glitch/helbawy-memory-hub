import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/certificates_list_cubit.dart';
import '../widgets/certificates_list_view.dart';

class CertificatesListPage extends StatelessWidget {
  const CertificatesListPage({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(title: Text(l10n.certTitle)),
      sectionSpacing: AppSpacing.s16,
      children: [
        CommandHeader(
          command: 'ls certificates/',
          title: l10n.certTitle,
          subtitle: l10n.certTagline,
        ),
        BlocBuilder<CertificatesListCubit, CertificatesListState>(
          builder: (context, state) => CertificatesListView(
            state: state,
            clock: clock,
            onRetry: context.read<CertificatesListCubit>().load,
          ),
        ),
      ],
    );
  }
}
