import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/usecases/delete_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/restore_certificate.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_deletion_cubit.dart';
import 'package:my_hub/utils/style/app_motion.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';

void main() {
  const window = DeleteCertificate.undoWindow;

  late FakeCertificates certificates;
  late TestClock clock;

  CertificateDeletionCubit build() => CertificateDeletionCubit(
    deleteCertificate: DeleteCertificate(certificates),
    restoreCertificate: RestoreCertificate(certificates),
    clock: clock.call,
  );

  setUp(() {
    certificates = FakeCertificates()
      ..items.addAll([aCertificate(), aCertificate(id: 2)]);
    clock = TestClock();
  });

  /// Runs with fake timers, which `testWidgets` provides.
  void scenario(
    String name,
    Future<void> Function(WidgetTester tester, CertificateDeletionCubit cubit)
    body,
  ) => testWidgets(name, (tester) async {
    final cubit = build();
    await body(tester, cubit);
    await cubit.close();
  });

  CertificateDeletionPendingState pending(CertificateDeletionCubit cubit) =>
      cubit.state as CertificateDeletionPendingState;

  Future<void> pass(WidgetTester tester, Duration duration) async {
    clock.advance(duration);
    await tester.pump(duration);
  }

  test('the line lasts as long as the offer', () {
    expect(AppMotion.undo, window);
  });

  scenario('offers Undo for five seconds', (tester, cubit) async {
    expect(cubit.state, isA<CertificateDeletionIdleState>());

    expect(await cubit.delete(1), isTrue);

    expect(pending(cubit).certificateId, 1);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window - const Duration(milliseconds: 1));
    expect(cubit.state, isA<CertificateDeletionPendingState>());
    await pass(tester, const Duration(milliseconds: 1));
    expect(cubit.state, isA<CertificateDeletionIdleState>());
  });

  scenario('Undo restores the certificate', (tester, cubit) async {
    await cubit.delete(1);

    await cubit.undo();

    expect(
      cubit.state,
      isA<CertificateDeletionRestoredState>().having(
        (state) => state.certificateId,
        'id',
        1,
      ),
    );
    expect(certificates.deleted, isEmpty);
    await tester.pump(window);
    expect(cubit.state, isA<CertificateDeletionRestoredState>());
  });

  scenario('Undo after the deadline does nothing', (tester, cubit) async {
    await cubit.delete(1);
    clock.advance(window);

    await cubit.undo();

    expect(cubit.state, isA<CertificateDeletionIdleState>());
    expect(certificates.deleted, hasLength(1));
  });

  scenario('a newer delete replaces the offer', (tester, cubit) async {
    await cubit.delete(1);
    await pass(tester, const Duration(seconds: 3));

    await cubit.delete(2);
    await pass(tester, const Duration(seconds: 3));

    expect(pending(cubit).certificateId, 2);
    await cubit.undo();
    expect(certificates.deleted.keys, [1]);
  });

  scenario('a failed delete is counted and keeps the offer', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    certificates.deleteFailure = FailureKind.saveFailed;

    expect(await cubit.delete(2), isFalse);

    expect(pending(cubit).certificateId, 1);
    expect(cubit.state.deleteFailureCount, 1);
    await pass(tester, window);
    expect(cubit.state.deleteFailureCount, 1);
  });

  scenario('a failed Undo is offered again for five seconds', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    await pass(tester, const Duration(seconds: 3));
    certificates.restoreFailure = FailureKind.saveFailed;

    await cubit.undo();

    expect(pending(cubit).undoFailureCount, 1);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window);
    expect(cubit.state, isA<CertificateDeletionIdleState>());
  });

  scenario('clear withdraws the offer', (tester, cubit) async {
    await cubit.delete(1);

    cubit.clear();

    expect(cubit.state, isA<CertificateDeletionIdleState>());
    await cubit.undo();
    expect(certificates.deleted, hasLength(1));
  });
}
