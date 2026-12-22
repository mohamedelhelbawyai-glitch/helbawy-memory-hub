import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/learning_link_draft.dart';
import '../bloc/learning_topic_form_bloc.dart';

/// Dynamic keyed URL rows for resource links on the topic form.
class LearningResourceLinksEditor extends StatelessWidget {
  const LearningResourceLinksEditor({
    super.key,
    required this.links,
    required this.invalidLinkKeys,
  });

  final List<LearningLinkDraft> links;
  final Set<int> invalidLinkKeys;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<LearningTopicFormBloc>();
    return FormFieldLabel(
      label: l10n.fieldResourceLinks,
      isOptional: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final link in links)
            _ResourceLinkRow(
              key: ValueKey(link.key),
              initialUrl: link.url,
              error: invalidLinkKeys.contains(link.key) ? l10n.badLink : null,
              onChanged: (url) =>
                  bloc.add(LearningTopicFormLinkChangedEvent(link.key, url)),
              onRemove: () =>
                  bloc.add(LearningTopicFormLinkRemovedEvent(link.key)),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () =>
                  bloc.add(const LearningTopicFormLinkAddedEvent()),
              icon: const AppIcon(AppAssetsIcons.plus),
              label: Text(l10n.learningAddLink),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourceLinkRow extends StatefulWidget {
  const _ResourceLinkRow({
    super.key,
    required this.initialUrl,
    required this.error,
    required this.onChanged,
    required this.onRemove,
  });

  final String initialUrl;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  @override
  State<_ResourceLinkRow> createState() => _ResourceLinkRowState();
}

class _ResourceLinkRowState extends State<_ResourceLinkRow> {
  static const _errorLines = 3;

  late final TextEditingController _controller = TextEditingController(
    text: widget.initialUrl,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: widget.onChanged,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: l10n.learningHintLink,
              errorText: widget.error,
              errorMaxLines: _errorLines,
            ),
          ),
        ),
        IconButton(
          onPressed: widget.onRemove,
          tooltip: l10n.learningRemoveLink,
          constraints: const BoxConstraints(
            minWidth: AppSizes.touchTarget,
            minHeight: AppSizes.touchTarget,
          ),
          icon: const AppIcon(AppAssetsIcons.x),
        ),
      ],
    );
  }
}
