import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/bloc/home_certificates_cubit.dart';

import '../../support/certificate_fakes.dart';

void main() {
  late FakeCount count;
  late HomeCertificatesCubit cubit;

  setUp(() {
    count = FakeCount();
    cubit = HomeCertificatesCubit(count);
  });
  tearDown(() => cubit.close());

  Future<void> emit(Result<int> result) async {
    count.watches.last.add(result);
    await pumpEventQueue();
  }

  test('starts untouched, then loads', () async {
    expect(cubit.state, isA<HomeCertificatesInitialState>());

    cubit.load();

    expect(cubit.state, isA<HomeCertificatesLoadingState>());
  });

  test('follows the count', () async {
    cubit.load();

    await emit(const Success(0));
    expect(cubit.state, isA<HomeCertificatesEmptyState>());

    await emit(const Success(3));
    expect(cubit.state, const HomeCertificatesLoadedState(3));
  });

  test('reports a failure and retries by listening again', () async {
    cubit.load();
    await emit(const Failed(Failure(FailureKind.storageUnreadable)));
    expect(cubit.state, isA<HomeCertificatesErrorState>());

    cubit.load();
    await emit(const Success(1));

    expect(cubit.state, const HomeCertificatesLoadedState(1));
    expect(count.watches, hasLength(2));
    expect(count.watches.first.hasListener, isFalse);
  });

  test('stops listening when closed', () async {
    cubit.load();

    await cubit.close();

    expect(count.watches.single.hasListener, isFalse);
  });
}
