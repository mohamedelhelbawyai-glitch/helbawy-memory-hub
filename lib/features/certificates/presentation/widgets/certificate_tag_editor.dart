import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import 'form_field_label.dart';
import 'typed_text_direction.dart';

/// Tags added one at a time, each removable.
class CertificateTagEditor extends StatefulWidget {
  const CertificateTagEditor({
    super.key,
    required this.tags,
    required this.onAdded,
    required this.onRemoved,
  });

  final List<String> tags;
  final ValueChanged<String> onAdded;
  final ValueChanged<String> onRemoved;

  @override
  State<CertificateTagEditor> createState() => _CertificateTagEditorState();
}

class _CertificateTagEditorState extends State<CertificateTagEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    widget.onAdded(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormFieldLabel(
      label: l10n.fieldTags,
      isOptional: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          if (widget.tags.isNotEmpty)
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final tag in widget.tags)
                  _RemovableTag(tag: tag, onRemoved: widget.onRemoved),
              ],
            ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) => TextField(
                    controller: _controller,
                    textDirection: typedTextDirection(value.text),
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(hintText: l10n.tagHint),
                  ),
                ),
              ),
              OutlinedButton(onPressed: _add, child: Text(l10n.tagAdd)),
            ],
          ),
          Text(l10n.tagHelp, style: context.typography.caption),
        ],
      ),
    );
  }
}

class _RemovableTag extends StatelessWidget {
  const _RemovableTag({required this.tag, required this.onRemoved});

  final String tag;
  final ValueChanged<String> onRemoved;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.s12),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.borderStrong),
        borderRadius: AppRadius.smallAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(tag, overflow: TextOverflow.ellipsis)),
          IconButton(
            tooltip: '${AppLocalizations.of(context).tagRemove}: $tag',
            onPressed: () => onRemoved(tag),
            icon: const AppIcon(AppAssetsIcons.x),
          ),
        ],
      ),
    );
  }
}
