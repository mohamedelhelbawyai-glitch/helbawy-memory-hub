import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../app/pages/loading_page.dart';
import '../app/pages/storage_error_page.dart';
import '../features/app_lock/presentation/bloc/pin_entry_bloc.dart';
import '../features/app_lock/presentation/bloc/pin_setup_bloc.dart';
import '../features/app_lock/presentation/pages/lock_page.dart';
import '../features/app_lock/presentation/pages/pin_setup_page.dart';
import '../features/app_lock/presentation/pages/pin_verify_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/welcome/presentation/bloc/welcome_cubit.dart';
import '../features/welcome/presentation/pages/welcome_page.dart';
import '../shared/blocs/app_lock/app_lock_bloc.dart';
import '../shared/blocs/settings/settings_cubit.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'pages/not_found_page.dart';
import 'pages/shell_page.dart';

/// Builds the app's router. State holders for single screens come from
/// [locator].
GoRouter buildAppRouter({
  required GetIt locator,
  required SettingsCubit settings,
  required AppLockBloc lock,
  required Listenable refresh,
}) {
  Widget currentPin(Widget page) => BlocProvider(
    create: (_) => locator<PinEntryBloc>()..add(const PinEntryStartEvent()),
    child: page,
  );

  return GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      location: state.uri.path,
      settings: settings.state,
      lock: lock.state,
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellPage(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<WelcomeCubit>(),
          child: const WelcomePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.lock,
        // No transition: nothing underneath may show while locking.
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: currentPin(const LockPage()),
        ),
      ),
      GoRoute(
        path: AppRoutes.pinSetup,
        builder: (context, state) => BlocProvider(
          create: (_) => locator<PinSetupBloc>(),
          child: const PinSetupPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.pinVerify,
        builder: (context, state) => currentPin(
          PinVerifyPage(
            purpose: AppRoutes.pinPurposeOf(state.uri.queryParameters),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.storageError,
        builder: (context, state) => const StorageErrorPage(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );
}
