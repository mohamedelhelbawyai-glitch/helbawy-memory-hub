import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/learning_stage.dart';
import '../bloc/learning_list_cubit.dart';

/// Selects the `To learn` tab once per [createdTopicId], for example after
/// saving a new topic.
class LearningTabRequestListener extends StatefulWidget {
  const LearningTabRequestListener({
    super.key,
    required this.createdTopicId,
    required this.child,
  });

  final int? createdTopicId;
  final Widget child;

  @override
  State<LearningTabRequestListener> createState() =>
      _LearningTabRequestListenerState();
}

class _LearningTabRequestListenerState
    extends State<LearningTabRequestListener> {
  int? _handledTopicId;

  @override
  void initState() {
    super.initState();
    _handle();
  }

  @override
  void didUpdateWidget(LearningTabRequestListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.createdTopicId != oldWidget.createdTopicId) _handle();
  }

  void _handle() {
    final topicId = widget.createdTopicId;
    if (topicId != null && topicId != _handledTopicId) {
      _handledTopicId = topicId;
      context.read<LearningListCubit>().selectStage(LearningStage.toLearn);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
