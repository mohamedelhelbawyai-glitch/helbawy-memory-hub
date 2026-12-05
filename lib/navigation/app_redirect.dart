import '../shared/blocs/app_lock/app_lock_bloc.dart';
import '../shared/blocs/settings/settings_cubit.dart';
import 'app_routes.dart';

/// Where the router must send the owner instead of [location], if anywhere.
///
/// It handles startup and the welcome. Locking during use is not a redirect: it
/// pushes the lock route, so the screens underneath survive.
String? appRedirect({
  required String location,
  required SettingsState settings,
  required AppLockState lock,
}) {
  if (settings is SettingsErrorState || lock is AppLockErrorState) {
    return _unlessAt(location, AppRoutes.storageError);
  }
  if (settings is! SettingsLoadedState || lock is! AppLockLoadedState) {
    // A retry keeps the error screen until its result is known.
    return location == AppRoutes.storageError
        ? null
        : _unlessAt(location, AppRoutes.loading);
  }

  final isWelcomeFinished = settings.preferences.isWelcomeFinished;
  final landing = isWelcomeFinished ? AppRoutes.home : AppRoutes.welcome;
  switch (location) {
    case AppRoutes.loading || AppRoutes.storageError:
      return lock.isLocked ? AppRoutes.lock : landing;
    case AppRoutes.lock:
      return lock.isLocked ? null : landing;
    case AppRoutes.welcome:
      return isWelcomeFinished ? AppRoutes.home : null;
    case AppRoutes.pinSetup || AppRoutes.pinVerify:
      return null;
    default:
      return isWelcomeFinished ? null : AppRoutes.welcome;
  }
}

String? _unlessAt(String location, String target) =>
    location == target ? null : target;
