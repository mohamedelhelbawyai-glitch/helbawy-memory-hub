import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/learning_count/domain/learning_count.dart';
import '../../domain/repositories/learning_topic_repository.dart';

final class LearningCountImpl implements LearningCount {
  const LearningCountImpl(this._topics);

  final LearningTopicRepository _topics;

  @override
  Stream<Result<int>> watch() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<int>> counts;
    var reads = 0;
    Future<void> emit() async {
      final read = ++reads;
      final count = await _topics.count();
      if (!counts.isClosed && read == reads) counts.add(count);
    }

    counts = StreamController(
      onListen: () {
        changes = _topics.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return counts.stream;
  }
}
