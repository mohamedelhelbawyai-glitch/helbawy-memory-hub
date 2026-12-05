import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_certificates_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: const HomeAppBar(),
      children: [
        CommandHeader(
          command: 'ls ~/memory',
          title: l10n.homeTitle,
          subtitle: l10n.tagline,
        ),
        const HomeCertificatesSection(),
      ],
    );
  }
}
