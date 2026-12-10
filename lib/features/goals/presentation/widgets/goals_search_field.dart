import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/goals_list_cubit.dart';

/// Searches the selected tab by title or tag. Follows the list when its search
/// is cleared from elsewhere.
class GoalsSearchField extends StatefulWidget {
  const GoalsSearchField({super.key, required this.text});

  /// The list's current search.
  final String text;

  @override
  State<GoalsSearchField> createState() => _GoalsSearchFieldState();
}

class _GoalsSearchFieldState extends State<GoalsSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(GoalsSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => TextField(
        controller: _controller,
        textDirection: typedTextDirection(_controller.text),
        textInputAction: TextInputAction.search,
        onChanged: context.read<GoalsListCubit>().search,
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).listSearchHint,
          prefixIcon: const AppIcon(AppAssetsIcons.search),
        ),
      ),
    );
  }
}
