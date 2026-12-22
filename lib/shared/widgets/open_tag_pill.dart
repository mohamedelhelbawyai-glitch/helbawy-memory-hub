import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/app_routes.dart';
import 'tag_pill.dart';

/// A tag that opens everything carrying it, across all types.
class OpenTagPill extends StatelessWidget {
  const OpenTagPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) =>
      TagPill(label, onTap: () => context.push(AppRoutes.tag(label)));
}
