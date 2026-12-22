import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/usecases/delete_learning_topic.dart';
import '../../domain/usecases/restore_learning_topic.dart';

part 'learning_topic_deletion_state.dart';

/// Deleting a learning topic and taking it back. It outlives the screens, so
/// Undo survives navigation and locking.
class LearningTopicDeletionCubit extends Cubit<LearningTopicDeletionState> {
  LearningTopicDeletionCubit({
    required this._deleteTopic,
    required this._restoreTopic,
    required this._clock,
  }) : super(const LearningTopicDeletionIdleState());

  final DeleteLearningTopic _deleteTopic;
  final RestoreLearningTopic _restoreTopic;
  final Clock _clock;
  Timer? _expiry;
  bool _isDeleting = false;
  bool _isRestoring = false;
  int _offers = 0;

  /// Grows with every [clear], so a delete that was under way when the offer
  /// was withdrawn does not bring it back.
  int _generation = 0;

  /// Completes with whether the topic was deleted and can be undone. Ignored
  /// while another delete runs. A new delete replaces the earlier offer.
  Future<bool> delete(int topicId) async {
    if (_isDeleting) return false;
    _isDeleting = true;
    final generation = _generation;
    final result = await _deleteTopic(topicId);
    _isDeleting = false;
    if (isClosed || generation != _generation) return false;
    if (result is Failed) {
      emit(state.withDeleteFailure());
      return false;
    }
    _offerUndo(topicId, offerId: ++_offers);
    return true;
  }

  Future<void> undo() async {
    final offer = state;
    if (offer is! LearningTopicDeletionPendingState || _isRestoring) return;
    if (!_clock().isBefore(offer.deadline)) return expire();
    _isRestoring = true;
    _expiry?.cancel();
    final result = await _restoreTopic(offer.topicId);
    _isRestoring = false;
    if (isClosed) return;
    // A newer delete or a reset has taken over meanwhile; a failure of this
    // Undo is still reported, since that topic stays deleted.
    if (!identical(state, offer)) {
      if (result is Failed) emit(state.withDeleteFailure());
      return;
    }
    if (result is Failed) {
      _offerUndo(
        offer.topicId,
        offerId: offer.offerId,
        failures: offer.undoFailureCount + 1,
      );
    } else {
      emit(
        LearningTopicDeletionRestoredState(
          offer.topicId,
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
    emit(
      LearningTopicDeletionIdleState(
        deleteFailureCount: state.deleteFailureCount,
      ),
    );
  }

  void _offerUndo(int topicId, {int failures = 0, required int offerId}) {
    _expiry?.cancel();
    _expiry = Timer(DeleteLearningTopic.undoWindow, expire);
    emit(
      LearningTopicDeletionPendingState(
        topicId: topicId,
        deadline: _clock().add(DeleteLearningTopic.undoWindow),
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
