import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/security/domain/entities/pin_check.dart';
import '../../../../shared/security/domain/usecases/load_lock_settings.dart';
import '../../../../shared/security/domain/usecases/unlock_with_biometrics.dart';
import '../../../../shared/security/domain/usecases/verify_pin.dart';

part 'pin_entry_event.dart';
part 'pin_entry_state.dart';

const pinLength = 4;

/// Entering the current PIN, on the lock screen or before changing the lock.
class PinEntryBloc extends Bloc<PinEntryEvent, PinEntryState> {
  PinEntryBloc({
    required this._loadSettings,
    required this._verifyPin,
    required this._unlockWithBiometrics,
    required Clock clock,
  }) : _now = clock,
       super(const PinEntryState()) {
    on<PinEntryStartEvent>(_onStart);
    on<PinEntryDigitEvent>(_onDigit);
    on<PinEntryDeleteEvent>(_onDelete);
    on<PinEntryBiometricEvent>(_onBiometric);
    on<PinEntryTickEvent>(_onTick);
  }

  final LoadLockSettings _loadSettings;
  final VerifyPin _verifyPin;
  final UnlockWithBiometrics _unlockWithBiometrics;
  final Clock _now;

  DateTime? _waitUntil;
  Timer? _ticker;

  Future<void> _onStart(
    PinEntryStartEvent event,
    Emitter<PinEntryState> emit,
  ) async {
    switch (await _loadSettings()) {
      case Success(value: final overview):
        final settings = overview.settings;
        final remaining = settings.attempts.remainingAt(_now());
        if (remaining > Duration.zero) _startWait(_now().add(remaining));
        emit(
          state.copyWith(
            isReady: true,
            remainingWait: remaining,
            isBiometricOffered:
                settings.isBiometricEnabled && overview.isBiometricAvailable,
          ),
        );
      case Failed():
        emit(state.copyWith(problem: PinEntryProblem.couldNotCheck));
    }
  }

  Future<void> _onDigit(
    PinEntryDigitEvent event,
    Emitter<PinEntryState> emit,
  ) async {
    if (!state.acceptsInput) return;
    final digits = '${state.digits}${event.digit}';
    if (digits.length < pinLength) {
      emit(state.copyWith(digits: digits));
      return;
    }
    emit(state.copyWith(digits: digits, isBusy: true));
    switch (await _verifyPin(digits)) {
      case Success(value: PinAccepted()):
        emit(state.copyWith(isBusy: false, isVerified: true));
      case Success(value: PinRejected(:final triesLeft)):
        emit(
          state.copyWith(
            digits: '',
            isBusy: false,
            problem: PinEntryProblem.wrongPin,
            triesLeft: triesLeft,
          ),
        );
      case Success(value: PinBlocked(:final waitUntil)):
        _startWait(waitUntil);
        emit(
          state.copyWith(
            digits: '',
            isBusy: false,
            remainingWait: waitUntil.difference(_now()),
          ),
        );
      case Failed():
        emit(
          state.copyWith(
            digits: '',
            isBusy: false,
            problem: PinEntryProblem.couldNotCheck,
          ),
        );
    }
  }

  void _onDelete(PinEntryDeleteEvent event, Emitter<PinEntryState> emit) {
    if (!state.acceptsInput || state.digits.isEmpty) return;
    emit(
      state.copyWith(
        digits: state.digits.substring(0, state.digits.length - 1),
      ),
    );
  }

  Future<void> _onBiometric(
    PinEntryBiometricEvent event,
    Emitter<PinEntryState> emit,
  ) async {
    if (!state.acceptsInput || !state.isBiometricOffered) return;
    emit(state.copyWith(isBusy: true));
    final result = await _unlockWithBiometrics(event.reason);
    emit(switch (result) {
      Success(value: true) => state.copyWith(isBusy: false, isVerified: true),
      Success(value: false) => state.copyWith(
        isBusy: false,
        problem: PinEntryProblem.biometricFailed,
      ),
      Failed() => state.copyWith(
        isBusy: false,
        problem: PinEntryProblem.couldNotCheck,
      ),
    });
  }

  void _onTick(PinEntryTickEvent event, Emitter<PinEntryState> emit) {
    final waitUntil = _waitUntil;
    if (waitUntil == null) return;
    final remaining = waitUntil.difference(_now());
    if (remaining > Duration.zero) {
      emit(state.copyWith(remainingWait: remaining));
      return;
    }
    _stopWait();
    emit(state.copyWith(remainingWait: Duration.zero));
  }

  void _startWait(DateTime waitUntil) {
    _stopWait();
    _waitUntil = waitUntil;
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const PinEntryTickEvent()),
    );
  }

  void _stopWait() {
    _ticker?.cancel();
    _ticker = null;
    _waitUntil = null;
  }

  @override
  Future<void> close() {
    _stopWait();
    return super.close();
  }
}
