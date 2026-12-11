import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/usecases/delete_skill.dart';
import '../../domain/usecases/restore_skill.dart';

part 'skill_deletion_state.dart';

/// Deleting a skill and taking it back. It outlives the screens, so Undo
/// survives navigation and locking.
class SkillDeletionCubit extends Cubit<SkillDeletionState> {
  SkillDeletionCubit({
    required this._deleteSkill,
    required this._restoreSkill,
    required this._clock,
  }) : super(const SkillDeletionIdleState());

  final DeleteSkill _deleteSkill;
  final RestoreSkill _restoreSkill;
  final Clock _clock;
  Timer? _expiry;
  bool _isDeleting = false;
  bool _isRestoring = false;
  int _offers = 0;

  /// Grows with every [clear], so a delete that was under way when the offer
  /// was withdrawn does not bring it back.
  int _generation = 0;

  /// Completes with whether the skill was deleted and can be undone. Ignored
  /// while another delete runs. A new delete replaces the earlier offer.
  Future<bool> delete(int skillId) async {
    if (_isDeleting) return false;
    _isDeleting = true;
    final generation = _generation;
    final result = await _deleteSkill(skillId);
    _isDeleting = false;
    if (isClosed || generation != _generation) return false;
    if (result is Failed) {
      emit(state.withDeleteFailure());
      return false;
    }
    _offerUndo(skillId, offerId: ++_offers);
    return true;
  }

  Future<void> undo() async {
    final offer = state;
    if (offer is! SkillDeletionPendingState || _isRestoring) return;
    if (!_clock().isBefore(offer.deadline)) return expire();
    _isRestoring = true;
    _expiry?.cancel();
    final result = await _restoreSkill(offer.skillId);
    _isRestoring = false;
    if (isClosed) return;
    // A newer delete or a reset has taken over meanwhile; a failure of this
    // Undo is still reported, since that skill stays deleted.
    if (!identical(state, offer)) {
      if (result is Failed) emit(state.withDeleteFailure());
      return;
    }
    if (result is Failed) {
      _offerUndo(
        offer.skillId,
        offerId: offer.offerId,
        failures: offer.undoFailureCount + 1,
      );
    } else {
      emit(
        SkillDeletionRestoredState(
          offer.skillId,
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
    emit(SkillDeletionIdleState(deleteFailureCount: state.deleteFailureCount));
  }

  void _offerUndo(int skillId, {int failures = 0, required int offerId}) {
    _expiry?.cancel();
    _expiry = Timer(DeleteSkill.undoWindow, expire);
    emit(
      SkillDeletionPendingState(
        skillId: skillId,
        deadline: _clock().add(DeleteSkill.undoWindow),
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
