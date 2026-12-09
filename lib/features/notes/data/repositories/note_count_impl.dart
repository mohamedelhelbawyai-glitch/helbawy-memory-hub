import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/note_count/domain/note_count.dart';
import '../../domain/repositories/note_repository.dart';

final class NoteCountImpl implements NoteCount {
  const NoteCountImpl(this._notes);

  final NoteRepository _notes;

  @override
  Stream<Result<int>> watch() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<int>> counts;
    var reads = 0;
    Future<void> emit() async {
      final read = ++reads;
      final count = await _notes.count();
      if (!counts.isClosed && read == reads) counts.add(count);
    }

    counts = StreamController(
      onListen: () {
        changes = _notes.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return counts.stream;
  }
}
