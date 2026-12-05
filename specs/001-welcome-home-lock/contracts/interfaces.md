# Interface contracts

## Handlers (`lib/handlers/`, stateless, registered in get_it)
- `PreferencesHandler`, `SecureStorageHandler` (errors propagate), `BiometricHandler`, `PrivacyScreenHandler` (missing platform channel ignored).

## Domain interfaces (`shared/*/domain/repositories`), all return `Result<T>`
- `PreferencesRepository`: `load()`, `saveTheme`, `saveLanguage`, `finishWelcome`, `clear()`.
- `LockRepository`: `load()` (failure when marker and record disagree or reading fails), `savePin`, `readPinRecord`, `readAttempts`, `saveAttempts`, `setBiometric`, `setLockAfter`, `disable()`, `eraseAll()`.
- `PinHasher`: `create(pin)`, `matches(pin, record)`.
- `BiometricGateway`: `isAvailable()`, `authenticate(reason)`.
- `PreviewPrivacy`: `setHidden(bool)`.

## Use cases
Listed in `plan.md`. Attempt counting and the wait formula live in `VerifyPin`, which returns `PinAccepted` | `PinRejected(triesLeft)` | `PinBlocked(waitUntil)`.

## State holders
- `SettingsCubit` (`shared/blocs`): `load`, `reload`, `setTheme`, `setLanguage`, `finishWelcome`.
- `AppLockBloc` (`shared/blocs`) loaded state: `settings`, `isBiometricAvailable`, `isLocked`, `isCovered`, `saveFailureCount`, `eraseCount`.
- `PinEntryBloc` (one per lock or verify screen): calls `VerifyPin` and `UnlockWithBiometrics`; owns digits, countdown and error.
- `PinSetupBloc` (one per setup screen): choose, confirm, `CreatePin`.
- `WelcomeCubit`: the step.
- Invariants: biometric on ⇒ lock on; nothing unlocks during a wait; disabling follows a successful verify.

## UI surfaces
Welcome (3 steps) · Home · Settings (+ Lock after dialog) · PIN setup · PIN verify (turn off, change) · Lock (+ Forgot dialog) · Storage error (+ Reset dialog) · blank loading. All are `go_router` routes (`plan.md` Navigation).
