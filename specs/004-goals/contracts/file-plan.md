# Contracts: file plan (for Phase 05, file by file)

Every new or changed file, with the existing file whose pattern it copies and the review slice it belongs to. Signatures: [`interfaces.md`](interfaces.md); UI and strings: [`ui-and-l10n.md`](ui-and-l10n.md); rules and SQL: [`../data-model.md`](../data-model.md). Paths are from the repo root. Actions: **new**, **move** (`git mv` then fix imports, no behaviour change), **change**.

Order inside a slice follows the build order of the rules (domain → data → DI → presentation → routes → tests); within a group the order shown is the dependency order.

## Slice A — storage, domain, data, list, create, detail, favorite, Home row

### A1. Shared and core (R5-2 … R5-7)

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| A1.1 | `lib/core/calendar_date.dart` | new | `dateOnly`, `daysBetween` — body of `CertificateStatus.daysBetween` (`lib/features/certificates/domain/entities/certificate_status.dart`) |
| A1.2 | `lib/features/certificates/domain/entities/certificate_status.dart` | change (R5-5) | `daysBetween` delegates to `lib/core/calendar_date.dart`; public API unchanged |
| A1.3 | `lib/shared/widgets/today_builder.dart` | move (R5-2) | from `lib/features/certificates/presentation/widgets/today_builder.dart`; import `../../core/clock.dart`; update `certificates_list_view.dart`, `certificate_detail_view.dart` |
| A1.4 | `lib/shared/widgets/labelled_section.dart` | move (R5-4) | from `lib/features/certificates/presentation/widgets/labelled_section.dart`; update `certificate_file_section.dart`, `certificate_detail_view.dart`, `certificate_facts_card.dart` |
| A1.5 | `lib/shared/widgets/app_date_input.dart` | move + rename (R5-3) | from `certificate_date_input.dart`, class `CertificateDateInput` → `AppDateInput`; update `certificate_form_fields.dart` |
| A1.6 | `lib/shared/widgets/confirm_dialog.dart` | change, additive (R5-7) | add `Future<bool> showConfirm(BuildContext, {required String title, required String body, required String confirmLabel, required String cancelLabel})`: `FilledButton(confirmLabel)` over `OutlinedButton(cancelLabel)`, no destructive style; `showDestructiveConfirm` untouched |
| A1.7 | `lib/shared/goal_overview/domain/entities/goal_status.dart` | new (R5-6) | enum + `isOpen` |
| A1.8 | `lib/shared/goal_overview/domain/entities/goal_summary.dart` | new | value class; pattern `lib/features/notes/domain/entities/note.dart` |
| A1.9 | `lib/shared/goal_overview/domain/entities/goal_due.dart` | new | sealed `GoalDue` + `of`; uses A1.1 |
| A1.10 | `lib/shared/goal_overview/domain/repositories/goal_count.dart` | new | `lib/shared/note_count/domain/note_count.dart` |
| A1.11 | `lib/shared/goal_overview/domain/repositories/goals_in_progress.dart` | new | interface in `interfaces.md` §1 |
| A1.12 | `lib/shared/goal_overview/presentation/widgets/goal_status_label.dart` | new | function `goalStatusLabel` |
| A1.13 | `lib/shared/goal_overview/presentation/widgets/goal_status_badge.dart` | new | `lib/features/certificates/presentation/widgets/certificate_status_badge.dart` |
| A1.14 | `lib/shared/goal_overview/presentation/widgets/goal_due_badge.dart` | new | same |
| A1.15 | `lib/shared/goal_overview/presentation/widgets/goal_progress_bar.dart` | new | — |
| A1.16 | `lib/shared/goal_overview/presentation/widgets/goal_favorite_button.dart` | new | `_FavoriteButton` in `lib/features/notes/presentation/widgets/note_row.dart` |
| A1.17 | `lib/shared/goal_overview/presentation/widgets/goal_summary_row.dart` | new | `lib/features/notes/presentation/widgets/note_row.dart` |

### A2. Database

| # | Path | Action | Notes |
|---|---|---|---|
| A2.1 | `lib/handlers/database/app_schema.dart` | change (R5-1) | append `_createGoals` (SQL in data-model §3); `appMigrations = [_createCertificates, _createNotes, _createGoals]` |

### A3. Goals domain (`lib/features/goals/domain/`)

| # | Path | Copy pattern from |
|---|---|---|
| A3.1 | `entities/goal_milestone.dart` | `notes/domain/entities/note.dart` (value equality) |
| A3.2 | `entities/goal_progress.dart` | `certificates/domain/entities/certificate_status.dart` (static rules) |
| A3.3 | `entities/goal_completion.dart` | same |
| A3.4 | `entities/goal.dart` | `notes/domain/entities/note.dart` + rule methods |
| A3.5 | `entities/goal_milestone_draft.dart` | `note.dart` |
| A3.6 | `entities/goal_draft.dart` | `notes/domain/entities/note_draft.dart` |
| A3.7 | `entities/goal_list_query.dart` | — (pure; data-model §2.1) |
| A3.8 | `repositories/goal_repository.dart` | `notes/domain/repositories/note_repository.dart` |
| A3.9 | `usecases/load_goals.dart`, `watch_goals.dart`, `get_goal.dart`, `save_new_goal.dart`, `set_goal_favorite.dart`, `set_goal_progress.dart`, `set_goal_milestone_done.dart`, `mark_goal_done.dart`, `validate_goal.dart`, `check_past_target_date.dart` | `notes/domain/usecases/{load_notes,watch_notes,get_note,save_new_note,set_note_favorite,validate_note}.dart` |

### A4. Goals data (`lib/features/goals/data/`)

| # | Path | Copy pattern from |
|---|---|---|
| A4.1 | `models/goal_milestone_row_model.dart` | `notes/data/models/note_row_model.dart` |
| A4.2 | `models/goal_row_model.dart` | `note_row_model.dart` + `_encodeDate` / `_optional` of `certificates/data/models/certificate_row_model.dart` |
| A4.3 | `datasources/goal_local_datasource.dart` | `notes/data/datasources/note_local_datasource.dart` (all methods incl. `update`, `markDeleted`, `unmarkDeleted` — used in slice B) |
| A4.4 | `repositories/goal_repository_impl.dart` | `notes/data/repositories/note_repository_impl.dart` |
| A4.5 | `repositories/goal_count_impl.dart` | `notes/data/repositories/note_count_impl.dart` |
| A4.6 | `repositories/goals_in_progress_impl.dart` | `note_count_impl.dart` |

### A5. Presentation (`lib/features/goals/presentation/`)

| # | Path | Copy pattern from |
|---|---|---|
| A5.1 | `bloc/goals_list_cubit.dart`, `bloc/goals_list_state.dart` | `notes/presentation/bloc/notes_list_cubit.dart` / `_state.dart` (query methods may be stubs that only `selectStatus` + `toggleFavorite` work in A; search/filter in B) |
| A5.2 | `bloc/goal_detail_cubit.dart`, `bloc/goal_detail_state.dart` | `notes/presentation/bloc/note_detail_cubit.dart` / `_state.dart` |
| A5.3 | `bloc/goal_form_bloc.dart`, `bloc/goal_form_event.dart`, `bloc/goal_form_state.dart` (new-goal path: text, date, milestones, tags, save, past-date, done question) | `certificates/presentation/bloc/certificate_form_bloc.dart` / `_event.dart` / `_state.dart` |
| A5.4 | `widgets/goals_skeleton.dart` | `notes/presentation/widgets/notes_skeleton.dart` |
| A5.5 | `widgets/add_goal_button.dart` (used inside `goals_list_view.dart`, not the page) | `certificates/presentation/widgets/add_certificate_button.dart` |
| A5.6 | `widgets/goal_status_tabs.dart` | — (`TabBar`, ui §2) |
| A5.7 | `widgets/goal_status_request_listener.dart` | — |
| A5.8 | `widgets/goals_list_view.dart` (rows, tabs, empty, tab-empty, error, loading) | `notes/presentation/widgets/notes_list_view.dart` |
| A5.9 | `pages/goals_list_page.dart` | `notes/presentation/pages/notes_list_page.dart` (no selection) |
| A5.10 | `widgets/goal_questions.dart` | `notes/presentation/widgets/note_delete_dialog.dart` |
| A5.11 | `widgets/goal_facts_card.dart` | `certificates/presentation/widgets/certificate_facts_card.dart` |
| A5.12 | `widgets/goal_progress_section.dart` | — (`Slider`, ui §2) |
| A5.13 | `widgets/goal_milestone_checklist.dart` | — (`CheckboxListTile`) |
| A5.14 | `widgets/goal_detail_actions.dart` (star only in A; Edit and Delete buttons added in B) | `notes/presentation/widgets/note_detail_actions.dart` |
| A5.15 | `widgets/goal_detail_view.dart` | `notes/presentation/widgets/note_detail_view.dart` |
| A5.16 | `pages/goal_detail_page.dart` | `notes/presentation/pages/note_detail_page.dart` |
| A5.17 | `widgets/goal_milestone_row.dart` | — (ui §2) |
| A5.18 | `widgets/goal_milestones_editor.dart` | — (`ReorderableListView`) |
| A5.19 | `widgets/goal_form_view.dart` (new-goal fields) | `certificates/presentation/widgets/certificate_form_view.dart` + `certificate_form_fields.dart` |
| A5.20 | `pages/goal_form_page.dart` | `certificates/presentation/pages/certificate_form_page.dart` |

### A6. Home row, wiring, routes, strings, docs

| # | Path | Action | Notes |
|---|---|---|---|
| A6.1 | `lib/features/home/presentation/bloc/home_goals_cubit.dart`, `home_goals_state.dart` | new | `home_notes_cubit.dart` / `home_notes_state.dart` |
| A6.2 | `lib/features/home/presentation/widgets/home_goals_row.dart` | new | `home_notes_row.dart` |
| A6.3 | `lib/features/home/presentation/widgets/home_areas_section.dart` | change (R5-9) | three cubits, three placeholders, empty only when all three empty |
| A6.4 | `lib/app/di/service_locator.dart` | change | `GoalRepository? goals`; `_registerGoalData`, `_registerGoalUseCases`, `_registerGoalStateHolders` with the slice-A use cases and holders; slice B adds its own (`UpdateGoal`, `DeleteGoal`, `RestoreGoal`, `GoalDeletionCubit`, `HomeGoalsInProgressCubit`) |
| A6.5 | `lib/navigation/app_routes.dart` | change | `goals`, `goalNew`, `goal`, `goalEdit`, `goalsShowing`, `goalsShowingOf` |
| A6.6 | `lib/navigation/app_router.dart` | change | `goals` route tree (`/goals`, `/goals/new`, `/goals/:id`; `/goals/:id/edit` added in B); Home provider `HomeGoalsCubit` |
| A6.7 | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | change | all keys of ui §5.2 (add all in A; some are used in B) |
| A6.8 | `lib/features/goals/goals.md` | new | `lib/features/notes/notes.md` |
| A6.9 | `lib/features/home/home.md` | change | Goals row and dependency on `shared/goal_overview/` |

### A7. Tests (slice A)

| # | Path | Copy pattern from |
|---|---|---|
| A7.1 | `test/core/calendar_date_test.dart` | `test/features/certificates/domain/certificate_status_test.dart` |
| A7.2 | `test/shared/goal_overview/goal_due_test.dart` | same |
| A7.3 | `test/features/goals/domain/goal_progress_test.dart`, `goal_test.dart`, `goal_draft_test.dart`, `goal_completion_test.dart`, `goal_list_query_test.dart`, `validate_goal_test.dart`, `check_past_target_date_test.dart` | `test/features/notes/domain/note_draft_test.dart`, `validate_note_test.dart` |
| A7.4 | `test/handlers/database/app_database_test.dart` | change: version 3, tables `goals`, `goals_listing`, `goal_milestones`, `goal_tags`; v2 → v3 upgrade keeps certificates and notes; goals CHECK constraints and cascade |
| A7.5 | `test/features/goals/data/goal_repository_test.dart` | `test/features/notes/data/note_repository_test.dart` |
| A7.6 | `test/support/goal_fakes.dart` (`aGoal()`, `FakeGoalRepository`, `FakeGoalCount`, `FakeGoalsInProgress`) | `test/support/note_fakes.dart` |
| A7.7 | `test/support/certificate_fakes.dart` (`FakeLocalData` takes `FakeGoalRepository? goals`), `test/support/app_harness.dart` (+ `goals`) | change (R5-10) |
| A7.8 | `test/features/goals/presentation/goals_list_cubit_test.dart`, `goal_detail_cubit_test.dart`, `goal_form_bloc_test.dart` | `test/features/notes/presentation/notes_list_cubit_test.dart`, `note_detail_cubit_test.dart`; `test/features/certificates/presentation/certificate_form_bloc_test.dart` |
| A7.9 | `test/features/goals/presentation/goals_list_page_test.dart`, `goal_detail_page_test.dart`, `goal_form_page_test.dart` | `test/features/notes/presentation/notes_list_page_test.dart`, `note_detail_page_test.dart`, `note_form_page_test.dart` |
| A7.10 | `test/shared/goal_overview/goal_summary_row_test.dart` | `test/shared/widgets/promoted_widgets_test.dart` |
| A7.11 | `test/shared/widgets/promoted_widgets_test.dart` | change: cover moved `TodayBuilder`, `LabelledSection`, `AppDateInput`, new `showConfirm` |
| A7.12 | `test/features/home/home_goals_cubit_test.dart`; `test/features/home/home_page_test.dart` (change: three rows, empty only when all zero, one error) | `home_notes_cubit_test.dart`, `home_page_test.dart` |
| A7.13 | `test/app/goals_flow_test.dart` (create, list tab, detail slider, milestones, mark done) | `test/app/notes_flow_test.dart` |

## Slice B — edit, delete and Undo, search/filter/sort, Home "Goals in progress", polish

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| B1 | `lib/features/goals/domain/usecases/update_goal.dart`, `delete_goal.dart`, `restore_goal.dart` | new | `notes/domain/usecases/{update_note,delete_notes,restore_notes}.dart` |
| B2 | `lib/features/goals/presentation/bloc/goal_form_*.dart`; `lib/navigation/app_router.dart` (`/goals/:id/edit`) | change | edit path: `Started` load, `StatusChanged`, `ProgressChanged`, not-dirty close, past date only when changed, `NotFound` on save |
| B3 | `lib/features/goals/presentation/widgets/goal_status_chips.dart` | new | `lib/features/settings/presentation/widgets/choice_setting.dart` |
| B4 | `lib/features/goals/presentation/widgets/goal_form_progress_slider.dart` | new | `goal_progress_section.dart` (A5.12) |
| B5 | `lib/features/goals/presentation/widgets/goal_form_view.dart`, `pages/goal_form_page.dart` | change | edit title, chips, slider, `_EditProblem` states |
| B6 | `lib/features/goals/presentation/bloc/goal_deletion_cubit.dart`, `goal_deletion_state.dart` | new | `notes/presentation/bloc/note_deletion_cubit.dart` / `_state.dart` (single id; `_isDeleting`) |
| B7 | `lib/features/goals/presentation/widgets/goal_delete_dialog.dart`; `goal_detail_actions.dart`, `pages/goal_detail_page.dart` (Edit and Delete buttons); `lib/app/di/service_locator.dart` (slice-B registrations) | new / change | `notes/presentation/widgets/note_delete_dialog.dart` |
| B8 | `lib/app/app.dart`, `lib/app/app_undo_listener.dart`, `lib/app/widgets/app_gate.dart` | change (R5-8) | `interfaces.md` §6 |
| B9 | `lib/features/goals/presentation/widgets/goals_search_field.dart`, `goals_filter_button.dart`, `goals_filter_sheet.dart`, `goals_filter_chips.dart`; `goals_list_view.dart`, `bloc/goals_list_cubit.dart` (query methods) | new / change | `lib/features/certificates/presentation/widgets/attach_source_sheet.dart` (bottom sheet) |
| B10 | `lib/features/home/presentation/bloc/home_goals_in_progress_cubit.dart`, `home_goals_in_progress_state.dart`; `widgets/home_goals_in_progress_section.dart`; `pages/home_page.dart` (`clock`); `lib/navigation/app_router.dart` (provider, `HomePage(clock:)`) | new / change (R5-9) | `home_notes_cubit.dart` + `NotesListCubit.toggleFavorite` |
| B11 | `lib/features/goals/goals.md`, `lib/features/home/home.md`, `lib/features/certificates/certificates.md` (moved widgets note), `README.md` (feature list, if it lists features) | change | docs |
| B12 | Tests: `test/features/goals/presentation/goal_form_bloc_edit_test.dart`, `goal_edit_page_test.dart`, `goal_deletion_cubit_test.dart`, `goal_delete_ui_test.dart`, `goals_filter_test.dart` (cubit + sheet + chips); `test/features/home/home_goals_in_progress_cubit_test.dart`; `test/app/goals_delete_flow_test.dart`; `test/app/ui_matrix_test.dart` (goals sweep) | new / change | `note_form_bloc_edit_test.dart`, `note_edit_page_test.dart`, `note_deletion_cubit_test.dart`, `note_delete_ui_test.dart`, `test/app/notes_delete_flow_test.dart`, `ui_matrix_test.dart` notes group |

`GoalListQuery` (A3.7) and its unit test are in slice A because the list state uses it; slice B only wires search, filters and sort into the UI.
