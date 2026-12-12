import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';

/// Opens the form for a new learning topic.
class AddTopicButton extends StatelessWidget {
  const AddTopicButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => context.go(AppRoutes.learningNew),
      child: Text(AppLocalizations.of(context).learningAdd),
    );
  }
}
