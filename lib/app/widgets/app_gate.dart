import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/certificates/presentation/bloc/certificate_deletion_cubit.dart';
import '../../features/goals/presentation/bloc/goal_deletion_cubit.dart';
import '../../features/learning/presentation/bloc/learning_topic_deletion_cubit.dart';
import '../../features/notes/presentation/bloc/note_deletion_cubit.dart';
import '../../features/skills/presentation/bloc/skill_deletion_cubit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../navigation/app_routes.dart';
import '../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../shared/blocs/settings/settings_cubit.dart';
import 'privacy_cover.dart';

/// Keeps the lock route on top while the app is locked, covers the content
/// until it is there, and reports the app's lifecycle to the lock.
class AppGate extends StatefulWidget {
  const AppGate({
    super.key,
    required this.router,
    required this.messengerKey,
    required this.child,
  });

  final GoRouter router;
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final Widget child;

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  late final AppLifecycleListener _lifecycle;
  bool _isSyncScheduled = false;

  AppLockBloc get _lock => context.read<AppLockBloc>();

  bool get _isLockOnTop {
    final matches = widget.router.routerDelegate.currentConfiguration.matches;
    return matches.isNotEmpty && matches.last.matchedLocation == AppRoutes.lock;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _lock.add(const AppLockHiddenEvent()),
      onShow: () => _lock.add(const AppLockResumedEvent()),
    );
    widget.router.routerDelegate.addListener(_scheduleSync);
    _scheduleSync();
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_scheduleSync);
    _lifecycle.dispose();
    super.dispose();
  }

  /// Navigation cannot change during a build or a route change, so wait a frame.
  void _scheduleSync() {
    if (_isSyncScheduled) return;
    _isSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isSyncScheduled = false;
      if (mounted) _syncLockRoute();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _syncLockRoute() {
    final state = _lock.state;
    if (state is! AppLockLoadedState) return;
    final matches = widget.router.routerDelegate.currentConfiguration.matches;
    if (matches.isEmpty) return;
    // Startup screens are left to the redirect.
    if (_basePath == AppRoutes.loading || _isOnStorageError) return;

    if (state.isLocked && !_isLockOnTop) {
      _clearMessages();
      widget.router.push(AppRoutes.lock);
    } else if (!state.isLocked && _isLockOnTop && widget.router.canPop()) {
      _closeLockRoute();
    }
    setState(() {});
  }

  String get _basePath =>
      widget.router.routerDelegate.currentConfiguration.uri.path;

  bool get _isOnStorageError => _basePath == AppRoutes.storageError;

  /// A dialog opened from the lock screen sits above it and must close first.
  void _closeLockRoute() {
    widget.router.routerDelegate.navigatorKey.currentState?.popUntil(
      (route) => route is! PopupRoute,
    );
    widget.router.pop();
  }

  /// One message at a time: the newest replaces the current one.
  void _report(String message) {
    widget.messengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// At once, so nothing from the screens shows on the lock screen.
  void _clearMessages() {
    widget.messengerKey.currentState
      ?..clearSnackBars()
      ..removeCurrentSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<AppLockBloc, AppLockState>(
          listener: (context, state) {
            setState(() {});
            _scheduleSync();
          },
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listenWhen: (before, after) => !_isLocked(before) && _isLocked(after),
          listener: (context, state) => _clearMessages(),
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listenWhen: (before, after) => _erased(before, after),
          listener: (context, state) async {
            // What was deleted is erased, so there is nothing left to undo.
            context.read<CertificateDeletionCubit>().clear();
            context.read<NoteDeletionCubit>().clear();
            context.read<GoalDeletionCubit>().clear();
            context.read<SkillDeletionCubit>().clear();
            context.read<LearningTopicDeletionCubit>().clear();
            await context.read<SettingsCubit>().reload();
            if (!mounted) return;
            // Drops any PIN screen still open over the welcome.
            widget.router.go(AppRoutes.welcome);
            _report(l10n.toastResetB);
          },
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listenWhen: (before, after) =>
              before is AppLockLoadedState &&
              after is AppLockLoadedState &&
              after.saveFailureCount > before.saveFailureCount,
          listener: (context, state) => _report(l10n.couldNotSave),
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listenWhen: (before, after) => _confirmedLockOff(before, after),
          listener: (context, state) => _report(l10n.toastLockOffB),
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listenWhen: (before, after) => _confirmedLockAfter(before, after),
          listener: (context, state) => _report(l10n.toastLockAfterB),
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (before, after) =>
              before is SettingsLoadedState &&
              after is SettingsLoadedState &&
              after.saveFailureCount > before.saveFailureCount,
          listener: (context, state) => _report(l10n.couldNotSave),
        ),
      ],
      child: Stack(
        children: [
          widget.child,
          if (_isContentHidden) const Positioned.fill(child: PrivacyCover()),
        ],
      ),
    );
  }

  bool get _isContentHidden {
    final state = _lock.state;
    if (state is! AppLockLoadedState) return false;
    // The storage error screen shows no data and its buttons must work.
    final isExposed = state.isLocked && !_isLockOnTop && !_isOnStorageError;
    return state.isCovered || isExposed;
  }

  bool _isLocked(AppLockState state) =>
      state is AppLockLoadedState && state.isLocked;

  bool _confirmedLockOff(AppLockState before, AppLockState after) =>
      before is AppLockLoadedState &&
      after is AppLockLoadedState &&
      after.eraseCount == before.eraseCount &&
      before.isEnabled &&
      !after.isEnabled;

  bool _confirmedLockAfter(AppLockState before, AppLockState after) =>
      before is AppLockLoadedState &&
      after is AppLockLoadedState &&
      after.eraseCount == before.eraseCount &&
      after.settings.lockAfter != before.settings.lockAfter;

  /// A reset either counts up, or recovers from the storage error screen.
  bool _erased(AppLockState before, AppLockState after) {
    if (after is! AppLockLoadedState || after.eraseCount == 0) return false;
    return before is! AppLockLoadedState ||
        after.eraseCount > before.eraseCount;
  }
}
