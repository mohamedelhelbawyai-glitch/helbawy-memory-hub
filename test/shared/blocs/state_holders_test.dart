import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:my_hub/app/di/service_locator.dart';
import 'package:my_hub/features/app_lock/presentation/bloc/pin_entry_bloc.dart';
import 'package:my_hub/handlers/preferences_handler.dart';
import 'package:my_hub/handlers/secure_storage_handler.dart';
import 'package:my_hub/shared/blocs/app_lock/app_lock_bloc.dart';
import 'package:my_hub/shared/blocs/settings/settings_cubit.dart';
import 'package:my_hub/shared/preferences/domain/entities/app_preferences.dart';
import 'package:my_hub/shared/security/domain/entities/lock_after.dart';

import '../../support/certificate_fakes.dart';
import '../../support/fakes.dart';

/// Reads work; every write fails, as with a full or broken store.
class _ReadOnlyPreferences extends PreferencesHandler {
  const _ReadOnlyPreferences();

  @override
  Future<void> writeString(String key, String value) async =>
      throw StateError('read only');

  @override
  Future<void> writeInt(String key, int value) async =>
      throw StateError('read only');
}

class _SlowRead extends SecureStorageHandler {
  _SlowRead();

  Completer<void>? hold;

  @override
  Future<String?> read(String key) async {
    await hold?.future;
    return super.read(key);
  }
}

class _FailsFirstRead extends SecureStorageHandler {
  _FailsFirstRead();

  bool _hasFailed = false;

  @override
  Future<String?> read(String key) {
    if (!_hasFailed) {
      _hasFailed = true;
      throw Exception('busy keystore');
    }
    return super.read(key);
  }
}

class _UnreadablePreferences extends PreferencesHandler {
  _UnreadablePreferences();

  bool isBroken = true;

  @override
  Future<String?> readString(String key) {
    if (isBroken) throw StateError('unreadable');
    return super.readString(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GetIt wire({PreferencesHandler? preferences}) {
    final locator = GetIt.asNewInstance()..allowReassignment = true;
    registerDependencies(
      locator,
      biometrics: FakeBiometrics(),
      previewPrivacy: FakePrivacy(),
      pinHasher: FakePinHasher(),
      installMarker: FakeInstallMarker(),
      localData: FakeLocalData(),
      certificates: FakeCertificates(),
    );
    if (preferences != null) {
      locator.registerSingleton<PreferencesHandler>(preferences);
    }
    return locator;
  }

  group('SettingsCubit', () {
    test('keeps the chosen theme and language', () async {
      emptyStorage();
      final first = wire()<SettingsCubit>();
      await first.load();
      await first.setTheme(ThemePreference.dark);
      await first.setLanguage(LanguagePreference.arabic);

      final restarted = wire()<SettingsCubit>();
      await restarted.load();

      expect(
        (restarted.state as SettingsLoadedState).preferences,
        const AppPreferences(
          theme: ThemePreference.dark,
          language: LanguagePreference.arabic,
        ),
      );
    });

    test('takes a change back when it cannot be saved', () async {
      emptyStorage();
      final cubit = wire(
        preferences: const _ReadOnlyPreferences(),
      )<SettingsCubit>();
      await cubit.load();

      await cubit.setTheme(ThemePreference.dark);

      final state = cubit.state as SettingsLoadedState;
      expect(state.preferences.theme, ThemePreference.system);
      expect(state.saveFailureCount, 1);
    });

    test('reports unreadable storage and recovers on retry', () async {
      emptyStorage();
      final preferences = _UnreadablePreferences();
      final cubit = wire(preferences: preferences)<SettingsCubit>();

      await cubit.load();
      expect(cubit.state, isA<SettingsErrorState>());

      preferences.isBroken = false;
      await cubit.load();
      expect(cubit.state, isA<SettingsLoadedState>());
    });
  });

  group('AppLockBloc', () {
    Future<AppLockBloc> loaded(GetIt locator) async {
      final bloc = locator<AppLockBloc>()..add(const AppLockLoadEvent());
      await bloc.stream.firstWhere((state) => state is AppLockLoadedState);
      return bloc;
    }

    test('starts locked when the lock is on', () async {
      seedFinishedOwner(pin: '1234');

      final bloc = await loaded(wire());

      expect((bloc.state as AppLockLoadedState).isLocked, isTrue);
    });

    test('a PIN screen that cannot read storage can be retried', () async {
      seedFinishedOwner(pin: '1234');
      final locator = wire();
      locator.registerSingleton<SecureStorageHandler>(_FailsFirstRead());
      final bloc = locator<PinEntryBloc>()..add(const PinEntryStartEvent());
      await bloc.stream.firstWhere((state) => state.problem != null);

      bloc.add(const PinEntryStartEvent());
      final ready = await bloc.stream.firstWhere((state) => state.isReady);

      expect(ready.problem, isNull);
      await bloc.close();
    });

    test('a slow refresh cannot undo a later change', () async {
      seedFinishedOwner(pin: '1234');
      final secure = _SlowRead();
      final locator = wire()..allowReassignment = true;
      locator.registerSingleton<SecureStorageHandler>(secure);
      final bloc = await loaded(locator);
      final seen = <AppLockState>[];
      final subscription = bloc.stream.listen(seen.add);

      final hold = secure.hold = Completer<void>();
      bloc
        ..add(const AppLockRefreshEvent())
        ..add(const AppLockDisableEvent());
      await pumpEventQueue();
      secure.hold = null;
      hold.complete();
      await pumpEventQueue();

      expect((bloc.state as AppLockLoadedState).isEnabled, isFalse);
      expect(seen.whereType<AppLockErrorState>(), isEmpty);
      await subscription.cancel();
      await bloc.close();
    });

    test('keeps the old choice when saving fails', () async {
      seedFinishedOwner(pin: '1234');
      final bloc = await loaded(
        wire(preferences: const _ReadOnlyPreferences()),
      );

      bloc.add(const AppLockLockAfterChangeEvent(LockAfter.fifteenMinutes));
      final state = await bloc.stream.firstWhere(
        (state) => state is AppLockLoadedState && state.saveFailureCount == 1,
      ) as AppLockLoadedState;

      expect(state.settings.lockAfter, LockAfter.oneMinute);
    });
  });
}
