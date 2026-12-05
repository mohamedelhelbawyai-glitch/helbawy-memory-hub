import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/usecases/load_certificates.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificates_list_cubit.dart';

import '../../../support/certificate_fakes.dart';

void main() {
  late FakeCertificates certificates;
  late CertificatesListCubit cubit;
  late List<CertificatesListState> states;

  setUp(() {
    certificates = FakeCertificates();
    cubit = CertificatesListCubit(
      loadCertificates: LoadCertificates(certificates),
      watchCertificates: WatchCertificates(certificates),
    );
    states = [];
    cubit.stream.listen(states.add);
  });
  tearDown(() => cubit.close());

  test('goes from initial through loading to empty', () async {
    expect(cubit.state, isA<CertificatesListInitialState>());

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<CertificatesListLoadingState>(),
      isA<CertificatesListEmptyState>(),
    ]);
  });

  test('loads the certificates', () async {
    certificates.items.add(aCertificate());

    await cubit.load();

    expect(
      (cubit.state as CertificatesListLoadedState).certificates,
      hasLength(1),
    );
  });

  test('shows a failure, never emptiness, and retries', () async {
    certificates.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<CertificatesListErrorState>());

    certificates.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<CertificatesListEmptyState>());
    expect(certificates.listeners, 1);
  });

  test('reloads on a change while keeping the rows', () async {
    certificates.items.add(aCertificate());
    await cubit.load();
    await pumpEventQueue();
    states.clear();

    certificates.items.add(aCertificate(id: 2));
    certificates.notifyChanged();
    await pumpEventQueue();

    expect(states, [isA<CertificatesListLoadedState>()]);
  });

  test('stops listening when closed', () async {
    await cubit.load();

    await cubit.close();

    expect(certificates.listeners, 0);
  });
}
