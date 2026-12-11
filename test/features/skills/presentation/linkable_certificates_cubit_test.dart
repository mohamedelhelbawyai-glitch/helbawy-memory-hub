import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/usecases/load_linkable_certificates.dart';
import 'package:my_hub/features/skills/presentation/bloc/linkable_certificates_cubit.dart';

import '../../../support/skill_fakes.dart';

void main() {
  late FakeCertificateLookup lookup;
  late LinkableCertificatesCubit cubit;

  setUp(() {
    lookup = FakeCertificateLookup();
    cubit = LinkableCertificatesCubit(
      loadCertificates: LoadLinkableCertificates(lookup),
    );
  });
  tearDown(() => cubit.close());

  test('goes from initial through loading to the certificates', () async {
    lookup.certificates.add(aCertificateReference(id: 7));
    final hold = lookup.holdReads = Completer<void>();
    expect(cubit.state, isA<LinkableCertificatesInitialState>());

    final loading = cubit.load();
    expect(cubit.state, isA<LinkableCertificatesLoadingState>());
    hold.complete();
    await loading;

    expect(
      cubit.state,
      LinkableCertificatesLoadedState([aCertificateReference(id: 7)]),
    );
  });

  test('no certificates is empty', () async {
    await cubit.load();

    expect(cubit.state, isA<LinkableCertificatesEmptyState>());
  });

  test('a read failure is an error that can be retried', () async {
    lookup.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<LinkableCertificatesErrorState>());

    lookup
      ..isUnreadable = false
      ..certificates.add(aCertificateReference());
    await cubit.load();

    expect(cubit.state, isA<LinkableCertificatesLoadedState>());
  });

  test('reads again each time it loads', () async {
    await cubit.load();
    lookup.certificates.add(aCertificateReference(id: 8));
    await cubit.load();

    expect(lookup.reads, 2);
    expect(
      (cubit.state as LinkableCertificatesLoadedState).certificates.single.id,
      8,
    );
  });
}
