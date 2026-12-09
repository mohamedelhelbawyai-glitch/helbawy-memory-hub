import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/entities/note.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/features/notes/domain/repositories/note_draft_repository.dart';
import 'package:my_hub/features/notes/domain/repositories/note_repository.dart';
import 'package:my_hub/shared/note_count/domain/note_count.dart';

Note aNote({
  int id = 1,
  String title = 'Ideas for the weekend',
  String body = '# Plan\nWrite something useful',
  NoteType type = NoteType.idea,
  List<String> tags = const [],
  bool isFavorite = false,
  DateTime? createdAt,
  DateTime? updatedAt,
}) => Note(
  id: id,
  title: title,
  body: body,
  type: type,
  tags: tags,
  isFavorite: isFavorite,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 5),
);

/// Notes in memory, sorted like SQLite (`updatedAt DESC, createdAt DESC, id DESC`).
class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({this.drafts});

  FakeNoteDraftRepository? drafts;
  final items = <Note>[];
  final deleted = <int, Note>{};
  final created = <NoteDraft>[];
  final updated = <(int, NoteDraft)>[];
  final _changes = StreamController<void>.broadcast();

  bool isUnreadable = false;
  FailureKind? createFailure;
  FailureKind? updateFailure;
  FailureKind? favoriteFailure;
  FailureKind? deleteFailure;
  FailureKind? restoreFailure;

  Completer<void>? holdReads;
  Completer<void>? holdSave;
  Completer<void>? holdFavorite;
  Completer<void>? holdDelete;

  int listeners = 0;
  int _nextId = 100;
  DateTime _now = DateTime(2026, 12, 5, 12);

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes {
    late final StreamController<void> forward;
    StreamSubscription<void>? source;
    forward = StreamController(
      onListen: () {
        listeners++;
        source = _changes.stream.listen(forward.add);
      },
      onCancel: () {
        listeners--;
        return source?.cancel();
      },
    );
    return forward.stream;
  }

  List<Note> _sorted() {
    final copy = List.of(items);
    copy.sort((a, b) {
      final byUpdated = b.updatedAt.compareTo(a.updatedAt);
      if (byUpdated != 0) return byUpdated;
      final byCreated = b.createdAt.compareTo(a.createdAt);
      if (byCreated != 0) return byCreated;
      return b.id.compareTo(a.id);
    });
    return copy;
  }

  @override
  Future<Result<List<Note>>> list() => _read(_sorted);

  @override
  Future<Result<int>> count() => _read(() => items.length);

  @override
  Future<Result<Note>> find(int id) async {
    final matches = await _read(
      () => items.where((note) => note.id == id).toList(),
    );
    return switch (matches) {
      Failed(:final failure) => Failed(failure),
      Success(value: []) => const Failed(Failure(FailureKind.notFound)),
      Success(value: [final note, ...]) => Success(note),
    };
  }

  @override
  Future<Result<int>> create(NoteDraft draft) async {
    created.add(draft);
    await holdSave?.future;
    if (createFailure case final kind?) return Failed(Failure(kind));
    final id = _nextId++;
    _now = _now.add(const Duration(seconds: 1));
    items.add(
      Note(
        id: id,
        title: draft.title,
        body: draft.body,
        type: draft.type,
        tags: List.unmodifiable(draft.tags),
        isFavorite: false,
        createdAt: _now,
        updatedAt: _now,
      ),
    );
    drafts?.drafts.remove(NoteDraft.newDraftKey);
    drafts?.notifyChanged();
    notifyChanged();
    return Success(id);
  }

  @override
  Future<Result<void>> update(int id, NoteDraft draft) async {
    updated.add((id, draft));
    await holdSave?.future;
    if (updateFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((note) => note.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    _now = _now.add(const Duration(seconds: 1));
    items[index] = items[index].copyWith(
      title: draft.title,
      body: draft.body,
      type: draft.type,
      tags: List.unmodifiable(draft.tags),
      updatedAt: _now,
    );
    drafts?.drafts.remove(NoteDraft.editDraftKey(id));
    drafts?.notifyChanged();
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) async {
    await holdFavorite?.future;
    if (favoriteFailure case final kind?) return Failed(Failure(kind));
    final index = items.indexWhere((note) => note.id == id);
    if (index < 0) return const Failed(Failure(FailureKind.notFound));
    items[index] = items[index].copyWith(isFavorite: isFavorite);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteMany(List<int> ids) async {
    await holdDelete?.future;
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    final unique = ids.toSet();
    final found = <Note>[];
    for (final id in unique) {
      final index = items.indexWhere((note) => note.id == id);
      if (index < 0) return const Failed(Failure(FailureKind.notFound));
      found.add(items[index]);
    }
    for (final note in found) {
      items.removeWhere((other) => other.id == note.id);
      deleted[note.id] = note;
      drafts?.drafts.remove(NoteDraft.editDraftKey(note.id));
    }
    drafts?.notifyChanged();
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> restoreMany(List<int> ids) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    final unique = ids.toSet();
    final found = <Note>[];
    for (final id in unique) {
      final note = deleted[id];
      if (note == null) return const Failed(Failure(FailureKind.notFound));
      found.add(note);
    }
    for (final note in found) {
      deleted.remove(note.id);
      items.add(note);
    }
    notifyChanged();
    return const Success(null);
  }

  Future<Result<T>> _read<T>(T Function() value) async {
    await holdReads?.future;
    return isUnreadable
        ? const Failed(Failure(FailureKind.storageUnreadable))
        : Success(value());
  }
}

class FakeNoteDraftRepository implements NoteDraftRepository {
  FakeNoteDraftRepository({this.notes});

  final FakeNoteRepository? notes;
  final drafts = <String, NoteDraft>{};
  final _changes = StreamController<void>.broadcast();

  bool isUnreadable = false;
  FailureKind? saveFailure;
  FailureKind? deleteFailure;

  Completer<void>? holdReads;
  Completer<void>? holdSave;

  int saveCalls = 0;
  int deleteCalls = 0;
  DateTime _now = DateTime(2026, 12, 5, 12);

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;

  bool _isVisible(NoteDraft draft) {
    final noteId = draft.noteId;
    if (noteId == null || notes == null) return true;
    return notes!.items.any((note) => note.id == noteId);
  }

  @override
  Future<Result<NoteDraft?>> mostRecentDraft() async {
    await holdReads?.future;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    final active = drafts.values.where(_isVisible).toList();
    if (active.isEmpty) return const Success(null);
    active.sort((a, b) {
      final timeA = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeB = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final byTime = timeB.compareTo(timeA);
      if (byTime != 0) return byTime;
      final aIsNew = a.noteId == null ? 1 : 0;
      final bIsNew = b.noteId == null ? 1 : 0;
      final byNew = bIsNew.compareTo(aIsNew);
      if (byNew != 0) return byNew;
      return b.draftKey.compareTo(a.draftKey);
    });
    return Success(active.first);
  }

  @override
  Future<Result<NoteDraft?>> findDraft(String draftKey) async {
    await holdReads?.future;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    final draft = drafts[draftKey];
    if (draft == null || !_isVisible(draft)) return const Success(null);
    return Success(draft);
  }

  @override
  Future<Result<void>> saveDraft(NoteDraft draft) async {
    saveCalls++;
    await holdSave?.future;
    if (saveFailure case final kind?) return Failed(Failure(kind));
    if (!_isVisible(draft)) return const Failed(Failure(FailureKind.notFound));
    _now = _now.add(const Duration(seconds: 1));
    drafts[draft.draftKey] = draft.copyWith(updatedAt: draft.updatedAt ?? _now);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteDraft(String draftKey) async {
    deleteCalls++;
    if (deleteFailure case final kind?) return Failed(Failure(kind));
    drafts.remove(draftKey);
    notifyChanged();
    return const Success(null);
  }
}

/// A note count driven directly by a test.
class FakeNoteCount implements NoteCount {
  final watches = <StreamController<Result<int>>>[];

  @override
  Stream<Result<int>> watch() {
    final controller = StreamController<Result<int>>();
    watches.add(controller);
    return controller.stream;
  }
}
