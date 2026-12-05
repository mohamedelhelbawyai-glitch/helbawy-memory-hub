import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/usecases/load_certificates.dart';
import '../../domain/usecases/watch_certificates.dart';

part 'certificates_list_state.dart';

class CertificatesListCubit extends Cubit<CertificatesListState> {
  CertificatesListCubit({
    required this._loadCertificates,
    required this._watchCertificates,
  }) : super(const CertificatesListInitialState());

  final LoadCertificates _loadCertificates;
  final WatchCertificates _watchCertificates;
  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Reads the certificates, and again after every change. Also the retry.
  Future<void> load() async {
    _changes ??= _watchCertificates().listen((_) => _read());
    if (state is! CertificatesListLoadedState) {
      emit(const CertificatesListLoadingState());
    }
    await _read();
  }

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final result = await _loadCertificates();
    if (isClosed || read != _reads) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty =>
        const CertificatesListEmptyState(),
      Success(:final value) => CertificatesListLoadedState(value),
      Failed(:final failure) => CertificatesListErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
