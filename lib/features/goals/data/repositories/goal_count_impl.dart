import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/repositories/goal_count.dart';
import '../../domain/repositories/goal_repository.dart';

final class GoalCountImpl implements GoalCount {
  const GoalCountImpl(this._goals);

  final GoalRepository _goals;

  @override
  Stream<Result<int>> watch() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<int>> counts;
    var reads = 0;
    Future<void> emit() async {
      final read = ++reads;
      final count = await _goals.count();
      if (!counts.isClosed && read == reads) counts.add(count);
    }

    counts = StreamController(
      onListen: () {
        changes = _goals.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return counts.stream;
  }
}
