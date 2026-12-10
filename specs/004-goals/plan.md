# Implementation Plan: Goals

**Branch**: `004-goals` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md) (approved, `U11`) | **Plan**: approved (`U14`; R5 `U12`; Q1–Q5 `U13`) | **Work item**: `WI-0005`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md)

## Summary

Goals are permanent on-device records in the shared SQLite file `my_hub.db`, added by forward-only migration 3 (`goals`, `goal_milestones`, `goal_tags`), with soft delete, a favorite that never touches `updated_at`, and Reset handled by the existing `EraseAppData`. The feature is a new module `lib/features/goals/` (`domain`, `data`, `presentation`) mirroring Notes and Certificates. Progress, status, completion-date, due-date and list-query rules are pure Dart in the domain. Home reaches Goals only through a new shared module `lib/shared/goal_overview/` (count, in-progress list, row widgets). The app-wide `GoalDeletionCubit` joins the existing `AppUndoListener` and `AppGate`. **No new package, no platform permission, no native change.**

## Technical Context

- **Language/Version**: Dart `^3.13.2`, Flutter (`pubspec.yaml`).
- **Primary dependencies (all existing)**: `flutter_bloc` ^9.1.2 + `equatable` ^3.0.0, `go_router` 18.1.5, `get_it` ^9.3.0, `sqflite_common_ffi` ^2.4.7, `intl`, `flutter_localizations`. Flutter widgets for controls: `TabBar`, `Slider`, `ReorderableListView`, `CheckboxListTile`, `ChoiceChip`, `FilterChip`, `InputChip`, `showModalBottomSheet`.
- **Storage**: `<support>/hub/db/my_hub.db` via `AppDatabase`, schema version 2 → 3.
- **Testing**: `flutter_test`; hand-written fakes (`test/support/`); real SQLite through `sqflite_common_ffi` for data and migration tests.
- **Target platforms**: Android and iOS (`CLAUDE.md`); nothing for `web`, `macos`, `linux`, `windows`.
- **Project type**: mobile app, feature-first clean architecture (`lib/features/<name>/{domain,data,presentation}`).
- **Performance / scale**: one owner, tens to hundreds of goals; the list loads all visible goals and filters in memory (research R-8).
- **Constraints**: offline only (`SC-008`); EN/AR × light/dark × 320 px × 2.0× text; Arabic uses Western digits (`useWesternDigits()`, `U5`).

## Constitution Check

`.specify/memory/constitution.md` is an unfilled template and no mistakes log exists, so, as in `003-notes`, the constitution is the set of project rules: `CLAUDE.md`, `.claude/rules/mobile-clean-architecture.md`, `.claude/rules/clean-code.md`, `.claude/rules/mobile-project-awareness.md`, the profile Rules Digest, and workflow §6. Each principle is checked below. **Result: PASS**, with the exceptions recorded under *Complexity Tracking*.

| # | Principle (source) | Result | Evidence |
|---|---|---|---|
| C1 | Every user-facing string in `app_en.arb` and `app_ar.arb`; never edit `lib/l10n/generated/` (`CLAUDE.md`) | Pass | 65 new keys with both languages in `contracts/ui-and-l10n.md` §5.2; `flutter gen-l10n` regenerates |
| C2 | Check Arabic RTL and light/dark for UI (`CLAUDE.md`) | Pass | UI matrix sweep in `ui_matrix_test.dart` (slice B) and quickstart device checks |
| C3 | Per-environment settings in `AppEnvironment`; no secrets (`CLAUDE.md`) | Pass (n/a) | No setting, key or secret added |
| C4 | Network logging debug-only (`CLAUDE.md`) | Pass (n/a) | No network call |
| C5 | Backend/storage not chosen without asking (`CLAUDE.md`) | Pass | User chose device-only SQLite migration 3 (`U5`) |
| C6 | Dependency direction `presentation → domain ← data`; domain imports no Flutter, storage or JSON (arch §1) | Pass | Goals domain imports only `core/` and `shared/goal_overview/domain/`; data implements domain interfaces; pages import use cases through state holders |
| C7 | Feature module with `<feature>.md`; build order domain → data → presentation (arch §2, §10) | Pass | `lib/features/goals/goals.md`; `file-plan.md` order |
| C8 | No cross-feature imports; shared code never depends on a feature (arch §2) | Pass | Home uses `shared/goal_overview/` only; `AppRoutes` imports only the shared `GoalStatus`; `lib/app` and `lib/navigation` compose features, as today |
| C9 | Entities separate from row models; mapping in the data layer (arch §1, §4) | Pass | `GoalRowModel`, `GoalMilestoneRowModel` ↔ `Goal`, `GoalMilestone` |
| C10 | One use case per business action; one failure style (`Result`/`Failure`) (arch §3) | Pass | 13 use cases (`interfaces.md` §3); no new `FailureKind` |
| C11 | Existing state library (`flutter_bloc`), Cubit vs Bloc rule, no god holder (arch §5.1, §12) | Pass | Five Cubits and one Bloc, same split as siblings (`research.md` R-6) |
| C12 | Every async screen covers Initial, Loading, Loaded, Empty, Error; error fields `message`, `code`, `exception`, `stackTrace`, `isRetryable` (arch §5.1) | Pass with exception E3 | `interfaces.md` §5. Exception E3: list Empty is derived from Loaded (needs counts); `exception` typed `Object?` (project convention, siblings) |
| C13 | Thin pages; every component its own widget; no `_buildX()` (arch §5.2) | Pass | 30+ named widgets in `ui-and-l10n.md` §2; pages only wire `BlocConsumer`, `PopScope`, navigation |
| C14 | Design tokens only; no hardcoded colors, sizes, strings, asset paths (arch §6) | Pass | Existing tokens and icons only (`ui-and-l10n.md` §4); the `—` and `·` glyphs go through keys |
| C15 | DI through `get_it`; constructors take interfaces; no mutable singleton (arch §7) | Pass | `interfaces.md` §7; `GoalDeletionCubit` is a factory owned by `MyHubApp` |
| C16 | Navigation in one place; constants in `AppRoutes` (arch §8, profile) | Pass | `contracts/ui-and-l10n.md` §1 |
| C17 | Tests per layer; mirror source paths; existing test style (arch §9) | Pass | Test plan below; `file-plan.md` A7, B12 |
| C18 | Reuse before adding; no duplicate component (awareness §5, workflow DoD) | Pass | *Reuse evidence* below; three certificate widgets moved, not copied |
| C19 | No new dependency without approval (awareness §3, R5) | Pass | None added |
| C20 | Both platforms checked for native impact (awareness §6–7) | Pass (n/a) | No permission, plist, manifest, Gradle, Xcode or backup-rule change |
| C21 | Never touch generated files or secrets (awareness §9, R8) | Pass | Only `.arb` sources change |
| C22 | Clean code: small functions, intention-revealing names, no boolean flag parameters, no duplication (`clean-code.md`) | Pass | Named-argument booleans are data (`isDone`, `isFavorite`), as in siblings; two events for accept/decline instead of a flag |
| C23 | R1: no invented screens, fields, rules (workflow §6) | Pass | Fields from `FR-001`; no clear-search button, no status filter, no Recently Deleted screen. Plural and placeholder forms derived from approved copy are flagged (Q2) |
| C24 | R5: ask before a migration, a non-additive shared change, a new shared module | Pass | R5-1…R5-10 approved (U12) |

## Structure Decision

```text
lib/
├── core/calendar_date.dart                         (new: dateOnly, daysBetween)
├── handlers/database/app_schema.dart               (+ migration 3 _createGoals)
├── shared/
│   ├── goal_overview/                              (new shared module, R5-6)
│   │   ├── domain/entities/{goal_status,goal_summary,goal_due}.dart
│   │   ├── domain/repositories/{goal_count,goals_in_progress}.dart
│   │   └── presentation/widgets/{goal_summary_row,goal_status_badge,goal_due_badge,goal_progress_bar,goal_favorite_button,goal_status_label}.dart
│   └── widgets/
│       ├── today_builder.dart                      (moved from certificates, R5-2)
│       ├── labelled_section.dart                   (moved from certificates, R5-4)
│       ├── app_date_input.dart                     (moved + renamed from CertificateDateInput, R5-3)
│       └── confirm_dialog.dart                     (+ showConfirm, R5-7)
├── features/
│   ├── goals/
│   │   ├── goals.md
│   │   ├── domain/{entities,repositories,usecases}/
│   │   ├── data/{models,datasources,repositories}/
│   │   └── presentation/{bloc,pages,widgets}/
│   ├── home/presentation/
│   │   ├── bloc/{home_goals_cubit,home_goals_state,home_goals_in_progress_cubit,home_goals_in_progress_state}.dart
│   │   ├── widgets/{home_goals_row,home_goals_in_progress_section}.dart, home_areas_section.dart (changed)
│   │   └── pages/home_page.dart (changed: clock, in-progress section)
│   └── certificates/                               (imports of the three moved widgets; CertificateStatus.daysBetween delegates)
├── app/{app.dart, app_undo_listener.dart, widgets/app_gate.dart, di/service_locator.dart}   (changed)
├── navigation/{app_routes.dart, app_router.dart}   (changed)
└── l10n/{app_en.arb, app_ar.arb}                   (changed)
```

The exact list of files, each with the file it copies its pattern from, is [contracts/file-plan.md](contracts/file-plan.md).

### Reuse evidence (each file opened)

| Existing code | Reused for |
|---|---|
| `lib/core/result.dart`, `lib/core/clock.dart` | `Result`/`Failure`/`FailureKind` (no new kind); `Clock` for timestamps, `today` and the 5 s Undo |
| `lib/handlers/database/app_database.dart`, `app_schema.dart` | Shared `my_hub.db`, migration list, damaged-file protection |
| `lib/shared/local_data/` (`LocalDataRepositoryImpl`, `StartupCleanup`) | Reset already deletes the file (all goals incl. deleted); repositories await `StartupCleanup.run()` like Notes. No change |
| `lib/features/notes/data/**` | Datasource, row model, repository error mapping, count stream: copied patterns (`file-plan.md` A4) |
| `lib/features/notes/presentation/bloc/{notes_list,note_detail,note_deletion}_cubit.dart` | List, detail and deletion holders |
| `lib/features/certificates/presentation/bloc/certificate_form_bloc.dart`, `pages/certificate_form_page.dart` | Form without drafts: dirty check, discard question, save failure, `NotFound`, `LoadError` |
| `lib/features/certificates/presentation/widgets/{today_builder,labelled_section,certificate_date_input}.dart`, `certificate_status.dart` (`daysBetween`) | Moved to shared / core (R5-2…R5-5) |
| `lib/shared/widgets/` `AppPage`, `CommandHeader`, `AppCard`, `AppBadge`, `AppEmptyState`, `AppIcon`, `AppTextInput`, `FormFieldLabel`, `TagEditor`, `TagPill`, `SectionCaption`, `ShimmerContainer`, `StoredDataError`, `ItemGone`, `StorageFullBanner`, `savedSnackBar`, `showDiscardChangesDialog`, `showDestructiveConfirm` | Used as is |
| `lib/shared/utils/{date_format,typed_text_direction}.dart`, `lib/app/app_locale.dart` | Dates in both languages with Western digits; mixed-direction text |
| `lib/app/app_undo_listener.dart`, `widgets/undo_message.dart`, `widgets/app_gate.dart` | One Undo offer across areas; erase clears offers |
| `lib/features/home/**` (`HomeNotesCubit`, `HomeNotesRow`, `HomeAreasSection`) | Goals count cubit and row are copies; areas section extended |
| `lib/utils/style/theme/form_themes.dart`, `surface_themes.dart`, `navigation_themes.dart`; `app_dimensions.dart`; `app_assets_icons.dart` | Slider, checkbox, chip, tab bar, progress and sheet themes; `progressHeight`; every needed icon already registered |

No duplicate: the row, badges and progress bar exist once (shared); the date input, today builder and labelled section exist once (shared); the Undo listener stays single.

## State Decision

| Holder | Kind | Reason |
|---|---|---|
| `GoalsListCubit` | Cubit | Data-driven list plus simple commands (tab, search, query, star) — like `NotesListCubit` |
| `GoalDetailCubit` | Cubit | One goal plus single-step commands (star, slider, tick, mark done) — like `NoteDetailCubit` |
| `GoalFormBloc` | Bloc | Multi-step form with many field events, two confirm steps (past date, Done) and save outcomes — like `CertificateFormBloc` |
| `GoalDeletionCubit` | Cubit, app-wide | Delete, 5 s offer, Undo surviving navigation and lock — like `NoteDeletionCubit` |
| `HomeGoalsCubit` | Cubit | Count stream — copy of `HomeNotesCubit` |
| `HomeGoalsInProgressCubit` | Cubit | Top-3 stream plus star — data-driven |

Contracts for each holder, repository and use case: [contracts/interfaces.md](contracts/interfaces.md). UI surfaces: [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md) §2.

## Routing

`/goals` and `/goals/:id` in the Home branch (tabs shown); `/goals/new` and `/goals/:id/edit` on the root navigator (no tabs), as Notes and Certificates. `/goals?status=&goal=` asks the list to show a tab after a new goal is saved (`D9`). Home opens a goal with `push` so Back returns to Home (`HOME-GP.3`). `appRedirect` is unchanged. Details: `contracts/ui-and-l10n.md` §1.

## New Tokens, Routes, Keys

- **Design tokens / assets**: none new (existing `progressHeight`, icons `target`, `listFilter`, `gripVertical`, `chevronUp`, `chevronDown`, `starFilled`, …).
- **Routes**: `AppRoutes.goals`, `goalNew`, `goal(id)`, `goalEdit(id)`, `goalsShowing(status, goalId:)`, `goalsShowingOf(query)`.
- **Persistence**: migration 3 tables `goals`, `goal_milestones`, `goal_tags`, index `goals_listing`. No preference or secure-storage key.
- **Endpoints, env vars**: none.
- **Translation keys**: 65 new keys (EN + AR) and 43 reused, listed in `contracts/ui-and-l10n.md` §5.

## Platform Impact

None. No Android or iOS permission, `AndroidManifest.xml`, `Info.plist`, entitlement, Gradle, Xcode, notification, background or backup-rule change. `my_hub.db` is already in device backup (`FR-008`). Both platforms: same Dart code; nothing native.

## New Dependencies

None.

## R5 Items (all approved by the user, U12, 2026-12-09)

| # | What | Why | Alternative (rejected) |
|---|---|---|---|
| R5-1 | Append migration 3 `_createGoals` to `lib/handlers/database/app_schema.dart` (schema v3: `goals`, `goals_listing`, `goal_milestones`, `goal_tags`) | Store goals with the app's other data (`U5`, `FR-003`) | Separate DB file (duplicates reset and error handling) |
| R5-2 | Move `TodayBuilder` from `features/certificates/presentation/widgets/` to `lib/shared/widgets/today_builder.dart`; update 2 certificate imports | Goals list, detail and Home need day counts that refresh on resume | Copy it into Goals (duplicate) |
| R5-3 | Move and rename `CertificateDateInput` → `AppDateInput` in `lib/shared/widgets/app_date_input.dart`; update `certificate_form_fields.dart` | Goal target date uses the same pick / clear input and copy (`datePick`, `dateClear`) | Copy it (duplicate) |
| R5-4 | Move `LabelledSection` to `lib/shared/widgets/labelled_section.dart`; update 3 certificate imports | `// Area`, `// Target date`, `// Why it matters`, `// Goals in progress` sections | Copy it (duplicate) |
| R5-5 | Add `lib/core/calendar_date.dart` (`dateOnly`, `daysBetween`); `CertificateStatus.daysBetween` delegates to it (public API kept) | Days left / overdue by local date (`D20`) without duplicating the DST-safe day math | Duplicate the 3-line function in Goals |
| R5-6 | New shared module `lib/shared/goal_overview/` (`GoalStatus`, `GoalSummary`, `GoalDue`, `GoalCount`, `GoalsInProgress`, row widgets) | Home must show the Goals count and list-identical rows without importing the feature (`HOME-GO`, `HOME-GP.4`) | Router-injected Goals widget into Home; duplicated row in Home (see Complexity Tracking E1) |
| R5-7 | Add `showConfirm` (non-destructive two-button confirm) to `lib/shared/widgets/confirm_dialog.dart` — additive | Past-date warning (`D1`) and Done question (`D2`) | Two feature-local dialogs |
| R5-8 | `lib/app/app.dart`, `app_undo_listener.dart`, `widgets/app_gate.dart`: third deletion cubit; mutual withdrawal of offers; restored goal opens its detail; `_isBrowsing` parameterized per area (certificate behaviour unchanged); erase clears the goal offer | One Undo across areas (`GO-06.E5`, `GO-06.E7`, `D15`) | A second listener (snack bar ping-pong) |
| R5-9 | Home: `HomeAreasSection` reads three counts (empty state only when all are 0, one error, three placeholders); `HomePage` takes `clock` and shows `HomeGoalsInProgressSection`; router adds two Home providers | `HOME-GO.1`–`.4`, `HOME-GP.1`–`.5`, `D13`, `D14` | — |
| R5-10 | Shared test infrastructure: `app_database_test.dart` (v3), `FakeLocalData` and `AppHarness` (+ goals), `home_page_test.dart`, `promoted_widgets_test.dart`, `ui_matrix_test.dart` | Tests for the changes above | — |

## Implementation Slices (two code-review slices)

**Slice A — storage, domain, data, list, create, detail, favorite, Home row.** Shared moves and `goal_overview`; migration 3; all domain entities, rules and repository; data layer; `GoalsListCubit` (tabs, star), list page with loading / error / no goals / empty tab; new-goal form (title, why, area, target date, milestones with drag and Move up/down/Remove, tags, past-date warning, storage-full banner, Done question at 100%); detail (facts, slider, milestone ticks, Done question, star); Home Goals row and areas section; DI, routes, all strings; tests for every layer touched. *Why this split*: it delivers every Must story's core (`GO-01`, `GO-03`, `GO-04.1`–`.3`, `GO-02`) end to end on one tested data layer, and puts every R5 storage / shared change in the first review. The star is in A because the shared row draws it and `setFavorite` is one statement; leaving it out would mean reworking the row in B.

**Slice B — edit, delete and Undo, search / filter / sort, Home "Goals in progress", polish.** Detail Edit and Delete buttons and the `/goals/:id/edit` route; edit form (status chips, slider without milestones, not-dirty close, past date only when changed, gone on save); `GoalDeletionCubit`, delete dialog, `AppUndoListener` / `AppGate` / `MyHubApp`; search field, filter sheet, chips, no-matches; Home in-progress section and cubit; UI matrix sweep; app flow tests; docs. *Why*: these touch the app-wide layer (Undo) and Home composition, and depend on slice A's repository and row.

## Requirement Map

| Spec IDs | Covered by |
|---|---|
| `GO-01.1`, `GO-01.E4` | `GoalFormView`, `GoalDraft` (limits, tags), `AppTextInput`, `AppDateInput`, `TagEditor`, `GoalMilestonesEditor` (A) |
| `GO-01.2`, `GO-05.E4` | `ValidateGoal`, `GoalFormBloc` errors (A) |
| `GO-01.3`, `GO-01.E1`, `GO-05.E5`, `D1`, `D18` | `CheckPastTargetDate`, `pastDateQuestionCount`, `askToSavePastDate`, `GoalFormSaveConfirmedEvent` (A; edit rule B) |
| `GO-01.4`, `GO-01.E6`, `U10` | `GoalDraft` milestone recompute, `GoalProgress`, `GoalLocalDatasource.insert` (A) |
| `GO-01.E2`, `D9` | `GoalFormSavedState`, `AppRoutes.goalsShowing`, `GoalStatusRequestListener` (A) |
| `GO-01.E3`, `GO-05.2`, `GO-05.E3` | `PopScope` + `showDiscardChangesDialog` in `GoalFormPage` (A new, B edit) |
| `GO-01.E5`, `GO-05.E6` | `StorageFullBanner`, `couldNotSave` snack bar, failure mapping in `GoalRepositoryImpl` (A) |
| `GO-01.E7`, `GO-06.E9`, `D17` | `isSaving` guard; `GoalDetailCubit` mark-done guard; `GoalDeletionCubit` `_isDeleting` / `_isRestoring` (A, B) |
| `GO-01.E8`, `D16`, `FR-006` | Form bloc lives on the route; `AppGate` keeps the route under the lock; no drafts table (A) |
| `GO-03.1`, `GO-03.E8`, `FR-005`, `SC-004` | `GoalStatusTabs`, `GoalListQuery.countByStatus`, list order `updated_at DESC, created_at DESC, id DESC` (A) |
| `GO-03.2`, `GO-03.3`, `GO-03.E1`, `GO-03.E2`, `U9`, `D20` | `GoalSummaryRow`, `GoalProgressBar`, `GoalStatusBadge`, `GoalDueBadge`, `GoalDue.of`, `daysBetween`, `TodayBuilder` (A) |
| `GO-03.E3`, `GO-03.E4`, `D10` | `GoalsListView` derived states (A) |
| `GO-03.E5`, `GO-03.E6`, `GO-03.E9` | `GoalsSkeleton`, `StoredDataError` (list, detail, form load) (A) |
| `GO-03.E7`, `D12` | Nested routes keep the list page and cubit (A) |
| `GO-03.E10`, `GO-05.E8` | `GoalDetailNotFoundState`, `GoalFormNotFoundState`, `ItemGone(backRoute: AppRoutes.goals)` (A, B) |
| `GO-04.1`, `D7`, `SC-003` | `GoalProgressSection` (`onChangeEnd`), `SetGoalProgress`, `Goal.withSliderProgress` (A) |
| `GO-04.2`, `GO-04.E1`, `D2` | `asksToMarkDone`, `doneQuestionCount`, `GoalFormDoneQuestionState`, `MarkGoalDone`, `askToMarkDone` (A) |
| `GO-04.3`, `GO-04.E5`, `D3` | `GoalCompletion.dateFor`, `markDone` SQL, `CHECK ((status='done') = (completed_at IS NOT NULL))` (A) |
| `GO-04.4`, `GO-04.E4`, `GO-04.E6`, `D4`, `D6` | `GoalStatusChips`, `GoalDraft.withStatus` (B) |
| `GO-04.E2`, `A6` | `GoalProgress.statusAfterRise` only raises (A) |
| `GO-04.E3` | Slider disabled for Done/Abandoned; checklist enabled (A) |
| `GO-04.E7`, `GO-FAV.3` | Optimistic update + revert + `actionFailureCount` (A) |
| `GO-04.E8`, `D19` | `saveTracking` / `update` / `markDone` set `updated_at`; change stream refreshes list and Home (A) |
| `GO-05.1`, `GO-05.E1`, `GO-05.E7` | `GoalDraft.of`, `UpdateGoal`, edit form (B) |
| `GO-05.E2` | Not dirty → `GoalFormClosedState`, no write (B) |
| `GO-06.1`, `GO-06.E1`–`E8`, `FR-004`, `D15`, `SC-005` | `DeleteGoal`, `RestoreGoal`, `GoalDeletionCubit`, `deleteGoalAfterConfirming`, `AppUndoListener`, `AppGate` (B) |
| `GO-02.1`, `GO-02.3`, `GO-02.E1`, `D8` | `GoalMilestonesEditor`, `GoalMilestoneRow`, `withMilestoneMoved` (A) |
| `GO-02.2`, `GO-02.E6`, `D5` | `GoalProgress.ofMilestones` (A) |
| `GO-02.E2`, `GO-02.E3`, `GO-02.E4`, `GO-02.E5` | `countedMilestones`, `resolvedForSave`, checklist, `SetGoalMilestoneDone` (A) |
| `HOME-GO.1`–`.4`, `FR-010`, `D14` | `HomeGoalsCubit`, `HomeGoalsRow`, `HomeAreasSection`, `GoalCountImpl` (A) |
| `HOME-GP.1`–`.5`, `D13` | `HomeGoalsInProgressCubit`, `HomeGoalsInProgressSection`, `GoalsInProgressImpl`, `listInProgress` (B) |
| `GO-SF.1`–`.8` | `GoalListQuery`, `GoalsSearchField`, `GoalsFilterSheet`, `GoalsFilterChips`, cubit query methods (rules A, UI B) |
| `GO-FAV.1`, `GO-FAV.2`, `A7` | `GoalFavoriteButton`, `setFavorite` SQL without `updated_at` (A; Home B) |
| `FR-001`, `FR-002` | data-model §2 (A) |
| `FR-003`, `FR-007`, `FR-008`, `SC-002` | Migration 3, `EraseAppData` unchanged, backup scope (A) |
| `FR-009`, `SC-007`, UI matrix edge case | 65 EN/AR keys; `ui_matrix_test.dart` goals sweep (A keys, B sweep) |
| `SC-001`, `SC-006`, `SC-008` | App flow tests and quickstart device checks (A, B) |
| Edge cases (offline, empty, errors, item gone, lock, app closed, permission, reset, dates, progress bounds, text bounds, repeated taps) | Rows above; "app closed" = no drafts (`D16`); permission and accounts n/a |

## Test Plan

| Layer | Tests (paths in `file-plan.md`) |
|---|---|
| Core / shared domain | `daysBetween` across DST and year ends; `GoalDue.of`: no date, Done/Abandoned → none, today → Due today, 1 → "1 day left", 14 → soon, 15 → not soon, −1 → Overdue |
| Goals domain | `GoalProgress.ofMilestones` (1/8 = 13, 1/3 = 33, 2/3 = 67, 0/n, n/n), `snapToStep` (0, 2.4 → 0, 2.5 → 5, 97.6 → 100, clamp); `statusAfterRise` (Planned → In progress only above 0; never down; Done/Abandoned unchanged); `Goal.withSliderProgress`, `withMilestoneDone`, `asksToMarkDone`; `GoalDraft` (80-char title in runes, tags 8 / `#` / duplicates, milestone add/title/done/remove/move incl. first/last, empty-title milestones not counted and dropped, removing all keeps progress, `withStatus(done)` with and without milestones, chip after slider wins); `GoalCompletion.dateFor` (set, keep, clear); `ValidateGoal`; `CheckPastTargetDate` (new past, new today, edit unchanged past, edit changed to past); `GoalListQuery` (tab, search title and tag ignoring case, favorites, tags any-of, three sorts with ties `D11`, no-date last, counts ignore filters, `activeFilterCount`, `withoutFilters`, `cleared`) |
| Data (`sqflite_common_ffi`) | Schema v3 tables and index; v2 → v3 keeps certificates and notes; CHECK constraints (status, progress range, done ⇔ completed_at, empty milestone title) and cascade; create with milestones and tags in order; list order and ties; `find` deleted → `notFound`; `update` replaces milestones and tags, keeps `created_at` and favorite, sets / keeps / clears `completed_at`; `saveTracking` writes ticks and `updated_at`; `markDone` sets completion, no-op when Done; `setFavorite` keeps `updated_at`; delete hides from list, count and in-progress; restore brings everything back unchanged incl. `updated_at`; `listInProgress(limit: 3)`; out-of-storage → `storageFull`; damaged DB → `storageUnreadable`; count stream emits after changes |
| State holders | `GoalsListCubit`: load, error, retry, tab, search, query methods, counts, star optimistic + revert, stale read dropped, `selectStatus` before first read. `GoalDetailCubit`: load, not found after delete, slider save / revert / Planned → In progress / question at 100%, tick save / revert / question, mark done success / failure / repeat tap, star. `GoalFormBloc` new: validation, title limit, past-date question and confirm, save success → Saved with status, save at 100% → DoneQuestion → accept / decline / accept-failure, storage full, save failed, double Save ignored, events ignored while saving. Edit: load, not found, load error, not dirty → Closed, dirty save, past date only when changed, chips, slider, Done chip progress, notFound on save. `GoalDeletionCubit`: delete, failure count, expiry after 5 s, Undo, Undo failure re-offer, replace offer, clear, repeat delete ignored. `HomeGoalsCubit`, `HomeGoalsInProgressCubit` (states, retry, star revert) |
| Widgets | List page: tabs and counts, In progress selected, rows (title ellipsis, meta line variants, bar and %, badges, +N tags, star does not open), empty, tab empty, loading, error with Reset; filter sheet ("Show N", Clear all, dismiss), chips and removal, no matches with Clear all clearing search. Detail page: facts line variants, outcome lines, slider disabled cases, checklist, Done dialog, item gone, error. Form page: new vs edit fields, discard dialog only when dirty, past-date dialog buttons, Done dialog, storage banner, milestone reorder by buttons and drag, counter "n / 80". Home: three rows, empty only when all zero, one error, in-progress section 0 / 2 / 5 goals, push to detail and Back. Shared row in EN and AR |
| App flows | Create → list tab → detail → slider → milestones → Mark as Done → Done tab; edit and discard; delete → Undo within 5 s → detail opens; Undo across screens and lock; new delete replaces Undo (goal vs note vs certificate); Reset during Undo erases goals; restart keeps every field (`SC-002`) |
| UI matrix | Goals list (with filters and chips), detail (with milestones), form (new and edit, many milestones), filter sheet, dialogs, Home with in-progress section: light / dark × EN / AR × 320 px × 2.0× text, no overflow, Western digits |

**Profile DoD checks**: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (full suite, counts reported), `flutter build apk --flavor staging --debug` and an iOS debug build without codesign where the toolchain allows. UI matrix verified by `ui_matrix_test.dart`; cells not covered listed in `verification.md`. Device-only checks (`quickstart.md`) are reported as pending device QA if not run.

## Risks

- **Undo listener grows to three cubits.** Mitigation: per-area browsing rule keeps certificate and note behaviour byte-identical; existing certificate and note delete flow tests must stay green; new cross-area replacement tests.
- **`ReorderableListView` inside the page's scroll view.** Drag auto-scroll is limited with a shrink-wrapped list; Move up / Move down cover long lists. Widget test drags with `tester.drag` on the handle.
- **Moving three certificate widgets.** Pure moves with import updates; the full certificates test suite guards behaviour.
- **Code-point title sort for Arabic** may misplace hamza forms (Q3).

## Open Questions (resolved: the user accepted every default, U13, 2026-12-09)

| # | Question | Resolution (U13: default accepted) |
|---|---|---|
| Q1 | Star tooltips: add `goalFavoriteAdd` / `goalFavoriteRemove` (same text as the Notes keys), or rename the Notes keys to shared `favoriteAdd` / `favoriteRemove` (non-additive change to Notes)? | Add the two Goals keys; Notes untouched |
| Q2 | Approve the derived Arabic forms: plural forms of "N days left" / "Overdue by N days" (one, two, few, many, other), "ترتيب حسب: {sort}" chip, "عرض {n}" button, and the order of "n / m منجزة · التقدّم p%"? | Use them as listed in `contracts/ui-and-l10n.md` §5.2 |
| Q3 | "Title A to Z" uses lower-cased Unicode order (no collation package). Arabic hamza / taa marbuta forms may sort slightly off. Accept? | Accept |
| Q4 | A goal opened from Home "Goals in progress" returns to Home on Back; after editing it from there, Back returns to the Goals list (as everywhere else). Accept? | Accept |
| Q5 | Filter sheet: changes apply on "Show N" and are dropped on dismiss; the sheet's "Clear all" resets filters and sort in the sheet; the chip row's "Clear all" clears filters and sort but keeps the search text; "No matches" "Clear all" also clears search (`D10`). Accept? | Accept |

## Documentation and Registry Deliverables

- Phase 03 (this phase): `specs/004-goals/{plan,research,data-model,quickstart}.md`, `specs/004-goals/contracts/{interfaces,ui-and-l10n,file-plan}.md`.
- Proposed for `context-registrar` (R11): `specs/004-goals/feature_context.md`, `specs/feature_catalog.json` entry `FEAT-004` `planned → in_progress`, `WI-0005` §4/§5/§6.1.
- Phase 05 code docs: `lib/features/goals/goals.md` (new), `lib/features/home/home.md`, `lib/features/certificates/certificates.md` (moved widgets), `README.md` if it lists features or structure.

## Complexity Tracking

| # | Exception | Why needed | Simpler alternative rejected because |
|---|---|---|---|
| E1 | A shared module (`lib/shared/goal_overview/`) that holds goal row widgets as well as domain types | Home must render rows identical to the list rows (`HOME-GP.4`) and may not import the Goals feature | Router-injected Goals widget into `HomePage`: a new composition pattern, and its loading/error could not be coordinated with the areas section. Duplicating the row in Home: duplicate UI that drifts |
| E2 | Two Home cubits for Goals (`HomeGoalsCubit`, `HomeGoalsInProgressCubit`) | The count must behave exactly like the sibling counts in `HomeAreasSection`; the in-progress list adds a star command | One combined cubit mixes two streams and two screens' concerns |
| E3 | The Goals list has no separate `Empty` state class; "no goals", "empty tab" and "no matches" are derived from `GoalsListLoadedState` | All three need the tab counts and the active query to render (`GO-03.E3`, `GO-03.E4`, `GO-SF.6`) | A separate `Empty` state would have to carry the query and counts anyway, duplicating `Loaded` |
| E4 | Tab request through the URL (`/goals?status=&goal=`) and a small listener widget | `D9` after the form (on the root navigator) leaves; the list cubit must survive | A global "selected tab" holder is mutable app state for one screen (rule §7) |
