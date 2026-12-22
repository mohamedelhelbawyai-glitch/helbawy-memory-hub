import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/skill_count/domain/skill_count.dart';
import '../../domain/repositories/skill_repository.dart';

final class SkillCountImpl implements SkillCount {
  const SkillCountImpl(this._skills);

  final SkillRepository _skills;

  @override
  Stream<Result<int>> watch() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<int>> counts;
    var reads = 0;
    Future<void> emit() async {
      final read = ++reads;
      final count = await _skills.count();
      if (!counts.isClosed && read == reads) counts.add(count);
    }

    counts = StreamController(
      onListen: () {
        changes = _skills.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return counts.stream;
  }
}
