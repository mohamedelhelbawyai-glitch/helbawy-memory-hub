import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../domain/usecases/delete_certificate.dart';
import '../../domain/usecases/restore_certificate.dart';

part 'certificate_deletion_state.dart';

/// Deleting a certificate and taking it back. It outlives the screens, so Undo
/// survives navigation and locking.
class CertificateDeletionCubit extends Cubit<CertificateDeletionState> {
  CertificateDeletionCubit({
    required this._deleteCertificate,
    required this._restoreCertificate,
    required this._clock,
  }) : super(const CertificateDeletionIdleState());

  final DeleteCertificate _deleteCertificate;
  final RestoreCertificate _restoreCertificate;
  final Clock _clock;
  Timer? _expiry;
  bool _isRestoring = false;

  /// Completes with whether the certificate was deleted. A new delete replaces
  /// the earlier offer to undo.
  Future<bool> delete(int certificateId) async {
    final result = await _deleteCertificate(certificateId);
    if (isClosed) return result is Success;
    if (result is Failed) {
      emit(state.withDeleteFailure());
      return false;
    }
    _offerUndo(certificateId);
    return true;
  }

  Future<void> undo() async {
    final offer = state;
    if (offer is! CertificateDeletionPendingState || _isRestoring) return;
    if (!_clock().isBefore(offer.deadline)) return expire();
    _isRestoring = true;
    _expiry?.cancel();
    final result = await _restoreCertificate(offer.certificateId);
    _isRestoring = false;
    // A newer delete or a reset has taken over meanwhile.
    if (isClosed || !identical(state, offer)) return;
    if (result is Failed) {
      _offerUndo(offer.certificateId, failures: offer.undoFailureCount + 1);
    } else {
      emit(
        CertificateDeletionRestoredState(
          offer.certificateId,
          deleteFailureCount: offer.deleteFailureCount,
        ),
      );
    }
  }

  /// Withdraws the offer when its time is up.
  void expire() => clear();

  /// Withdraws any offer to undo.
  void clear() {
    _expiry?.cancel();
    emit(
      CertificateDeletionIdleState(
        deleteFailureCount: state.deleteFailureCount,
      ),
    );
  }

  void _offerUndo(int certificateId, {int failures = 0}) {
    _expiry?.cancel();
    _expiry = Timer(DeleteCertificate.undoWindow, expire);
    emit(
      CertificateDeletionPendingState(
        certificateId: certificateId,
        deadline: _clock().add(DeleteCertificate.undoWindow),
        undoFailureCount: failures,
        deleteFailureCount: state.deleteFailureCount,
      ),
    );
  }

  @override
  Future<void> close() {
    _expiry?.cancel();
    return super.close();
  }
}
