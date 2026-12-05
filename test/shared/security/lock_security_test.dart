import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/preferences_handler.dart';
import 'package:my_hub/handlers/secure_storage_handler.dart';
import 'package:my_hub/shared/security/data/repositories/lock_repository_impl.dart';
import 'package:my_hub/shared/security/data/repositories/pbkdf2_pin_hasher.dart';
import 'package:my_hub/shared/security/domain/entities/lock_after.dart';
import 'package:my_hub/shared/security/domain/entities/lock_settings.dart';
import 'package:my_hub/shared/security/domain/entities/pin_check.dart';
import 'package:my_hub/shared/security/domain/usecases/should_lock_after_background.dart';
import 'package:my_hub/shared/security/domain/usecases/unlock_with_biometrics.dart';
import 'package:my_hub/shared/security/domain/usecases/verify_pin.dart';

import '../../support/fakes.dart';

const _repository = LockRepositoryImpl(
  PreferencesHandler(),
  SecureStorageHandler(),
);

class _NoDeleting extends SecureStorageHandler {
  const _NoDeleting();

  @override
  Future<void> delete(String key) async => throw Exception('keystore');

  @override
  Future<void> deleteAll() async => throw Exception('keystore');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<T> valueOf<T>(Future<Result<T>> result) async =>
      switch (await result) {
        Success(:final value) => value,
        Failed(:final failure) => fail('failed: ${failure.exception}'),
      };

  test('waits double every five wrong PINs, up to 15 minutes', () {
    final waits = [
      for (var count = 5; count <= 40; count += 5)
        VerifyPin.waitAfter(count)!.inSeconds,
    ];

    expect(waits, [30, 60, 120, 240, 480, 900, 900, 900]);
    expect(VerifyPin.waitAfter(4), isNull);
    expect(VerifyPin.waitAfter(5000), VerifyPin.longestWait);
  });

  group('verifying', () {
    late TestClock clock;
    late VerifyPin verify;

    setUp(() {
      seedFinishedOwner(pin: '1234');
      clock = TestClock();
      verify = VerifyPin(_repository, FakePinHasher(), clock.call);
    });

    Future<PinCheck> enter(String pin) => valueOf(verify(pin));

    test('the fifth wrong PIN blocks even the right one', () async {
      for (var tries = 4; tries >= 1; tries--) {
        expect((await enter('0000') as PinRejected).triesLeft, tries);
      }
      expect(await enter('0000'), isA<PinBlocked>());
      expect(await enter('1234'), isA<PinBlocked>());

      clock.advance(const Duration(seconds: 30));
      expect(await enter('1234'), isA<PinAccepted>());
      expect((await enter('0000') as PinRejected).triesLeft, 4);
    });

    test('the tenth wrong PIN waits a minute', () async {
      for (var attempt = 0; attempt < 5; attempt++) {
        await enter('0000');
      }
      clock.advance(const Duration(seconds: 30));
      for (var attempt = 0; attempt < 4; attempt++) {
        await enter('0000');
      }

      final blocked = await enter('0000') as PinBlocked;

      expect(blocked.waitUntil.difference(clock.now).inSeconds, 60);
    });

    test('moving the clock back cannot stretch a wait', () async {
      for (var attempt = 0; attempt < 5; attempt++) {
        await enter('0000');
      }
      clock.advance(const Duration(days: -1));

      final blocked = await enter('1234') as PinBlocked;

      expect(blocked.waitUntil.difference(clock.now).inSeconds, 30);
    });

    test('a biometric cannot skip a wait', () async {
      for (var attempt = 0; attempt < 5; attempt++) {
        await enter('0000');
      }
      final biometrics = FakeBiometrics()..succeeds = true;
      final unlock = UnlockWithBiometrics(_repository, biometrics, clock.call);

      expect(await valueOf(unlock('reason')), isFalse);
      expect(biometrics.prompts, 0);
    });
  });

  group('a failing store', () {
    const broken = LockRepositoryImpl(PreferencesHandler(), _NoDeleting());

    test('leaves the app closed when a reset cannot wipe', () async {
      seedFinishedOwner(pin: '1234');

      expect(await broken.eraseAll(), isA<Failed<void>>());
      expect((await valueOf(_repository.load())).isEnabled, isTrue);
    });

    test('keeps the old PIN when a change cannot be saved', () async {
      seedFinishedOwner(pin: '1234');

      final saved = await broken.savePin(FakePinHasher.record('9999'));

      expect(saved, isA<Failed<void>>());
      final record = await valueOf(_repository.readPinRecord());
      expect(await FakePinHasher().matches('1234', record), isTrue);
    });

    test('keeps the lock on when it cannot be disabled', () async {
      seedFinishedOwner(pin: '1234');

      expect(await broken.disable(), isA<Failed<void>>());
      expect((await valueOf(_repository.load())).isEnabled, isTrue);
    });
  });

  test('a first PIN never inherits an old biometric choice', () async {
    seedStorage(
      preferences: {'installed': true},
      secure: {SecureKeys.biometricEnabled: 'true'},
    );

    await valueOf(_repository.savePin(FakePinHasher.record('1234')));

    expect((await valueOf(_repository.load())).isBiometricEnabled, isFalse);
  });

  group('repository', () {
    test('stores no trace of the PIN itself', () async {
      emptyStorage();
      const hasher = Pbkdf2PinHasher(iterations: 10);
      await valueOf(_repository.load());
      await valueOf(_repository.savePin(await hasher.create('4821')));

      final stored = await const FlutterSecureStorage().readAll();

      expect(stored.keys, [SecureKeys.pinRecord]);
      expect(stored.values.single, isNot(contains('4821')));
    });

    test('refuses to load as unlocked when the PIN record is gone', () async {
      seedStorage(preferences: {'installed': true, 'lockEnabled': true});

      expect(await _repository.load(), isA<Failed<LockSettings>>());
    });

    test('refuses to load when the PIN record is damaged', () async {
      seedStorage(
        preferences: {'installed': true, 'lockEnabled': true},
        secure: {SecureKeys.pinRecord: 'not json'},
      );

      expect(await _repository.load(), isA<Failed<LockSettings>>());
    });

    test('a new install wipes what an old one left in the keychain', () async {
      seedStorage(secure: {SecureKeys.pinRecord: 'old'});

      final settings = await valueOf(_repository.load());

      expect(settings.isEnabled, isFalse);
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    });
  });

  test('the hasher salts every record and recognises only its PIN', () async {
    const hasher = Pbkdf2PinHasher(iterations: 10);
    final first = await hasher.create('1234');
    final second = await hasher.create('1234');

    expect(first.hash, isNot(second.hash));
    expect(await hasher.matches('1234', first), isTrue);
    expect(await hasher.matches('1235', first), isFalse);
  });

  test('locks after the chosen time, or if the clock went backwards', () {
    final clock = TestClock();
    final shouldLock = ShouldLockAfterBackground(clock.call);
    bool after(Duration away) => shouldLock(
      hiddenAt: clock.now.subtract(away),
      lockAfter: LockAfter.fiveMinutes,
    );

    expect(after(const Duration(minutes: 4, seconds: 59)), isFalse);
    expect(after(const Duration(minutes: 5)), isTrue);
    expect(after(const Duration(minutes: -1)), isTrue);
  });
}
