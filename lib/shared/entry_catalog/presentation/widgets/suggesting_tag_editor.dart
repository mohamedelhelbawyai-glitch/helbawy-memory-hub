import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../widgets/tag_editor.dart';
import '../bloc/all_tags_cubit.dart';

/// The Tags field of an entry form, with the tags in use offered as the owner
/// types.
class SuggestingTagEditor extends StatelessWidget {
  const SuggestingTagEditor({
    super.key,
    required this.tags,
    required this.onAdded,
    required this.onRemoved,
  });

  final List<String> tags;
  final ValueChanged<String> onAdded;
  final ValueChanged<String> onRemoved;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllTagsCubit, List<String>>(
      builder: (context, allTags) => TagEditor(
        tags: tags,
        allTags: allTags,
        onAdded: onAdded,
        onRemoved: onRemoved,
      ),
    );
  }
}
