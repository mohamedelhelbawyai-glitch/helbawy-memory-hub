import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../utils/typed_text_direction.dart';
import '../../../widgets/app_icon.dart';

/// The Search field: placeholder, search icon and a button that clears it.
class EntrySearchField extends StatefulWidget {
  const EntrySearchField({
    super.key,
    required this.onChanged,
    required this.onCleared,
    this.autofocus = false,
  });

  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;
  final bool autofocus;

  @override
  State<EntrySearchField> createState() => _EntrySearchFieldState();
}

class _EntrySearchFieldState extends State<EntrySearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onCleared();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => TextField(
        controller: _controller,
        autofocus: widget.autofocus,
        textDirection: typedTextDirection(_controller.text),
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: l10n.searchPlaceholder,
          prefixIcon: const AppIcon(AppAssetsIcons.search),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.searchClear,
                  onPressed: _clear,
                  icon: const AppIcon(AppAssetsIcons.x),
                ),
        ),
      ),
    );
  }
}
