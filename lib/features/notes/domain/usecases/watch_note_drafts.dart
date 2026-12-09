import '../repositories/note_draft_repository.dart';

final class WatchNoteDrafts {
  const WatchNoteDrafts(this._drafts);

  final NoteDraftRepository _drafts;

  Stream<void> call() => _drafts.changes;
}
