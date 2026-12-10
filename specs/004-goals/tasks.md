# Tasks: Goals

**Input**: [spec.md](spec.md) (approved U11), [plan.md](plan.md) (approved U14; R5-1…R5-10 U12; Q1–Q5 U13), [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md) · **Work item**: `WI-0005` · **Branch**: `004-goals`

**Format**: `- [ ] T### [P?] [US#?] description — exact repo-relative path (needs: IDs) · pattern: file to copy`. `[P]` = may run alongside neighbouring `[P]` tasks (different files, every `needs` done). `pattern:` names the existing file whose structure the new file copies (from `contracts/file-plan.md`); "—" means no sibling pattern, follow the contract row named in the task.

**Rules**
- Test tasks come BEFORE the implementation tasks they verify (write the failing test first, then the implementation).
- One file per task wherever possible. A task that must touch several files (a `git mv` with import fixes, a check run) says so.
- Tests use hand-written fakes (`test/support/`) and real SQLite through `sqflite_common_ffi`; test paths mirror `lib/`; app-wide flows live in `test/app/`. No mocking library.
- Every user-facing string comes from `AppLocalizations`; colors, text styles, spacing, sizes and icons come from `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppAssetsIcons`. No new token, asset, package, permission or native change (plan *New Dependencies*, *Platform Impact*).
- Never hand-edit `lib/l10n/generated/`, lockfiles or generated plugin files. Run `flutter gen-l10n` after every `.arb` change. Never commit unless the user asks.
- Imports inside `lib/` are relative. Goals code never imports `lib/features/notes/` or `lib/features/certificates/`; `lib/shared/` never imports a feature; Home imports only `lib/shared/goal_overview/` (plan C6, C8).
- Review slices: **Slice A** (T001–T110) and **Slice B** (T111–T165) are the plan's two code-review slices; Slice B starts only after Checkpoint A.

**User stories** (spec priority): **US1** Create a goal (`GO-01`, P1) · **US2** View goals by status (`GO-03`, P1) · **US3** Update status and progress (`GO-04`, P1) · **US4** Edit a goal (`GO-05`, P1) · **US5** Delete a goal (`GO-06`, P1) · **US7** Goals on Home (`HOME-GO`, P1) · **US6** Milestones (`GO-02`, P2) · **US8** Goals in progress on Home (`HOME-GP`, P3) · **US9** Search, filter and sort (`GO-SF`, P3) · **US10** Favorite (`GO-FAV`, P3).

**Story order note**: P1 stories come first inside each slice, in dependency order (US2 list is where every other story lands). US6 milestone widgets are built inside the US1 form and US3 detail phases because GO-01.1 puts Milestones in the new form and the detail layout shows the checklist; they are tagged `[US6]` and US6 has its own checkpoint. US10's star is drawn by the shared row (US2) and the detail actions (US3); it is tagged `[US10]` there and has its own checkpoint. US3's status chips (GO-04.4) live in the Edit form, so they are built in the US4 phase of Slice B.

---

# SLICE A — storage, domain, data, list, create, detail, favorite, Home row (code review 1)

## Phase 1: Setup (strings, routes, shared moves R5-2…R5-5, R5-7, migration 3 R5-1)

**Purpose**: Everything the foundational code and every story need to compile: strings, route constants, the shared widgets moved out of Certificates, the day math, the non-destructive confirm dialog, and the schema.

- [X] T001 [P] Add the 65 new English keys of `contracts/ui-and-l10n.md` §5.2, each with an `@key` description and typed placeholders (`goalsTabSummary` status String + count int; `goalDaysLeft`, `goalOverdueBy`, `listFilterSortCount`, `listShowCount` n int with plural rules; `goalTargetDateLine`, `goalAreaAndDate`, `listSortChip` String; `goalPercent`, `goalMilestonesDone`, `goalMilestonesSummary` int), using the spec's exact copy (FR-009) — `lib/l10n/app_en.arb` (needs: none) · pattern: existing `notes*` keys in the same file
- [X] T002 [P] Add the same 65 keys in Arabic with the approved text, the derived plural forms (one, two, few, many, other) of `goalDaysLeft` / `goalOverdueBy`, the derived `listSortChip`, `listShowCount` and `goalMilestonesSummary` order (Q2, U13), and Western-digit placeholders (U5) — `lib/l10n/app_ar.arb` (needs: none) · pattern: existing `notes*` keys in the same file
- [X] T003 Run `flutter gen-l10n` and confirm the 65 getters exist; do not edit the output — `lib/l10n/generated/` (generated) (needs: T001, T002)
- [X] T004 [P] Write `dateOnly` and `daysBetween` tests: same day = 0, tomorrow = 1, yesterday = −1, across a daylight-saving change, across year end, time of day ignored (D20) — `test/core/calendar_date_test.dart` (needs: none) · pattern: `test/features/certificates/domain/certificate_status_test.dart`
- [X] T005 Implement `DateTime dateOnly(DateTime)` and `int daysBetween(DateTime from, DateTime to)` with the body of `CertificateStatus.daysBetween` (R5-5) — `lib/core/calendar_date.dart` (needs: T004) · pattern: `lib/features/certificates/domain/entities/certificate_status.dart`
- [X] T006 Make `CertificateStatus.daysBetween` delegate to `lib/core/calendar_date.dart`, keeping its public API; run `flutter test test/features/certificates` — `lib/features/certificates/domain/entities/certificate_status.dart` (needs: T005) · pattern: —
- [X] T007 Extend shared-widget tests: `TodayBuilder` rebuilds with a new day on resume (injected `Clock`), `LabelledSection` shows label and child, `AppDateInput` shows `datePick` until set and offers `dateClear` once set, `showConfirm` returns `true` on confirm and `false` on cancel or dismiss, shows both labels and no destructive style; all import from `lib/shared/widgets/` — `test/shared/widgets/promoted_widgets_test.dart` (needs: T003) · pattern: existing groups in the same file
- [X] T008 Move `TodayBuilder` with `git mv` (R5-2), fix its `../../core/clock.dart` import and the imports in `certificates_list_view.dart` and `certificate_detail_view.dart`; no behaviour change — `lib/shared/widgets/today_builder.dart` (from `lib/features/certificates/presentation/widgets/today_builder.dart`), `lib/features/certificates/presentation/widgets/certificates_list_view.dart`, `lib/features/certificates/presentation/widgets/certificate_detail_view.dart` (needs: T007) · pattern: the moved file itself
- [X] T009 Move `LabelledSection` with `git mv` (R5-4) and fix the imports in `certificate_file_section.dart`, `certificate_detail_view.dart`, `certificate_facts_card.dart`; no behaviour change — `lib/shared/widgets/labelled_section.dart` (from `lib/features/certificates/presentation/widgets/labelled_section.dart`) and the three callers (needs: T008) · pattern: the moved file itself
- [X] T010 [P] Move `certificate_date_input.dart` with `git mv` to `app_date_input.dart`, rename class `CertificateDateInput` → `AppDateInput` (R5-3), and update `certificate_form_fields.dart`; no behaviour change — `lib/shared/widgets/app_date_input.dart`, `lib/features/certificates/presentation/widgets/certificate_form_fields.dart` (needs: T007) · pattern: the moved file itself
- [X] T011 [P] Add `Future<bool> showConfirm(BuildContext, {required String title, required String body, required String confirmLabel, required String cancelLabel})`: `FilledButton(confirmLabel)` over `OutlinedButton(cancelLabel)`, dismiss = `false`; leave `showDestructiveConfirm` untouched (R5-7, additive) — `lib/shared/widgets/confirm_dialog.dart` (needs: T007) · pattern: `showDestructiveConfirm` in the same file
- [X] T012 [P] Add `enum GoalStatus { inProgress, planned, done, abandoned }` (declaration order = tab order) with `bool get isOpen` (R5-6) — `lib/shared/goal_overview/domain/entities/goal_status.dart` (needs: none) · pattern: — (data-model §1)
- [X] T013 Add route constants `goals`, `goalNew`, `goal(id)`, `goalEdit(id)`, `goalsShowing(status, goalId:)` and the parser `goalsShowingOf(Map<String, String>)` returning `({GoalStatus status, int goalId})?` (null for a missing or unknown value); import only `goal_status.dart` — `lib/navigation/app_routes.dart` (needs: T012) · pattern: `notes`, `note(id)` constants in the same file
- [X] T014 [P] Extend database tests: schema version 3 with tables `goals`, `goal_milestones`, `goal_tags` and index `goals_listing`; v2 → v3 upgrade keeps certificate and note rows; CHECK constraints reject a bad status, progress outside 0–100, `done` without `completed_at` (and the reverse), an empty milestone title; deleting a goal row cascades to milestones and tags; damaged file still `storageUnreadable` (FR-003, R5-10) — `test/handlers/database/app_database_test.dart` (needs: none) · pattern: the v2 group in the same file
- [X] T015 Append migration 3 `_createGoals` with the SQL of data-model §3 and set `appMigrations = [_createCertificates, _createNotes, _createGoals]`; migrations 1 and 2 untouched (R5-1) — `lib/handlers/database/app_schema.dart` (needs: T014) · pattern: `_createNotes` in the same file

**Setup checkpoint**: `flutter gen-l10n` · `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/core test/shared/widgets test/handlers test/features/certificates` green (moves changed no certificate behaviour).

---

## Phase 2: Foundational (shared goal overview, Goals domain, data, DI, fakes, state holders)

**Purpose**: The domain rules, storage and state holders every story uses.
**⚠️ CRITICAL**: No user story phase starts before the Foundation checkpoint.

### Shared goal overview domain (R5-6)

- [X] T016 [P] Add `GoalSummary` (id, title, area?, targetDate?, status, progress, tags, isFavorite; value equality; `copyWith(isFavorite:)`) — `lib/shared/goal_overview/domain/entities/goal_summary.dart` (needs: T012) · pattern: `lib/features/notes/domain/entities/note.dart`
- [X] T017 [P] Write `GoalDue.of` tests: no date → null; Done / Abandoned → null (U9); today → `GoalDueToday`; +1 → `GoalDaysLeft(1)`; +14 → soon; +15 → not soon; −1 → `GoalOverdue(1)`; `isOpen` for each status (GO-03.2, GO-03.3, GO-03.E2, D20) — `test/shared/goal_overview/goal_due_test.dart` (needs: T005, T012) · pattern: `test/features/certificates/domain/certificate_status_test.dart`
- [X] T018 Implement sealed `GoalDue` (`GoalDueToday`, `GoalDaysLeft(days)` with `isSoon`, `GoalOverdue(days)`, `soonDays = 14`, `static GoalDue? of(...)` using `daysBetween`) — `lib/shared/goal_overview/domain/entities/goal_due.dart` (needs: T017) · pattern: `lib/features/certificates/domain/entities/certificate_status.dart`
- [X] T019 [P] Add `abstract interface class GoalCount { Stream<Result<int>> watch(); }` — `lib/shared/goal_overview/domain/repositories/goal_count.dart` (needs: none) · pattern: `lib/shared/note_count/domain/note_count.dart`
- [X] T020 Add `abstract interface class GoalsInProgress` with `watch({required int limit})` and `setFavorite(int, {required bool isFavorite})` (interfaces §1) — `lib/shared/goal_overview/domain/repositories/goals_in_progress.dart` (needs: T016) · pattern: `lib/shared/note_count/domain/note_count.dart`

### Goals domain entities and rules

- [X] T021 [P] Write `GoalProgress` tests: `ofMilestones` 1/8 = 13, 1/3 = 33, 2/3 = 67, 0/n = 0, n/n = 100; `snapToStep` 0, 2.4 → 0, 2.5 → 5, 97.6 → 100, clamp below 0 and above 100; `statusAfterRise` Planned + >0 → In progress, Planned + 0 → Planned, In progress / Done / Abandoned unchanged, never downward (FR-002, GO-02.E6, D4, D5, A6, SC-003) — `test/features/goals/domain/goal_progress_test.dart` (needs: T012) · pattern: `test/features/notes/domain/note_draft_test.dart`
- [X] T022 Implement `GoalProgress` (`step`, `full`, `ofMilestones`, `snapToStep`, `statusAfterRise`) — `lib/features/goals/domain/entities/goal_progress.dart` (needs: T021) · pattern: `lib/features/certificates/domain/entities/certificate_status.dart`
- [X] T023 [P] Write `GoalCompletion.dateFor` tests: becomes Done → now; stays Done → previous date kept; leaves Done → null; not Done → null (GO-04.3, GO-04.E5, D3) — `test/features/goals/domain/goal_completion_test.dart` (needs: T012) · pattern: `test/features/notes/domain/note_draft_test.dart`
- [X] T024 Implement `GoalCompletion.dateFor` — `lib/features/goals/domain/entities/goal_completion.dart` (needs: T023) · pattern: `lib/features/certificates/domain/entities/certificate_status.dart`
- [X] T025 [P] Add `GoalMilestone` (id, title, isDone; value equality) — `lib/features/goals/domain/entities/goal_milestone.dart` (needs: none) · pattern: `lib/features/notes/domain/entities/note.dart`
- [X] T026 [P] Write `Goal` tests: `summary` maps row fields; `withSliderProgress` snaps to 5 and raises Planned to In progress; `withMilestoneDone` recomputes progress (halves up) and raises Planned, never lowers status for Done / Abandoned / In progress (GO-04.E2, A6); `asksToMarkDone` true only at 100 and not Done (D2) — `test/features/goals/domain/goal_test.dart` (needs: T016, T022, T025) · pattern: `test/features/notes/domain/note_draft_test.dart`
- [X] T027 Implement `Goal` with `summary`, `withSliderProgress`, `withMilestoneDone`, `asksToMarkDone` — `lib/features/goals/domain/entities/goal.dart` (needs: T026) · pattern: `lib/features/notes/domain/entities/note.dart`
- [X] T028 [P] Add `GoalMilestoneDraft` (key, title, isDone; value equality) — `lib/features/goals/domain/entities/goal_milestone_draft.dart` (needs: none) · pattern: `lib/features/notes/domain/entities/note.dart`
- [X] T029 Write `GoalDraft` tests: `limitTitle` 80 runes (EN, AR, emoji); tags trim, drop one leading `#`, ignore empty, duplicate and 9th; `GoalDraft.of(goal)` copies every field with milestone key = id (GO-05.E1); `withSliderProgress` only without counted milestones; `withStatus(done)` sets 100 without milestones and keeps the milestone share with them (D6); chip after slider wins (D4, GO-04.E6); milestone add / title / done / remove / move (final-index, first and last) recompute progress and raise Planned (GO-01.E6, U10); empty-title milestones not counted (GO-02.E4); removing the last counted milestone keeps progress (GO-02.E5, D5); `resolvedForSave` trims and drops empty milestones; value equality for the dirty check (GO-05.E2) — `test/features/goals/domain/goal_draft_test.dart` (needs: T027, T028) · pattern: `test/features/notes/domain/note_draft_test.dart`
- [X] T030 Implement `GoalDraft` (`maxTitleLength`, `maxTags`, `limitTitle`, `of`, `withTag`, `withoutTag`, `withSliderProgress`, `withStatus`, milestone methods, `countedMilestones`, `hasMilestones`, `asksToMarkDone`, `resolvedForSave`, equality) — `lib/features/goals/domain/entities/goal_draft.dart` (needs: T029) · pattern: `lib/features/notes/domain/entities/note_draft.dart`
- [X] T031 [P] Write `GoalListQuery` tests: tab filter; search on title and tags ignoring case and surrounding spaces; favorites only; tags any-of; `recentlyUpdated` with ties by createdAt then id (D11); `titleAToZ` lower-cased with ties; `targetDate` earliest first, no date last, ties by updatedAt (GO-SF.4, D11); `countByStatus` has all four statuses and ignores search and filters (GO-SF.7, SC-004); `tagsOf` distinct and sorted; `activeFilterCount`; `withoutFilters` keeps status and search; `cleared` also empties search (D10) — `test/features/goals/domain/goal_list_query_test.dart` (needs: T027) · pattern: `test/features/notes/domain/note_draft_test.dart`
- [X] T032 Implement `GoalSort` and `GoalListQuery` (`matches`, `select`, `countByStatus`, `tagsOf`, `activeFilterCount`, `withoutFilters`, `cleared`, `copyWith`) — `lib/features/goals/domain/entities/goal_list_query.dart` (needs: T031) · pattern: — (data-model §2.1)
- [X] T033 Add the `GoalRepository` interface of interfaces §2 — `lib/features/goals/domain/repositories/goal_repository.dart` (needs: T027, T030) · pattern: `lib/features/notes/domain/repositories/note_repository.dart`

### Goals use cases (Slice A set)

- [X] T034 [P] Write `ValidateGoal` tests: empty and spaces-only title → `titleRequired`; any title → none (GO-01.2, GO-05.E4) — `test/features/goals/domain/validate_goal_test.dart` (needs: T030) · pattern: `test/features/notes/domain/validate_note_test.dart`
- [X] T035 Implement `ValidateGoal` and `enum GoalError { titleRequired }` — `lib/features/goals/domain/usecases/validate_goal.dart` (needs: T034) · pattern: `lib/features/notes/domain/usecases/validate_note.dart`
- [X] T036 [P] Write `CheckPastTargetDate` tests: new goal with a past date → true; today → false; no date → false; edit with an unchanged past date → false; edit changed to a past date → true (GO-01.3, GO-05.E5, D1) — `test/features/goals/domain/check_past_target_date_test.dart` (needs: T030) · pattern: `test/features/notes/domain/validate_note_test.dart`
- [X] T037 Implement `CheckPastTargetDate` using `daysBetween` — `lib/features/goals/domain/usecases/check_past_target_date.dart` (needs: T005, T036) · pattern: `lib/features/notes/domain/usecases/validate_note.dart`
- [X] T038 [P] Implement `LoadGoals` — `lib/features/goals/domain/usecases/load_goals.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/load_notes.dart`
- [X] T039 [P] Implement `WatchGoals` — `lib/features/goals/domain/usecases/watch_goals.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/watch_notes.dart`
- [X] T040 [P] Implement `GetGoal` — `lib/features/goals/domain/usecases/get_goal.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/get_note.dart`
- [X] T041 [P] Implement `SaveNewGoal` (`create(draft.resolvedForSave())`) — `lib/features/goals/domain/usecases/save_new_goal.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/save_new_note.dart`
- [X] T042 [P] Implement `SetGoalFavorite` — `lib/features/goals/domain/usecases/set_goal_favorite.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/set_note_favorite.dart`
- [X] T043 [P] Implement `SetGoalProgress` (`withSliderProgress`, `saveTracking`, success carries the updated goal) — `lib/features/goals/domain/usecases/set_goal_progress.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/set_note_favorite.dart`
- [X] T044 [P] Implement `SetGoalMilestoneDone` (`withMilestoneDone`, `saveTracking`, success carries the updated goal) — `lib/features/goals/domain/usecases/set_goal_milestone_done.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/set_note_favorite.dart`
- [X] T045 [P] Implement `MarkGoalDone` — `lib/features/goals/domain/usecases/mark_goal_done.dart` (needs: T033) · pattern: `lib/features/notes/domain/usecases/set_note_favorite.dart`

### Goals data

- [X] T046 [P] Write repository tests on `sqflite_common_ffi`: create with milestones and tags in order, kept after reopen (SC-002); new goal Planned 0% without ticks, In progress with ticks (GO-01.4, GO-01.E6); list order `updated_at DESC, created_at DESC, id DESC` (GO-03.E8, D11); `find` deleted or absent → `notFound` (GO-03.E10); `update` replaces fields, milestones (order, ticks) and tags, keeps `created_at` and favorite, sets / keeps / clears `completed_at` (D3, GO-04.E5), `notFound` when deleted (GO-05.E8); `saveTracking` writes progress, status, ticks and `updated_at` (GO-04.E8, D19); `markDone` sets status and completion, no-op when Done (GO-04.E1); `setFavorite` keeps `updated_at` (GO-FAV.2, A7); `delete` hides from list, count and in-progress (FR-004, GO-06.1); `restore` brings every value back unchanged incl. `updated_at` (GO-06.E3, D19); `listInProgress(limit: 3)` (HOME-GP.1); `ENOSPC` / `SQLITE_FULL` → `storageFull`, other write errors → `saveFailed` (GO-01.E5, GO-05.E6); damaged file → `storageUnreadable` (GO-03.E6); `GoalCountImpl.watch` and `GoalsInProgressImpl.watch` emit now and after each change, latest read wins (HOME-GO.3, HOME-GP.5) — `test/features/goals/data/goal_repository_test.dart` (needs: T015, T033) · pattern: `test/features/notes/data/note_repository_test.dart`
- [X] T047 Implement `GoalMilestoneRowModel` (`rowOf`, `milestoneOf`) — `lib/features/goals/data/models/goal_milestone_row_model.dart` (needs: T025, T028) · pattern: `lib/features/notes/data/models/note_row_model.dart`
- [X] T048 Implement `GoalRowModel` (`statusNames`, `newRowOf`, `rowOf`, `goalOf`; empty trimmed text → null; date `yyyy-MM-dd`) — `lib/features/goals/data/models/goal_row_model.dart` (needs: T027, T030, T047) · pattern: `lib/features/notes/data/models/note_row_model.dart` + `_encodeDate` / `_optional` of `lib/features/certificates/data/models/certificate_row_model.dart`
- [X] T049 Implement `MissingGoal` and `GoalLocalDatasource` with every method of data-model §3.1 (incl. `update`, `markDeleted`, `unmarkDeleted` used by Slice B), each write in one transaction, `GoalCompletion.dateFor` inside `update` — `lib/features/goals/data/datasources/goal_local_datasource.dart` (needs: T015, T024, T048) · pattern: `lib/features/notes/data/datasources/note_local_datasource.dart` (drop drafts)
- [X] T050 Implement `GoalRepositoryImpl(datasource, StartupCleanup, Clock)` with `_read` / `_write` / `_failureKindOf` / `_isOutOfStorage` and the `changes` stream — `lib/features/goals/data/repositories/goal_repository_impl.dart` (needs: T046, T049) · pattern: `lib/features/notes/data/repositories/note_repository_impl.dart` (no `onDraftsChanged`)
- [X] T051 [P] Implement `GoalCountImpl` — `lib/features/goals/data/repositories/goal_count_impl.dart` (needs: T019, T050) · pattern: `lib/features/notes/data/repositories/note_count_impl.dart`
- [X] T052 [P] Implement `GoalsInProgressImpl` (re-read `listInProgress(limit:)` on each change, latest read wins, map `Goal.summary`; `setFavorite` delegates) — `lib/features/goals/data/repositories/goals_in_progress_impl.dart` (needs: T020, T050) · pattern: `lib/features/notes/data/repositories/note_count_impl.dart`
- [X] T053 Register Goals data and Slice-A use cases: optional `GoalRepository? goals`; `_registerGoalData` (datasource, repository, `GoalCount`, `GoalsInProgress`) and `_registerGoalUseCases` (T035, T037, T038–T045) after the note ones (interfaces §7) — `lib/app/di/service_locator.dart` (needs: T035, T037, T038, T039, T040, T041, T042, T043, T044, T045, T050, T051, T052) · pattern: `_registerNoteData` / `_registerNoteUseCases` in the same file

### Test support

- [X] T054 Add `aGoal()` builder, `FakeGoalRepository` (in-memory, change stream, per-method failure injection), `FakeGoalCount`, `FakeGoalsInProgress` — `test/support/goal_fakes.dart` (needs: T019, T020, T033) · pattern: `test/support/note_fakes.dart`
- [X] T055 Let `FakeLocalData` take `FakeGoalRepository? goals` and erase it on reset (R5-10) — `test/support/certificate_fakes.dart` (needs: T054) · pattern: the `notes` parameter in the same file

### State holders (shared by several stories)

- [X] T056 [P] Write `GoalsListCubit` tests: Initial → Loading → Loaded; read failure → Error (never empty, GO-03.E6) and `load()` retries; `selectStatus` changes the tab and applies when called before the first read (D9); counts from all goals (SC-004); background reload keeps query and `actionFailureCount` (GO-04.E8); stale read dropped; `toggleFavorite` optimistic, per-id guard, revert + `actionFailureCount` on failure, order unchanged (GO-FAV.1–.3); subscription cancelled on close — `test/features/goals/presentation/goals_list_cubit_test.dart` (needs: T054) · pattern: `test/features/notes/presentation/notes_list_cubit_test.dart`
- [X] T057 [P] Implement `GoalsListState` (Initial, Loading, Loaded with `goals`, `query`, `actionFailureCount` and getters `counts`, `shown`, `allTags`, `isEmpty`, `isTabEmpty`; Error with the standard fields) — `lib/features/goals/presentation/bloc/goals_list_state.dart` (needs: T032) · pattern: `lib/features/notes/presentation/bloc/notes_list_state.dart`
- [X] T058 Implement `GoalsListCubit` with `load`, `selectStatus`, `toggleFavorite` (query methods of interfaces §5.1 come in T149) — `lib/features/goals/presentation/bloc/goals_list_cubit.dart` (needs: T038, T039, T042, T056, T057) · pattern: `lib/features/notes/presentation/bloc/notes_list_cubit.dart` (no drafts, no selection)
- [X] T059 [P] Write `GoalDetailCubit` tests: load; NotFound on first read and when the goal disappears from the change stream (GO-03.E10); Error + retry (GO-03.E9); `setProgress` optimistic, Planned → In progress, revert + `failedAction: tracking` on failure (GO-04.1, GO-04.E7), ignored with milestones or when not open; `setMilestoneDone` recomputes and saves (GO-02.2, GO-02.E3), revert on failure; `doneQuestionCount` grows when a save leaves 100% and not Done (GO-04.2, D2); `markDone` success via `WatchGoals`, failure → `failedAction: markDone`, repeat tap ignored (D17); reload keeps `failedAction`, `actionFailureCount`, `doneQuestionCount`; `toggleFavorite` optimistic + revert (GO-FAV.3) — `test/features/goals/presentation/goal_detail_cubit_test.dart` (needs: T054) · pattern: `test/features/notes/presentation/note_detail_cubit_test.dart`
- [X] T060 [P] Implement `GoalDetailState` (Initial, Loading, NotFound, Loaded with `goal`, `failedAction`, `actionFailureCount`, `doneQuestionCount`; Error with the standard fields) and `enum GoalDetailAction { favorite, tracking, markDone }` — `lib/features/goals/presentation/bloc/goal_detail_state.dart` (needs: T027) · pattern: `lib/features/notes/presentation/bloc/note_detail_state.dart`
- [X] T061 Implement `GoalDetailCubit` (`load`, `toggleFavorite`, `setProgress`, `setMilestoneDone`, `markDone`) — `lib/features/goals/presentation/bloc/goal_detail_cubit.dart` (needs: T039, T040, T042, T043, T044, T045, T059, T060) · pattern: `lib/features/notes/presentation/bloc/note_detail_cubit.dart`
- [X] T062 [P] Write `GoalFormBloc` new-goal tests: starts Editing with Planned 0%; title event limits to 80; empty title Save → `titleRequired` + `rejectedSaveCount`, nothing saved (GO-01.2); past date Save → `pastDateQuestionCount + 1`, nothing saved; `SaveConfirmed` saves anyway (GO-01.3, GO-01.E1, D1); valid save → `Saved(goalId, status: planned, isNew: true)` (GO-01.4, GO-01.E2); ticked milestones → In progress with share (GO-01.E6); save at 100% → `DoneQuestion` → accepted → `MarkGoalDone` then `Saved(done)`, declined → `Saved(saved status)`, accept failure → `Saved(markDoneFailed: true)` (GO-04.2, D2, D18); `storageFull` / `saveFailed` → Editing with entries, `saveFailure`, `saveFailureCount + 1` (GO-01.E5, SC-006); second Save while saving ignored and field events ignored while saving (GO-01.E7, D17) — `test/features/goals/presentation/goal_form_bloc_test.dart` (needs: T054) · pattern: `test/features/certificates/presentation/certificate_form_bloc_test.dart`
- [X] T063 [P] Implement the new-goal events (`Started`, `TextChanged` + `GoalTextField`, `TargetDateChanged`, five milestone events, `TagAdded`, `TagRemoved`, `SaveRequested`, `SaveConfirmed`, `MarkDoneAccepted`, `MarkDoneDeclined`) — `lib/features/goals/presentation/bloc/goal_form_event.dart` (needs: T030) · pattern: `lib/features/certificates/presentation/bloc/certificate_form_event.dart`
- [X] T064 [P] Implement the new-goal states (`GoalFormEditingState` with every field of interfaces §5.3, `GoalFormDoneQuestionState`, `GoalFormSavedState`) — `lib/features/goals/presentation/bloc/goal_form_state.dart` (needs: T030, T035) · pattern: `lib/features/certificates/presentation/bloc/certificate_form_state.dart`
- [X] T065 Implement `GoalFormBloc` new-goal path (validation, past-date stop and confirm, save, Done question, failures, `isSaving` guard); the `updateGoal` dependency and the edit path are added in T115 — `lib/features/goals/presentation/bloc/goal_form_bloc.dart` (needs: T035, T037, T040, T041, T045, T062, T063, T064) · pattern: `lib/features/certificates/presentation/bloc/certificate_form_bloc.dart` (no attachments, no drafts)
- [X] T066 Register `GoalsListCubit` (factory), `GoalDetailCubit` (`factoryParam<int>`), `GoalFormBloc` (`factoryParam<int?>`) in `_registerGoalStateHolders` — `lib/app/di/service_locator.dart` (needs: T053, T058, T061, T065) · pattern: `_registerNoteStateHolders` in the same file
- [X] T067 Wire `goals` into `AppHarness` so existing tests stay green and app tests can seed goals — `test/support/app_harness.dart` (needs: T055, T066) · pattern: the `notes` wiring in the same file

**Foundation checkpoint**: `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/core test/shared/goal_overview test/features/goals test/handlers` green · `flutter test` full suite still green.

---

## Phase 3: User Story 2 — View goals by status (P1) · `GO-03` 🎯 MVP

**Goal**: The Goals list with status tabs and counts, the shared row (title, area · date, progress bar with %, status and due badges, tags, star), and every list state.
**Independent test**: Seed goals in each status with past, near, far and no dates; open `/goals`; check tab order and counts, In progress selected, row content and Overdue badges; empty every tab and the whole list; force a read error.

- [X] T068 [US2] Write shared row tests in EN and AR: title one line with ellipsis; meta line `area · date`, area only, date only, `—` (GO-03.E1); bar and `n%` with Western digits (GO-03.2); status badge variants; due badge `Due today` / `1 day left` / `N days left` warning ≤14 and outline >14 / `Overdue` destructive, none for Done, Abandoned or no date (GO-03.3, GO-03.E2, U9); 2 tags + `+N`; star tooltip add / remove, tapping it does not call `onTap` (GO-FAV.2) — `test/shared/goal_overview/goal_summary_row_test.dart` (needs: T003, T016, T018) · pattern: `test/shared/widgets/promoted_widgets_test.dart`
- [X] T069 [P] [US2] Implement `String goalStatusLabel(AppLocalizations, GoalStatus)` — `lib/shared/goal_overview/presentation/widgets/goal_status_label.dart` (needs: T003, T012) · pattern: —
- [X] T070 [US2] Implement `GoalStatusBadge` (Planned neutral, In progress outline, Done success, Abandoned neutral) — `lib/shared/goal_overview/presentation/widgets/goal_status_badge.dart` (needs: T069) · pattern: `lib/features/certificates/presentation/widgets/certificate_status_badge.dart`
- [X] T071 [P] [US2] Implement `GoalDueBadge` from `GoalDue` — `lib/shared/goal_overview/presentation/widgets/goal_due_badge.dart` (needs: T003, T018) · pattern: `lib/features/certificates/presentation/widgets/certificate_status_badge.dart`
- [X] T072 [P] [US2] Implement `GoalProgressBar` (`LinearProgressIndicator` with `AppSizes.progressHeight` + `goalPercent`) — `lib/shared/goal_overview/presentation/widgets/goal_progress_bar.dart` (needs: T003) · pattern: — (ui §2 shared row)
- [X] T073 [P] [US10] Implement `GoalFavoriteButton` (`starFilled` / `star`, `goalFavoriteRemove` / `goalFavoriteAdd` tooltip, `AppSizes.touchTarget`) — `lib/shared/goal_overview/presentation/widgets/goal_favorite_button.dart` (needs: T003) · pattern: `_FavoriteButton` in `lib/features/notes/presentation/widgets/note_row.dart`
- [X] T074 [US2] Implement `GoalSummaryRow(summary, today, onTap, onToggleFavorite)` with `typedTextDirection` on title and area — `lib/shared/goal_overview/presentation/widgets/goal_summary_row.dart` (needs: T068, T070, T071, T072, T073) · pattern: `lib/features/notes/presentation/widgets/note_row.dart`
- [X] T075 [US2] Write list page tests: `<` + `Goals`, `$ ls goals/` header and tagline; tabs In progress, Planned, Done, Abandoned with counts and In progress selected (GO-03.1, FR-005); tab tap shows that status; rows newest-updated first; `?status=planned&goal=<id>` (`goalsShowingOf`) selects Planned (D9); no goals → `$ ls goals/ → 0`, `No goals yet`, body, `Add goal`, tabs with 0 and no search or filter (GO-03.E3); empty tab → `<tab> · 0` + body (GO-03.E4); loading → skeleton, no `Add goal` (GO-03.E5); read error → `StoredDataError` with `Try again` and `Reset app` that asks first, never the empty state (GO-03.E6); row tap navigates to `AppRoutes.goal(id)`; star toggles without opening or reordering, failure → `Could not save. Try again.` (GO-FAV.1–.3) — `test/features/goals/presentation/goals_list_page_test.dart` (needs: T067, T074) · pattern: `test/features/notes/presentation/notes_list_page_test.dart`
- [X] T076 [P] [US2] Implement `GoalsSkeleton` (three `ShimmerContainer(height: AppSizes.listRowMinHeight)` with `Semantics(label: loading)`) — `lib/features/goals/presentation/widgets/goals_skeleton.dart` (needs: T003) · pattern: `lib/features/notes/presentation/widgets/notes_skeleton.dart`
- [X] T077 [P] [US1] Implement `AddGoalButton` (full-width `goalsAdd` → `context.go(AppRoutes.goalNew)`) — `lib/features/goals/presentation/widgets/add_goal_button.dart` (needs: T003, T013) · pattern: `lib/features/certificates/presentation/widgets/add_certificate_button.dart`
- [X] T078 [P] [US2] Implement `GoalStatusTabs` (`TabController(length: 4)` synced to `query.status`, scrollable `TabBar`, label + count, `onTap` → `selectStatus`, controller disposed) — `lib/features/goals/presentation/widgets/goal_status_tabs.dart` (needs: T057, T069) · pattern: — (ui §2, research R-17)
- [X] T079 [P] [US2] Implement `GoalStatusRequestListener` (calls `selectStatus` in `initState` and when the request record changes) — `lib/features/goals/presentation/widgets/goal_status_request_listener.dart` (needs: T013, T058) · pattern: — (ui §2, research R-9)
- [X] T080 [US2] Implement `GoalsListView` (state switch: skeleton, `StoredDataError(onRetry)`, Loaded → `AddGoalButton`, then no-goals / tabs + tab-empty / rows; search, filter and no-matches parts come in T154) — `lib/features/goals/presentation/widgets/goals_list_view.dart` (needs: T058, T074, T076, T077, T078) · pattern: `lib/features/notes/presentation/widgets/notes_list_view.dart`
- [X] T081 [US2] Implement thin `GoalsListPage(clock:, statusRequest:)` (`AppPage`, `CommandHeader('ls goals/')`, `GoalStatusRequestListener`, `TodayBuilder` → `GoalsListView`, `BlocListener` on `actionFailureCount` → `couldNotSave`) — `lib/features/goals/presentation/pages/goals_list_page.dart` (needs: T008, T079, T080) · pattern: `lib/features/notes/presentation/pages/notes_list_page.dart` (no selection)
- [X] T082 [US2] Register `/goals` in the Home branch (`GoalsListCubit..load()`, `statusRequest` from `goalsShowingOf(state.uri.queryParameters)`) and add `goals` to Home's child routes `[certificates, notes, goals]` — `lib/navigation/app_router.dart` (needs: T013, T066, T081) · pattern: the `notes` route in the same file

**Checkpoint US2**: `dart format lib test` · `flutter analyze` · `flutter test test/shared/goal_overview test/features/goals/presentation/goals_list_page_test.dart test/features/goals/presentation/goals_list_cubit_test.dart` green.

---

## Phase 4: User Story 1 — Create a goal (P1) · `GO-01` (with the form part of US6 `GO-02`) 🎯 MVP

**Goal**: The New goal form with Title, Why it matters, Area, Target date, Milestones and Tags; validation, past-date warning, discard question, storage errors, Done question at 100%, and the jump to the new goal's tab.
**Independent test**: Open Goals, tap `Add goal`, try to save with no title, pick a past date and confirm the warning, then save a valid goal and find it in the Planned tab at 0%.

- [X] T083 [US1] Write new-form page tests: `<` + `New goal`, fields Title, Why it matters, Area, Target date, Milestones, Tags; no Status chips and no slider (GO-01.1, U7); optional markers; `n / 80` and input stops at 80; `Select a date` then `Clear date`; tag rules and remove (GO-01.E4); empty title → `Add a title to save this.` (GO-01.2); past date → `This date has passed` with `Save anyway` (saves) and `Change date` / dismiss (stays, entries kept) (GO-01.3, GO-01.E1); Cancel, Back and system back ask `Discard your changes?` only when something changed, Discard leaves, Keep editing stays (GO-01.E3); storage full → banner with `Try again`, other failure → `Could not save. Try again.`, entries kept (GO-01.E5); Save disabled while saving (GO-01.E7); success → `Saved` and navigation to `AppRoutes.goalsShowing(status, goalId:)` (GO-01.E2); save at 100% → `Mark this goal as done?` (GO-01.E6, GO-04.2); milestones: `Add milestone` adds a row with checkbox and title field (GO-02.1), Move up disabled on first and Move down on last, Remove, drag by handle reorders (GO-02.3, GO-02.E1), summary `n / m done · Progress p%` (GO-02.E2), empty text when none; no bottom tabs — `test/features/goals/presentation/goal_form_page_test.dart` (needs: T067, T082) · pattern: `test/features/notes/presentation/note_form_page_test.dart`
- [X] T084 [P] [US1] Implement `askToMarkDone` and `askToSavePastDate` with `showConfirm` (dismiss = false) — `lib/features/goals/presentation/widgets/goal_questions.dart` (needs: T003, T011) · pattern: `lib/features/notes/presentation/widgets/note_delete_dialog.dart`
- [X] T085 [P] [US6] Implement `GoalMilestoneRow` (`StatefulWidget` owning and disposing its `TextEditingController`; drag handle `gripVertical`, `Checkbox`, title field hint `goalMilestoneHint` with `typedTextDirection`, Move up / Move down / Remove buttons ≥ `AppSizes.touchTarget`, disabled at the ends; wraps the title field to its own line at 320 px and 2.0× text) — `lib/features/goals/presentation/widgets/goal_milestone_row.dart` (needs: T003, T063) · pattern: — (ui §2 form)
- [X] T086 [US6] Implement `GoalMilestonesEditor` (label, empty text, shrink-wrapped `ReorderableListView.builder` without default handles, `onReorder` converted to final index, `Add milestone`, summary when counted milestones exist) — `lib/features/goals/presentation/widgets/goal_milestones_editor.dart` (needs: T085) · pattern: — (ui §2 form, research R-16)
- [X] T087 [US1] Implement `GoalFormView` new-goal fields (`StorageFullBanner`, Title `AppTextInput` max 80 autofocus, Why it matters multiline, Area, `AppDateInput`, `GoalMilestonesEditor`, `TagEditor`, `FilledButton(save)` disabled while saving, `OutlinedButton(cancel)`); edit-only parts come in T120 — `lib/features/goals/presentation/widgets/goal_form_view.dart` (needs: T010, T065, T086) · pattern: `lib/features/certificates/presentation/widgets/certificate_form_view.dart` + `certificate_form_fields.dart`
- [X] T088 [US1] Implement thin `GoalFormPage(clock:)` new path (`BlocConsumer`, `PopScope` + `showDiscardChangesDialog`, listeners for past-date question, Done question, Saved → `savedSnackBar` (+ `couldNotSave` when `markDoneFailed`) → `context.go(AppRoutes.goalsShowing(...))`, `saveFailed` → `couldNotSave`) — `lib/features/goals/presentation/pages/goal_form_page.dart` (needs: T084, T087) · pattern: `lib/features/certificates/presentation/pages/certificate_form_page.dart`
- [X] T089 [US1] Register `/goals/new` on the root navigator, declared before `:id`, with `GoalFormBloc(param1: null)` — `lib/navigation/app_router.dart` (needs: T082, T088) · pattern: the `noteNew` route in the same file

**Checkpoint US1**: `dart format lib test` · `flutter analyze` · `flutter test test/features/goals/presentation/goal_form_page_test.dart test/features/goals/presentation/goal_form_bloc_test.dart` green.

---

## Phase 5: User Story 3 — Update status and progress, detail part (P1) · `GO-04.1`–`.3` (with the detail part of US6 and US10)

**Goal**: The goal detail screen with facts, the 5% slider that saves on release, milestone ticks that save at once, the Done question at 100%, the star, and the loading, error and item-gone states.
**Independent test**: On a Planned goal without milestones, move the slider and see In progress; reach 100% and answer the question both ways; tick milestones on a goal with milestones; open a deleted goal's URL.

- [X] T090 [US3] Write detail page tests: top bar `<` + `Goals` with star; status badge + `Goals` label; full title wraps; tags only when any; facts `// Area` (or `—`) and `// Target date` with `· N days left` / `· Due today` / `· Overdue by N days`, date only for Done and Abandoned, `—` without a date; `// Progress` + `%`; slider in 5% steps saves on release and raises Planned to In progress (GO-04.1, SC-003); slider disabled for Done / Abandoned (GO-04.E3) and with milestones with `Set by your milestones` (GO-02.E2); failed save puts the slider back and shows `Could not save. Try again.` (GO-04.E7); save at 100% asks `Mark this goal as done?`, `Mark as Done` → Done, `Not now` / dismiss keeps status (GO-04.2, GO-04.E1); `Goal reached. Nice work.` / `You set this goal aside.`; `// Milestones` with `n / m done`, ticking saves and recomputes, works for Done goals (GO-02.2, GO-02.E3, GO-04.E3); `// Why it matters` when filled; skeleton while loading, read error with `Try again` / `Reset app` (GO-03.E9); gone → `This item is gone` + `Back to list` → `/goals` (GO-03.E10); star toggles and reverts on failure (GO-FAV.1, GO-FAV.3) — `test/features/goals/presentation/goal_detail_page_test.dart` (needs: T067, T089) · pattern: `test/features/notes/presentation/note_detail_page_test.dart`
- [X] T091 [P] [US3] Implement `GoalFactsCard` (`AppCard` with `LabelledSection(fieldArea)` and `LabelledSection(fieldTargetDate)` using `goalTargetDateLine`, `goalDaysLeft`, `goalDueToday`, `goalOverdueBy`, `formatShortDate`, `goalNoValue`) — `lib/features/goals/presentation/widgets/goal_facts_card.dart` (needs: T009, T018, T027) · pattern: `lib/features/certificates/presentation/widgets/certificate_facts_card.dart`
- [X] T092 [P] [US3] Implement `GoalProgressSection` (`StatefulWidget` with local dragged value, `Slider(divisions: 20)`, `onChangeEnd` → `setProgress`, disabled with milestones or when not open, resets when the saved progress changes, help text) — `lib/features/goals/presentation/widgets/goal_progress_section.dart` (needs: T061) · pattern: — (ui §2 detail, research R-15)
- [X] T093 [P] [US6] Implement `GoalMilestoneChecklist` (caption + `goalMilestonesDone`, one leading `CheckboxListTile` per milestone with `typedTextDirection`, → `setMilestoneDone`; no reorder on detail, D8) — `lib/features/goals/presentation/widgets/goal_milestone_checklist.dart` (needs: T061) · pattern: — (ui §2 detail)
- [X] T094 [P] [US10] Implement `GoalDetailActions` with the star only (Edit and Delete come in T122 and T133); hidden unless Loaded — `lib/features/goals/presentation/widgets/goal_detail_actions.dart` (needs: T061, T073) · pattern: `lib/features/notes/presentation/widgets/note_detail_actions.dart`
- [X] T095 [US3] Implement `GoalDetailView` (badge row, title, tags, facts card, progress section, outcome line, checklist, why it matters) — `lib/features/goals/presentation/widgets/goal_detail_view.dart` (needs: T070, T091, T092, T093) · pattern: `lib/features/notes/presentation/widgets/note_detail_view.dart`
- [X] T096 [US3] Implement thin `GoalDetailPage(clock:)` (`BlocConsumer`: `actionFailureCount` → `couldNotSave`, `doneQuestionCount` → `askToMarkDone` → `markDone`; Loading → skeleton, NotFound → `ItemGone(backRoute: AppRoutes.goals)`, Error → `StoredDataError`, Loaded → `TodayBuilder` → `GoalDetailView`) — `lib/features/goals/presentation/pages/goal_detail_page.dart` (needs: T076, T084, T094, T095) · pattern: `lib/features/notes/presentation/pages/note_detail_page.dart`
- [X] T097 [US3] Register `/goals/:id` in the Home branch with `GoalDetailCubit(param1: id)..load()` and `key: ValueKey(id)` — `lib/navigation/app_router.dart` (needs: T089, T096) · pattern: the `note(id)` route in the same file

**Checkpoint US3 (detail part)**: `dart format lib test` · `flutter analyze` · `flutter test test/features/goals/presentation/goal_detail_page_test.dart test/features/goals/presentation/goal_detail_cubit_test.dart` green. Status chips (GO-04.4, GO-04.E4, GO-04.E6) finish US3 in T118–T121.

**Checkpoint US6 (Milestones, P2)**: GO-02 is complete after T085, T086, T093 with the tests T029, T046, T059, T083, T090. Independent test: add 3 milestones in the form, tick one and save (33%); tick on the detail screen; drag and Move up / Move down, save, reopen and check the order; remove all milestones and see the slider again. Run `flutter test test/features/goals`.

---

## Phase 6: User Story 7 — Goals on Home (P1) · `HOME-GO`

**Goal**: A Goals row below Notes with the live count; Home's empty state only when all three areas are empty.
**Independent test**: Check the Goals row below Notes with counts 0 / 1 / N, the empty state with only goals present, loading placeholders and the single read error.

- [X] T098 [P] [US7] Write `HomeGoalsCubit` tests: Initial, Loading, Empty, Loaded(count), Error, retry with `load()`, new count after a change (HOME-GO.3), subscription cancelled on close — `test/features/home/home_goals_cubit_test.dart` (needs: T054) · pattern: `test/features/home/home_notes_cubit_test.dart`
- [X] T099 [P] [US7] Implement `HomeGoalsState` — `lib/features/home/presentation/bloc/home_goals_state.dart` (needs: none) · pattern: `lib/features/home/presentation/bloc/home_notes_state.dart`
- [X] T100 [US7] Implement `HomeGoalsCubit` over `GoalCount` — `lib/features/home/presentation/bloc/home_goals_cubit.dart` (needs: T019, T098, T099) · pattern: `lib/features/home/presentation/bloc/home_notes_cubit.dart`
- [X] T101 [US7] Update Home tests: rows Certificates, Notes, Goals in that order; Goals subtitle `No items yet` / `1 item` / `N items` in EN and AR; tapping Goals opens `/goals` on In progress with no search or filter (HOME-GO.1); `Nothing here yet` only when all three are 0 (HOME-GO.2, D14); three placeholders while any is loading; one `StoredDataError` retrying all when any fails (HOME-GO.4) — `test/features/home/home_page_test.dart` (needs: T067, T100) · pattern: the Notes row tests in the same file
- [X] T102 [P] [US7] Implement `HomeGoalsRow` (icon `target`, `goalsTitle`, `itemCount(count)`, → `context.go(AppRoutes.goals)`) — `lib/features/home/presentation/widgets/home_goals_row.dart` (needs: T003, T013) · pattern: `lib/features/home/presentation/widgets/home_notes_row.dart`
- [X] T103 [US7] Make `HomeAreasSection` read three cubits: one error, three placeholders, empty state only when all three are Empty, rows Certificates, Notes, Goals (R5-9) — `lib/features/home/presentation/widgets/home_areas_section.dart` (needs: T100, T102) · pattern: current two-cubit code in the same file
- [X] T104 [US7] Register `HomeGoalsCubit` — `lib/app/di/service_locator.dart` (needs: T066, T100) · pattern: `HomeNotesCubit` registration in the same file
- [X] T105 [US7] Provide `HomeGoalsCubit..load()` in the Home route builder — `lib/navigation/app_router.dart` (needs: T097, T103, T104) · pattern: the `HomeNotesCubit` provider in the same file

**Checkpoint US7**: `dart format lib test` · `flutter analyze` · `flutter test test/features/home` green.

---

## Phase 7: Slice A close — flow test, docs, checks, code review 1

- [X] T106 Write Slice A app flow tests: Home → Goals row → Add goal → save with a past date after `Save anyway` → list on Planned with `Saved` (GO-01.E2) → detail → slider → In progress → reach 100% → `Mark as Done` → Done tab (GO-04.3); milestones on a new goal (3 added, 1 ticked, 1 empty title → 50%, empty one dropped) (GO-01.E6, GO-02.E4); detail Back returns to the list on the same tab (GO-03.E7); star on the list shows on detail without reorder (GO-FAV.1); Home count follows (HOME-GO.1); form entries kept after background and after App lock and unlock (GO-01.E8, FR-006, D16); everything without network (SC-008) — `test/app/goals_flow_test.dart` (needs: T105) · pattern: `test/app/notes_flow_test.dart`
- [X] T107 [P] Write the feature context file: purpose, flows, structure, rules (progress, completion, due), decisions D1–D20 pointers, dependency on `lib/shared/goal_overview/`, Slice A status — `lib/features/goals/goals.md` (needs: T105) · pattern: `lib/features/notes/notes.md`
- [X] T108 [P] Update Home docs: Goals row, three-area empty rule (D14), dependency on `lib/shared/goal_overview/` — `lib/features/home/home.md` (needs: T105) · pattern: the Notes row section in the same file
- [X] T109 Run Slice A checks: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` full suite (report exact pass / fail counts); at most 3 fix attempts per check (R14) — whole project (needs: T106, T107, T108)
- [X] T110 Run `code-reviewer` on the Slice A diff; fix CRITICAL / HIGH findings (R14, at most 2 rounds) and re-run T109 after fixes — Slice A diff (needs: T109) (merged into final review per U15)

**Checkpoint A**: format, analyzer and the full suite green; `code-reviewer` has no open CRITICAL / HIGH. Slice B starts only after Checkpoint A.

---

# SLICE B — edit, delete and Undo, Home "Goals in progress", search / filter / sort, polish (code review 2)

## Phase 8: User Story 4 — Edit a goal (P1) · `GO-05` (with the status-chip part of US3 `GO-04.4`)

**Goal**: The Edit form filled with the goal, status chips, the slider without milestones, the not-dirty close, past-date warning only when the date changed, the item-gone case, and the Edit button on detail.
**Independent test**: Open a goal, tap Edit, change fields, save and check Updated at; change fields and leave with Back to get the discard question; leave without changes; mark a goal Done and Abandoned with the chips and set it back to Planned.

- [X] T111 [P] [US4] Implement `UpdateGoal` (`update(id, draft.resolvedForSave())`) — `lib/features/goals/domain/usecases/update_goal.dart` (needs: T033, T110) · pattern: `lib/features/notes/domain/usecases/update_note.dart`
- [X] T112 [US4] Write edit-path bloc tests: `Started` → Loading → Editing filled with every field (GO-05.E1), NotFound, LoadError; not dirty Save → `Closed`, no write, Updated at unchanged (GO-05.E2, D19); dirty Save → `UpdateGoal`, `Saved(isNew: false)` (GO-05.1); cleared title → `titleRequired` (GO-05.E4); past date only when changed (GO-05.E5, D1); status chips: Done without milestones → 100% (GO-04.E4, D6), with milestones keeps the share; chip after slider wins (GO-04.E6, D4); leaving Done clears the completion date via update (GO-04.E5); Abandoned → Planned / In progress saved (GO-04.4); save at 100% not Done → Done question after save, warning first (GO-05.E7, D18); `notFound` on save → NotFound (GO-05.E8); failure keeps entries (GO-05.E6, SC-006) — `test/features/goals/presentation/goal_form_bloc_edit_test.dart` (needs: T110) · pattern: `test/features/notes/presentation/note_form_bloc_edit_test.dart`
- [X] T113 [US4] Add `GoalFormStatusChangedEvent` and `GoalFormProgressChangedEvent` and make `GoalFormStartedEvent` load in edit — `lib/features/goals/presentation/bloc/goal_form_event.dart` (needs: T112) · pattern: the new-goal events in the same file
- [X] T114 [US4] Add `GoalFormLoadingState`, `GoalFormNotFoundState`, `GoalFormLoadErrorState` (standard fields, `.from(Failure)`), `GoalFormClosedState` — `lib/features/goals/presentation/bloc/goal_form_state.dart` (needs: T112) · pattern: `lib/features/certificates/presentation/bloc/certificate_form_state.dart`
- [X] T115 [US4] Implement the edit path: take `UpdateGoal`, load in `Started`, `_lastMilestoneKey` above the largest loaded id, status and progress events, dirty check against the opening draft, past date only when changed, `Closed`, `NotFound` on save — `lib/features/goals/presentation/bloc/goal_form_bloc.dart` (needs: T111, T113, T114) · pattern: `lib/features/certificates/presentation/bloc/certificate_form_bloc.dart`
- [X] T116 [US4] Register `UpdateGoal` and pass it to the `GoalFormBloc` factory — `lib/app/di/service_locator.dart` (needs: T115) · pattern: `_registerGoalUseCases` in the same file
- [X] T117 [US4] Write edit page tests: detail Edit button opens `/goals/:id/edit`; `Edit goal`, fields filled, Status chips shown, slider shown only without milestones (U7); `Save changes` → `Saved` and back to detail (GO-05.1, GO-05.E7); Back / Cancel / system back with changes → `Discard your changes?`, Keep editing keeps entries, Discard returns to detail unchanged (GO-05.2, GO-05.E3); no changes → closes without asking or snack bar (GO-05.E2); cleared title error (GO-05.E4); changed past date warning (GO-05.E5); failure keeps entries (GO-05.E6); goal deleted meanwhile → `This item is gone` + `Back to list` (GO-05.E8); Done question after a 100% save (GO-05.E7); chips move the goal to Done / Abandoned tabs (GO-04.3, GO-04.4) — `test/features/goals/presentation/goal_edit_page_test.dart` (needs: T110) · pattern: `test/features/notes/presentation/note_edit_page_test.dart`
- [X] T118 [P] [US3] Implement `GoalStatusChips` (`FormFieldLabel(fieldStatus)` + four `ChoiceChip`s in `GoalStatus.values` order → `GoalFormStatusChangedEvent`) — `lib/features/goals/presentation/widgets/goal_status_chips.dart` (needs: T069, T113) · pattern: `lib/features/settings/presentation/widgets/choice_setting.dart`
- [X] T119 [P] [US3] Implement `GoalFormProgressSlider` (caption, `goalPercent`, `Slider(divisions: 20)` → `GoalFormProgressChangedEvent`, help `goalProgressHelp`) — `lib/features/goals/presentation/widgets/goal_form_progress_slider.dart` (needs: T113) · pattern: `lib/features/goals/presentation/widgets/goal_progress_section.dart`
- [X] T120 [US4] Add the edit parts to `GoalFormView`: `goalsEditTitle`, `saveChanges`, `GoalStatusChips` (edit only), `GoalFormProgressSlider` (edit only, no counted milestones), title `autofocus` only when new — `lib/features/goals/presentation/widgets/goal_form_view.dart` (needs: T118, T119) · pattern: current code in the same file
- [X] T121 [US4] Add the edit parts to `GoalFormPage`: `_EditProblem` for Loading (skeleton), NotFound (`ItemGone(backRoute: AppRoutes.goals)`), LoadError (`StoredDataError`); `Closed` → `context.go(AppRoutes.goal(id))` without a snack bar; `Saved` when not new → `context.go(AppRoutes.goal(id))` — `lib/features/goals/presentation/pages/goal_form_page.dart` (needs: T115, T120) · pattern: `lib/features/certificates/presentation/pages/certificate_form_page.dart`
- [X] T122 [US4] Add the Edit `IconButton(tooltip: editAction, pencil)` to `GoalDetailActions` — `lib/features/goals/presentation/widgets/goal_detail_actions.dart` (needs: T117) · pattern: `lib/features/notes/presentation/widgets/note_detail_actions.dart`
- [X] T123 [US4] Wire Edit → `context.go(AppRoutes.goalEdit(id))` in `GoalDetailPage` — `lib/features/goals/presentation/pages/goal_detail_page.dart` (needs: T122) · pattern: `lib/features/notes/presentation/pages/note_detail_page.dart`
- [X] T124 [US4] Register `/goals/:id/edit` on the root navigator with `GoalFormBloc(param1: id)..add(GoalFormStartedEvent())` and `key: ValueKey(id)` — `lib/navigation/app_router.dart` (needs: T116, T121, T123) · pattern: the `noteEdit` route in the same file

**Checkpoint US4 and US3 complete**: `dart format lib test` · `flutter analyze` · `flutter test test/features/goals` green.

---

## Phase 9: User Story 5 — Delete a goal (P1) · `GO-06`

**Goal**: Delete from detail with confirmation, a 5-second Undo that restores everything and opens the detail, one Undo across Certificates, Notes and Goals, safe under App lock and Reset.
**Independent test**: Delete a goal with milestones from its detail screen, check it is gone from the list, the counts and Home, then Undo within 5 seconds and check it comes back unchanged; delete again and wait 5 seconds.

- [X] T125 [P] [US5] Implement `DeleteGoal` with `undoWindow = Duration(seconds: 5)` — `lib/features/goals/domain/usecases/delete_goal.dart` (needs: T033, T110) · pattern: `lib/features/notes/domain/usecases/delete_notes.dart`
- [X] T126 [P] [US5] Implement `RestoreGoal` — `lib/features/goals/domain/usecases/restore_goal.dart` (needs: T033, T110) · pattern: `lib/features/notes/domain/usecases/restore_notes.dart`
- [X] T127 [US5] Write `GoalDeletionCubit` tests with an injected `Clock`: Idle; `delete` → Pending with a 5 s deadline and new `offerId`; expiry at 5 s (GO-06.E4); `undo` in time → Restored then Idle (GO-06.E3); `undo` after the deadline expires; failed delete → `deleteFailureCount + 1`, earlier offer kept; failed undo → fresh 5 s with `undoFailureCount + 1` (GO-06.E6); second `delete` while one runs and second `undo` while one runs ignored (GO-06.E9, D17); `clear()` withdraws; timer cancelled on close (SC-005) — `test/features/goals/presentation/goal_deletion_cubit_test.dart` (needs: T110) · pattern: `test/features/notes/presentation/note_deletion_cubit_test.dart`
- [X] T128 [P] [US5] Implement `GoalDeletionState` (Idle, Pending with `offer`, Restored) — `lib/features/goals/presentation/bloc/goal_deletion_state.dart` (needs: T110) · pattern: `lib/features/notes/presentation/bloc/note_deletion_state.dart`
- [X] T129 [US5] Implement `GoalDeletionCubit` (generation guard, `_isDeleting`, `_isRestoring`, `delete`, `undo`, `expire`, `clear`) — `lib/features/goals/presentation/bloc/goal_deletion_cubit.dart` (needs: T125, T126, T127, T128) · pattern: `lib/features/notes/presentation/bloc/note_deletion_cubit.dart` (single id)
- [X] T130 [US5] Register `DeleteGoal`, `RestoreGoal` and `GoalDeletionCubit` (factory, owned by `MyHubApp`) — `lib/app/di/service_locator.dart` (needs: T116, T129) · pattern: `NoteDeletionCubit` registration in the same file
- [X] T131 [US5] Write delete UI tests: Delete opens `Move to Recently Deleted?` with `You can undo this for 5 seconds right after deleting.`, destructive `Move to Recently Deleted` and `Cancel`; Cancel / dismiss deletes nothing (GO-06.E1); confirm → Goals list without the goal, counts updated (GO-06.E2); deleting the last goal shows the empty state (GO-06.E8); repeat tap ignored while running (GO-06.E9) — `test/features/goals/presentation/goal_delete_ui_test.dart` (needs: T124, T130) · pattern: `test/features/notes/presentation/note_delete_ui_test.dart`
- [X] T132 [US5] Implement `deleteGoalAfterConfirming(context, goalId)` (`showDestructiveConfirm` with `deleteTitle`, `deleteBody`, `deleteConfirm`, then `GoalDeletionCubit.delete`) — `lib/features/goals/presentation/widgets/goal_delete_dialog.dart` (needs: T129) · pattern: `lib/features/notes/presentation/widgets/note_delete_dialog.dart`
- [X] T133 [US5] Add the Delete `IconButton(tooltip: deleteAction, trash2)` to `GoalDetailActions` — `lib/features/goals/presentation/widgets/goal_detail_actions.dart` (needs: T122, T131) · pattern: `lib/features/notes/presentation/widgets/note_detail_actions.dart`
- [X] T134 [US5] Wire Delete in `GoalDetailPage`: `deleteGoalAfterConfirming` then `context.go(AppRoutes.goals)` (GO-06.E2) — `lib/features/goals/presentation/pages/goal_detail_page.dart` (needs: T123, T132, T133) · pattern: `lib/features/notes/presentation/pages/note_detail_page.dart`
- [X] T135 [US5] Write delete app flows: delete → list, tab counts and Home row count drop the goal (the Home in-progress section is checked in T156), `Moved to Recently Deleted` + `Undo` for 5 s with the timer line mirrored in AR (GO-06.1, GO-06.E2, HOME-GO.3); Undo → goal back unchanged (every field, milestones with ticks and order, tags, favorite, dates) and its detail opens (GO-06.E3, D15); 5 s pass → offer gone, goal not shown (GO-06.E4); a goal delete replaces a note or certificate Undo and the reverse (GO-06.E5); timer runs across screens and under App lock, Undo hidden behind the lock and offered after unlock if time is left (GO-06.E5, FR-006); failed delete / Undo (GO-06.E6); Reset from the read error during Undo erases all goals incl. deleted and removes the offer (GO-06.E7, FR-007); delete the last goal → empty state with Undo (GO-06.E8); existing certificate and note delete flows unchanged — `test/app/goals_delete_flow_test.dart` (needs: T134) · pattern: `test/app/notes_delete_flow_test.dart`
- [X] T136 [US5] Provide `GoalDeletionCubit` from the locator with `BlocProvider.value` and close it in `dispose` — `lib/app/app.dart` (needs: T130, T135) · pattern: `NoteDeletionCubit` in the same file
- [X] T137 [US5] Extend `AppUndoListener` for the goal offer (R5-8): `_offer` third case with `deletedMessage`; `_undo` / `_expire` over three cubits; mutual withdrawal of offers; `GoalDeletionRestoredState` → `router.go(AppRoutes.goal(id))` when unlocked and browsing; `_isBrowsing` → `_isBrowsingFor(location, list:, detail:)` with certificate behaviour byte-identical; goal delete-failure listener (interfaces §6) — `lib/app/app_undo_listener.dart` (needs: T136) · pattern: the note and certificate branches in the same file
- [X] T138 [US5] On erase, also `context.read<GoalDeletionCubit>().clear()` (GO-06.E7) — `lib/app/widgets/app_gate.dart` (needs: T136) · pattern: the note deletion clear in the same file

**Checkpoint US5**: `dart format lib test` · `flutter analyze` · `flutter test test/features/goals test/app/goals_delete_flow_test.dart test/app/notes_delete_flow_test.dart test/app/certificate_delete_flow_test.dart test/app/certificate_reset_flow_test.dart` green.

---

## Phase 10: User Story 8 — Goals in progress on Home (P3) · `HOME-GP`

**Goal**: A `// Goals in progress` section below the area rows with up to 3 newest-updated In progress goals, using the list row and its star.
**Independent test**: With 0, 2 and 5 In progress goals, check the section's presence, its 3 newest-updated rows, opening a goal and Back to Home, and starring from Home.

- [X] T139 [P] [US8] Write `HomeGoalsInProgressCubit` tests: Initial, Loading, Empty, Loaded(goals ≤ 3), Error, retry; fresh list after a change, delete or restore (HOME-GP.5); `toggleFavorite` optimistic, revert + `actionFailureCount` on failure (GO-FAV.3); subscription cancelled on close — `test/features/home/home_goals_in_progress_cubit_test.dart` (needs: T110) · pattern: `test/features/home/home_notes_cubit_test.dart`
- [X] T140 [P] [US8] Implement `HomeGoalsInProgressState` — `lib/features/home/presentation/bloc/home_goals_in_progress_state.dart` (needs: T110) · pattern: `lib/features/home/presentation/bloc/home_notes_state.dart`
- [X] T141 [US8] Implement `HomeGoalsInProgressCubit` (`shown = 3`, `load`, `toggleFavorite`) over `GoalsInProgress` — `lib/features/home/presentation/bloc/home_goals_in_progress_cubit.dart` (needs: T020, T139, T140) · pattern: `lib/features/home/presentation/bloc/home_notes_cubit.dart` + `toggleFavorite` of `lib/features/notes/presentation/bloc/notes_list_cubit.dart`
- [X] T142 [US8] Register `HomeGoalsInProgressCubit` — `lib/app/di/service_locator.dart` (needs: T130, T141) · pattern: `HomeNotesCubit` registration in the same file
- [X] T143 [US8] Update Home tests: section hidden with 0 In progress goals (HOME-GP.2); with 2 shows 2, with 5 shows the 3 most recently updated below the rows (HOME-GP.1, D13); rows look like list rows incl. bar, badges and star (HOME-GP.4); tapping a row pushes the detail and Back returns to Home (HOME-GP.3); star toggles, keeps order, shows `Could not save. Try again.` on failure (GO-FAV.1, GO-FAV.3); the shared read error's `Try again` also reloads the in-progress cubit — `test/features/home/home_page_test.dart` (needs: T101, T141) · pattern: the Goals row tests in the same file
- [X] T144 [US8] Implement `HomeGoalsInProgressSection(clock:)` (`LabelledSection(goalsInProgressTitle)` with up to 3 `GoalSummaryRow` inside `TodayBuilder`, `context.push(AppRoutes.goal(id))`, star → cubit; `SizedBox.shrink()` for other states; `actionFailureCount` → `couldNotSave`) — `lib/features/home/presentation/widgets/home_goals_in_progress_section.dart` (needs: T008, T009, T074, T141, T143) · pattern: `lib/features/home/presentation/widgets/home_notes_row.dart`
- [X] T145 [P] [US8] In `HomeAreasSection`, retry also calls `HomeGoalsInProgressCubit.load()` when that cubit is in Error (HOME-GO.4) — `lib/features/home/presentation/widgets/home_areas_section.dart` (needs: T141, T143) · pattern: current code in the same file
- [X] T146 [US8] Make `HomePage` take `required this.clock` and show `HomeGoalsInProgressSection(clock:)` after `HomeAreasSection` — `lib/features/home/presentation/pages/home_page.dart` (needs: T144) · pattern: current code in the same file
- [X] T147 [US8] Provide `HomeGoalsInProgressCubit..load()` in the Home route builder and pass `clock` to `HomePage(clock:)` — `lib/navigation/app_router.dart` (needs: T124, T142, T146) · pattern: the `HomeGoalsCubit` provider in the same file

**Checkpoint US8**: `dart format lib test` · `flutter analyze` · `flutter test test/features/home` green.

---

## Phase 11: User Story 9 — Search, filter and sort goals (P3) · `GO-SF`

**Goal**: Search field, `Filter and sort` sheet, active filter chips and the No matches state, all applied inside the selected tab.
**Independent test**: With several goals and tags, search by title and by tag, filter favorites only and by tags, sort three ways, switch tabs, clear everything, leave and reopen from Home.

- [X] T148 [US9] Write search / filter tests (cubit + widgets + router harness): search on title and tag ignoring case (GO-SF.1); sheet shows `// Sort by` with three options (default Recently updated), `Favorites only`, `// Tags` chips `#tag`, `Show N` live count and `Clear all`, no status filter; dismiss changes nothing (GO-SF.2, Q5); tags any-of and favorites only (GO-SF.3); target-date sort with no date last, title sort (GO-SF.4); button `Filter and sort (N)` and chips `Favorites only`, `#tag`, `Sort by: Target date` each with `Remove filter`, chip-row `Clear all` keeps search (GO-SF.5); `No matches` with `Clear all` that also clears search and empties the field (GO-SF.6, D10); empty tab with filters shows tab-empty (D10); switching tabs keeps search, filters and sort and counts ignore them (GO-SF.7); leaving Goals and reopening from Home resets everything (GO-SF.8, D12); detail Back keeps them (GO-03.E7) — `test/features/goals/presentation/goals_filter_test.dart` (needs: T110) · pattern: `test/features/notes/presentation/notes_list_page_test.dart`
- [X] T149 [US9] Add `search`, `applyQuery`, `removeFavoritesOnly`, `removeTag`, `resetSort`, `clearFilters`, `clearAll` to `GoalsListCubit` (interfaces §5.1) — `lib/features/goals/presentation/bloc/goals_list_cubit.dart` (needs: T148) · pattern: `selectStatus` in the same file
- [X] T150 [P] [US9] Implement `GoalsSearchField` (`StatefulWidget` owning and disposing a `TextEditingController`, hint `listSearchHint`, prefix `search` icon, no clear button, follows the cubit when `clearAll` empties search) — `lib/features/goals/presentation/widgets/goals_search_field.dart` (needs: T149) · pattern: — (ui §2 list)
- [X] T151 [P] [US9] Implement `showGoalsFilterSheet(context, goals:, query:) → Future<GoalListQuery?>` (modal sheet, draft query, sort options, favorites switch, tag `FilterChip`s, `Show N`, `Clear all` → `withoutFilters()`) — `lib/features/goals/presentation/widgets/goals_filter_sheet.dart` (needs: T032, T148) · pattern: `lib/features/certificates/presentation/widgets/attach_source_sheet.dart`
- [X] T152 [US9] Implement `GoalsFilterButton` (`listFilter` icon, `listFilterSort` or `listFilterSortCount(n)`, opens the sheet, `applyQuery` on a result) — `lib/features/goals/presentation/widgets/goals_filter_button.dart` (needs: T149, T151) · pattern: — (ui §2 list)
- [X] T153 [P] [US9] Implement `GoalsFilterChips` (`InputChip`s with `listRemoveFilter` tooltip and trailing `Clear all` → `clearFilters`) — `lib/features/goals/presentation/widgets/goals_filter_chips.dart` (needs: T149) · pattern: — (ui §2 list)
- [X] T154 [US9] Add search field, filter button, chips (when `activeFilterCount > 0`) and the No matches state (`searchX`, `listNoMatchesTitle`, `listNoMatchesBody`, `Clear all` → `clearAll`) to `GoalsListView`; tab-empty wins over No matches (D10) — `lib/features/goals/presentation/widgets/goals_list_view.dart` (needs: T150, T152, T153) · pattern: current code in the same file

**Checkpoint US9**: `dart format lib test` · `flutter analyze` · `flutter test test/features/goals` green.

**Checkpoint US10 (Favorite, P3)**: GO-FAV is complete after T073, T094 (detail star), T074 (row star), T144 (Home star) with the tests T046, T056, T059, T068, T075, T090, T139, T143, T156. Independent test: star a goal on the list, check detail and Home, unstar from detail, restart, check Updated at and order unchanged.

---

## Phase 12: Polish — UI matrix, flows, docs, DoD, code review 2, verify, registry

- [X] T155 Extend the UI matrix with a Goals group: list (rows, filters and chips), empty and tab-empty states, filter sheet, detail with milestones and outcome lines, new and edit forms with many milestones, past-date and Done dialogs, delete dialog, Undo line, Home with the in-progress section; light / dark × EN / AR × 320 px × 2.0× text; no overflow, clipping or unthemed surface; Western digits and Arabic month names (SC-007, FR-009, UI matrix edge case) — `test/app/ui_matrix_test.dart` (needs: T138, T147, T154) · pattern: the notes group in the same file
- [X] T156 Extend Goals app flows: Edit with changes → `Saved` → Updated at moves; Edit unchanged → no change (GO-05.1, GO-05.E2); Abandoned and back to Planned through chips (GO-04.4); detail Back keeps tab, search, filters and sort (GO-03.E7, GO-SF.7); reopen from Home resets them (GO-SF.8); star from Home shows on the list and detail (GO-FAV.1); deleting an In progress goal removes it from Home `Goals in progress` and Undo brings it back (HOME-GP.5); simulated restart keeps every field, milestone order and tick, tag, favorite and status (SC-002, FR-003) — `test/app/goals_flow_test.dart` (needs: T138, T147, T154) · pattern: `test/app/notes_flow_test.dart`
- [X] T157 [P] Update the feature context file for Slice B (edit, delete and Undo, search / filter / sort, Home section, status: done) — `lib/features/goals/goals.md` (needs: T155, T156) · pattern: `lib/features/notes/notes.md`
- [X] T158 [P] Update Home docs for the `Goals in progress` section and `HomePage(clock:)` — `lib/features/home/home.md` (needs: T155, T156) · pattern: current text in the same file
- [X] T159 [P] Note that `TodayBuilder`, `LabelledSection` and `AppDateInput` now live in `lib/shared/widgets/` and that `CertificateStatus.daysBetween` delegates to `lib/core/calendar_date.dart` — `lib/features/certificates/certificates.md` (needs: T155, T156) · pattern: current text in the same file
- [X] T160 [P] If `README.md` lists features or the `lib/` structure, add Goals and `lib/shared/goal_overview/`; otherwise record "no change" in T164 — `README.md` (needs: T155, T156) · pattern: the Notes entry in the same file
- [X] T161 DoD self-check (read-only greps, fix in the owning file and re-run its tests): no inline user-facing strings, colors, font sizes or asset paths in `lib/features/goals/`, `lib/shared/goal_overview/` and changed Home files; no import of `features/notes` or `features/certificates` from Goals and none of `features/goals` from Home or `lib/shared/`; `app_routes.dart` imports only `goal_status.dart`; domain imports no Flutter, `sqflite` or JSON; every `TabController`, `TextEditingController`, stream subscription and timer disposed or cancelled (`GoalStatusTabs`, `GoalsSearchField`, `GoalMilestoneRow`, cubits, `GoalDeletionCubit`); no `print` / `debugPrint`, temp files or untracked TODO; no `_buildX()` beyond one-liners; `pubspec.yaml`, `android/`, `ios/` and `lib/l10n/generated/` not hand-edited — `lib/`, `test/` (needs: T157, T158, T159, T160)
- [X] T162 Run final Phase 05 checks: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` full suite (exact pass / fail counts), `flutter build apk --flavor staging --debug`, and `flutter build ios --flavor staging --debug --no-codesign` where the toolchain allows (R14: at most 3 fix attempts per check) — whole project (needs: T161)
- [X] T163 Run `code-reviewer` on the Slice B diff (Phase 05 exit gate); fix CRITICAL / HIGH findings (R14, at most 2 rounds) and re-run T162 after fixes — Slice B diff (needs: T162) (merged into final review per U15, run by orchestrator)
- [X] T164 Phase 06 verification (`qa-verifier`): map every spec ID to passing evidence; record the UI matrix cells verified by T155 and any not covered; run the `quickstart.md` device checks or list them as **pending device QA** (incl. SC-001 timing, real out-of-storage, OS backup scope FR-008, airplane mode SC-008, App lock in the app switcher FR-006); state "no platform change" for Android and iOS — `specs/004-goals/verification.md` (needs: T163)
- [X] T165 Phase 07 handoff (`context-registrar`): `feature_context.md`, `FEAT-004` → `done` in `feature_catalog.json`, `WI-0005` §4 / §5 / §6 / §8 (coverage matrix and verification summary), `summary.md` row — `specs/004-goals/feature_context.md`, `specs/feature_catalog.json`, `specs/work_ledger/work_items/WI-0005-goals.md`, `specs/work_ledger/summary.md` (needs: T164)

**Checkpoint B**: final checks and builds green, `code-reviewer` with no open CRITICAL / HIGH, then Phase 06 (`T164`) and Phase 07 (`T165`).

---

## Dependencies & Execution Order

- **Slice A**: Setup (`T001`/`T002` → `T003` → `T007` → `T008` → `T009`; `T010`, `T011` after `T007`; `T004` → `T005` → `T006`; `T012` → `T013`; `T014` → `T015`) → Foundational (shared domain `T016`–`T020`; domain `T021`–`T033`; use cases `T034`–`T045`; data `T046`–`T052`; DI `T053`; fakes `T054`, `T055`; holders `T056`–`T065`; `T066` → `T067`) → **US2** (`T068`–`T082`) → **US1** (`T083`–`T089`) → **US3 detail** (`T090`–`T097`) → **US7** (`T098`–`T105`) → close (`T106`, `T107`/`T108` → `T109` → `T110`).
- **Slice B** (blocked on `T110`): **US4 + US3 chips** (`T111`–`T124`) → **US5** (`T125`–`T138`) → **US8** (`T139`–`T147`) → **US9** (`T148`–`T154`) → Polish (`T155`/`T156` → `T157`–`T160` → `T161` → `T162` → `T163` → `T164` → `T165`).
- Files touched by more than one task are serialized through `needs`: `lib/app/di/service_locator.dart` (`T053` → `T066` → `T104` → `T116` → `T130` → `T142`), `lib/navigation/app_router.dart` (`T082` → `T089` → `T097` → `T105` → `T124` → `T147`), `goal_form_event.dart` / `goal_form_state.dart` / `goal_form_bloc.dart` (`T063`/`T064`/`T065` → `T113`/`T114`/`T115`), `goal_form_view.dart` (`T087` → `T120`), `goal_form_page.dart` (`T088` → `T121`), `goal_detail_actions.dart` (`T094` → `T122` → `T133`), `goal_detail_page.dart` (`T096` → `T123` → `T134`), `goals_list_cubit.dart` (`T058` → `T149`), `goals_list_view.dart` (`T080` → `T154`), `home_areas_section.dart` (`T103` → `T145`), `home_page_test.dart` (`T101` → `T143`), `goals_flow_test.dart` (`T106` → `T156`), `goals.md` (`T107` → `T157`), `home.md` (`T108` → `T158`), `certificate_detail_view.dart` (`T008` → `T009`).
- No dependency cycle. `[P]` is only set on tasks whose files no open task touches.

---

## Coverage Matrix

| Requirement / scenario / decision | Task IDs |
|---|---|
| `GO-01.1` | T001, T030, T083, T085, T086, T087, T088, T089, T106 |
| `GO-01.2` | T034, T035, T062, T065, T083, T087 |
| `GO-01.3` | T036, T037, T062, T065, T083, T084, T088 |
| `GO-01.4` | T029, T030, T046, T049, T062, T065, T106 |
| `GO-01.E1` | T062, T065, T083, T084, T088, T106 |
| `GO-01.E2` | T013, T062, T079, T081, T083, T088, T106 |
| `GO-01.E3` | T083, T088 |
| `GO-01.E4` | T010, T029, T030, T083, T087 |
| `GO-01.E5` | T046, T050, T062, T065, T083, T087, T088 |
| `GO-01.E6` | T029, T030, T046, T062, T065, T083, T086, T106 |
| `GO-01.E7` | T062, T065, T083, T087 |
| `GO-01.E8` | T106, T164 |
| `GO-03.1` | T012, T031, T056, T075, T078, T080, T082 |
| `GO-03.2` | T017, T068, T072, T074, T075, T080 |
| `GO-03.3` | T017, T018, T068, T071 |
| `GO-03.E1` | T068, T074 |
| `GO-03.E2` | T004, T005, T008, T017, T018, T068, T071 |
| `GO-03.E3` | T075, T080 |
| `GO-03.E4` | T075, T080 |
| `GO-03.E5` | T075, T076, T077, T080 |
| `GO-03.E6` | T046, T056, T075, T080 |
| `GO-03.E7` | T081, T082, T106, T148, T156 |
| `GO-03.E8` | T031, T032, T046, T049, T075 |
| `GO-03.E9` | T059, T061, T090, T096 |
| `GO-03.E10` | T046, T059, T061, T090, T096 |
| `GO-04.1` | T021, T022, T026, T027, T043, T059, T061, T090, T092, T106 |
| `GO-04.2` | T026, T027, T059, T061, T062, T065, T084, T090, T096 |
| `GO-04.3` | T023, T024, T045, T046, T049, T061, T090, T106, T117 |
| `GO-04.4` | T112, T115, T117, T118, T156 |
| `GO-04.E1` | T046, T059, T061, T062, T065, T084, T090, T096 |
| `GO-04.E2` | T021, T022, T026, T029, T059 |
| `GO-04.E3` | T090, T092, T093 |
| `GO-04.E4` | T029, T030, T112, T118 |
| `GO-04.E5` | T023, T024, T046, T049, T112 |
| `GO-04.E6` | T029, T030, T112, T115 |
| `GO-04.E7` | T059, T061, T090, T092 |
| `GO-04.E8` | T046, T056, T058, T098, T106 |
| `GO-05.1` | T111, T112, T115, T117, T121, T122, T123, T124, T156 |
| `GO-05.2` | T117, T121 |
| `GO-05.E1` | T029, T030, T112, T115, T117, T120 |
| `GO-05.E2` | T112, T115, T117, T121, T156 |
| `GO-05.E3` | T117, T121 |
| `GO-05.E4` | T034, T112, T117 |
| `GO-05.E5` | T036, T037, T112, T117 |
| `GO-05.E6` | T046, T112, T117 |
| `GO-05.E7` | T112, T115, T117, T121 |
| `GO-05.E8` | T046, T112, T114, T117, T121 |
| `GO-06.1` | T046, T125, T127, T129, T131, T134, T135 |
| `GO-06.E1` | T131, T132 |
| `GO-06.E2` | T131, T134, T135 |
| `GO-06.E3` | T046, T126, T127, T135, T137 |
| `GO-06.E4` | T127, T129, T135 |
| `GO-06.E5` | T135, T137 |
| `GO-06.E6` | T127, T129, T135, T137 |
| `GO-06.E7` | T135, T138 |
| `GO-06.E8` | T131, T135 |
| `GO-06.E9` | T127, T129, T131 |
| `GO-02.1` | T029, T083, T085, T086 |
| `GO-02.2` | T021, T022, T026, T029, T059, T090, T093 |
| `GO-02.3` | T029, T046, T083, T086 |
| `GO-02.E1` | T083, T085 |
| `GO-02.E2` | T029, T083, T086, T090, T092 |
| `GO-02.E3` | T044, T046, T059, T061, T090, T093 |
| `GO-02.E4` | T029, T030, T106 |
| `GO-02.E5` | T029, T030 |
| `GO-02.E6` | T021, T022 |
| `HOME-GO.1` | T098, T100, T101, T102, T103, T105, T106 |
| `HOME-GO.2` | T101, T103 |
| `HOME-GO.3` | T046, T098, T135 |
| `HOME-GO.4` | T098, T101, T103, T143, T145 |
| `HOME-GP.1` | T046, T052, T139, T141, T143, T144, T146 |
| `HOME-GP.2` | T139, T143, T144 |
| `HOME-GP.3` | T143, T144, T147 |
| `HOME-GP.4` | T074, T143, T144 |
| `HOME-GP.5` | T046, T052, T139, T141, T143, T156 |
| `GO-SF.1` | T031, T032, T148, T149, T150 |
| `GO-SF.2` | T031, T148, T151 |
| `GO-SF.3` | T031, T148, T151 |
| `GO-SF.4` | T031, T032, T148 |
| `GO-SF.5` | T031, T148, T152, T153 |
| `GO-SF.6` | T148, T154 |
| `GO-SF.7` | T031, T148, T149, T156 |
| `GO-SF.8` | T148, T156 |
| `GO-FAV.1` | T042, T056, T073, T075, T090, T094, T143, T144, T156 |
| `GO-FAV.2` | T046, T056, T068, T075 |
| `GO-FAV.3` | T056, T059, T075, T090, T139, T143 |
| `FR-001` | T014, T015, T029, T030, T048 |
| `FR-002` | T021, T022, T026, T029 |
| `FR-003` | T014, T015, T046, T156 |
| `FR-004` | T046, T049, T127 |
| `FR-005` | T031, T075, T080 |
| `FR-006` | T106, T135, T164 |
| `FR-007` | T055, T135, T138 |
| `FR-008` | T164 |
| `FR-009` | T001, T002, T003, T155 |
| `FR-010` | T101, T103, T143, T146 |
| `SC-001` | T106, T164 |
| `SC-002` | T046, T156 |
| `SC-003` | T021, T029, T090 |
| `SC-004` | T031, T056, T075 |
| `SC-005` | T127, T135 |
| `SC-006` | T046, T062, T112 |
| `SC-007` | T155, T164 |
| `SC-008` | T106, T164 |
| `D1` | T036, T037, T062, T083, T112 |
| `D2` | T026, T059, T061, T062, T065, T084 |
| `D3` | T023, T024, T046, T049 |
| `D4` | T021, T029, T112 |
| `D5` | T021, T029 |
| `D6` | T029, T112 |
| `D7` | T090, T092 |
| `D8` | T086, T093 |
| `D9` | T013, T056, T075, T079, T083 |
| `D10` | T031, T080, T148, T154 |
| `D11` | T031, T046 |
| `D12` | T082, T148, T156 |
| `D13` | T141, T143, T144 |
| `D14` | T101, T103 |
| `D15` | T135, T137 |
| `D16` | T106 |
| `D17` | T059, T062, T127 |
| `D18` | T062, T112 |
| `D19` | T046, T112 |
| `D20` | T004, T017 |
| `A6`, `A7`, `U9`, `U10` | A6: T021, T026; A7: T046; U9: T017, T068; U10: T029, T062 |
| R5-1 … R5-10 | R5-1 T014–T015; R5-2 T008; R5-3 T010; R5-4 T009; R5-5 T005–T006; R5-6 T012, T016–T020, T069–T074; R5-7 T011; R5-8 T136–T138; R5-9 T103, T144–T147; R5-10 T007, T014, T055, T067, T101, T155 |
| UI matrix (light/dark × EN/AR, 320 px, 2.0× text, Western digits, Arabic months) | T002, T068, T085, T155, T164 |
| Docs (`goals.md`, `home.md`, `certificates.md`, `README.md`) | T107, T108, T157, T158, T159, T160 |
| Registry (`feature_context.md`, `feature_catalog.json`, `WI-0005`, `summary.md`) | T165 |
| DoD checks (gen-l10n, format, analyze, tests, builds, DoD sweep, code review, verification) | T003, T109, T110, T161, T162, T163, T164 |
