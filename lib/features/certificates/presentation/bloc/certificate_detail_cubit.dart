import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/share_origin.dart';
import '../../domain/usecases/get_certificate.dart';
import '../../domain/usecases/open_verification_link.dart';
import '../../domain/usecases/share_certificate_file.dart';
import '../../domain/usecases/watch_certificates.dart';

part 'certificate_detail_state.dart';

/// One certificate and what can be done with it.
class CertificateDetailCubit extends Cubit<CertificateDetailState> {
  CertificateDetailCubit(
    this._id, {
    required this._getCertificate,
    required this._watchCertificates,
    required this._shareFile,
    required this._openLink,
  }) : super(const CertificateDetailInitialState());

  final int _id;
  final GetCertificate _getCertificate;
  final WatchCertificates _watchCertificates;
  final ShareCertificateFile _shareFile;
  final OpenVerificationLink _openLink;
  StreamSubscription<void>? _changes;

  /// The path of a file that could not be rendered, although it looked whole.
  String? _unreadablePath;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchCertificates().listen((_) => _read());
    if (state is! CertificateDetailLoadedState) {
      emit(const CertificateDetailLoadingState());
    }
    await _read();
  }

  Future<void> share(ShareOrigin? origin) async {
    if (state case CertificateDetailLoadedState(
      detail: CertificateDetail(
        :final certificate,
        fileCondition: ReadyFile(:final path),
      ),
    )) {
      await _perform(
        CertificateAction.share,
        _shareFile(path, certificate.file!.kind, origin),
      );
    }
  }

  Future<void> openLink() async {
    if (state case CertificateDetailLoadedState(:final detail)) {
      final link = detail.certificate.verificationLink;
      if (link == null) return;
      await _perform(CertificateAction.openLink, _openLink(link));
    }
  }

  void reportUnreadable() {
    if (state case final CertificateDetailLoadedState loaded) {
      if (loaded.detail.fileCondition case ReadyFile(:final path)) {
        _unreadablePath = path;
        emit(loaded.copyWith(detail: _withKnownDamage(loaded.detail)));
      }
    }
  }

  Future<void> _perform(
    CertificateAction action,
    Future<Result<void>> attempt,
  ) async {
    if (await attempt is! Failed || isClosed) return;
    if (state case final CertificateDetailLoadedState loaded) {
      emit(
        loaded.copyWith(
          failedAction: action,
          actionFailureCount: loaded.actionFailureCount + 1,
        ),
      );
    }
  }

  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getCertificate(_id);
    if (isClosed || read != _reads) return;
    emit(switch (result) {
      Success(:final value) => CertificateDetailLoadedState(
        _withKnownDamage(value),
      ),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const CertificateDetailNotFoundState(),
      Failed(:final failure) => CertificateDetailErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  CertificateDetail _withKnownDamage(CertificateDetail detail) =>
      switch (detail.fileCondition) {
        ReadyFile(:final path) when path == _unreadablePath =>
          CertificateDetail(detail.certificate, const UnavailableFile()),
        _ => detail,
      };

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
