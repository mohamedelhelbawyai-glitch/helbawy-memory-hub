# welcome

## Purpose
The welcome feature guides new users through initial setup steps for language, theme, and optional app lock configuration before accessing the main app. It relies on shared domain entities and blocs from lib/shared/ to manage state without defining its own business logic.

## Flows
- User selects a preferred language via `WelcomeLanguageStep` which updates `SettingsCubit`.
- User selects a preferred theme via `WelcomeThemeStep` which updates `SettingsCubit`.
- User configures app lock settings via `WelcomeLockStep` which interacts with `AppLockBloc`.
- User navigates between steps using `WelcomeCubit` state transitions (`next`, `back`).
- User completes setup by calling `finishWelcome` on `SettingsCubit` to proceed.

## State holders
- WelcomeCubit: Manages the current step index (language, theme, appLock).
- SettingsCubit: Holds user preferences including language and theme selections.
- AppLockBloc: Manages the state of the app lock configuration.

## Files
- welcome_cubit.dart: Defines the step enumeration and navigation logic for the welcome flow.
- welcome_page.dart: Main page orchestrating the layout, conditionally rendering steps based on settings.
- welcome_actions.dart: Renders the bottom bar with Back, Next, or Get started buttons.
- welcome_header.dart: Displays the app logo, step title, body text, and progress indicator.
- welcome_language_step.dart: Presents a list of language options for selection.
- welcome_lock_step.dart: Presents the app lock toggle and biometric setup options.
- welcome_theme_step.dart: Presents a list of theme options for selection.
- welcome_step_indicator.dart: Renders a visual progress bar showing completed steps.

## Depends on
- lib/shared/blocs/settings/settings_cubit.dart
- lib/shared/blocs/app_lock/app_lock_bloc.dart
- lib/shared/preferences/domain/entities/app_preferences.dart
- lib/navigation/app_lock_flows.dart
- lib/l10n/generated/app_localizations.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`). On-device biometric checks are pending.
