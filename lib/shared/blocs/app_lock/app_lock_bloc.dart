import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/clock.dart';
import '../../../core/result.dart';
import '../../security/domain/entities/lock_after.dart';
import '../../security/domain/entities/lock_settings.dart';
import '../../security/domain/usecases/disable_app_lock.dart';
import '../../security/domain/usecases/erase_app_data.dart';
import '../../security/domain/usecases/load_lock_settings.dart';
import '../../security/domain/usecases/set_biometric_unlock.dart';
import '../../security/domain/usecases/set_lock_after.dart';
import '../../security/domain/usecases/set_preview_privacy.dart';
import '../../security/domain/usecases/should_lock_after_background.dart';

part 'app_lock_event.dart';
part 'app_lock_state.dart';

/// Whether the app is locked, and how the lock is set up.
class AppLockBloc extends Bloc<AppLockEvent, AppLockState> {
  AppLockBloc({
    required this._loadSettings,
    required this._setBiometric,
    required this._setLockAfter,
    required this._disableLock,
    required this._shouldLock,
    required this._setPreviewPrivacy,
    required this._eraseData,
    required Clock clock,
  }) : _now = clock,
       super(const AppLockInitialState()) {
    on<AppLockStorageEvent>(
      _onStorageEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    on<AppLockLockNowEvent>(_onLockNow);
    on<AppLockUnlockEvent>(_onUnlock);
    on<AppLockHiddenEvent>(_onHidden);
    on<AppLockResumedEvent>(_onResumed);
  }

  final LoadLockSettings _loadSettings;
  final SetBiometricUnlock _setBiometric;
  final SetLockAfter _setLockAfter;
  final DisableAppLock _disableLock;
  final ShouldLockAfterBackground _shouldLock;
  final SetPreviewPrivacy _setPreviewPrivacy;
  final EraseAppData _eraseData;
  final Clock _now;

  DateTime? _hiddenAt;

  Future<void> _onStorageEvent(
    AppLockStorageEvent event,
    Emitter<AppLockState> emit,
  ) => switch (event) {
    AppLockLoadEvent() => _onLoad(event, emit),
    AppLockRefreshEvent() => _refresh(emit),
    AppLockBiometricToggleEvent() => _onBiometricToggle(event, emit),
    AppLockLockAfterChangeEvent() => _onLockAfterChange(event, emit),
    AppLockDisableEvent() => _onDisable(event, emit),
    AppLockEraseEvent() => _onErase(event, emit),
  };

  Future<void> _onLoad(
    AppLockLoadEvent event,
    Emitter<AppLockState> emit,
  ) async {
    emit(const AppLockLoadingState());
    switch (await _loadSettings()) {
      case Success(value: final overview):
        await _setPreviewPrivacy(isHidden: overview.settings.isEnabled);
        emit(
          AppLockLoadedState(
            settings: overview.settings,
            isBiometricAvailable: overview.isBiometricAvailable,
            isLocked: overview.settings.isEnabled,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure));
    }
  }

  void _onLockNow(AppLockLockNowEvent event, Emitter<AppLockState> emit) {
    final current = state;
    if (current is AppLockLoadedState && current.isEnabled) {
      emit(current.copyWith(isLocked: true));
    }
  }

  void _onUnlock(AppLockUnlockEvent event, Emitter<AppLockState> emit) {
    final current = state;
    if (current is AppLockLoadedState) {
      emit(current.copyWith(isLocked: false));
    }
  }

  void _onHidden(AppLockHiddenEvent event, Emitter<AppLockState> emit) {
    final current = state;
    if (current is! AppLockLoadedState || !current.isEnabled) return;
    _hiddenAt ??= _now();
    final locksAtOnce = current.settings.lockAfter == LockAfter.immediately;
    emit(
      current.copyWith(
        isCovered: true,
        isLocked: current.isLocked || locksAtOnce,
      ),
    );
  }

  void _onResumed(AppLockResumedEvent event, Emitter<AppLockState> emit) {
    final current = state;
    if (current is! AppLockLoadedState) return;
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    final isExpired =
        hiddenAt != null &&
        current.isEnabled &&
        _shouldLock(hiddenAt: hiddenAt, lockAfter: current.settings.lockAfter);
    emit(
      current.copyWith(
        isCovered: false,
        isLocked: current.isLocked || isExpired,
      ),
    );
    // The owner may have added or removed a fingerprint while away.
    add(const AppLockRefreshEvent());
  }

  Future<void> _onBiometricToggle(
    AppLockBiometricToggleEvent event,
    Emitter<AppLockState> emit,
  ) async {
    final current = state;
    if (current is! AppLockLoadedState || !current.isEnabled) return;
    final result = await _setBiometric(
      isEnabled: event.isEnabled,
      reason: event.reason,
    );
    await _afterSave(result, emit);
  }

  Future<void> _onLockAfterChange(
    AppLockLockAfterChangeEvent event,
    Emitter<AppLockState> emit,
  ) async {
    await _afterSave(await _setLockAfter(event.lockAfter), emit);
  }

  Future<void> _onDisable(
    AppLockDisableEvent event,
    Emitter<AppLockState> emit,
  ) async {
    await _afterSave(await _disableLock(), emit);
  }

  Future<void> _onErase(
    AppLockEraseEvent event,
    Emitter<AppLockState> emit,
  ) async {
    final before = state;
    final eraseCount = before is AppLockLoadedState ? before.eraseCount : 0;
    switch (await _eraseData()) {
      case Success():
        await _setPreviewPrivacy(isHidden: false);
        emit(
          AppLockLoadedState(
            settings: const LockSettings(),
            isBiometricAvailable:
                before is AppLockLoadedState && before.isBiometricAvailable,
            isLocked: false,
            eraseCount: eraseCount + 1,
          ),
        );
      case Failed(:final failure):
        if (before is AppLockLoadedState) {
          emit(before.copyWith(saveFailureCount: before.saveFailureCount + 1));
        } else {
          emit(_error(failure));
        }
    }
  }

  Future<void> _afterSave(
    Result<Object?> result,
    Emitter<AppLockState> emit,
  ) async {
    final current = state;
    if (result case Failed() when current is AppLockLoadedState) {
      emit(current.copyWith(saveFailureCount: current.saveFailureCount + 1));
    }
    // A failed save may have written part of the change; show what is stored.
    await _refresh(emit);
  }

  Future<void> _refresh(Emitter<AppLockState> emit) async {
    if (state is! AppLockLoadedState) return;
    final result = await _loadSettings();
    // Read the state again: it may have changed while loading.
    final current = state;
    if (current is! AppLockLoadedState) return;
    switch (result) {
      case Success(value: final overview):
        await _setPreviewPrivacy(isHidden: overview.settings.isEnabled);
        final latest = state;
        if (latest is! AppLockLoadedState) return;
        emit(
          latest.copyWith(
            settings: overview.settings,
            isBiometricAvailable: overview.isBiometricAvailable,
            isLocked: latest.isLocked && overview.settings.isEnabled,
          ),
        );
      case Failed(:final failure):
        emit(_error(failure));
    }
  }

  AppLockErrorState _error(Failure failure) => AppLockErrorState(
    message: failure.kind.name,
    exception: failure.exception,
    stackTrace: failure.stackTrace,
  );
}
