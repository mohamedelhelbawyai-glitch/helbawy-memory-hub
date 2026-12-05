# home

## Purpose
The landing screen: a command header and the "Certificates" row with its count. An empty state shows above the row while there is nothing yet. The app bar offers "Lock now" when the lock is on.

## Flows
- User opens the app and sees the `CommandHeader` displaying "ls ~/memory" and the tagline.
- The count states: placeholder while reading; empty state above the row at 0; the row alone otherwise; `StoredDataError` (retry, reset) when it cannot be read.
- Deleted certificates are not counted; Undo counts them again.
- Tapping the row opens the certificates list.
- With the lock on, the lock button in `HomeAppBar` adds `AppLockLockNowEvent` to `AppLockBloc`.

## State holders
- HomeCertificatesCubit: follows `CertificateCount`; loading again is the retry.

## Files
- home_page.dart: Main page widget building the layout with header and empty state.
- home_certificates_cubit.dart, home_certificates_state.dart: the count and its states.
- home_certificates_section.dart: what shows in each state.
- home_certificates_row.dart: the way into certificates.
- home_app_bar.dart: App bar widget that reads lock state and exposes the lock action.

## Depends on
- lib/shared/blocs/app_lock/app_lock_bloc.dart
- lib/shared/certificate_count/domain/certificate_count.dart (the only link to certificates)
- lib/shared/widgets/stored_data_error.dart
- lib/shared/widgets/shimmer_container.dart
- lib/shared/widgets/command_header.dart
- lib/shared/widgets/app_empty_state.dart
- lib/shared/widgets/app_icon.dart
- lib/shared/widgets/logo_mark.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`). On-device biometric checks are pending.
