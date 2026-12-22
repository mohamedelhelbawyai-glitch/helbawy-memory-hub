import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';
import '../entry_catalog/domain/usecases/resolve_tag.dart';
import '../entry_catalog/domain/usecases/suggest_tags.dart';
import '../utils/typed_text_direction.dart';
import 'app_icon.dart';
import 'form_field_label.dart';

/// Tags added one at a time, each removable. While typing, tags already used
/// by any entry are suggested; a typed tag that matches one ignoring case takes
/// its spelling.
class TagEditor extends StatefulWidget {
  const TagEditor({
    super.key,
    required this.tags,
    required this.onAdded,
    required this.onRemoved,
    this.allTags = const [],
  });

  final List<String> tags;

  /// Every tag in use, the pool of suggestions.
  final List<String> allTags;
  final ValueChanged<String> onAdded;
  final ValueChanged<String> onRemoved;

  @override
  State<TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<TagEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add([String? chosen]) {
    widget.onAdded(
      const ResolveTag()(widget.allTags, chosen ?? _controller.text),
    );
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
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => _Suggestions(
              tags: const SuggestTags()(
                widget.allTags,
                value.text,
                widget.tags,
              ),
              onChosen: _add,
            ),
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

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.tags, required this.onChosen});

  final List<String> tags;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).tagSuggestionsLabel,
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: [
          for (final tag in tags)
            ActionChip(label: Text(tag), onPressed: () => onChosen(tag)),
        ],
      ),
    );
  }
}
