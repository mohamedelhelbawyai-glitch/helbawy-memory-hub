import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/usecases/get_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_viewer_cubit.dart';

import '../../../support/certificate_fakes.dart';

void main() {
  late FakeCertificates certificates;

  setUp(() {
    certificates = FakeCertificates()..items.add(aCertificate(file: aFile()));
  });

  CertificateViewerCubit build([int id = 1]) {
    final cubit = CertificateViewerCubit(
      id,
      getCertificate: GetCertificate(certificates),
      watchCertificates: WatchCertificates(certificates),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('loads the file', () async {
    final cubit = build();
    expect(cubit.state, isA<CertificateViewerLoadingState>());

    await cubit.load();

    expect(
      (cubit.state as CertificateViewerReadyState).path,
      '/nowhere/proof.jpg',
    );
  });

  test('an unavailable or unrenderable file cannot be opened', () async {
    final cubit = build();
    await cubit.load();
    cubit.reportUnreadable();
    expect(cubit.state, isA<CertificateViewerUnreadableState>());

    certificates.conditions[1] = const UnavailableFile();
    certificates.notifyChanged();
    await pumpEventQueue();

    expect(
      cubit.state,
      const CertificateViewerUnreadableState(fileName: 'proof.jpg'),
    );
  });

  test('an unknown certificate is gone', () async {
    final cubit = build(9);

    await cubit.load();

    expect(cubit.state, isA<CertificateViewerNotFoundState>());
  });

  test('a read failure can be retried', () async {
    certificates.isUnreadable = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state, isA<CertificateViewerErrorState>());

    certificates.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<CertificateViewerReadyState>());
  });

  test('stops listening when closed', () async {
    final cubit = build();
    await cubit.load();

    await cubit.close();

    expect(certificates.listeners, 0);
  });
}
