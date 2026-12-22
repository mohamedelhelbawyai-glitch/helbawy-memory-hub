import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../utils/typed_text_direction.dart';
import '../../../widgets/app_icon.dart';

/// Searches one list. Follows the list when its search is cleared from
/// elsewhere.
class ListSearchField extends StatefulWidget {
  const ListSearchField({
    super.key,
    required this.text,
    required this.onChanged,
  });

  /// The list's current search.
  final String text;
  final ValueChanged<String> onChanged;

  @override
  State<ListSearchField> createState() => _ListSearchFieldState();
}

class _ListSearchFieldState extends State<ListSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(ListSearchField oldWidget) {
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
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).listSearchHint,
          prefixIcon: const AppIcon(AppAssetsIcons.search),
        ),
      ),
    );
  }
}
