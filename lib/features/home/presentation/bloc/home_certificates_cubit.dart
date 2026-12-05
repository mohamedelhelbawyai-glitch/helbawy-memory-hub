import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/certificate_count/domain/certificate_count.dart';

part 'home_certificates_state.dart';

/// The number of certificates shown on Home.
class HomeCertificatesCubit extends Cubit<HomeCertificatesState> {
  HomeCertificatesCubit(this._count)
    : super(const HomeCertificatesInitialState());

  final CertificateCount _count;
  StreamSubscription<Result<int>>? _subscription;

  /// Follows the count. Also the retry after an error.
  void load() {
    emit(const HomeCertificatesLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _count.watch().listen((result) => emit(_stateOf(result)));
  }

  HomeCertificatesState _stateOf(Result<int> result) => switch (result) {
    Success(value: 0) => const HomeCertificatesEmptyState(),
    Success(:final value) => HomeCertificatesLoadedState(value),
    Failed(:final failure) => HomeCertificatesErrorState(
      message: failure.kind.name,
      exception: failure.exception,
      stackTrace: failure.stackTrace,
    ),
  };

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
