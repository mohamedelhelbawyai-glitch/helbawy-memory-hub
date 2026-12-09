import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/usecases/delete_notes.dart';
import '../../domain/usecases/restore_notes.dart';

part 'note_deletion_state.dart';

/// Deleting a list of notes and taking it back. It outlives the screens, so Undo
/// survives navigation and locking.
class NoteDeletionCubit extends Cubit<NoteDeletionState> {
  NoteDeletionCubit({
    required this._deleteNotes,
    required this._restoreNotes,
    required this._clock,
  }) : super(const NoteDeletionIdleState());

  final DeleteNotes _deleteNotes;
  final RestoreNotes _restoreNotes;
  final Clock _clock;
  Timer? _expiry;
  bool _isRestoring = false;
  int _offers = 0;

  /// Grows with every [clear], so a delete that was under way when the offer
  /// was withdrawn does not bring it back.
  int _generation = 0;

  /// Completes with whether the notes were deleted. A new delete replaces
  /// the earlier offer to undo.
  Future<bool> delete(List<int> noteIds) async {
    if (noteIds.isEmpty) return false;
    final generation = _generation;
    final result = await _deleteNotes(noteIds);
    if (isClosed) return result is Success;
    if (generation != _generation) return result is Success;
    if (result is Failed) {
      emit(state.withDeleteFailure());
      return false;
    }
    _offerUndo(noteIds, offerId: ++_offers);
    return true;
  }

  Future<void> undo() async {
    final offer = state;
    if (offer is! NoteDeletionPendingState || _isRestoring) return;
    if (!_clock().isBefore(offer.deadline)) return expire();
    _isRestoring = true;
    _expiry?.cancel();
    final result = await _restoreNotes(offer.noteIds);
    _isRestoring = false;
    if (isClosed) return;
    // A newer delete or a reset has taken over meanwhile; a failure of this
    // Undo is still reported, since those notes stay deleted.
    if (!identical(state, offer)) {
      if (result is Failed) emit(state.withDeleteFailure());
      return;
    }
    if (result is Failed) {
      _offerUndo(
        offer.noteIds,
        offerId: offer.offerId,
        failures: offer.undoFailureCount + 1,
      );
    } else {
      emit(
        NoteDeletionRestoredState(
          offer.noteIds,
          deleteFailureCount: offer.deleteFailureCount,
        ),
      );
    }
  }

  /// Withdraws the offer when its time is up.
  void expire() => clear();

  /// Withdraws any offer to undo.
  void clear() {
    _generation++;
    _expiry?.cancel();
    emit(NoteDeletionIdleState(deleteFailureCount: state.deleteFailureCount));
  }

  void _offerUndo(List<int> noteIds, {int failures = 0, required int offerId}) {
    _expiry?.cancel();
    _expiry = Timer(DeleteNotes.undoWindow, expire);
    emit(
      NoteDeletionPendingState(
        noteIds: noteIds,
        deadline: _clock().add(DeleteNotes.undoWindow),
        undoFailureCount: failures,
        deleteFailureCount: state.deleteFailureCount,
        offerId: offerId,
      ),
    );
  }

  @override
  Future<void> close() {
    _expiry?.cancel();
    return super.close();
  }
}
