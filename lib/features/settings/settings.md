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

## Recently Deleted and Backup (WI-0006, `specs/005-search-recently-deleted-backup/`)
- "// your data" section: `DataSection` with `RecentlyDeletedRow` and `BackupRow`.
- **Recently Deleted** (`/settings/recently-deleted`): `RecentlyDeletedCubit` lists deleted certificates, notes and goals (newest deleted first) with type and days left; Restore, and Delete permanently after `confirmPurge`. Logic in `lib/shared/recycle_bin/`; entries are erased 30 days after deletion when the app starts (`StartupCleanup`).
- **Backup** (`/settings/backup`) with Export (`/settings/backup/export`, `ExportBackupBloc`) and Restore (`/settings/backup/restore`, `RestoreBackupBloc`); both on the root navigator so nothing can lead away while they run. Logic, file format and restore engine in `lib/shared/backup/`. Passwords are hidden (`AppTextInput.isObscured`), never stored or logged; a restore is all or nothing.
- Files added: `recently_deleted_page.dart`, `backup_page.dart`, `export_backup_page.dart`, `restore_backup_page.dart`; widgets `deleted_entry_tile`, `purge_dialog`, `recently_deleted_view`, `recently_deleted_row`, `backup_row`, `backup_action_card`, `backup_password_fields`, `backup_progress`, `backup_error_view`, `restore_password_step`, `restore_mode_step`, `restore_summary`, `replace_confirm_dialog`, `data_section`.
- Depends on `lib/shared/recycle_bin/`, `lib/shared/backup/`, `lib/shared/entry_catalog/` (type labels).
- The Backup screens have no Claude design (`U3`); they use the existing components.
