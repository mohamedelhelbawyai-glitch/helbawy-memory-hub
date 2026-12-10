import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/usecases/delete_goal.dart';
import '../../domain/usecases/restore_goal.dart';

part 'goal_deletion_state.dart';

/// Deleting a goal and taking it back. It outlives the screens, so Undo
/// survives navigation and locking.
class GoalDeletionCubit extends Cubit<GoalDeletionState> {
  GoalDeletionCubit({
    required this._deleteGoal,
    required this._restoreGoal,
    required this._clock,
  }) : super(const GoalDeletionIdleState());

  final DeleteGoal _deleteGoal;
  final RestoreGoal _restoreGoal;
  final Clock _clock;
  Timer? _expiry;
  bool _isDeleting = false;
  bool _isRestoring = false;
  int _offers = 0;

  /// Grows with every [clear], so a delete that was under way when the offer
  /// was withdrawn does not bring it back.
  int _generation = 0;

  /// Completes with whether the goal was deleted and can be undone. Ignored
  /// while another delete runs. A new delete replaces the earlier offer.
  Future<bool> delete(int goalId) async {
    if (_isDeleting) return false;
    _isDeleting = true;
    final generation = _generation;
    final result = await _deleteGoal(goalId);
    _isDeleting = false;
    if (isClosed || generation != _generation) return false;
    if (result is Failed) {
      emit(state.withDeleteFailure());
      return false;
    }
    _offerUndo(goalId, offerId: ++_offers);
    return true;
  }

  Future<void> undo() async {
    final offer = state;
    if (offer is! GoalDeletionPendingState || _isRestoring) return;
    if (!_clock().isBefore(offer.deadline)) return expire();
    _isRestoring = true;
    _expiry?.cancel();
    final result = await _restoreGoal(offer.goalId);
    _isRestoring = false;
    if (isClosed) return;
    // A newer delete or a reset has taken over meanwhile; a failure of this
    // Undo is still reported, since that goal stays deleted.
    if (!identical(state, offer)) {
      if (result is Failed) emit(state.withDeleteFailure());
      return;
    }
    if (result is Failed) {
      _offerUndo(
        offer.goalId,
        offerId: offer.offerId,
        failures: offer.undoFailureCount + 1,
      );
    } else {
      emit(
        GoalDeletionRestoredState(
          offer.goalId,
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
    emit(GoalDeletionIdleState(deleteFailureCount: state.deleteFailureCount));
  }

  void _offerUndo(int goalId, {int failures = 0, required int offerId}) {
    _expiry?.cancel();
    _expiry = Timer(DeleteGoal.undoWindow, expire);
    emit(
      GoalDeletionPendingState(
        goalId: goalId,
        deadline: _clock().add(DeleteGoal.undoWindow),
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
