# Verification: Goals (GO-01..GO-06, GO-SF, GO-FAV, HOME-GO, HOME-GP) - WI-0005, branch 004-goals

Verifier: qa-verifier, 2026-12-10. final-auditor skipped (U15): strict, evidence-only pass. Verifier edited no files (role is read-only); this report was placed by context-registrar.

## Summary

| Check | Result | Evidence |
|---|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS | "Formatted 472 files (0 changed)", exit 0 |
| `flutter analyze` | PASS | "No issues found!", exit 0 |
| `flutter test` (full suite) | PASS | "+988: All tests passed!", 0 failed, 0 skipped (implementer re-run after U16; ui_matrix_test re-run by qa-verifier: +56 passed). `error Bad state ...` / `DatabaseException` lines come from app_database_test negative cases and are expected |
| Coverage (lcov, lines; measured at 980 tests) | INFO | lib/features/goals 1710/1763 = 97.0% (domain 91.8%, data 100%, presentation 97.8%); lib/shared/goal_overview 118/129 = 91.5%; together 96.6%; lib/features/home 94.1%; lib/core/calendar_date.dart 100%; lib/ 94.5%. Under 80%: goal_summary.dart 64.5%, goals_list_state.dart 76.2%, goal_deletion_state.dart 79.3%, goal.dart 79.7% (equality/props/copyWith). No numeric target in the profile |
| `flutter build apk --debug --flavor staging` | PASS (Phase 05 T162) | reported by implementer |
| `flutter build ios --debug --no-codesign --flavor staging` | PASS (Phase 05 T162) | reported by implementer |
| iOS simulator launch smoke | PASS (launch only) | `flutter run` on iPhone 18 Pro sim (iOS 27.2), staging: built, installed, started at Welcome step 1. Goals screens not driven on the simulator |
| Layer direction | PASS | goals/goal_overview domain imports no flutter/sqflite/dart:convert/data/presentation; presentation has no `/data/` import; data has no `presentation/` import |
| Cross-feature imports | PASS | goals and goal_overview import no notes/certificates/home; lib/shared and lib/core import no feature; `features/goals` imported outside the feature only by composition files (app.dart, app_undo_listener.dart, app_gate.dart, service_locator, app_router) |
| app_routes imports | PASS | only `shared/goal_overview/domain/entities/goal_status.dart` |
| Hardcoded colors/fonts/strings | PASS | 0 `Color(0x` / `Colors.`; 0 `fontSize`; 2 non-translatable interpolations: tab count (goal_status_tabs.dart:63), `'#$tag'` (goals_filter_sheet.dart:145) |
| l10n parity | PASS | 269 keys in app_en.arb = 269 in app_ar.arb; 46 `goal*` keys each. Regeneration (vs hand edit) of generated files not provable by grep |
| print/TODO/network/temp | PASS | none in goals, goal_overview, home, calendar_date; no dio/http/Socket in goals code |
| Disposal | PASS | TabController, TextEditingControllers disposed; StreamSubscriptions cancelled in GoalsListCubit, GoalDetailCubit, HomeGoalsCubit, HomeGoalsInProgressCubit and GoalCountImpl / GoalsInProgressImpl `onCancel`; GoalDeletionCubit Timer cancelled |
| No `_buildX()` helpers | PASS | 0 in goals / goal_overview |
| Code-review fixes | PASS | MEDIUM mounted/isClosed guards (goal_form_page.dart:82,119; goal_detail_page.dart:83; goals_filter_button.dart:44) + test; LOW 2 favorite revert scoped + test; LOW 3 form slider `Wrap` + matrix. LOW 4 accepted |
| Platform files | PASS | `git diff 80e450f -- android ios pubspec.yaml pubspec.lock` empty: no platform change, no new dependency |
| Working-tree strays | NOTE | macOS CocoaPods files: kept as they are by user choice (U17) |
| quickstart device checks 1-12 | NOT RUN | see Pending device QA |

User approved verification at the Phase 06 checkpoint (U16, 2026-12-10) after the 3 MEDIUM matrix cells were added; the user chose to keep the macOS CocoaPods files as they are (U17).

qwen (local-worker): 381,232 tok in / 144,446 tok out for the whole run (log: specs/004-goals/reviews/qwen_usage.log).

## AC-to-test mapping

Legend: **V** verified by a named passing test (assertions spot-checked); **P** partial; **N** not verified.

### GO-01 Create
- GO-01.1 V: goal_form_page_test "opens New goal with its fields, no status and no slider"; goals_flow_test "a goal from Home with a past date is tracked to Done"
- GO-01.2 V: validate_goal_test "an empty or spaces-only title is required"; goal_form_bloc_test "an empty title is refused and nothing is saved"; goal_form_page_test "an empty title cannot be saved"
- GO-01.3 V: check_past_target_date_test (5 cases incl. "today is not past"); goal_form_bloc_test "a past date asks first and saves nothing", "Save anyway saves a past date"; goal_form_page_test "a past date asks first and Save anyway saves"
- GO-01.4 V: goal_form_bloc_test "a valid goal is saved as Planned"; goal_repository_test "empty optional text is stored as null"
- GO-01.E1 V: goal_form_page_test "Change date keeps the entries and saves nothing"
- GO-01.E2 V: goal_form_page_test "a saved goal shows Saved and its tab on the list"; goals_list_page_test "the address of a saved goal selects its tab"
- GO-01.E3 V: goal_form_page_test "Cancel with changes asks before discarding", "Back without changes leaves without asking", "system back with changes asks first"
- GO-01.E4 V: goal_draft_test "limitTitle keeps 80 runes ...", "tags trim, drop one leading #, ...", "withTargetDate sets and clears the date"; goal_form_page_test "the title stops at 80 characters", "a target date can be set and cleared", "tags can be added and removed"
- GO-01.E5 V: goal_form_page_test "a full device shows the banner and keeps the entries", "another failure says Could not save"; goal_form_bloc_test "a $kind save keeps every entry"; goal_repository_test "SQLITE_FULL and ENOSPC map to storageFull, ..."
- GO-01.E6 V: goal_form_bloc_test "ticked milestones save In progress with their share", "a save at 100% asks to mark it done"; goals_flow_test "milestones on a new goal count only those with a title"
- GO-01.E7 V: goal_form_bloc_test "a second save and field changes are ignored while saving"; goal_form_page_test "Save is disabled while saving"
- GO-01.E8 V (harness) / device pending: goals_flow_test "form entries survive the background and the app lock"

### GO-03 List and detail read states
- GO-03.1 V: goals_list_page_test "tabs show every status with its count, In progress first"; goals_list_cubit_test "starts on In progress and counts every status"
- GO-03.2 V: goal_summary_row_test (meta line, progress bar + percent, due badges, no badge for done/abandoned/no date); goal_due_test
- GO-03.3 V: goal_due_test "yesterday is overdue by one day"; goal_summary_row_test "a due date shows Overdue"
- GO-03.E1 V: goal_summary_row_test (ellipsis, meta-line cases, tags + count, star, status badges)
- GO-03.E2 V: goal_due_test "today is due today", "tomorrow is one day left and soon", "14 days left is soon, 15 is not"; goal_summary_row_test badge variants
- GO-03.E3 V: goals_list_page_test "no goals shows the empty state with zero counts and no search"
- GO-03.E4 V: goals_list_page_test "an empty tab says so"; ui_matrix
- GO-03.E5 V: goals_list_page_test "shows placeholders and no Add goal while reading"
- GO-03.E6 V: goals_list_page_test "an unreadable store shows the error, never the empty state", "Try again reads the goals again"; goals_list_cubit_test
- GO-03.E7 V: goals_list_page_test "tapping a row opens the goal"; goals_filter_test / goals_flow_test "detail Back keeps the tab, search and sort"
- GO-03.E8 V: goal_list_query_test "recently updated first, ties by created then id"; goal_repository_test ordering + delete hides; goals_list_page_test newest first
- GO-03.E9 V: goal_detail_page_test "shows placeholders while reading", "a read error offers Try again"; goal_detail_cubit_test
- GO-03.E10 V: goal_detail_page_test "a missing goal is gone and Back to list opens Goals"; goal_detail_cubit_test

### GO-04 Status and progress
- GO-04.1 V: goal_progress_test snapToStep / statusAfterRise; goal_detail_page_test "the slider saves on release and moves Planned to In progress"; goal_detail_cubit_test
- GO-04.2 V: goal_detail_page_test "reaching 100% asks, and Mark as Done makes the goal Done"; goal_detail_cubit_test "reaching 100% asks once"
- GO-04.3 V: goal_completion_test "becoming Done records now"; goal_repository_test "markDone sets Done and the completion date"; goal_edit_page_test "the Done chip makes the goal Done"
- GO-04.4 V: goal_edit_page_test "the Abandoned chip sets the goal aside", "an abandoned goal can be planned again"; goals_flow_test status chips
- GO-04.E1 V: goal_detail_page_test "Not now keeps the status", "dismissing the question keeps the status"; goal_form_bloc_test accept/decline
- GO-04.E2 V: goal_test withMilestoneDone "un-ticking lowers progress", "never lowers or changes Done, ..."; goal_progress_test
- GO-04.E3 V: goal_detail_page_test Done / Abandoned outcome lines and slider off; milestones tickable on Done
- GO-04.E4 V: goal_draft_test / goal_form_bloc_edit_test Done chip with and without milestones
- GO-04.E5 V: goal_completion_test "leaving Done clears the date"; goal_repository_test; goal_form_bloc_edit_test
- GO-04.E6 V: goal_draft_test / goal_form_bloc_edit_test "chip chosen after the slider wins"
- GO-04.E7 V: goal_detail_page_test "a failed save puts the slider back and says so"; goal_detail_cubit_test reverts
- GO-04.E8 V: goal_repository_test saveTracking + watch streams; home_goals_in_progress_cubit_test

### GO-05 Edit
- GO-05.1 V: goal_edit_page_test "Save changes stores the goal ..."; goals_flow_test "Edit with changes saves and moves Updated at; unchanged edit writes nothing"
- GO-05.2 V: goal_edit_page_test "Cancel with changes asks; Discard ...", "system back with changes asks first"
- GO-05.E1–E8 V: goal_edit_page_test and goal_form_bloc_edit_test (opens with values; no-change close; Keep editing via shared dialog; cleared title refused; changed past date asks; failed save keeps entries; 100% asks after save, past-date first (D18); deleted meanwhile is gone)

### GO-06 Delete and Undo
- GO-06.1 V: goals_delete_flow_test "deleting a goal offers Undo for five seconds"
- GO-06.E1 V: goal_delete_ui_test confirm/cancel/dismiss
- GO-06.E2 V: goal_delete_ui_test list without the goal; goals_delete_flow_test Home counts; goals_flow_test in-progress + Undo
- GO-06.E3 V: goals_delete_flow_test "Undo brings the goal back unchanged and opens it"; goal_repository_test restore
- GO-06.E4 V: goal_deletion_cubit_test five seconds / deadline; goal_repository_test
- GO-06.E5 V (gap): goal↔note replacement, lock timing, return after unlock tested; no goal↔certificate replacement test (code review LOW 4, accepted)
- GO-06.E6 V: failed delete / failed Undo offered again
- GO-06.E7 V: "Reset from a read error during Undo erases every goal and the offer"
- GO-06.E8 V: deleting the last goal shows the empty state with Undo
- GO-06.E9 V: second confirm / delete / Undo ignored while running

### GO-02 Milestones
- GO-02.1 V: goal_form_page_test "Add milestone adds a row with a checkbox and a title"
- GO-02.2 V: goal_progress_test rounding (halves up, 0/100); goal_draft_test; goal_detail_page_test ticking
- GO-02.3 V: goal_form_page_test drag + move buttons; goal_draft_test "move uses the final index"; goals_flow_test restart keeps order (reorder-after-update repository test not separate, LOW 4 accepted)
- GO-02.E1 V: move buttons and Remove
- GO-02.E2 V: summary counts; milestones lock the slider; Edit without slider
- GO-02.E3 V: goal_detail_cubit_test / page ticking; goal_test raises Planned
- GO-02.E4 V: empty-title milestones not counted / dropped
- GO-02.E5 P: goal_draft_test "removing the last counted milestone keeps progress"; slider re-use after removing all milestones not asserted end to end
- GO-02.E6 V: goal_progress_test 1/8 = 13, 1/3, 2/3

### HOME-GO / HOME-GP
- HOME-GO.1–4 V: home_page_test counts (en/ar), order, tap opens /goals on In progress, empty-state rules, placeholders, unreadable count retry/reset; goals_delete_flow_test / home_goals_cubit_test / goals_flow_test counts
- HOME-GP.1–5 V: home_page_test section (two goals, top 3 of 5, hidden without in-progress, tap opens and Back returns Home, row look, star stored / failure reverts); goal_repository_test listInProgress; home_goals_in_progress_cubit_test fresh list after change/delete/restore; goals_flow_test delete + Undo

### GO-SF Search, filter, sort
- GO-SF.1 V: goal_list_query_test search; goals_filter_test
- GO-SF.2 V: goals_filter_test sheet contents, dismiss changes nothing, sheet Clear all
- GO-SF.3 V: favorites only, tags any-of
- GO-SF.4 P: target date (no date last) and title sorts tested with English titles; Arabic collation not tested (U13 Q3 accepted)
- GO-SF.5 V: activeFilterCount; chips remove own filter; chip-row Clear all keeps search
- GO-SF.6 V: No matches Clear all clears search; empty tab wins (D10)
- GO-SF.7 V: tab switching keeps search; counts ignore search/filters
- GO-SF.8 V: opening Goals from Home resets everything

### GO-FAV
- GO-FAV.1 V: list, detail, Home star toggles and persist; flows across screens and restart
- GO-FAV.2 V: goal_repository_test "setFavorite keeps updatedAt"; no reorder; star tap does not open
- GO-FAV.3 V: failed star reverts with message on list, detail and Home

### Functional requirements
- FR-001 V: goal_repository_test create/reopen on real sqflite_ffi; app_database_test goals CHECK and ON DELETE CASCADE
- FR-002 V: goal_progress_test, goal_test, goal_draft_test
- FR-003 V (harness) / device pending: reopen; app_database_test v2→v3 keeps certificates and notes; restart flow; no network code
- FR-004 V: soft delete hides from list/count/in-progress; find/update of deleted → notFound
- FR-005 V: see GO-03.1/.2/.E1
- FR-006 P: form entries survive background/lock; lock screen bare during Undo; app-switcher cover only tested app-wide; device pending
- FR-007 V (harness): Reset during Undo erases goals; database deletion removes files
- FR-008 N (static only): android backup_rules.xml excludes only sharedpref and hub/staging/, so my_hub.db is included; iOS excludes one path (AppDelegate.swift:66). OS backup/restore pending device QA
- FR-009 V: l10n parity 269/269; Arabic labels with Western digits; matrix asserts Arabic month and no Eastern Arabic digits
- FR-010 V: see HOME-GO.1, HOME-GP.1

### Success criteria
- SC-001 N: 60-second timing needs a person on a device
- SC-002 V: reopen + restart keep every field, order, tick, tag, star, status
- SC-003 V: rounding and 5% snapping/clamping
- SC-004 V: tab filtering and counts
- SC-005 V: Undo for five seconds restores unchanged
- SC-006 V: refused/asked/failed saves write nothing or keep entries
- SC-007 P: ui_matrix_test "goals screens fit" and "goal badges, mixed text and save failures fit" pass in all 8 cells. Still uncovered: list loading/read error, "No goals yet", form discard dialog, item gone, Home Goals row error, Move up/down and drag in RTL, visual theming (no goldens)
- SC-008 P: offline flow test; no network imports; airplane mode pending device QA

### Gaps
No scenario lacks a test except SC-001 (timing) and FR-008 (OS backup), which need a device. Partial: GO-02.E5, GO-SF.4, FR-006, SC-007, SC-008, GO-06.E5 (certificate case). The MEDIUM matrix gaps (Goals form storage-full cell, Due-today/soon badges at 2.0×, long Arabic and mixed text) are closed by "goal badges, mixed text and save failures fit" (U16). Accepted from code review: LOW 4.

## UI matrix (test/app/ui_matrix_test.dart)

Cells: {en, ar} × {light, dark} × {text 1.0, 2.0}, all at 320×568 logical px; both goals cases pass in all 8 cells (file: +56 passed). The test fails on any overflow or exception.

Verified:
- Home with "// Goals in progress" (long title, area, tags, star)
- Goals list with long rows
- Filter sheet (sort, long tag, Favorites only, Show 1), "Filter and sort (3)", chip row and its Clear all
- "No matches" and its Clear all; tab-empty "Abandoned · 0"
- Done detail ("Goal reached"); Planned overdue detail → Edit with the no-milestone slider
- In-progress detail with milestones and long why-it-matters; Arabic month, no Eastern Arabic digits
- Edit form with 6 milestone rows and status chips; Abandoned outcome line
- Delete dialog and Undo line
- New goal form with date picker, milestone row; past-date dialog then the Done dialog
- Badges "Overdue" (destructive), "15 days left" (outline)
- Edit form storage-full banner → "Could not save" snack bar → discard
- "Due today" and "7 days left" (warning) badges on Home in-progress rows and the list at 1.0× and 2.0×
- Long Arabic title, area, tags and milestone plus English ones on list, detail and edit form, and a typed mixed AR+EN title

RTL direction also asserted: Undo line runs toward the start in Arabic (goals_delete_flow_test).

Not verified (no matrix cell):
- Goals list loading placeholders and list/detail read error at 320 px × 2.0×
- Whole-list empty state "No goals yet"
- Discard dialog from the Goals form
- Item-gone screen
- Home Goals row loading/error
- Move up / Move down and drag direction in RTL
- Detail "Set by your milestones" text at 2.0× (opened, not asserted)
- Visual theming (no golden screenshots)

## DoD (workflow §5)

| Item | Status | Evidence |
|---|---|---|
| Every phase DONE, reviewer verdicts PASS | Phase 07 closes | code review PASS (reviews/code_review_r1.md); final-auditor skipped (U15) |
| Work item Completed, registries, summary row | Phase 07 | T165 |
| User approved spec, plan, verification | Met | U11, U14, U16 |
| No open blocker | Met | Q-GO-1, Q-GO-2 resolved |
| Every ID maps to task + passing evidence | Met except SC-001, FR-008 (device); partials listed | tasks.md Coverage Matrix + mapping above |
| Nothing built outside spec | Met | Recently Deleted screen not built (out of scope) |
| Reuse scan; no duplicates | Met | TodayBuilder, LabelledSection, AppDateInput moved to lib/shared/widgets (R5-2..R5-4); Home via shared goal_overview |
| Layering / constitution | Met | static checks |
| No forbidden package; deps approved | Met | pubspec unchanged since 80e450f |
| Tokens, routes, strings in config | Met | static checks; l10n parity |
| Honest UI states | Met | loading, empty, tab-empty, no-match, read error, item gone, save errors, storage full tested |
| UI matrix verified | Partly, remaining uncovered cells listed | above |
| Format, analyze clean; suite green | Met | 0 changed; No issues found; 988 passed, 0 failed |
| Unit + widget tests | Met | 21 Goals test files + home, goal_overview, flows, matrix |
| Disposal, async gaps, no prints/TODO/temp | Met | static checks; code review MEDIUM fixed |
| On-device behaviour listed as pending | Met | below |
| feature_context.md, feature_catalog.json current | Phase 07 | T165 |
| tasks.md checked; deviations noted | Partly until T164/T165 checked | deviations IM1–IM17 in WI §6.1; no mistakes log in repo; specs/project_profile.md still says "no features yet" (inherited drift) |
| Android / iOS platform change | None | no android/ or ios/ diff since 80e450f |

## Pending device QA (NOT RUN)

1. App lock in the real app switcher on Goals screens and dialogs (FR-006): Android recents, iOS app switcher
2. OS backup/restore includes goals and excludes lock data (FR-008)
3. SC-001: Home → Goals → create a goal with title, date and two milestones in under 60 s
4. Real out-of-storage on the Goals form; damaged `my_hub.db` on Home, list and detail
5. Real-device rendering: smallest phone, largest system text, light/dark, Arabic RTL, mixed-direction text
6. iOS run beyond launch (simulator launched to Welcome only); Android run (build only)
7. Milestone drag-reorder feel and Move up / Move down in RTL on a touch screen
8. Undo 5 s across a real OS suspend/lock, and replacement by a certificate Undo
9. Airplane-mode pass of all scenarios (SC-008)
10. Upgrade on a device with v2 data (certificates + notes) to schema v3
11. quickstart device checks 1–12 in full

## Out-of-scope working-tree changes
`macos/Runner.xcodeproj/project.pbxproj`, `macos/Runner.xcworkspace/contents.xcworkspacedata` and untracked `macos/Podfile.lock` come from CocoaPods during a macOS build. Kept as they are by user choice (U17); excluded from the Goals commit.
