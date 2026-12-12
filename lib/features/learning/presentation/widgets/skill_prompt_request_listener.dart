import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/learning_topic_detail_cubit.dart';

/// Fires [onPrompt] once per [offerSkillToken] only after the detail cubit is
/// loaded with `canAddAsSkill == true`, avoiding post-edit reload races and
/// preventing duplicate dialogs on rebuild or unlock.
class SkillPromptRequestListener extends StatefulWidget {
  const SkillPromptRequestListener({
    super.key,
    required this.offerSkillToken,
    required this.onPrompt,
    required this.child,
  });

  final int? offerSkillToken;
  final VoidCallback onPrompt;
  final Widget child;

  @override
  State<SkillPromptRequestListener> createState() =>
      _SkillPromptRequestListenerState();
}

class _SkillPromptRequestListenerState
    extends State<SkillPromptRequestListener> {
  int? _handledToken;

  @override
  void initState() {
    super.initState();
    _tryHandle(context.read<LearningTopicDetailCubit>().state);
  }

  @override
  void didUpdateWidget(SkillPromptRequestListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.offerSkillToken != oldWidget.offerSkillToken) {
      _tryHandle(context.read<LearningTopicDetailCubit>().state);
    }
  }

  void _tryHandle(LearningTopicDetailState state) {
    final token = widget.offerSkillToken;
    if (token == null || token == _handledToken) return;
    if (state is LearningTopicDetailLoadedState && state.detail.canAddAsSkill) {
      _handledToken = token;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPrompt();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LearningTopicDetailCubit, LearningTopicDetailState>(
      listener: (_, state) => _tryHandle(state),
      child: widget.child,
    );
  }
}
