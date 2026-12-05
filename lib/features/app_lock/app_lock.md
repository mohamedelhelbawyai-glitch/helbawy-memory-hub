# app_lock

## Purpose
Manages the presentation layer for locking and unlocking the app via PIN entry or biometric authentication. It handles user input, verification logic, and state transitions without containing domain or data logic.

## Flows
- User enters a 4-digit PIN to unlock the app or verify identity before changing settings.
- User sets a new PIN by entering it twice with mismatch validation and saving confirmation.
- Biometric authentication is automatically prompted when the lock screen becomes visible if enabled.
- Incorrect PIN attempts trigger an error message and potentially block further input for a duration.
- "Forgot PIN?" on the lock screen resets the whole app after confirmation: stored records and files first, then the lock, then preferences, so a failed erase leaves the lock in place.
- Locking clears any on-screen message.

## Restored backups
Backups carry preferences but not the PIN or the install marker (`InstallMarker`, a file the native side keeps out of backups). When the lock is read without the marker, with the lock on and no PIN, the settings were restored: the lock settings are removed and the app opens. With the marker present, a missing PIN or any read error keeps the app closed. The marker is made again on every load, so a half made one is completed. An existing install without a marker gains one; if its PIN is already missing it is treated as restored.

## State holders
- PinEntryBloc: Manages state for entering the current PIN, including digits, verification status, and wait timers.
- PinSetupBloc: Manages state for creating a new PIN, tracking stages between choosing and confirming.

## Files
- pin_entry_bloc.dart: Defines the bloc that handles PIN entry logic and state transitions.
- pin_setup_bloc.dart: Defines the bloc that handles new PIN creation and validation.
- pin_entry_event.dart: Declares event classes triggered during PIN entry operations.
- pin_entry_state.dart: The PIN entry state and its problem enum.
- pin_setup_event.dart: The PIN setup events.
- pin_setup_state.dart: Declares state classes and enums for the PIN setup process.
- lock_page.dart: Renders the main lock screen with PIN input and biometric prompts.
- pin_setup_page.dart: Renders the page for creating a new PIN with keypad and confirmation.
- pin_verify_page.dart: Renders a verification page asking for the current PIN or biometric.
- biometric_auto_prompt.dart: Listens to app lifecycle events to trigger biometric prompts.
- current_pin_view.dart: Composes the layout for entering the current PIN with error messages.
- forgot_pin_button.dart: Provides the button that resets the app after confirmation.
- when_current.dart: Leaves a PIN page once done, only while it is on top.
- pin_dots.dart: Renders visual indicators showing how many digits have been entered.
- pin_entry_message.dart: Generates text messages based on state, such as countdowns or errors.
- pin_key.dart: Defines reusable widgets for numeric keys and action buttons.
- pin_keypad.dart: Constructs the full numeric keypad with biometric and delete options.
- pin_screen_layout.dart: Provides a shared layout structure for all PIN-related screens.

## Depends on
- lib/shared/security/domain/usecases/load_lock_settings.dart
- lib/shared/security/domain/usecases/verify_pin.dart
- lib/shared/security/domain/usecases/unlock_with_biometrics.dart
- lib/shared/security/domain/usecases/create_pin.dart
- lib/shared/blocs/app_lock/app_lock_bloc.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`). On-device biometric checks are pending.
