import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/usecases/get_note.dart';
import 'package:my_hub/features/notes/domain/usecases/open_note_link.dart';
import 'package:my_hub/features/notes/domain/usecases/set_note_favorite.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_notes.dart';
import 'package:my_hub/features/notes/presentation/bloc/note_detail_cubit.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/note_fakes.dart';

void main() {
  late FakeNoteRepository notes;
  late FakeLinks links;

  setUp(() {
    notes = FakeNoteRepository()
      ..items.add(aNote(id: 1, body: 'See [Docs](https://example.com)'));
    links = FakeLinks();
  });

  NoteDetailCubit build([int id = 1]) {
    final cubit = NoteDetailCubit(
      id,
      getNote: GetNote(notes),
      watchNotes: WatchNotes(notes),
      setFavorite: SetNoteFavorite(notes),
      openLink: OpenNoteLink(links),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  NoteDetailLoadedState loaded(NoteDetailCubit cubit) =>
      cubit.state as NoteDetailLoadedState;

  test('goes from initial through loading to loaded', () async {
    final cubit = build();
    expect(cubit.state, isA<NoteDetailInitialState>());
    final states = <NoteDetailState>[];
    cubit.stream.listen(states.add);

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<NoteDetailLoadingState>(),
      isA<NoteDetailLoadedState>(),
    ]);
  });

  test('an unknown note is gone', () async {
    final cubit = build(999);

    await cubit.load();

    expect(cubit.state, isA<NoteDetailNotFoundState>());
  });

  test('a read failure can be retried', () async {
    notes.isUnreadable = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state, isA<NoteDetailErrorState>());

    notes.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<NoteDetailLoadedState>());
  });

  test('reloads after a change and goes to NotFound when deleted', () async {
    final cubit = build();
    await cubit.load();

    notes.items.clear();
    notes.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<NoteDetailNotFoundState>());
  });

  test('toggleFavorite updates optimistically and persists', () async {
    final cubit = build();
    await cubit.load();

    await cubit.toggleFavorite();

    expect(loaded(cubit).note.isFavorite, isTrue);
    expect(notes.items.single.isFavorite, isTrue);
    expect(loaded(cubit).actionFailureCount, 0);
  });

  test('toggleFavorite reverts and records failure on error', () async {
    final cubit = build();
    await cubit.load();
    notes.favoriteFailure = FailureKind.saveFailed;

    await cubit.toggleFavorite();

    expect(loaded(cubit).note.isFavorite, isFalse);
    expect(loaded(cubit).failedAction, NoteDetailAction.favorite);
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('toggleFavorite ignores concurrent taps', () async {
    final cubit = build();
    await cubit.load();
    final hold = notes.holdFavorite = Completer<void>();

    final first = cubit.toggleFavorite();
    final second = cubit.toggleFavorite();
    await pumpEventQueue();
    expect(loaded(cubit).note.isFavorite, isTrue);

    hold.complete();
    await Future.wait([first, second]);

    expect(loaded(cubit).note.isFavorite, isTrue);
    expect(notes.items.single.isFavorite, isTrue);
  });

  test('openLink opens URL and counts failure', () async {
    final cubit = build();
    await cubit.load();
    final uri = Uri.parse('https://example.com');

    await cubit.openLink(uri);
    expect(links.opened.single, uri);
    expect(loaded(cubit).actionFailureCount, 0);

    links.fails = true;
    await cubit.openLink(uri);
    expect(loaded(cubit).failedAction, NoteDetailAction.openLink);
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('stops listening when closed', () async {
    final cubit = build();
    await cubit.load();

    await cubit.close();

    expect(notes.listeners, 0);
  });
}
