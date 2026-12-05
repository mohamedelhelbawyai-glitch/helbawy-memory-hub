import 'dart:async';

import '../../../../core/result.dart';
import '../../../../shared/certificate_count/domain/certificate_count.dart';
import '../../domain/repositories/certificate_repository.dart';

final class CertificateCountImpl implements CertificateCount {
  const CertificateCountImpl(this._certificates);

  final CertificateRepository _certificates;

  @override
  Stream<Result<int>> watch() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<int>> counts;
    Future<void> emit() async {
      final count = await _certificates.count();
      if (!counts.isClosed) counts.add(count);
    }

    counts = StreamController(
      onListen: () {
        changes = _certificates.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return counts.stream;
  }
}
