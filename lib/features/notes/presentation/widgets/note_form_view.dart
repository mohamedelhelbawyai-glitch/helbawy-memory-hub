import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/storage_full_banner.dart';
import '../../../../shared/entry_catalog/presentation/widgets/suggesting_tag_editor.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/entities/note_markdown.dart';
import '../bloc/note_form_bloc.dart';
import 'note_body_field.dart';
import 'note_format_toolbar.dart';
import 'note_link_dialog.dart';
import 'note_markdown_view.dart';
import 'note_type_selector.dart';

/// The note being written, with its banner and actions. Leaving the app
/// writes the draft first.
class NoteFormView extends StatefulWidget {
  const NoteFormView({
    super.key,
    required this.state,
    required this.onCancel,
    this.focusBody = false,
  });

  final NoteFormEditingState state;
  final bool focusBody;
  final VoidCallback onCancel;

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  late final _body = TextEditingController(text: widget.state.draft.body);
  late final AppLifecycleListener _lifecycle;

  NoteFormBloc get _bloc => context.read<NoteFormBloc>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) {
          _bloc.add(const NoteFormFlushDraftRequestedEvent());
        }
      },
    );
  }

  @override
  void didUpdateWidget(NoteFormView old) {
    super.didUpdateWidget(old);
    final state = widget.state;
    if (state.formatRevision != old.state.formatRevision) {
      _body.value = TextEditingValue(
        text: state.draft.body,
        selection: TextSelection(
          baseOffset: state.selectionStart ?? state.draft.body.length,
          extentOffset: state.selectionEnd ?? state.draft.body.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _format(NoteFormatAction action) async {
    final selection = _body.selection;
    final start = selection.isValid ? selection.start : _body.text.length;
    final end = selection.isValid ? selection.end : _body.text.length;
    if (action != NoteFormatAction.link) {
      _bloc.add(
        NoteFormFormatAppliedEvent(
          action: action,
          selectionStart: start,
          selectionEnd: end,
        ),
      );
      return;
    }
    final entry = await showNoteLinkDialog(context);
    if (entry == null || !mounted) return;
    _bloc.add(
      NoteFormFormatAppliedEvent(
        action: action,
        selectionStart: start,
        selectionEnd: end,
        linkUrl: entry.url,
        linkLabel: entry.label,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    void save() => _bloc.add(const NoteFormSaveRequestedEvent());
    return AppPage(
      appBar: AppBar(
        title: Text(state.isNew ? l10n.notesNewTitle : l10n.notesEditTitle),
      ),
      children: [
        if (state.saveFailure == FailureKind.storageFull)
          StorageFullBanner(onRetry: save),
        if (state.showEmptyError) InlineProblem(l10n.noteContentRequired),
        AppTextInput(
          key: const ValueKey('note-title'),
          label: l10n.fieldTitle,
          hint: l10n.notesHintTitle,
          initialValue: state.draft.title,
          maxLength: NoteDraft.maxTitleLength,
          autofocus: !widget.focusBody,
          onChanged: (value) => _bloc.add(NoteFormTitleChangedEvent(value)),
        ),
        _ModeToggle(
          mode: state.mode,
          onChanged: (mode) => _bloc.add(NoteFormModeChangedEvent(mode)),
        ),
        if (state.mode == NoteEditorMode.write) ...[
          NoteFormatToolbar(onAction: _format),
          NoteBodyField(
            controller: _body,
            autofocus: widget.focusBody,
            onChanged: (value) => _bloc.add(NoteFormBodyChangedEvent(value)),
          ),
        ] else
          _Preview(markdown: state.draft.body),
        NoteTypeSelector(
          selected: state.draft.type,
          onChanged: (type) => _bloc.add(NoteFormTypeChangedEvent(type)),
        ),
        SuggestingTagEditor(
          tags: state.draft.tags,
          onAdded: (tag) => _bloc.add(NoteFormTagAddedEvent(tag)),
          onRemoved: (tag) => _bloc.add(NoteFormTagRemovedEvent(tag)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: state.isSaving ? null : save,
              child: Text(state.isNew ? l10n.save : l10n.saveChanges),
            ),
            OutlinedButton(
              onPressed: state.isSaving ? null : widget.onCancel,
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final NoteEditorMode mode;
  final ValueChanged<NoteEditorMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<NoteEditorMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: NoteEditorMode.write,
          label: Text(l10n.notesModeWrite),
        ),
        ButtonSegment(
          value: NoteEditorMode.preview,
          label: Text(l10n.notesModePreview),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (values) => onChanged(values.single),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.notePreviewMinHeight,
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: NoteMarkdownView(markdown: markdown),
      ),
    );
  }
}
