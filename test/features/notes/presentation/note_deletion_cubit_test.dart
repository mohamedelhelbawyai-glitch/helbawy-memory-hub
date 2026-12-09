import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/usecases/delete_notes.dart';
import 'package:my_hub/features/notes/domain/usecases/restore_notes.dart';
import 'package:my_hub/features/notes/presentation/bloc/note_deletion_cubit.dart';
import 'package:my_hub/utils/style/app_motion.dart';

import '../../../support/note_fakes.dart';
import '../../../support/fakes.dart';

void main() {
  const window = DeleteNotes.undoWindow;

  late FakeNoteRepository notes;
  late TestClock clock;

  NoteDeletionCubit build() => NoteDeletionCubit(
    deleteNotes: DeleteNotes(notes),
    restoreNotes: RestoreNotes(notes),
    clock: clock.call,
  );

  setUp(() {
    notes = FakeNoteRepository()
      ..items.addAll([aNote(), aNote(id: 2), aNote(id: 3)]);
    clock = TestClock();
  });

  /// Runs with fake timers, which `testWidgets` provides.
  void scenario(
    String name,
    Future<void> Function(WidgetTester tester, NoteDeletionCubit cubit) body,
  ) => testWidgets(name, (tester) async {
    final cubit = build();
    await body(tester, cubit);
    await cubit.close();
  });

  NoteDeletionPendingState pending(NoteDeletionCubit cubit) =>
      cubit.state as NoteDeletionPendingState;

  Future<void> pass(WidgetTester tester, Duration duration) async {
    clock.advance(duration);
    await tester.pump(duration);
  }

  test('the line lasts as long as the offer', () {
    expect(AppMotion.undo, window);
  });

  scenario('offers Undo for five seconds', (tester, cubit) async {
    expect(cubit.state, isA<NoteDeletionIdleState>());

    expect(await cubit.delete([1]), isTrue);

    expect(pending(cubit).noteIds, [1]);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window - const Duration(milliseconds: 1));
    expect(cubit.state, isA<NoteDeletionPendingState>());
    await pass(tester, const Duration(milliseconds: 1));
    expect(cubit.state, isA<NoteDeletionIdleState>());
  });

  scenario('Undo restores the note', (tester, cubit) async {
    await cubit.delete([1]);

    await cubit.undo();

    expect(
      cubit.state,
      isA<NoteDeletionRestoredState>().having((state) => state.noteIds, 'ids', [
        1,
      ]),
    );
    expect(notes.deleted, isEmpty);
    await tester.pump(window);
    expect(cubit.state, isA<NoteDeletionRestoredState>());
  });

  scenario('Undo after the deadline does nothing', (tester, cubit) async {
    await cubit.delete([1]);
    clock.advance(window);

    await cubit.undo();

    expect(cubit.state, isA<NoteDeletionIdleState>());
    expect(notes.deleted, hasLength(1));
  });

  scenario('a newer delete replaces the offer', (tester, cubit) async {
    await cubit.delete([1]);
    await pass(tester, const Duration(seconds: 3));

    await cubit.delete([2]);
    await pass(tester, const Duration(seconds: 3));

    expect(pending(cubit).noteIds, [2]);
    await cubit.undo();
    expect(notes.deleted.keys, [1]);
  });

  scenario('a failed delete is counted and keeps the offer', (
    tester,
    cubit,
  ) async {
    await cubit.delete([1]);
    notes.deleteFailure = FailureKind.saveFailed;

    expect(await cubit.delete([2]), isFalse);

    expect(pending(cubit).noteIds, [1]);
    expect(cubit.state.deleteFailureCount, 1);
    await pass(tester, window);
    expect(cubit.state.deleteFailureCount, 1);
  });

  scenario('a failed Undo is offered again for five seconds', (
    tester,
    cubit,
  ) async {
    await cubit.delete([1]);
    await pass(tester, const Duration(seconds: 3));
    notes.restoreFailure = FailureKind.saveFailed;

    await cubit.undo();

    expect(pending(cubit).undoFailureCount, 1);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window);
    expect(cubit.state, isA<NoteDeletionIdleState>());
  });

  scenario('clear withdraws the offer', (tester, cubit) async {
    await cubit.delete([1]);

    cubit.clear();

    expect(cubit.state, isA<NoteDeletionIdleState>());
    await cubit.undo();
    expect(notes.deleted, hasLength(1));
  });

  scenario('one delete can take several notes and Undo restores them all', (
    tester,
    cubit,
  ) async {
    expect(await cubit.delete([1, 2]), isTrue);
    expect(pending(cubit).noteIds, [1, 2]);
    expect(notes.deleted.keys, [1, 2]);

    await cubit.undo();

    expect(notes.deleted, isEmpty);
    expect(notes.items, hasLength(3));
  });

  scenario('every offer has a newer offerId', (tester, cubit) async {
    await cubit.delete([1]);
    final first = pending(cubit).offerId;

    await cubit.delete([2]);

    expect(pending(cubit).offerId, greaterThan(first));
  });

  scenario('a delete finishing after clear does not bring the offer back', (
    tester,
    cubit,
  ) async {
    final hold = notes.holdDelete = Completer<void>();

    final deleting = cubit.delete([1]);
    cubit.clear();
    hold.complete();
    await deleting;

    expect(cubit.state, isA<NoteDeletionIdleState>());
  });
}
