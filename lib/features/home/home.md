# home

## Purpose
The landing screen: a command header and the "Certificates" and "Notes" rows with their counts. An empty state shows above the rows while both are empty. The app bar offers "Lock now" when the lock is on.

## Flows
- User opens the app and sees the `CommandHeader` displaying "ls ~/memory" and the tagline.
- The count states: placeholders while either count is read; the empty state above the rows only when both are 0; the rows alone otherwise; one `StoredDataError` (retry both, reset) when either cannot be read.
- Deleted certificates and notes are not counted; Undo counts them again.
- Tapping a row opens its list (`/certificates` or `/notes`).
- With the lock on, the lock button in `HomeAppBar` adds `AppLockLockNowEvent` to `AppLockBloc`.

## State holders
- HomeCertificatesCubit: follows `CertificateCount`; loading again is the retry.
- HomeNotesCubit: follows `NoteCount` the same way.

## Files
- home_page.dart: Main page widget building the layout with header and empty state.
- home_certificates_cubit.dart, home_certificates_state.dart: the count and its states.
- home_notes_cubit.dart, home_notes_state.dart: the notes count and its states.
- home_areas_section.dart: what shows in each state, from both counts.
- home_certificates_row.dart, home_notes_row.dart: the ways into certificates and notes.
- home_app_bar.dart: App bar widget that reads lock state and exposes the lock action.

## Depends on
- lib/shared/blocs/app_lock/app_lock_bloc.dart
- lib/shared/certificate_count/domain/certificate_count.dart (the only link to certificates)
- lib/shared/note_count/domain/note_count.dart (the only link to notes)
- lib/shared/widgets/stored_data_error.dart
- lib/shared/widgets/shimmer_container.dart
- lib/shared/widgets/command_header.dart
- lib/shared/widgets/app_empty_state.dart
- lib/shared/widgets/app_icon.dart
- lib/shared/widgets/logo_mark.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`); Notes row added in WI-0004. On-device biometric checks are pending.
