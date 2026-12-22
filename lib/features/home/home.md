# home

## Purpose
The landing screen: a command header and the "Certificates", "Notes", "Skills", "Goals" and "To learn" rows, in that order, with their counts. An empty state shows above the rows while all five are empty. The app bar offers "Lock now" when the lock is on. Below the rows, "Goals in progress" lists up to three goals in progress.

## Flows
- User opens the app and sees the `CommandHeader` displaying "ls ~/memory" and the tagline.
- The count states: placeholders while any count is read; the empty state above the rows only when all five are 0; the rows alone otherwise; one `StoredDataError` (retry all, reset) when any cannot be read.
- Deleted certificates, notes, skills, goals and learning topics are not counted; Undo counts them again.
- Tapping a row opens its list (`/certificates`, `/notes`, `/skills`, `/goals` or `/learning`; Goals opens on In progress, To learn opens on To learn).
- With the lock on, the lock button in `HomeAppBar` adds `AppLockLockNowEvent` to `AppLockBloc`.
- "Goals in progress" (`// Goals in progress`): up to 3 In progress goals, most recently updated first, as the same rows as the Goals list (title, area and date, bar and percent, status and due badges, tags, star); hidden with none, while reading and on a read error (the areas show those); a fresh list after any change, delete or Undo.
- Tapping a goal there pushes its detail; Back returns to Home. The star saves at once without reordering and goes back with "Could not save. Try again." when it fails.
- The areas' "Try again" also reads the goals in progress again when they failed with the same error.

## State holders
- HomeCertificatesCubit: follows `CertificateCount`; loading again is the retry.
- HomeNotesCubit: follows `NoteCount` the same way.
- HomeSkillsCubit: follows `SkillCount` the same way.
- HomeGoalsCubit: follows `GoalCount` the same way.
- HomeLearningCubit: follows `LearningCount` the same way.
- HomeGoalsInProgressCubit: follows `GoalsInProgress` (limit 3) and stars goals optimistically; loading again is the retry.

## Files
- home_page.dart: Main page widget building the layout with header and empty state; takes `clock` for the goals' due badges.
- home_certificates_cubit.dart, home_certificates_state.dart: the count and its states.
- home_notes_cubit.dart, home_notes_state.dart: the notes count and its states.
- home_skills_cubit.dart, home_skills_state.dart: the skills count and its states.
- home_goals_cubit.dart, home_goals_state.dart: the goals count and its states.
- home_learning_cubit.dart, home_learning_state.dart: the learning topics count and its states.
- home_areas_section.dart: what shows in each state, from the five counts.
- home_certificates_row.dart, home_notes_row.dart, home_skills_row.dart, home_goals_row.dart, home_learning_row.dart: the ways into certificates, notes, skills, goals and To learn.
- home_app_bar.dart: App bar widget that reads lock state and exposes the lock action.
- home_goals_in_progress_cubit.dart, home_goals_in_progress_state.dart: the goals in progress and their states.
- home_goals_in_progress_section.dart: the "Goals in progress" section.

## Depends on
- lib/shared/blocs/app_lock/app_lock_bloc.dart
- lib/shared/certificate_count/domain/certificate_count.dart (the only link to certificates)
- lib/shared/note_count/domain/note_count.dart (the only link to notes)
- lib/shared/skill_count/domain/skill_count.dart (the only link to skills)
- lib/shared/goal_overview/ (`GoalCount`, `GoalsInProgress` and the shared `GoalSummaryRow`; the only link to goals)
- lib/shared/learning_count/domain/learning_count.dart (the only link to learning)
- lib/shared/widgets/stored_data_error.dart
- lib/shared/widgets/shimmer_container.dart
- lib/shared/widgets/command_header.dart
- lib/shared/widgets/app_empty_state.dart
- lib/shared/widgets/app_icon.dart
- lib/shared/widgets/logo_mark.dart
- lib/shared/widgets/labelled_section.dart
- lib/shared/widgets/today_builder.dart

## Status
Built in WI-0002 (`specs/001-welcome-home-lock/`); Notes row added in WI-0004; Goals row added in WI-0005. Skills row added in WI-0006 (U13: order Certificates, Notes, Skills, Goals). To learn row added in WI-0007 (5th row below Goals; empty only when all five areas are 0). On-device biometric checks are pending. "Goals in progress" added in WI-0005 Slice B.

## Search and Favorites (WI-0008)
- `HomeSearchRow` ("Search everything") sits at the top and pushes `/search` (`lib/features/search/`).
- `HomeFavoritesSection` (`HomeFavoritesCubit`, `WatchFavorites`) shows up to 4 starred entries of every type, newest updated first, with their type; with none it says how to add one; when the entries cannot be read the section is hidden (the areas show the error).
