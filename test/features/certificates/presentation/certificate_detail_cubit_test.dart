import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/usecases/get_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/open_verification_link.dart';
import 'package:my_hub/features/certificates/domain/usecases/share_certificate_file.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_detail_cubit.dart';

import '../../../support/certificate_fakes.dart';

void main() {
  late FakeCertificates certificates;
  late FakeSharing sharing;
  late FakeLinks links;

  setUp(() {
    certificates = FakeCertificates()
      ..items.add(aCertificate(file: aFile(), link: 'https://example.com'));
    sharing = FakeSharing();
    links = FakeLinks();
  });

  CertificateDetailCubit build([int id = 1]) {
    final cubit = CertificateDetailCubit(
      id,
      getCertificate: GetCertificate(certificates),
      watchCertificates: WatchCertificates(certificates),
      shareFile: ShareCertificateFile(sharing),
      openLink: OpenVerificationLink(links),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  CertificateDetailLoadedState loaded(CertificateDetailCubit cubit) =>
      cubit.state as CertificateDetailLoadedState;

  test('goes from initial through loading to loaded', () async {
    final cubit = build();
    expect(cubit.state, isA<CertificateDetailInitialState>());
    final states = <CertificateDetailState>[];
    cubit.stream.listen(states.add);

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<CertificateDetailLoadingState>(),
      isA<CertificateDetailLoadedState>(),
    ]);
  });

  test('an unknown certificate is gone', () async {
    final cubit = build(9);

    await cubit.load();

    expect(cubit.state, isA<CertificateDetailNotFoundState>());
  });

  test('a read failure can be retried', () async {
    certificates.isUnreadable = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state, isA<CertificateDetailErrorState>());

    certificates.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<CertificateDetailLoadedState>());
  });

  test('reloads after a change', () async {
    final cubit = build();
    await cubit.load();

    certificates.items.clear();
    certificates.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<CertificateDetailNotFoundState>());
  });

  test('shares the file and opens the link', () async {
    final cubit = build();
    await cubit.load();

    await cubit.share(null);
    await cubit.openLink();

    expect(sharing.shared.single.$1, '/nowhere/proof.jpg');
    expect(links.opened.single, Uri.parse('https://example.com'));
    expect(loaded(cubit).actionFailureCount, 0);
  });

  test('every failed action is counted', () async {
    final cubit = build();
    await cubit.load();
    sharing.fails = true;
    links.fails = true;

    await cubit.share(null);
    expect(loaded(cubit).failedAction, CertificateAction.share);
    await cubit.openLink();

    expect(loaded(cubit).failedAction, CertificateAction.openLink);
    expect(loaded(cubit).actionFailureCount, 2);
  });

  test('a file that cannot be rendered is no longer shared', () async {
    final cubit = build();
    await cubit.load();

    cubit.reportUnreadable();
    await cubit.share(null);
    expect(loaded(cubit).detail.fileCondition, isA<UnavailableFile>());
    certificates.notifyChanged();
    await pumpEventQueue();

    expect(loaded(cubit).detail.fileCondition, isA<UnavailableFile>());
    expect(sharing.shared, isEmpty);
  });

  test('stops listening when closed', () async {
    final cubit = build();
    await cubit.load();

    await cubit.close();

    expect(certificates.listeners, 0);
  });
}
