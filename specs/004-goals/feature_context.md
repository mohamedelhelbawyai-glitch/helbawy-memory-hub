# Feature: Goals (FEAT-004)

> Short form of the feature context. Behaviour is defined in `spec.md`; structure and contracts in `plan.md` and `contracts/`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | Done (`WI-0005` completed 2026-12-10); spec approved (`U11`), plan approved (`U14`), verification approved (`U16`); pending device QA listed below |
| Version | 1.0.1 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `contracts/file-plan.md`, `checklists/requirements.md`, `verification.md`, `reviews/` (incl. `code_review_r1.md`) |

Code context (Phase 05): `lib/features/goals/goals.md`.

Acceptance criteria ↔ task IDs: `tasks.md` *Coverage Matrix*.

## Overview and scope
The owner creates goals with a target date (`GO-01`), breaks them into milestones (`GO-02`), views them by status tab In progress / Planned / Done / Abandoned with progress bar and due badge (`GO-03`), updates progress and status (`GO-04`), edits (`GO-05`) and deletes them with a 5-second Undo (`GO-06`). Extras chosen in `U8`: search, filter and sort (`GO-SF`), favorite star on list and detail (`GO-FAV`), a Goals row on Home (`HOME-GO`) and Home "Goals in progress", top 3 (`HOME-GP`). Behaviour follows the stories; look and copy follow the Claude design (`U4`, `U6`).

No account, backend or API (`U5`). Out of scope (`spec.md` *Out of Scope*): Recently Deleted screen and restore after the 5-second Undo; swipe and multi-select delete; drafts that survive closing the app (`D16`); milestone reorder on detail (`D8`); showing the completion date (`U7`); Home Quick Add, Favorites, Recently updated, Certificates expiring soon, global search; a status filter in "Filter and sort"; reminders, sharing, export, sync.

## Screens and navigation
- **Home**: `HomeGoalsRow` below the Notes row with the live goal count (`HOME-GO`); *Amendment* 2026-12-11 (WI-0006, U13): Home order is now Certificates, Notes, Skills, Goals; Goals sits below Skills. `HomeGoalsInProgressSection` below the area rows, top 3 In progress goals with the list row anatomy, hidden when none (`HOME-GP`, `D13`). Home empty state only when certificates, notes and goals are all 0 (`D14`).
- **Goals list** `/goals` (Home branch): status tabs with counts, search, filter sheet, filter chips, rows, `AddGoalButton` (Loaded states only). `/goals?status=&goal=` shows a goal's tab after a new goal is saved (`D9`).
- **Detail** `/goals/:id` (Home branch): facts, progress slider (saves on lift), milestone checklist, star, Edit, Delete; item-gone and read-error states.
- **Form** `/goals/new`, `/goals/:id/edit` (root navigator, no tabs): Title, Why it matters, Area, Target date, Milestones (drag, Move up / Move down / Remove), Tags; Edit adds Status chips and the slider when there are no milestones (`U7`).
- A goal opened from Home is pushed, so Back returns to Home (`HOME-GP.3`, `U13` Q4). Route and page details: `contracts/ui-and-l10n.md` §1–§2.

## States and rules
Fields, validations, copy and own decisions `D1`–`D20`: `spec.md`. Rule code: `data-model.md` §2.1.
- **Progress**: milestone share rounded to the nearest whole percent, halves up (1/8 → 13%) (`D5`); slider snaps to 5% steps; empty-title milestones are not counted and are dropped on save; removing all milestones keeps the last value.
- **Status changes**: only two automatic moves: Planned → In progress when progress rises above 0 (`D4`), and Done after the owner accepts "Mark this goal as done?" at 100% (`D2`), asked after the save. Nothing moves a status down by itself (`A6`). A chip picked later in Edit wins (`D4`); Done chip without milestones sets 100% (`D6`).
- **Completion date**: set when the status becomes Done, cleared when it leaves Done (`D3`); stored, not shown.
- **Past target date**: warning before save, on Edit only when the date was changed (`D1`); when both dialogs meet, the warning comes first (`D18`).
- **Days**: counted by local calendar date; today = "Due today", tomorrow = "1 day left"; badge only for Planned / In progress goals with a date (`D20`, `U9`).
- **List query**: tab, search (title and tags, ignoring case), favorites, tags any-of and three sorts with fixed ties (`D11`), done in memory; tab counts ignore search and filters; empty-tab vs no-match rules (`D10`); query kept inside Goals, reset when opened from Home (`D12`).

## Data
Local and permanent in shared SQLite `my_hub.db`, forward-only migration 3 (R5-1): tables `goals` (index `goals_listing`), `goal_milestones`, `goal_tags`. Soft delete via `deleted_at`; Undo clears it and changes nothing else. Favorite updates only `is_favorite`, never `updated_at` (`A7`). `CHECK ((status = 'done') = (completed_at IS NOT NULL))`. Reset deletes `my_hub.db` through the existing `EraseAppData`; no preference or secure-storage key. See `data-model.md` §3–§5.

## Code structure
- New module `lib/features/goals/` (`domain`, `data`, `presentation`), mirroring Notes and Certificates; domain rules are pure Dart; the datasource applies `GoalCompletion.dateFor` inside the update transaction.
- New shared module `lib/shared/goal_overview/` (`GoalStatus`, `GoalSummary`, `GoalDue`, `GoalCount`, `GoalsInProgress`, row widgets); Home uses only this module (exception E1).
- New `lib/core/calendar_date.dart`; `TodayBuilder`, `LabelledSection` and `AppDateInput` (was `CertificateDateInput`) moved to `lib/shared/widgets/`.
- State holders: `GoalsListCubit`, `GoalDetailCubit`, `GoalDeletionCubit` (app-wide), `HomeGoalsCubit`, `HomeGoalsInProgressCubit` as Cubits; `GoalFormBloc` as Bloc. Contracts: `contracts/interfaces.md`. File list: `contracts/file-plan.md`.
- Plan exceptions E1–E4: `plan.md` *Complexity Tracking*.

## Dependencies, platform, and approved R5 items
- **Feature dependencies**: `FEAT-001`, `FEAT-002`, `FEAT-003`.
- **New pub packages**: none.
- **Platform / permissions**: none (no Android or iOS permission, manifest, `Info.plist`, Gradle, Xcode or backup-rule change).
- **Approved R5 items (`U12`, 2026-12-09)**:
  1. Migration 3 `_createGoals` in `lib/handlers/database/app_schema.dart`.
  2. Move `TodayBuilder` to `lib/shared/widgets/today_builder.dart`.
  3. Move and rename `CertificateDateInput` → `AppDateInput` (`lib/shared/widgets/app_date_input.dart`).
  4. Move `LabelledSection` to `lib/shared/widgets/labelled_section.dart`.
  5. Add `lib/core/calendar_date.dart`; `CertificateStatus.daysBetween` delegates to it.
  6. New shared module `lib/shared/goal_overview/`.
  7. Additive `showConfirm` in `lib/shared/widgets/confirm_dialog.dart`.
  8. Third deletion cubit in `MyHubApp`, `AppUndoListener` and `AppGate`.
  9. Home reads three counts and shows the in-progress section.
  10. Shared test helpers updated (`app_database_test.dart`, `FakeLocalData`, `AppHarness`, `home_page_test.dart`, `promoted_widgets_test.dart`, `ui_matrix_test.dart`).

## Implementation deviations (Phase 05)
Slice A (T001–T109) and Slice B (T111–T163) implemented. One code review of the whole diff after Slice B (`U15`): PASS, 0 CRITICAL/HIGH, 1 MEDIUM and LOW 2–3 fixed, LOW 4 accepted (`reviews/code_review_r1.md`). Deviations from the plan, recorded in `WI-0005` §6.1 as `IM1`–`IM25`:
- Domain / data: `GoalDraft.withTargetDate(DateTime?)` to clear the date (IM1); a new goal saved as Done gets `completed_at = now`, per the schema check (IM2).
- Shared / DI / tests: `showConfirm` pops via `Navigator.of(context)` (IM3); `_registerGoalData(GetIt, {GoalRepository? goals})` (IM4); public `GoalRowModel.statusOf` (IM5); `FakeLocalData` 4th argument `FakeGoalRepository` (IM6).
- Form: `GoalFormBloc` gets `getGoal` / `updateGoal` in T115 (IM7); milestone reorder via `onReorderItem` (IM8); milestone row stacks below two touch targets' width, named constant (IM11); `GoalFormPage` owns the past-date listener (IM12).
- List / detail: stateless `GoalStatusTabs`, `today` passed inside `TodayBuilder` (IM9); inbox icon for the empty tab (IM10); row meta follows the area text direction, tags without '#' (IM13); `GoalDetailView` takes callbacks (IM14); `GoalProgressSection` shows the dragged value only while dragging, fixing a stuck thumb after a failed save (IM15); slider in `Semantics(label: fieldProgress)` (IM16); Done outcome line in the design's success colour with a check icon (IM17, `U6`, Slice B).
- Slice B: `GoalDeletionCubit` stays Restored until the next delete/clear, like its siblings (T127 said Idle) (IM18); delete returns false when the offer was withdrawn (contract §5.4) (IM19); new `goal_sort_label.dart` helper for sheet and chips (IM20); filter sheet uses shared `OptionRow` and a "Filter and sort" title, modal bottom sheet as contracted (IM21); new search/filter widgets read `GoalsListCubit` from context while `GoalsListView` keeps callbacks (IM22); Row → Wrap in detail view, progress section, milestone checklist and form slider for 320 px × 2.0× (IM23); Abandoned and Done outcome lines restyled to the design (IM24, `U6`); mounted/isClosed guards after awaited dialogs (IM25, review MEDIUM).

## Verification (Phase 06)
`verification.md` (qa-verifier, 2026-12-10; `final-auditor` skipped per `U15`): format 0 changed / 472 files, analyze 0 issues, 988 passed / 0 failed; coverage `lib/features/goals` + `lib/shared/goal_overview` 96.6% lines; Android and iOS debug builds pass; iOS simulator launch smoke only. UI matrix: 8 cells pass, 3 MEDIUM cells added before approval (`U16`); uncovered cells listed in `verification.md`. Partial: GO-02.E5, GO-SF.4, FR-006, SC-007, SC-008, GO-06.E5 (certificate case).

**Pending device QA** (11 items, full list in `verification.md`): app lock in the real app switcher (FR-006); OS backup/restore scope (FR-008, static check shows `my_hub.db` included in Android backup); SC-001 60-second timing; real out-of-storage and damaged database; real-device rendering; iOS beyond launch and an Android run; milestone drag and Move up/down in RTL; Undo across a real suspend/lock and certificate Undo replacement; airplane mode (SC-008); v2 → v3 upgrade on a device; quickstart checks 1–12.

## Open items
- None. Plan questions Q1–Q5 resolved by `U13` (defaults accepted; see `plan.md` *Open Questions*).

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 0.1.0 | 2026-12-09 | context-registrar | Created after Phase 03 plan approval (`U14`) and R5 approval (`U12`) (`WI-0005`) |
| 0.1.1 | 2026-12-09 | context-registrar | Phase 04: link to the `tasks.md` coverage matrix (`WI-0005`) |
| 0.2.0 | 2026-12-10 | context-registrar | Phase 05: Slice A implemented; deviations IM1–IM17 (`WI-0005`) |
| 1.0.0 | 2026-12-10 | context-registrar | Phase 05 Slice B, code review PASS, Phase 06 verification approved (`U16`), Phase 07 handoff: status Done, IM18–IM25, link `verification.md`, pending device QA (`WI-0005`) |
| 1.0.1 | 2026-12-11 | context-registrar | U13 amendment note on Home order (`WI-0006`) |
