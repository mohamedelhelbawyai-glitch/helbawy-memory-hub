# home

## Purpose
The landing screen: a command header and an empty state, since no memory areas are built yet. The app bar offers "Lock now" when the lock is on.

## Flows
- User opens the app and sees the `CommandHeader` displaying "ls ~/memory" and the tagline.
- `AppEmptyState` always shows for now.
- With the lock on, the lock button in `HomeAppBar` adds `AppLockLockNowEvent` to `AppLockBloc`.

## State holders
None

## Files
- home_page.dart: Main page widget building the layout with header and empty state.
- home_app_bar.dart: App bar widget that reads lock state and exposes the lock action.

## Depends on
- lib/shared/blocs/app_lock/app_lock_bloc.dart
- lib/shared/widgets/command_header.dart
- lib/shared/widgets/app_empty_state.dart
- lib/shared/widgets/app_icon.dart
- lib/shared/widgets/logo_mark.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`). On-device biometric checks are pending.
