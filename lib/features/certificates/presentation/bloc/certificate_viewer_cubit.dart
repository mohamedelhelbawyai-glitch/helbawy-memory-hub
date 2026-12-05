import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/certificate_file.dart';
import '../../domain/usecases/get_certificate.dart';
import '../../domain/usecases/watch_certificates.dart';

part 'certificate_viewer_state.dart';

/// The attached file of one certificate, full screen.
class CertificateViewerCubit extends Cubit<CertificateViewerState> {
  CertificateViewerCubit(
    this._id, {
    required this._getCertificate,
    required this._watchCertificates,
  }) : super(const CertificateViewerLoadingState());

  final int _id;
  final GetCertificate _getCertificate;
  final WatchCertificates _watchCertificates;
  StreamSubscription<void>? _changes;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchCertificates().listen((_) => _read());
    if (state is CertificateViewerErrorState) {
      emit(const CertificateViewerLoadingState());
    }
    await _read();
  }

  void reportUnreadable() {
    if (state case CertificateViewerReadyState(:final file)) {
      emit(CertificateViewerUnreadableState(fileName: file.name));
    }
  }

  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getCertificate(_id);
    if (isClosed || read != _reads) return;
    emit(switch (result) {
      Success(:final value) => _stateOf(value),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const CertificateViewerNotFoundState(),
      Failed(:final failure) => CertificateViewerErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  CertificateViewerState _stateOf(CertificateDetail detail) {
    final file = detail.certificate.file;
    return switch (detail.fileCondition) {
      ReadyFile(:final path) => CertificateViewerReadyState(file!, path),
      _ => CertificateViewerUnreadableState(fileName: file?.name),
    };
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
