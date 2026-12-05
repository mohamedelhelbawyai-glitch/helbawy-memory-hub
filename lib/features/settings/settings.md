# settings

## Purpose
This feature provides the Settings screen for My Hub, allowing users to configure appearance preferences and manage app lock security. It relies entirely on shared domain entities and business logic from lib/shared/.

## Flows
- User opens Settings page to view current theme and language selections.
- User selects a new Theme or Language via `ChoiceSetting` chips.
- User toggles App Lock, Biometric auth, or changes the lock timeout duration.
- User initiates a PIN change flow if App Lock is enabled.
- State updates are reflected immediately via `SettingsCubit` and `AppLockBloc`.

## State holders
- `SettingsCubit`: Manages theme and language preferences.
- `AppLockBloc`: Manages app lock state, biometric availability, and lock timeout settings.

## Files
- `settings_page.dart`: Main page widget assembling the sections.
- `appearance_section.dart`: Displays and updates Theme and Language choices using `SettingsCubit`.
- `choice_setting.dart`: Generic widget for rendering exclusive choice chips with help text.
- `lock_after_dialog.dart`: Dialog widget for selecting a lock timeout duration.
- `lock_after_row.dart`: List item displaying current lock timeout and triggering the selection dialog.
- `privacy_section.dart`: Displays App Lock, Biometric, and Lock After settings using `AppLockBloc`.
- `settings_card.dart`: Generic card widget to group settings with a caption.

## Depends on
- `lib/shared/blocs/settings/settings_cubit.dart`
- `lib/shared/blocs/app_lock/app_lock_bloc.dart`
- `lib/shared/preferences/domain/entities/app_preferences.dart`
- `lib/shared/security/domain/entities/lock_after.dart`
- `lib/navigation/app_lock_flows.dart`

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`). On-device biometric checks are pending.
