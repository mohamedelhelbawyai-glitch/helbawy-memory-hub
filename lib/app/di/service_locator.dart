import 'package:get_it/get_it.dart';

import '../../core/clock.dart';
import '../../features/app_lock/presentation/bloc/pin_entry_bloc.dart';
import '../../features/app_lock/presentation/bloc/pin_setup_bloc.dart';
import '../../features/welcome/presentation/bloc/welcome_cubit.dart';
import '../../handlers/biometric_handler.dart';
import '../../handlers/preferences_handler.dart';
import '../../handlers/privacy_screen_handler.dart';
import '../../handlers/secure_storage_handler.dart';
import '../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../shared/blocs/settings/settings_cubit.dart';
import '../../shared/preferences/data/repositories/preferences_repository_impl.dart';
import '../../shared/preferences/domain/repositories/preferences_repository.dart';
import '../../shared/preferences/domain/usecases/finish_welcome.dart';
import '../../shared/preferences/domain/usecases/load_preferences.dart';
import '../../shared/preferences/domain/usecases/save_language_preference.dart';
import '../../shared/preferences/domain/usecases/save_theme_preference.dart';
import '../../shared/security/data/repositories/device_gateways.dart';
import '../../shared/security/data/repositories/lock_repository_impl.dart';
import '../../shared/security/data/repositories/pbkdf2_pin_hasher.dart';
import '../../shared/security/domain/repositories/biometric_gateway.dart';
import '../../shared/security/domain/repositories/lock_repository.dart';
import '../../shared/security/domain/repositories/pin_hasher.dart';
import '../../shared/security/domain/repositories/preview_privacy.dart';
import '../../shared/security/domain/usecases/create_pin.dart';
import '../../shared/security/domain/usecases/disable_app_lock.dart';
import '../../shared/security/domain/usecases/erase_app_data.dart';
import '../../shared/security/domain/usecases/load_lock_settings.dart';
import '../../shared/security/domain/usecases/set_biometric_unlock.dart';
import '../../shared/security/domain/usecases/set_lock_after.dart';
import '../../shared/security/domain/usecases/set_preview_privacy.dart';
import '../../shared/security/domain/usecases/should_lock_after_background.dart';
import '../../shared/security/domain/usecases/unlock_with_biometrics.dart';
import '../../shared/security/domain/usecases/verify_pin.dart';

/// Wires the app together: handlers, repositories, use cases, state holders.
///
/// The optional arguments replace what only a real device can provide.
void registerDependencies(
  GetIt locator, {
  BiometricGateway? biometrics,
  PreviewPrivacy? previewPrivacy,
  PinHasher? pinHasher,
  Clock? clock,
}) {
  locator
    ..registerSingleton<Clock>(clock ?? DateTime.now)
    ..registerLazySingleton(PreferencesHandler.new)
    ..registerLazySingleton(SecureStorageHandler.new)
    ..registerLazySingleton<BiometricGateway>(
      () => biometrics ?? DeviceBiometricGateway(BiometricHandler()),
    )
    ..registerLazySingleton<PreviewPrivacy>(
      () =>
          previewPrivacy ?? const DevicePreviewPrivacy(PrivacyScreenHandler()),
    )
    ..registerLazySingleton<PinHasher>(
      () => pinHasher ?? const Pbkdf2PinHasher(),
    )
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(locator()),
    )
    ..registerLazySingleton<LockRepository>(
      () => LockRepositoryImpl(locator(), locator()),
    );
  _registerUseCases(locator);
  _registerStateHolders(locator);
}

void _registerUseCases(GetIt locator) {
  locator
    ..registerFactory(() => LoadPreferences(locator()))
    ..registerFactory(() => SaveThemePreference(locator()))
    ..registerFactory(() => SaveLanguagePreference(locator()))
    ..registerFactory(() => FinishWelcome(locator()))
    ..registerFactory(() => LoadLockSettings(locator(), locator()))
    ..registerFactory(() => CreatePin(locator(), locator()))
    ..registerFactory(() => VerifyPin(locator(), locator(), locator()))
    ..registerFactory(
      () => UnlockWithBiometrics(locator(), locator(), locator()),
    )
    ..registerFactory(() => SetBiometricUnlock(locator(), locator()))
    ..registerFactory(() => SetLockAfter(locator()))
    ..registerFactory(() => DisableAppLock(locator()))
    ..registerFactory(() => ShouldLockAfterBackground(locator()))
    ..registerFactory(() => SetPreviewPrivacy(locator()))
    ..registerFactory(() => EraseAppData(locator(), locator()));
}

void _registerStateHolders(GetIt locator) {
  locator
    ..registerFactory(
      () => SettingsCubit(
        loadPreferences: locator(),
        saveTheme: locator(),
        saveLanguage: locator(),
        finishWelcome: locator(),
      ),
    )
    ..registerFactory(
      () => AppLockBloc(
        loadSettings: locator(),
        setBiometric: locator(),
        setLockAfter: locator(),
        disableLock: locator(),
        shouldLock: locator(),
        setPreviewPrivacy: locator(),
        eraseData: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(
      () => PinEntryBloc(
        loadSettings: locator(),
        verifyPin: locator(),
        unlockWithBiometrics: locator(),
        clock: locator(),
      ),
    )
    ..registerFactory(() => PinSetupBloc(createPin: locator()))
    ..registerFactory(WelcomeCubit.new);
}
