import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../domain/usecases/load_linkable_certificates.dart';

part 'linkable_certificates_state.dart';

/// The certificates offered in the "Link certificates" sheet, read afresh each
/// time the sheet opens.
class LinkableCertificatesCubit extends Cubit<LinkableCertificatesState> {
  LinkableCertificatesCubit({required this._loadCertificates})
    : super(const LinkableCertificatesInitialState());

  final LoadLinkableCertificates _loadCertificates;

  /// Also the retry after an error.
  Future<void> load() async {
    emit(const LinkableCertificatesLoadingState());
    final result = await _loadCertificates();
    if (isClosed) return;
    emit(switch (result) {
      Success(value: []) => const LinkableCertificatesEmptyState(),
      Success(:final value) => LinkableCertificatesLoadedState(value),
      Failed(:final failure) => LinkableCertificatesErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }
}
