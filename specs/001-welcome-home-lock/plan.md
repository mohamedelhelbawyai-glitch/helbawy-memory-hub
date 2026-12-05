# Implementation Plan: Welcome, Home and App Lock

Spec: `spec.md` (approved 2026-12-05) · WI-0002 · Flutter 3.47.2 / Dart ^3.13.2 · branch `main`

## Summary
First-launch welcome, persisted theme and language, PIN and biometric app lock, empty Home and Settings. No backend, no network.

## Constitution Check
`.specify/memory/constitution.md` is an unfilled template: **no constitution**. The structure follows `.claude/rules/mobile-clean-architecture.md` (user instruction, U8), together with the profile rules digest: `flutter_bloc` only, `go_router` with `AppRoutes`, design tokens, en+ar strings, no secrets. Exceptions are in "Rule fit".

## New dependencies (first four approved, U2)
| Package | Constraint | Use |
|---|---|---|
| `shared_preferences` | ^2.5.6 | theme, language, welcome done, Lock after, "lock is on" marker |
| `flutter_secure_storage` | ^11.2.0 | PIN hash record, biometric flag, attempt state |
| `local_auth` | ^3.0.2 | enrolled check and biometric prompt |
| `cryptography` | ^2.9.0 | PBKDF2-HMAC-SHA256 |
| `get_it` | resolve at add time | DI required by the architecture rule §7 (**needs approval**, Q3) |

## Structure (Clean Architecture)
Dependencies point inward: `presentation → domain ← data`. Domain is pure Dart (no Flutter, bloc, storage or crypto imports).
```
lib/
  app/                         composition root only (may import everything)
    di/service_locator.dart    get_it registration: handlers → repositories → use cases → blocs
    app.dart                   providers + MaterialApp.router (moved from main.dart)
    widgets/                   app_gate (privacy cover, lock listener)
    pages/                     loading_page, storage_error_page
  core/                        result.dart (sealed Result, Failure), clock.dart
  handlers/                    stateless wrappers: preferences, secure_storage, biometric, privacy_screen
  shared/                      used by 2+ features; never imports a feature
    preferences/domain/        entities/ (app_preferences), repositories/, usecases/
    preferences/data/          models/, repositories/
    security/domain/           entities/ (lock_settings, lock_after, pin_check),
                               repositories/ (lock_repository, pin_hasher, biometric_gateway, preview_privacy), usecases/
    security/data/             models/ (pin_record_model, attempt_state_model), repositories/ (impls)
    blocs/settings/            settings_cubit + settings_state
    blocs/app_lock/            app_lock_bloc + event + state
    widgets/                   existing + option_row
  features/
    app_lock/                  app_lock.md · presentation/{bloc (pin_entry, pin_setup), pages (lock, pin_setup, pin_verify), widgets}
    welcome/                   welcome.md · presentation/{bloc (welcome_cubit), pages, widgets}
    settings/                  settings.md · presentation/{pages, widgets}
    home/                      home.md · presentation/{pages, widgets}
  navigation/                  app_router, app_routes, pages/shell_page
```
- **No cross-feature imports.** Welcome and Settings reach PIN setup/verify by route only. What two features need lives in `shared/`.
- A feature gets only the layers it has: all domain/data here is shared, so features hold presentation only. Home is static UI with no state holder.

### Use cases (one class each)
Preferences: `LoadPreferences`, `SaveThemePreference`, `SaveLanguagePreference`, `FinishWelcome`.
Security: `LoadLockSettings`, `CreatePin`, `VerifyPin`, `UnlockWithBiometrics`, `SetBiometricUnlock`, `SetLockAfter`, `DisableAppLock`, `ShouldLockAfterBackground`, `SetPreviewPrivacy`, `EraseAppData`.
Repositories return `Result<T>` (sealed: success or typed `Failure`); no exceptions cross into presentation and the two styles are not mixed.

## State
| Holder | Type | Scope | Why |
|---|---|---|---|
| `SettingsCubit` | Cubit | app-wide, provided at root | theme and language (rule §5.1); replaces `SettingsBloc` |
| `AppLockBloc` | Bloc | app-wide, provided at root | auth-like, explicit events |
| `PinSetupBloc`, `PinEntryBloc` | Bloc | per screen | multi-step input |
| `WelcomeCubit` | Cubit | per screen | current step |

- No mutable singletons: `SettingsBloc.instance` is removed (it is touched code). get_it registers stateless services as lazy singletons and blocs/cubits as factories; `app.dart` creates the app-wide ones once.
- Names: events `[Feature][Action]Event`, states `[Feature][Status]State`; events and states in their own files.
- `SettingsCubit` and `AppLockBloc` states: `Initial`, `Loading`, `Loaded`, `Error` (`message`, `code`, `exception`, `stackTrace`, `isRetryable`).
- Pages are wiring and layout only; each visible component is its own widget; no `_buildX()` helpers.

## Rule fit (exceptions and conflicts)
| Rule item | Plan | Reason |
|---|---|---|
| §9 tests under `test/unit`, `test/widget` | keep tests mirroring `lib/` | existing project convention wins (§0) |
| §2 global state in `app/bloc` | keep it in `shared/blocs` | existing equivalent (§0) |
| §5.1 `Empty` state | not defined for settings and lock | neither has an empty result; Home's empty state is static |
| §5.1 error `message` is user-friendly | holds a localization key resolved by the UI | blocs have no localizations; no hardcoded strings (§6) |
| §5.1 `hydrated_bloc` | not added | persistence goes through repositories; `flutter_bloc` already in use |
| §9 mocking library | hand-written fakes | project has none |
| `DioClient.instance` | unchanged | untouched code stays (§0.3) |

## Navigation (`go_router` only, U9)
| Path (`AppRoutes`) | Screen | How it is reached |
|---|---|---|
| `/` , `/settings` | Home, Settings in a `StatefulShellRoute` with `AppNavigationBar` | tabs |
| `/welcome` | Welcome | redirect while welcome is not finished |
| `/pin/setup`, `/pin/verify` | PIN setup and verify | `context.push<bool>`, closed with `context.pop(result)` |
| `/lock` | Lock | pushed over the current stack when the app locks; popped on unlock |
| `/loading`, `/storage-error` | startup states | redirect |

- No `Navigator.push`, no nested or hand-built navigator. Dialogs use `showDialog` and close with `context.pop`.
- Because `/lock` is pushed, the screens underneath stay alive and unlocking returns to them (AL-04.4). On cold start there is nothing underneath, so unlocking goes Home.
- The lock page uses no transition and `PopScope(canPop: false)`, so back cannot leave it. If anything navigates while locked, `AppGate` pushes `/lock` again (option A, U11).
- `AppGate` watches `AppLockBloc` and the router and does the push; the redirect (`navigation/app_redirect.dart`) handles only startup and the welcome, never locking during use.
- While the app is hidden with App lock on, `AppGate` paints a blank cover (not a screen, no navigation), removed after the lock decision on resume, so content never shows for a frame before `/lock`.
- **Check early:** a router test must prove a redirect refresh does not drop the screens under a pushed `/lock`. If it does, stop and ask.

## Security design
- PIN record: 16 random bytes salt (`Random.secure`), PBKDF2-HMAC-SHA256, 100 000 iterations, computed off the UI isolate, constant-time compare. Only salt, hash, iterations are stored. The PIN is never logged.
- A 4-digit PIN is guessable offline if the secure storage is extracted; protection rests on the OS keystore plus the attempt waits.
- Android: `resetOnError: false` (the package default silently wipes on errors, which would open the app). iOS: keychain accessibility `first_unlock_this_device` (no iCloud sync).
- **Fail closed:** preferences hold a "lock is on" marker. Marker set but record missing or unreadable → storage error screen, never an open app.
- iOS keychain survives uninstall: on a first run (no install marker in preferences) secure storage is cleared.
- Attempts: the counter is incremented and saved **before** the hash is compared, reset on success. Wait after every 5th: `min(30 s × 2^(n/5 − 1), 15 min)`. Remaining wait = `min(waitUntil − now, wait length)`; moving the clock forward can shorten a wait across restarts (accepted limit).
- Background lock: record time on hidden/paused; on resume lock if elapsed ≥ Lock after, or if elapsed < 0. "Immediately" locks as soon as the app is hidden. Cold start with lock on always locks.

## Platform impact (user approved, U3)
| | Change |
|---|---|
| Android | `USE_BIOMETRIC`; `MainActivity` extends `FlutterFragmentActivity` and handles channel `com.helbawy.my_hub/privacy` → `setPreviewHidden(bool)` using `FLAG_SECURE`; `LaunchTheme` parent `Theme.AppCompat.DayNight.NoActionBar` (values, values-night); backup rules excluding the `sharedpref` domain (`dataExtractionRules`, `fullBackupContent`); minSdk must be ≥ 24 |
| iOS | `NSFaceIDUsageDescription` (en, plus ar via `InfoPlist.strings` with a minimal `project.pbxproj` edit); same privacy channel in `AppDelegate`, cover view added by `SceneDelegate` on resign-active. Deployment target 15.0 already satisfies the packages (13.0) |

Added during implementation, approved by the user: Gradle dependency `androidx.appcompat:appcompat:1.7.1` (parent of the launch and normal themes); `NormalTheme` uses AppCompat too; Flutter deep linking disabled in `AndroidManifest.xml` and `Info.plist` (review #11).

**Side effect to accept:** with App lock on, `FLAG_SECURE` also blocks screenshots and screen recording on Android.

Privacy hiding is applied only while App lock is on.

## Tokens, keys, strings
- No new colors or text styles. New sizes (keypad key, PIN dot, step dot) go in `AppSizes`.
- Persistence keys live as constants beside the data repositories that use them (`PreferenceKeys`, `SecureKeys`).
- Strings: design wording (en and ar) for welcome, settings appearance/privacy, PIN screens, dialogs, Home, storage error; story wording for the wrong-PIN and mismatch messages; one new string not in the design: "Could not save. Try again." Tries and waits use ICU plurals; countdown shows `mm:ss` in Western digits. `homeGreeting` is removed.

## UI notes
- Reuse `AppPage`, `AppNavigationBar`, `CommandHeader`, `LogoMark`, `AppIcon`, `AppEmptyState`, theme button/switch/segmented/dialog styles. The design's toasts use the themed `SnackBar`.
- Lock and welcome screens set the system bar style from the theme (they have no `AppBar`).
- Keypad is forced left-to-right; chevrons and back arrows come from `AppAssetsIcons.mirroredInRtl`.

## Test plan
| Level | Covers |
|---|---|
| Unit | domain use cases (wait formula, lock-after); data repositories and hasher (record, attempts, restart, fail closed, first-run wipe); every cubit/bloc transition incl. Error and retry |
| Widget | welcome flow; settings switching; PIN setup/mismatch; lock, wrong PIN, countdown, biometric success/failure; back button while locked; forgot/reset; Home; storage error |
| Matrix | every screen in en/ar × light/dark at 320×568 and text scale 2.0 without overflow; palette contrast pairs |
| Manual / device (pending if no device) | app switcher, real biometrics, Face ID text, keychain after reinstall, Android build |

Fakes: package mock values for the two storages; fake `BiometricHandler`, fast hasher parameters, injected clock.

## Docs and registries
`README.md`, `specs/project_profile.md` drift notes (final report), `feature_context.md`, `specs/feature_catalog.json`.

## Complexity Tracking
| Choice | Simpler option rejected |
|---|---|
| Lock as a pushed route plus a blank cover | Redirect-only `/lock`: loses the screen the owner was on |
| Native privacy channel | Flutter-only cover on lifecycle: iOS may snapshot before it paints |
