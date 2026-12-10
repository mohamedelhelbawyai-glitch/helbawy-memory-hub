# WI-0005 Goals

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0005` |
| Task name | Goals |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | orchestrator |
| Requested by | user |
| Created | 2026-12-09 14:30 |
| Last updated | 2026-12-10 (Completed) |
| Related | spec folder `specs/004-goals/`; branch `004-goals` (created from `003-notes` at `80e450f`, Goals committed per U18 as "Add Goals feature (GO-01 to GO-06)", not pushed); baseline `80e450f` (`80e450fe73b6a90f6c0ac57cb7c3be97997ebc7f`, on `003-notes`); previous item `WI-0004` |

## 2. Task Description

**Request (verbatim):**
> Task : Build Goals Feature
> - you must follow claude design
> - work as orchestrator
> - you must run and follow this workflow : @.claude/workflows/build_new_feature/build_new_feature_workflow.md
> - here is the User stories :
>
> GO-01: Create a goal
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to set a goal with a target date, so that I commit to it and can track it.
>
> Acceptance criteria:
> 1. Given I am on Goals, when I tap "Add goal", then a form opens with Title, Why it matters, Area, Target date, Milestones and Tags.
> 2. Given Title is empty, when I tap Save, then nothing is saved and Title shows the error "Add a title to save this."
> 3. Given I picked a target date before today, when I tap Save, then I see a warning; I can still save after confirming.
> 4. Given the form is valid, when I tap Save, then the goal is stored with status Planned and progress 0%.
>
> GO-02: Add milestones to a goal
> Priority: Should | Release: Release 2
>
> User story:
> As the owner, I want to break a goal into milestones, so that progress is measured by real steps.
>
> Acceptance criteria:
> 1. Given I am creating or editing a goal, when I tap "Add milestone", then a new milestone row appears with a title field and a checkbox.
> 2. Given a goal has milestones, when I tick or untick a milestone, then progress becomes the share of milestones done, rounded to the nearest whole percent.
> 3. Given a goal has two or more milestones, when I drag a milestone, then the new order is saved.
>
> GO-03: View goals by status
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to see my goals grouped by status, so that I know what I am working on.
>
> Acceptance criteria:
> 1. Given I have goals, when I open Goals, then I see tabs In progress, Planned, Done and Abandoned; the In progress tab is selected.
> 2. Given a goal is listed, when I look at its row, then it shows title, area, a progress bar with percentage, and days left or "Overdue".
> 3. Given a Planned or In progress goal's target date has passed, when the list is shown, then that goal shows an "Overdue" badge.
>
> GO-04: Update goal status and progress
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to update a goal's status and progress, so that it reflects where I really am.
>
> Acceptance criteria:
> 1. Given a goal has no milestones, when I move the progress slider, then progress is saved in 5% steps; status becomes In progress if it was Planned and progress is above 0%.
> 2. Given a goal's progress reaches 100%, when it is saved, then I am asked whether to mark it Done.
> 3. Given I mark a goal Done, when it is saved, then the completion date is recorded; the goal moves to the Done tab.
> 4. Given I mark a goal Abandoned, when it is saved, then it moves to the Abandoned tab; I can set it back to Planned or In progress later.
>
> GO-05: Edit a goal
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to edit a goal's details, so that I can adjust it as plans change.
>
> Acceptance criteria:
> 1. Given I am on a goal's detail screen, when I tap Edit, change fields and tap "Save changes", then the changes are stored and Updated at is set to now.
> 2. Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing.
>
> GO-06: Delete a goal
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to delete a goal, so that goals I no longer care about do not clutter the list.
>
> Acceptance criteria:
> 1. Given I am on a goal's detail screen, when I tap Delete and confirm, then the goal and its milestones move to Recently Deleted; an Undo option shows for 5 seconds.
>
> - here is the claude desgin : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed
> Note: don't forget in the implementaion phase, when you launch a subagent, launch it as qwen model, and follow the rule in the orchestrator skill you have about qwen

**Restatement:** The owner keeps goals on the device: title, why it matters, optional area (free text), optional target date, milestones and tags. Goals are browsed in tabs In progress / Planned / Done / Abandoned (with counts, search, filter, sort and a favorite star); each row shows a progress bar with % and days left or Overdue. Progress is set with a 5% slider or from ticked milestones (nearest whole %); at 100% the owner is asked whether to mark Done. Editing asks Discard / Keep editing; delete has a 5-second Undo. Home gets a Goals row and a "Goals in progress" (top 3) section. Behaviour follows the stories; look and copy follow the design (U6).

**Out of scope:** Recently Deleted screen; 30-day delete wording (D19); backend/sync (U5, U8)

## 3. Status

**Current status:** `Completed` <!-- Initiated | In Progress | Blocked | Failed | Completed -->

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-09 14:30 | — → Initiated | Work item created (Phase 00 Ledger; no unfinished item in `summary.md`, all of WI-0001..WI-0004 Completed) | context-registrar |
| 2026-12-09 14:45 | Initiated → In Progress | Phase 01 Intake started; `requirements-analyst` draft done, awaiting `intake-auditor` review | context-registrar |
| 2026-12-09 15:00 | In Progress (no change) | Phase 01 Intake DONE (intake-auditor PASS); Phase 02 Specify started | context-registrar |
| 2026-12-09 15:03 | In Progress (no change) | Phase 02 Specify DONE (spec-reviewer PASS, user approved U11); Phase 03 Plan started | context-registrar |
| 2026-12-09 | In Progress (no change) | Phase 03 Plan DONE (plan-reviewer PASS, user approved U14); Phase 04 Tasks started | context-registrar |
| 2026-12-09 | In Progress (no change) | Phase 04 Tasks DONE (coverage-reviewer PASS); Phase 05 Implement started (Slice A) | context-registrar |
| 2026-12-10 | In Progress (no change) | Phase 05 Slice A T001–T109 DONE (gate green; code review moved to the end per U15); Slice B started at T111 | context-registrar |
| 2026-12-10 | In Progress (no change) | Phase 05 Slice B DONE (code review PASS); Phase 06 Verify DONE (verification approved, U16); Phase 07 Handoff started | context-registrar |
| 2026-12-10 | In Progress → Completed | Phase 07 Handoff DONE: DoD met with evidence (device-only items accepted as pending device QA), registries final, commit per U18 | context-registrar |

> `Blocked` = waiting on the user or an external input (name it under §7). `Failed` = stopped and will not continue as is (say why and what would be needed). `Completed` = the workflow's DoD (or the task's done criteria) is met with evidence.

## 4. Progress

**Resume point:** — (work item completed 2026-12-10; next: pending device QA in `specs/004-goals/verification.md`)

| # | Phase / step | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | `context-registrar` | DONE | — | 2026-12-09 14:30 | 2026-12-09 14:30 | `specs/work_ledger/work_items/WI-0005-goals.md`, `specs/work_ledger/summary.md`; pre-run commit `80e450f` (U1) |
| 01 | Intake | `requirements-analyst` / `intake-auditor` | DONE | intake-auditor (gemini-4-neon-low): PASS, 0 CRITICAL/HIGH, 2 LOW (fixed by registrar) | 2026-12-09 | 2026-12-09 | Author `requirements-analyst` done: Intake summary + gap table in §8, A2–A7, U5–U8, Q-GO-1; review fixes: L1 I5 bullet added to §8, L2 §2 Restatement and Out of scope filled |
| 02 | Specify | `spec-author` / `spec-reviewer` | DONE | spec-reviewer (Antigravity `gemini-4-hydrogen-high`, `agy` plan mode, read-only): PASS, 0 CRITICAL/HIGH, 1 MEDIUM (detail loading / read-error / item-gone scenarios missing → fixed as GO-03.E9/E10), 1 LOW (GO-01.E2 "(Planned)" wording → fixed); user approved (U11) | 2026-12-09 | 2026-12-09 | `specs/004-goals/spec.md`, `specs/004-goals/checklists/requirements.md`; D1–D20; U9, U10, U11; review `specs/004-goals/reviews/spec_review_r1.md` |
| 03 | Plan | `feature-architect` / `plan-reviewer` | DONE | plan-reviewer (Antigravity `gemini-4-hydrogen-high`): PASS, 0 CRITICAL/HIGH, 3 LOW (AddGoalButton placement; detail cubit counters kept across reload; Home retry incl. in-progress cubit), folded in by the architect; user approved (U14) | 2026-12-09 | 2026-12-09 | Author `feature-architect`: `specs/004-goals/{plan,research,data-model,quickstart}.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md`; A9–A20; U12–U14; review `specs/004-goals/reviews/plan_review_r1.md`; registry: `feature_context.md`, catalog FEAT-004 |
| 04 | Tasks | `task-planner` / `coverage-reviewer` | DONE | coverage-reviewer (Antigravity `gemini-4-neon-low`): PASS, 0 CRITICAL/HIGH, 1 MEDIUM (T135 asserted HOME-GP.5 before the Home in-progress section exists → moved after T147), 1 LOW (T144/T145 needs T143) — both fixed by the task-planner | 2026-12-09 | 2026-12-09 | Author `task-planner`: `specs/004-goals/tasks.md`, 165 tasks T001–T165 (Slice A T001–T110, code review T110; Slice B T111–T165, code review T163); TP1–TP6; review `specs/004-goals/reviews/coverage_review_r1.md`; coverage matrix in §8 |
| 05 | Implement | `flutter-expert` (+ `local-worker` / `qwen3.5:9b`) / `code-reviewer` (Antigravity `gemini-4-hydrogen-high`) | DONE | code-reviewer (Antigravity `gemini-4-hydrogen-high`, whole diff, T110 + T163 merged, U15): PASS | 2026-12-09 | 2026-12-10 | Slices 05a and 05b DONE; review `specs/004-goals/reviews/code_review_r1.md` |
| 05a | Implement — Slice A (T001–T109; code review T110 merged into T163, U15) | `flutter-expert` (+ `local-worker` / `qwen3.5:9b`) | DONE | — (review deferred to the single end-of-phase review, U15) | 2026-12-09 | 2026-12-10 | T001–T109 done in 3 `flutter-expert` runs, `qwen3.5:9b` drafting via `local-worker`; run 3 was interrupted by the Claude 5-hour usage limit and resumed. Gate: `dart format` 0 changed / 449 files, `flutter analyze` 0 issues, full suite 855 passed / 0 failed. Deviations IM1–IM17 (§6.1) |
| 05b | Implement — Slice B (T111–T165; code review T163 = whole diff incl. T110, U15) | `flutter-expert` (+ `local-worker` / `qwen3.5:9b`) / `code-reviewer` (Antigravity `gemini-4-hydrogen-high`) | DONE | code-reviewer (Antigravity `gemini-4-hydrogen-high`): PASS, 0 CRITICAL/HIGH, 1 MEDIUM fixed (mounted/isClosed guards after awaited dialogs), LOW 2–3 fixed (favorite revert scope; form slider Wrap + matrix cell), LOW 4 accepted (no goal↔certificate Undo test; no multi-milestone reorder-after-update repository test) | 2026-12-10 | 2026-12-10 | T111–T163 done in 2 `flutter-expert` runs + fix pass; deviations IM18–IM25 (§6.1); review `specs/004-goals/reviews/code_review_r1.md` |
| 06 | Verify | `qa-verifier` (`final-auditor` skipped, U15) | DONE | qa-verifier: approved by user (U16) after 3 MEDIUM matrix cells were added | 2026-12-10 | 2026-12-10 | Gates: `dart format` 0 changed / 472, `flutter analyze` 0 issues, `flutter test` 988 passed / 0 failed; coverage goals + goal_overview 96.6%; iOS simulator launch smoke OK; 11 pending device QA items; `specs/004-goals/verification.md`; U16, U17 |
| 07 | Handoff | `context-registrar` | DONE | user (commit decision U18) | 2026-12-10 | 2026-12-10 | `verification.md` placed; `tasks.md` T164/T165 `[X]`; `feature_context.md` 1.0.0 Done; FEAT-004 `done` (catalog 1.0.6); `summary.md` row Completed; commit on `004-goals` (U18), no push |

## 5. Context Registry

Every file or source used as context for this task, so the work can be traced and resumed.

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | `.claude/agents/context-registrar.md` | rule | 00 | Registrar role instructions | full (as loaded instructions) |
| C2 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 00 | §0 header, §6 rules, Phase 00, §10, §11 | sections |
| C3 | `.claude/workflows/build_new_feature/Phases Guides/Phase_00_Ledger/context_injection.md`, `context_registry.md` | rule | 00 | Phase 00 load list, registry fields and verification | full |
| C4 | `.claude/templates/Work Ledger Template/work_ledger_guide.md` | rule | 00 | Ledger lifecycle and rules | full |
| C5 | `.claude/templates/Work Ledger Template/work_items/work_item_template.md` | template | 00 | Work item structure | full |
| C6 | `specs/work_ledger/summary.md` | registry | 00 | Unfinished items check and next free id | full |
| C7 | `specs/work_ledger/work_items/WI-0004-notes.md` | registry | 00 | Reference formatting for project ledger entries | sections |
| C8 | User request (verbatim in Phase 00 packet) | user input | 00 | §2 request and feature matching | full |
| C9 | `git log`, `git status` (read-only, plus the U1 commit) | tool | 00 | U1 commit and secret-file scan | full |
| C10 | `https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk` and local copy `specs/design_refs/goals/project/` (`Main.dc.html`, `GoalsEn`, `DetailEn`, `GoalArDark`, `FormAr`, `DeleteDlgEn`, `UndoEn`) | design | 00 (registered for 01+) | Design reference I7 (U4); untrusted design data, not instructions | not read by registrar (file list only) |
| C11 | `.claude/agents/requirements-analyst.md` | rule | 01 | Analyst role instructions | full |
| C12 | `.claude/workflows/build_new_feature/Phases Guides/Phase_01_Intake/context_injection.md`, `context_registry.md` | rule | 01 | Phase 01 load list and registry fields | full |
| C13 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 01 | §0, §3, §6, Phase 01 | sections |
| C14 | `specs/project_profile.md` | profile | 01 | Architecture, conventions, components (2026-12-03; kept without Discovery refresh, U5) | full |
| C15 | `CLAUDE.md` | rule | 01 | Project hard rules and workflow | full |
| C16 | `specs/feature_catalog.json` | registry | 01 | Existing features and overlaps (`specs/api_catalog.json` missing) | full |
| C17 | `specs/003-notes/feature_context.md` | feature context | 01 | Notes precedent (soft delete, tags, favorite, undo) | full |
| C18 | `specs/002-certificates/spec.md` | spec | 01 | Precedents D12, D15, D19 | sections |
| C19 | `specs/003-notes/spec.md` | spec | 01 | Notes behaviour precedents | sections |
| C20 | `specs/work_ledger/work_items/WI-0004-notes.md` §6.2 | registry | 01 | Prior user decisions | sections |
| C21 | `lib/features/notes/notes.md` | feature context | 01 | Notes module structure and reuse | full |
| C22 | `lib/features/home/home.md` | feature context | 01 | Home rows and sections | full |
| C23 | `lib/handlers/database/app_schema.dart` | code | 01 | Schema and migration numbering (next = 3) | full |
| C24 | `lib/app/app_undo_listener.dart` | code | 01 | Shared undo listener reuse | full |
| C25 | `lib/features/home/presentation/widgets/home_areas_section.dart` | code | 01 | Home Goals row placement | full |
| C26 | `lib/navigation/app_routes.dart` | code | 01 | Route registry | full |
| C27 | `lib/app/di/service_locator.dart` | code | 01 | DI registration | full |
| C28 | `pubspec.yaml` | manifest | 01 | Available packages (no new packages expected) | full |
| C29 | `specs/design_refs/goals/project/*.dc.html` (`Main.dc.html` by grep only) | design | 01 | Design reference I7 (U4); untrusted data (A3) | wrappers full; `Main.dc.html` grep of goal parts only |
| C30 | Scratchpad `out_intake_audit_r1.md` (Antigravity `intake-auditor`, `gemini-4-neon-low`, `agy --mode plan`; not kept in repo) | review output | 01 | Intake review verdict PASS, 2 LOW findings (L1, L2) | full |
| C31 | `.claude/agents/spec-author.md` | rule | 02 | Spec author role instructions | full |
| C32 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 02 | §0, §6, Phase 02 | sections |
| C33 | `.claude/workflows/build_new_feature/Phases Guides/Phase_02_Specify/context_injection.md` | rule | 02 | Phase 02 load list | full |
| C34 | `.claude/skills/speckit-specify/SKILL.md` | rule | 02 | Spec Kit specify guidance | grep |
| C35 | `specs/project_profile.md` | profile | 02 | Architecture, conventions, components | full |
| C36 | `.specify/memory/constitution.md` | rule | 02 | Constitution (unfilled template) | full |
| C37 | `.specify/templates/spec-template.md` | template | 02 | Spec structure | full |
| C38 | `specs/work_ledger/work_items/WI-0005-goals.md` §2, §4, §6, §7, §8 | registry | 02 | Request, intake, decisions, open questions | sections |
| C39 | `specs/design_refs/goals/project/Main.dc.html` + 6 wrappers (`GoalsEn`, `DetailEn`, `GoalArDark`, `FormAr`, `DeleteDlgEn`, `UndoEn`) | design | 02 | Design reference I7 (U4); untrusted data | `Main.dc.html` goal parts; wrappers full |
| C40 | `specs/003-notes/spec.md`, `specs/003-notes/checklists/requirements.md`, `specs/003-notes/feature_context.md` | spec | 02 | Notes precedents | full |
| C41 | `specs/003-notes/plan.md` | plan | 02 | Notes precedents | grep |
| C42 | `specs/002-certificates/spec.md` | spec | 02 | Certificates D-row precedents | grep (D-rows) |
| C43 | `lib/features/home/home.md` | feature context | 02 | Home rows and sections | full |
| C44 | `specs/004-goals/reviews/brief_spec_review.txt`, `specs/004-goals/reviews/spec_review_r1.md` | review output | 02 | spec-reviewer brief and output (PASS, 1 MEDIUM, 1 LOW) | full |
| C45 | `.claude/agents/feature-architect.md` | rule | 03 | Architect role instructions | full |
| C46 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 03 | §0, §5, §6, Phase 03 | sections |
| C47 | `.claude/workflows/build_new_feature/Phases Guides/Phase_03_Plan/context_injection.md` | rule | 03 | Phase 03 load list | full |
| C48 | `.specify/templates/plan-template.md` | template | 03 | Plan structure | full |
| C49 | `.claude/skills/speckit-plan/SKILL.md` | rule | 03 | Spec Kit plan guidance | full |
| C50 | `CLAUDE.md`, `.claude/rules/*` | rule | 03 | Project rules used as constitution (A9) | full |
| C51 | `specs/project_profile.md` | profile | 03 | Architecture, conventions, components | full |
| C52 | `specs/004-goals/spec.md` | spec | 03 | Approved spec (U11) | full |
| C53 | `specs/003-notes/{plan,research,data-model,quickstart,feature_context}.md` + `contracts/` | plan | 03 | Notes precedents | full |
| C54 | `lib/features/notes/**`; certificates form bloc/page, `today_builder`, `labelled_section`, `certificate_date_input`, `certificate_status` | code | 03 | Patterns to copy and widgets to move (R5-2..R5-5) | full |
| C55 | `lib/features/home/**` | code | 03 | Home rows, areas section, cubits | full |
| C56 | `lib/app/{app,app_undo_listener}.dart`, `lib/app/widgets/{app_gate,undo_message}.dart`, `lib/app/di/service_locator.dart` | code | 03 | Undo listener, gate, DI (R5-8) | full |
| C57 | `lib/navigation/*` | code | 03 | Routes and router | full |
| C58 | `lib/core/{result,clock}.dart`, `lib/handlers/database/app_schema.dart` | code | 03 | Failure style, clock, migrations (R5-1) | full |
| C59 | `lib/shared/{note_count,local_data}/`, shared widgets | code | 03 | Shared module pattern, reset, reusable widgets | full |
| C60 | Style / theme / icon files | code | 03 | Design tokens and icons | full |
| C61 | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | code | 03 | Existing keys to reuse | full |
| C62 | `pubspec.yaml`, `pubspec.lock` | manifest | 03 | Available packages and versions | full |
| C63 | `go_router` 18.1.5 package source | code | 03 | Page key and push/Back behaviour (A15) | sections |
| C64 | `test/support/*`, `test/handlers/database/app_database_test.dart` | code | 03 | Test helpers and migration tests (R5-10) | full |
| C65 | `specs/design_refs/goals/project/Main.dc.html` | design | 03 | Design reference; untrusted data | grep |
| C66 | `specs/004-goals/reviews/brief_plan_review.txt`, `specs/004-goals/reviews/plan_review_r1.md` | review output | 03 | plan-reviewer brief and output (PASS, 3 LOW) | full |
| C67 | `.claude/agents/task-planner.md` | rule | 04 | Task planner role instructions | full |
| C68 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 04 | §0–§6, Phase 04 | sections |
| C69 | `.claude/workflows/build_new_feature/Phases Guides/Phase_04_Tasks/context_injection.md` | rule | 04 | Phase 04 load list | full |
| C70 | `specs/004-goals/{spec,plan,research,data-model,quickstart}.md` | spec / plan | 04 | Approved spec and plan to break into tasks | full |
| C71 | `specs/004-goals/contracts/{interfaces,ui-and-l10n,file-plan}.md` | plan | 04 | Contracts and file list for task paths | full |
| C72 | `specs/project_profile.md` | profile | 04 | Architecture, conventions, components | full |
| C73 | `.specify/templates/tasks-template.md` | template | 04 | Tasks structure | first 80 lines |
| C74 | `specs/003-notes/tasks.md` | tasks | 04 | Notes tasks precedent | full |
| C75 | Pattern and test paths named in tasks | code | 04 | Existence checks on paths referenced by tasks | existence checks |
| C76 | `specs/004-goals/reviews/brief_coverage_review.txt`, `specs/004-goals/reviews/coverage_review_r1.md` | review output | 04 | coverage-reviewer brief and output (PASS, 1 MEDIUM, 1 LOW) | full |
| C77 | `.claude/workflows/build_new_feature/Phases Guides/Phase_05_Implement/context_injection.md` | rule | 05 | Phase 05 load list | full |
| C78 | `.claude/agents/flutter-expert.md` | rule | 05 | Implementer role instructions | full |
| C79 | `local-worker` `SKILL.md` | rule | 05 | qwen drafting procedure | full |
| C80 | `.claude/skills/agentic-orchestration/SKILL.md` "Local Model (qwen)" | rule | 05 | qwen brief and acceptance check | sections |
| C81 | `specs/004-goals/{tasks,plan}.md`, `contracts/` | tasks / plan | 05 | Tasks to implement, contracts and file plan | full |
| C82 | Sibling pattern files (Notes, Certificates, Home, shared modules) named in tasks | code | 05 | Patterns to mirror | per task |
| C83 | `specs/004-goals/reviews/brief_code_review.txt`, `specs/004-goals/reviews/code_review_r1.md` | review output | 05b | code-reviewer brief and output (PASS, 1 MEDIUM, 3 LOW) | full |
| C84 | `.claude/workflows/build_new_feature/Phases Guides/Phase_06_Verify/` guides, `specs/004-goals/{spec,quickstart,tasks}.md`, `specs/project_profile.md` | rule / spec | 06 | qa-verifier load list, IDs to map, device checks | full |
| C85 | `specs/004-goals/reviews/qa_report_final.md` | review output | 06, 07 | qa-verifier report (source of `verification.md`) | full |
| C86 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` §5, Phase 07; `Phases Guides/Phase_07_Handoff/context_injection.md`, `context_registry.md`; `.claude/templates/Work Ledger Template/work_ledger_guide.md` | rule | 07 | DoD check, handoff registry fields, ledger rules | sections / full |
| C87 | `specs/004-goals/feature_context.md`, `specs/feature_catalog.json`, `specs/work_ledger/summary.md`, `specs/004-goals/tasks.md` | registry | 07 | Final registry updates | full |
| C88 | `git log`, `git status`, `git diff --cached` (read-only, plus the U18 commit) | tool | 07 | Commit style, staging check, secret-file scan | full |

**Produced artifacts** (files this task created or changed):

| Path | Created / changed | Phase / step |
|---|---|---|
| Commit `80e450f` on `003-notes` (prior uncommitted Notes / shared undo listener / `.claude/` / iOS work; `specs/design_refs/` left untracked) | created | 00 (U1) |
| `specs/work_ledger/work_items/WI-0005-goals.md` | created | 00 |
| `specs/work_ledger/summary.md` | changed | 00 |
| Branch `004-goals` (from `003-notes` at `80e450f`; nothing committed) | created | 02 |
| `specs/004-goals/spec.md` | created | 02 |
| `specs/004-goals/checklists/requirements.md` | created | 02 |
| `specs/004-goals/reviews/` (`review.sh` runner, reviewer briefs, outputs) | created | 02 |
| `specs/004-goals/plan.md` | created | 03 |
| `specs/004-goals/research.md` | created | 03 |
| `specs/004-goals/data-model.md` | created | 03 |
| `specs/004-goals/quickstart.md` | created | 03 |
| `specs/004-goals/contracts/interfaces.md`, `ui-and-l10n.md`, `file-plan.md` | created | 03 |
| `specs/004-goals/reviews/brief_plan_review.txt`, `plan_review_r1.md` | created | 03 |
| `specs/004-goals/feature_context.md` | created | 03 |
| `specs/feature_catalog.json` (FEAT-004 added, `in_progress`; version 1.0.5) | changed | 03 |
| `specs/004-goals/tasks.md` | created | 04 |
| `specs/004-goals/reviews/brief_coverage_review.txt`, `coverage_review_r1.md` | created | 04 |
| `specs/004-goals/feature_context.md` (coverage link; 0.1.1) | changed | 04 |
| `lib/features/goals/**` | created | 05a |
| `lib/shared/goal_overview/**` | created | 05a |
| `lib/core/calendar_date.dart` | created | 05a |
| `lib/features/home/presentation/bloc/home_goals_cubit.dart`, `home_goals_state.dart`, `lib/features/home/presentation/widgets/home_goals_row.dart` (+ Home changes) | created / changed | 05a |
| `lib/shared/widgets/{today_builder,labelled_section,app_date_input}.dart` (moved from certificates, R5-2..R5-4) | moved | 05a |
| `lib/handlers/database/app_schema.dart` (migration 3) | changed | 05a |
| `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` (Goals keys; generated l10n regenerated) | changed | 05a |
| Tests (new and updated; 855 total) | created / changed | 05a |
| `specs/004-goals/reviews/qwen_briefs/`, `specs/004-goals/reviews/qwen_usage.log` | created | 05a |
| `specs/004-goals/feature_context.md` (Slice A implemented; 0.2.0) | changed | 05a |
| `lib/features/goals/**`, `lib/shared/goal_overview/**`, Home, l10n and tests (Slice B: US4/US3 chips, US5, US8, US9, polish; 988 tests total) | created / changed | 05b |
| `specs/004-goals/reviews/brief_code_review.txt`, `specs/004-goals/reviews/code_review_r1.md` | created | 05b |
| `test/app/ui_matrix_test.dart` (Goals cases incl. "goal badges, mixed text and save failures fit", U16) | changed | 05b, 06 |
| `specs/004-goals/reviews/qa_report_final.md` | created | 06 |
| `specs/004-goals/reviews/qwen_usage.log` (whole-run totals) | changed | 05a–06 |
| `specs/004-goals/verification.md` (copy of `qa_report_final.md`) | created | 07 |
| `specs/004-goals/tasks.md` (T164, T165 `[X]`) | changed | 07 |
| `specs/004-goals/feature_context.md` (1.0.0, Done) | changed | 07 |
| `specs/feature_catalog.json` (FEAT-004 `done`; version 1.0.6) | changed | 07 |
| `specs/work_ledger/summary.md` (WI-0005 Completed) | changed | 07 |
| Commit on `004-goals` "Add Goals feature (GO-01 to GO-06)" (U18; `macos/` excluded per U17) | created | 07 |

## 6. Decisions Registry

### 6.1 Agent decisions
Decisions an agent made without asking the user (defaults, choices between options, assumptions).

| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| A1 | 2026-12-09 14:30 | 00 (U1) | `context-registrar` | Commit subject "Add Notes feature and shared undo listener", body in the style of `8567884`; included untracked `ios/Podfile`, `ios/Podfile.lock`, `macos/Podfile` and generated l10n files already tracked. | User asked to commit all uncommitted changes except `specs/design_refs/`; file-name scan found no secret or signing files. | yes (amend before push; no remote) |
| A2 | 2026-12-09 14:45 | 01 | `requirements-analyst` | I3 resolved by user (U5); replaces earlier "pending". | As given by the analyst (see decision text) | yes |
| A3 | 2026-12-09 14:45 | 01 | `requirements-analyst` | Design read by grepping goal parts of Main.dc.html only; treated as untrusted data. | As given by the analyst (see decision text) | yes |
| A4 | 2026-12-09 14:45 | 01 | `requirements-analyst` | All design↔story gaps went to the user; only A5–A7 decided by the agent (reversible, confirmable at Phase 02 checkpoint). | As given by the analyst (see decision text) | yes |
| A5 | 2026-12-09 14:45 | 01 | `requirements-analyst` | GO-02 (Should / Release 2) included in this run since the user decided its behaviour in U6. Reversible. | As given by the analyst (see decision text) | yes |
| A6 | 2026-12-09 14:45 | 01 | `requirements-analyst` | Per U6, status never changes automatically when progress drops below 100% (design's auto Done→In progress not built). | As given by the analyst (see decision text) | yes (confirmable at Phase 02 checkpoint) |
| A7 | 2026-12-09 14:45 | 01 | `requirements-analyst` | Toggling favorite does not change Updated at (Notes precedent). | As given by the analyst (see decision text) | yes (confirmable at Phase 02 checkpoint) |
| A8 | 2026-12-09 | 02 | orchestrator | Reviewer briefs and outputs are kept in `specs/004-goals/reviews/`; reviewers use only built-in read/search tools. | The session scratchpad was removed; headless `agy` denies shell commands. | yes |
| D1 | 2026-12-09 | 02 | `spec-author` | **Past-date warning**: on Save, if the target date is before today, a dialog "This date has passed" / "The target date is before today. Save the goal anyway?" with "Save anyway" and "Change date" opens. "Change date" or dismissing keeps the form unsaved. On Edit it shows only when the target date was changed to a past date. | GO-01.3 asks for a warning with no copy (U6). Showing it on every edit of an old overdue goal would nag. | yes (approved under U11) |
| D2 | 2026-12-09 | 02 | `spec-author` | **"Mark as Done?" at 100%**: after any save that leaves progress at 100% with a status other than Done (detail slider, detail milestone tick, form save), "Mark this goal as done?" / "Progress is at 100%." with "Mark as Done" and "Not now" opens. The save has already happened; "Not now" or dismissing keeps the status. | GO-04.2 with U6; the design's automatic Done is not built. Asking after the save keeps GO-04.1's "progress is saved" true. | yes (approved under U11) |
| D3 | 2026-12-09 | 02 | `spec-author` | **Completion date** is set when the status becomes Done (Edit chip or D2) and cleared when it leaves Done. | GO-04.3 says when it is recorded, not what happens on undoing Done. | yes (approved under U11) |
| D4 | 2026-12-09 | 02 | `spec-author` | **Planned → In progress** applies when progress rises above 0% from the slider or a milestone tick (design); a status chip picked afterwards in the same Edit form wins. | GO-04.1 names the slider only; the design applies the same rule to milestones. | yes (approved under U11) |
| D5 | 2026-12-09 | 02 | `spec-author` | **Milestone rounding**: halves round up (12.5% → 13%). Milestones with an empty title are not counted and are dropped on save (design). Removing all milestones keeps the last progress value. | U6 says "nearest whole %" without a tie rule. | yes (approved under U11) |
| D6 | 2026-12-09 | 02 | `spec-author` | **Done chip and progress**: without milestones, choosing Done sets progress to 100% (design); with milestones, progress stays the milestone share. | The design forces 100% then recomputes from milestones and flips back; A6 forbids the flip. | yes (approved under U11) |
| D7 | 2026-12-09 | 02 | `spec-author` | **Slider**: the detail slider saves when the finger is lifted, not at every step; it is disabled for Done and Abandoned goals (design), so status is changed in Edit. | U7 says "saves immediately"; one save per gesture avoids many saves. | yes (approved under U11) |
| D8 | 2026-12-09 | 02 | `spec-author` | **Milestone order** is changed only in the form (drag, Move up, Move down) and saved with the form; the detail screen has no reorder. | GO-02.3 does not say where; the design's reorder controls are only in the form. | yes (approved under U11) |
| D9 | 2026-12-09 | 02 | `spec-author` | **Selected tab**: Goals opens on In progress (GO-03.1). Returning from a goal's detail or form keeps the tab. After saving a new goal the list shows that goal's status tab. | Otherwise a new Planned goal would be invisible under In progress. | yes (approved under U11) |
| D10 | 2026-12-09 | 02 | `spec-author` | **Empty-tab vs no-match**: a tab with no goals shows the tab-empty state even when search or filters are active; "No matches" shows only when the tab has goals. "Clear all" in "No matches" also clears the search text. | The design shows nothing when an empty tab has filters, and its "Clear all" leaves the search text, so the button could do nothing. | yes (approved under U11) |
| D11 | 2026-12-09 | 02 | `spec-author` | **Sort ties**: "Recently updated" ties go to the most recently created; "Target date" ties go to the most recently updated. | Stable, predictable order (`003` D1 precedent). | yes (approved under U11) |
| D12 | 2026-12-09 | 02 | `spec-author` | **List state lifetime**: search, filters, sort and tab are kept while moving inside Goals and reset when Goals is opened from Home (design). | Design's open-from-Home resets them. | yes (approved under U11) |
| D13 | 2026-12-09 | 02 | `spec-author` | **Home "Goals in progress"** sits below the area rows (Certificates, Notes, Goals), uses the list row anatomy including the progress bar and star, and is hidden with no In progress goals. | The design places it under the not-built Favorites section. | yes (approved under U11) |
| D14 | 2026-12-09 | 02 | `spec-author` | **Home empty state** shows only when certificates, notes and goals are all 0. | Extends `003` D14 to a third area. | yes (approved under U11) |
| D15 | 2026-12-09 | 02 | `spec-author` | **Delete and Undo**: after deleting, the Goals list shows; Undo restores the goal unchanged and opens its detail screen (design, as Certificates); a new delete replaces the Undo; the 5 seconds run across screens and while locked; failed Undo is offered again; Reset during the 5 seconds erases everything and removes the Undo. | Design flow plus `002`/`003` safety rules. Notes stays on the current screen after Undo; Goals follows the design. | yes (approved under U11) |
| D16 | 2026-12-09 | 02 | `spec-author` | **No drafts**: form entries survive background and App lock but not closing the app. | Not asked in GO-01/GO-05; Notes drafts came from a Notes story. | yes (approved under U11) |
| D17 | 2026-12-09 | 02 | `spec-author` | **Repeated taps** on Save, Save changes, Delete, Undo, Mark as Done and Save anyway are ignored while running. | `002` D29 precedent. | yes (approved under U11) |
| D18 | 2026-12-09 | 02 | `spec-author` | **Ask placement**: when an Edit save triggers both the past-date warning and the 100% question, the warning comes first (before saving) and the question after saving. | Two dialogs can meet on one save. | yes (approved under U11) |
| D19 | 2026-12-09 | 02 | `spec-author` | **Updated at** changes on create, on "Save changes" with real changes, on detail slider and milestone changes, and on "Mark as Done"; it does not change on favorite (A7), on an unchanged save, or on Undo. | GO-05.1 covers Edit only. | yes (approved under U11) |
| D20 | 2026-12-09 | 02 | `spec-author` | **Day counting** uses the device's local calendar date: target today = "Due today", tomorrow = "1 day left". | The design counts whole days; needed for testable badges. | yes (approved under U11) |
| A9 | 2026-12-09 | 03 | `feature-architect` | Constitution Check PASS: project rules (`CLAUDE.md`, `.claude/rules/*`, profile, workflow §6) used as the constitution, 24 principles. | `.specify/memory/constitution.md` is an unfilled template (as in `003-notes`). | yes |
| A10 | 2026-12-09 | 03 | `feature-architect` | Plan exceptions E1–E4: shared module `lib/shared/goal_overview/` holds goal row widgets; two Home cubits; empty / tab-empty / no-match derived from Loaded; post-create tab via URL `/goals?status=&goal=` plus a listener widget. | See `plan.md` *Complexity Tracking* for rejected alternatives. | yes |
| A11 | 2026-12-09 | 03 | `feature-architect` | Cubits for list, detail, deletion and Home; Bloc for the form. | Project Cubit vs Bloc rule; same split as siblings. | yes |
| A12 | 2026-12-09 | 03 | `feature-architect` | Domain rules are pure Dart; the datasource applies `GoalCompletion.dateFor` inside the update transaction. | Testable rules; completion date consistent with stored status. | yes |
| A13 | 2026-12-09 | 03 | `feature-architect` | Done question asked after the save (detail `doneQuestionCount`; form `GoalFormDoneQuestionState` before Saved); past-date warning before the save (`D18`). | Keeps `D2` and `D1` order. | yes |
| A14 | 2026-12-09 | 03 | `feature-architect` | Detail slider saves on `onChangeEnd` and reverts on failure. | `D7`: one save per gesture. | yes |
| A15 | 2026-12-09 | 03 | `feature-architect` | A goal opened from Home uses `context.push`, so Back returns to Home. | Verified in `go_router` 18.1.5 source. | yes |
| A16 | 2026-12-09 | 03 | `feature-architect` | Search, filter and sort run in memory. | Tens to hundreds of goals (research R-8). | yes |
| A17 | 2026-12-09 | 03 | `feature-architect` | `GoalDeletionCubit` guards against a double delete; `NoteDeletionCubit` unchanged. | `D17`; no change to Notes. | yes |
| A18 | 2026-12-09 | 03 | `feature-architect` | No clear button in the search field. | R1: not in stories or design. | yes |
| A19 | 2026-12-09 | 03 | `feature-architect` | Spec Kit `setup-plan.sh` not run. | Plan written directly from the template. | yes |
| A20 | 2026-12-09 | 03 | `feature-architect` | Project profile drift: the plan follows the code. | Code beats docs (awareness rule). | yes |
| TP1 | 2026-12-09 | 04 | `task-planner` | US6 milestone widgets are built inside the US1 form and US3 detail phases, tagged [US6], with a US6 checkpoint. | As given by the task-planner | yes |
| TP2 | 2026-12-09 | 04 | `task-planner` | US10 star is built with the shared row and detail actions, with a US10 checkpoint. | As given by the task-planner | yes |
| TP3 | 2026-12-09 | 04 | `task-planner` | US3 status chips are in the Slice B Edit phase. | As given by the task-planner | yes |
| TP4 | 2026-12-09 | 04 | `task-planner` | The form bloc gets UpdateGoal in T115, not T065 (build order only; end state matches `contracts/interfaces.md`). | As given by the task-planner | yes |
| TP5 | 2026-12-09 | 04 | `task-planner` | The three widget moves are the only multi-file implementation tasks. | As given by the task-planner | yes |
| TP6 | 2026-12-09 | 04 | `task-planner` | T160 changes `README.md` only if it lists features / structure. | As given by the task-planner | yes |
| IM1 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalDraft.withTargetDate(DateTime?)` added. | `copyWith` cannot clear a nullable date. | yes |
| IM2 | 2026-12-09..10 | 05a | `flutter-expert` | A new goal saved as Done gets `completed_at = now`. | The schema ties done to a completion date; `data-model.md` said null. | yes |
| IM3 | 2026-12-09..10 | 05a | `flutter-expert` | `showConfirm` uses `Navigator.of(context).pop`. | Works without a router. | yes |
| IM4 | 2026-12-09..10 | 05a | `flutter-expert` | `_registerGoalData(GetIt, {GoalRepository? goals})`. | Matches the Notes signature. | yes |
| IM5 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalRowModel.statusOf` made a public helper. | As given by the implementer | yes |
| IM6 | 2026-12-09..10 | 05a | `flutter-expert` | `FakeLocalData` takes `FakeGoalRepository` as its 4th argument. | As given by the implementer | yes |
| IM7 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalFormBloc` gets `getGoal` and `updateGoal` in T115. | Unused fields would break analyze. | yes |
| IM8 | 2026-12-09..10 | 05a | `flutter-expert` | Milestone reorder uses Flutter's `onReorderItem`. | `onReorder` is deprecated. | yes |
| IM9 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalStatusTabs` is stateless (selected / counts / onSelected); `GoalsListView` receives `today` inside `TodayBuilder`. | As given by the implementer | yes |
| IM10 | 2026-12-09..10 | 05a | `flutter-expert` | Empty tab uses the inbox icon. | As given by the implementer | yes |
| IM11 | 2026-12-09..10 | 05a | `flutter-expert` | The milestone row stacks below the width of two touch targets (a named constant, not a design token). | As given by the implementer | yes |
| IM12 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalFormPage` owns the past-date listener. | As given by the implementer | yes |
| IM13 | 2026-12-09..10 | 05a | `flutter-expert` | Row meta follows the area text direction; tags shown without '#'. | As given by the implementer | yes |
| IM14 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalDetailView` takes callbacks, like `NoteDetailView`. | As given by the implementer | yes |
| IM15 | 2026-12-09..10 | 05a | `flutter-expert` | `GoalProgressSection` shows the dragged value only while a finger is down. | Fixes a real bug where the thumb stayed after a failed save. | yes |
| IM16 | 2026-12-09..10 | 05a | `flutter-expert` | Slider wrapped in `Semantics(label: fieldProgress)`. | As the design does. | yes |
| IM17 | 2026-12-09..10 | 05 (Slice B) | `flutter-expert` | Done outcome line restyled to the design's success colour + check icon. | Per U6 (look follows the design). | yes |
| IM18 | 2026-12-10 | 05b | `flutter-expert` | `GoalDeletionCubit` stays Restored until the next delete/clear, like its siblings (T127 said Idle). | Consistency with the Notes/Certificates deletion cubits. | yes |
| IM19 | 2026-12-10 | 05b | `flutter-expert` | Delete returns false when the offer was withdrawn. | Per contract §5.4. | yes |
| IM20 | 2026-12-10 | 05b | `flutter-expert` | New `goal_sort_label.dart` helper shared by the filter sheet and chips. | Avoids duplicated sort-label mapping. | yes |
| IM21 | 2026-12-10 | 05b | `flutter-expert` | Filter sheet uses the shared `OptionRow` and a "Filter and sort" title; modal bottom sheet as contracted. | Reuse of an existing shared widget; title from the design. | yes |
| IM22 | 2026-12-10 | 05b | `flutter-expert` | New search/filter widgets read `GoalsListCubit` from context while `GoalsListView` keeps callbacks. | As given by the implementer | yes |
| IM23 | 2026-12-10 | 05b | `flutter-expert` | Row → Wrap in `goal_detail_view`, `goal_progress_section`, `goal_milestone_checklist`, `goal_form_progress_slider`. | Fit at 320 px × 2.0× text (UI matrix). | yes |
| IM24 | 2026-12-10 | 05b | `flutter-expert` | Abandoned and Done outcome lines restyled to the design. | Per U6 (look follows the design). | yes |
| IM25 | 2026-12-10 | 05b | `flutter-expert` | `mounted` / `isClosed` guards after awaited dialogs. | Code review MEDIUM finding. | yes |
| A21 | 2026-12-10 | 07 (U18) | `context-registrar` | Commit "Add Goals feature (GO-01 to GO-06)" in the style of `80e450f`; `git add -A` with `macos/` unstaged (U17); untracked `specs/design_refs/goals/` (U4 local design copy, 240 KB) included. | Packet named only `macos/` to exclude; U1's `design_refs` exclusion applied to the Notes commit. File-name and content scan found no secret or signing file; `coverage/` and `build/` are gitignored. | yes (amend before push; no remote) |

### 6.2 User decisions
Answers, approvals, rejections and choices made by the user.

| # | When | Phase / step | Question / checkpoint | User's decision (verbatim if short) | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-09 | 00 (pre-Phase 01) | What to do with existing uncommitted `003-notes` work before branching | "Commit it for me" | Committed by `context-registrar` on `003-notes` as `80e450f` (`80e450fe73b6a90f6c0ac57cb7c3be97997ebc7f`), excluding `specs/design_refs/`; no secret files found; not pushed. Baseline for this run. |
| U2 | 2026-12-09 | 00 (pre-Phase 01) | Agent roster approval (R7) | Approved full roster: `context-registrar` (00, all registry writes, 07); `requirements-analyst` → `intake-auditor` (01); `spec-author` → `spec-reviewer` (02); `feature-architect` → `plan-reviewer` (03); `task-planner` → `coverage-reviewer` (04); `flutter-expert` driving qwen via `local-worker` (drafts every file it can, per orchestrator skill "qwen first") → `code-reviewer` in 2 slices (05); `qa-verifier` → `final-auditor` (06). | Sub-agents authorized under R7. No lean variant: `final-auditor` runs. |
| U3 | 2026-12-09 | 00 (pre-Phase 01) | Model routing | Authors are Claude Code sub-agents; all reviewers run as Antigravity models via `agy -p`: hydrogen (`gemini-4-hydrogen-high`) for `spec-reviewer`, `plan-reviewer`, `code-reviewer`, `final-auditor`; neon (`gemini-4-neon-low`) for `intake-auditor`, `coverage-reviewer`. Phase 05 implementation: `flutter-expert` drives `qwen3.5:9b` (`local-worker`). | Routing applied to every phase. |
| U4 | 2026-12-09 | 00 (pre-Phase 01) | Design reference (I7) | Claude design canvas `https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk` ("you must follow claude design"). | Local copy for agents: `specs/design_refs/goals/project/Main.dc.html` (prototype, render with `section="goals"`; screens list / detail item `g1` / form) plus wrapper artboards `GoalsEn`, `DetailEn`, `GoalArDark`, `FormAr`, `DeleteDlgEn`, `UndoEn` in the same folder. |
| U5 | 2026-12-09 | 01 | Basics ("Accept all four") | I3 = no backend; device-only, my_hub.db, SQLite migration 3. I6/I8/I9 = none. Keep current Project Profile + Certificates/Notes feature context files, no Discovery refresh. Arabic keeps Western digits (D15). | Sets I3, I6, I8, I9; no Discovery refresh; Western digits. |
| U6 | 2026-12-09 | 01 | Conflicts ("Story wins, design look") | behaviour follows acceptance criteria; styling, copy and extras follow design. Progress bar with % on list rows; tab order In progress, Planned, Done, Abandoned with design counts; milestone progress rounded to nearest whole %; milestone drag reorder PLUS design Move up/Move down/Remove; ask whether to mark Done at 100%; past-target-date warning with new EN/AR copy (own decision). | Behaviour from acceptance criteria, look/copy from design; resolves gaps 1–5, 7, 10. |
| U7 | 2026-12-09 | 01 | Form ("Use these defaults") | New goal form hides Status and Progress (new = Planned, 0%); Edit form shows Status chips and slider when no milestones; detail slider and milestone checkboxes save immediately; Target date and Area optional, Area free text; completion date stored, not shown. | Form/detail defaults; resolves gaps 6, 8, 9, 11, 12. |
| U8 | 2026-12-09 | 01 | Extras (multi-select, all chosen) | Goals row on Home (below Notes); Favorite star (list + detail); Home "Goals in progress" (top 3); Search, filter & sort on Goals list. Not chosen → deferred: Recently Deleted screen; delete copy without 30-day promise (D19). | Extras in scope; Recently Deleted screen and 30-day copy deferred (D19). |
| U9 | 2026-12-09 | 02 | Q-GO-1: due badge visibility | "Planned/In progress with date" | The due badge shows only for Planned and In progress goals with a target date (design rule; GO-03.2). Closes Q-GO-1. |
| U10 | 2026-12-09 | 02 | Q-GO-2: milestones ticked on the new-goal form | "Progress follows ticks" | Milestones ticked on the new-goal form count before first save; the goal is saved In progress above 0%, and the 100% Done question applies (GO-01.4, GO-01.E6). Closes Q-GO-2. |
| U11 | 2026-12-09 | 02 | Spec approval (Phase 02 checkpoint) | Approved | `specs/004-goals/spec.md` approved, including D1–D20 and the new EN/AR copy. |
| U12 | 2026-12-09 | 03 | R5 items R5-1..R5-10 (plan checkpoint) | "Approve all 10" | Approved: migration 3; move `TodayBuilder`, `CertificateDateInput` → `AppDateInput`, `LabelledSection` to `lib/shared/widgets/`; `lib/core/calendar_date.dart`; `lib/shared/goal_overview/`; additive `showConfirm`; third deletion cubit in `AppUndoListener` / `AppGate` / `MyHubApp`; Home three counts + in-progress section; shared test helpers. |
| U13 | 2026-12-09 | 03 | Plan questions Q1–Q5 | Defaults accepted | Q1 separate Goals star tooltip keys; Q2 derived Arabic plurals per `contracts/ui-and-l10n.md` §5.2; Q3 simple Unicode lower-case title sort; Q4 Home-opened goal returns Home on Back; Q5 filter sheet applies on "Show N", dismissed = dropped. |
| U14 | 2026-12-09 | 03 | Plan approval (Phase 03 checkpoint) | Approved | `specs/004-goals/plan.md` and companions approved; Phase 04 Tasks starts. |
| U15 | 2026-12-10 | 05 | Run cost (the user said the run "consumed too much tokens and too much time"); cuts offered | Chose only "One review, one verify" | A single code review of the whole diff after Slice B (T110 and T163 merged, Antigravity `gemini-4-hydrogen-high`), then `qa-verifier`; `final-auditor` skipped in Phase 06. qwen coding, per-step ledger and all extras kept. Amends U2 (2 review slices, `final-auditor`). |
| U16 | 2026-12-10 | 06 | Verification approval (Phase 06 checkpoint); 3 MEDIUM matrix gaps offered | "Add the 3 cells, then approve" | Goals form storage-full, Due-today/soon at 2.0×, and long Arabic/mixed-text matrix cells added (`ui_matrix_test` "goal badges, mixed text and save failures fit"); verification approved. |
| U17 | 2026-12-10 | 06 | macOS CocoaPods files in the working tree (`macos/Runner.xcodeproj/project.pbxproj`, `macos/Runner.xcworkspace/contents.xcworkspacedata`, untracked `macos/Podfile.lock`) | "Leave them as they are" | Kept in the working tree, excluded from the Goals commit. |
| U18 | 2026-12-10 | 06 (for 07) | Commit decision | "Commit" | One commit on `004-goals`, no push. |

## 7. Open Questions & Blockers

| # | Item | Type (question / blocker) | Raised | Waiting on | Resolved (date, link to decision) |
|---|---|---|---|---|---|
| Q-GO-1 | Show the due badge only for Planned / In progress goals that have a target date (design), or on every row (GO-03.2 literal)? Recommended: design. Not blocking Phase 01. | question | 2026-12-09 (01) | — | 2026-12-09, U9 |
| Q-GO-2 | Do milestones ticked on the new-goal form count before the first save? | question | 2026-12-09 (02) | — | 2026-12-09, U10 |

## 8. Workflow Notes *(optional)*

## Implement (Phase 05)
- Deviation ids are `IM1`–`IM25` in §6.1 (the implementer's I1–I17 for Slice A; renamed because I1–I9 are intake field ids).
- macOS project changes (`macos/Runner.xcodeproj/project.pbxproj`, `macos/Runner.xcworkspace/contents.xcworkspacedata`, `macos/Podfile.lock`) were made by CocoaPods during a macOS build before Slice A run 3. They are not part of the feature; kept in the working tree and excluded from the commit (U17).
- Inherited doc drift: `specs/project_profile.md` still says "no features yet". Recommended: a Project Discovery refresh.

## Verification (Phase 06)
- Report: `specs/004-goals/verification.md` (qa-verifier; `final-auditor` skipped, U15). Approved by the user (U16).
- Gates: `dart format` 0 changed / 472 files; `flutter analyze` 0 issues; `flutter test` 988 passed / 0 failed / 0 skipped; coverage lines `lib/features/goals` + `lib/shared/goal_overview` 96.6%; Android and iOS debug builds pass (T162); iOS simulator launch smoke OK (launch only).
- Not fully verified: SC-001 and FR-008 (device only); partial GO-02.E5, GO-SF.4, FR-006, SC-007, SC-008, GO-06.E5 (certificate case). UI matrix cells not covered are listed in `verification.md`.
- qwen (`local-worker`, `qwen3.5:9b`) totals for the whole run: 381,232 tokens in / 144,446 tokens out (`specs/004-goals/reviews/qwen_usage.log`).
- Pending device QA (11 items, full text in `verification.md`): app lock in the real app switcher (FR-006); OS backup/restore scope (FR-008); SC-001 60-second timing; real out-of-storage and damaged `my_hub.db`; real-device rendering; iOS beyond launch and an Android run; milestone drag and Move up/down in RTL; Undo across a real suspend/lock and certificate Undo replacement; airplane mode (SC-008); v2 → v3 upgrade on a device; quickstart checks 1–12.

## Intake
- Profile used: specs/project_profile.md (2026-12-03; stale, kept without Discovery refresh per U5) + specs/002-certificates/feature_context.md, specs/003-notes/feature_context.md
- I1 Story (verbatim): GO-01..GO-06, WI §2 (unchanged)
- I2 Use cases (verbatim): GO-01 AC1-4, GO-02 AC1-3, GO-03 AC1-3, GO-04 AC1-4, GO-05 AC1-2, GO-06 AC1 — WI §2
- I3 Backend need: no — device-only, my_hub.db, SQLite migration 3 (U5) · I4 Handoff: not needed
- I5 Target project: /Users/mohamedkhaledmohamedel-helbawy/Desktop/Projects/helbawy-memory-hub (this repo)
- I6–I9: I6 none (U5) · I7 Claude design (U4) specs/design_refs/goals/project/Main.dc.html · I8 none (U5) · I9 none (U5)
- Restatement: The owner keeps goals on the device: title, why it matters, optional area (free text), optional target date, milestones and tags. Goals are browsed in tabs In progress / Planned / Done / Abandoned (with counts, search, filter, sort and a favorite star); each row shows a progress bar with % and days left or Overdue. Progress is set with a 5% slider or from ticked milestones (nearest whole %); at 100% the owner is asked whether to mark Done. Editing asks Discard / Keep editing; delete has a 5-second Undo. Home gets a Goals row and a "Goals in progress" (top 3) section. Behaviour follows the stories; look and copy follow the design (U6).
- Reuse / overlaps: lib/handlers/database/app_schema.dart; lib/app/app_undo_listener.dart, lib/app/app.dart, lib/app/widgets/app_gate.dart, lib/app/widgets/undo_message.dart; lib/app/di/service_locator.dart; lib/shared/widgets/{tag_editor,tag_pill,discard_changes_dialog,confirm_dialog,app_badge,app_empty_state,stored_data_error,storage_full_banner,saved_snack_bar,item_gone,app_text_input,form_field_label}.dart; lib/shared/utils/date_format.dart; lib/app/app_locale.dart (useWesternDigits, D15); lib/core/clock.dart; lib/features/certificates/presentation/widgets/{certificate_date_input,today_builder,labelled_section}.dart (feature-local → moving to shared needs R5); lib/features/notes/ (soft delete, tags table, favorite without updated_at bump, NoteDeletionCubit pattern); lib/features/home/presentation/widgets/home_areas_section.dart; lib/shared/note_count/ (count pattern); lib/navigation/app_routes.dart, app_router.dart; specs/002-certificates/spec.md D12/D19
- Classification: business-logic (new module lib/features/goals/ with domain, data, presentation)
- Touchpoints:
  - Persistence: migration 3 — goals table (status, progress, target_date, completed_at stored not shown, is_favorite, created_at, updated_at, deleted_at); milestones table (position, done); goal tags table.
  - Goals list: tabs with counts, progress bar with %, due badge, favorite star, search (title, tags), filter (favorites only, tags), sort (Updated, Title, Target date).
  - Routes: /goals, /goals/new, /goals/:id, /goals/:id/edit.
  - Home: Goals row below Notes with count + "Goals in progress" section (top 3 In progress, newest updated first), via a shared interface in lib/shared/ (R5).
  - Shared modules changed (R5 at Plan): AppUndoListener, MyHubApp, AppGate, DI; moving date input and TodayBuilder to shared; a non-destructive confirm dialog (past-date warning, "mark Done?").
  - l10n EN + AR, Western digits.
  - None: network, permissions, notifications, native config; no new packages expected (Flutter TabBar, Slider, ReorderableListView).
  - Deferred: Recently Deleted screen; delete copy without 30-day promise (D19).
- Approved agent roster: U2, 2026-12-09

## Tasks (Phase 04)
- Coverage matrix: see end of `specs/004-goals/tasks.md` (all 104 spec IDs covered; reviewer spot-checked 10).
- Review findings (coverage-reviewer, `specs/004-goals/reviews/coverage_review_r1.md`) and how fixed:

| Severity | Finding | Fix |
|---|---|---|
| MEDIUM | T135 asserted `HOME-GP.5` before the Home in-progress section exists | T135 moved after T147 (task-planner) |
| LOW | T144/T145 needs T143 | Dependency added (task-planner) |

- Gaps noted LOW by the task-planner, left open:
  - No unit tests for the thin use-case wrappers (covered via state-holder and repository tests).
  - No dedicated `goalsShowingOf` parser test (covered by T075 / T106).
  - `test/app/acceptance_test.dart` is not in the file plan (full-suite runs T109 / T162 catch breaks).
  - Device-only items deferred to T164 pending device QA: app lock in the app switcher (FR-006), backup scope (FR-008), 60 s SC-001, real out-of-storage, airplane mode.

### Design ↔ story gaps with resolutions

| # | Gap | Resolution | Decision |
|---|---|---|---|
| 1 | Row progress bar with % | Shown, design-system styled | U6 |
| 2 | Tab order and counts | In progress, Planned, Done, Abandoned; design counts | U6 |
| 3 | Due badge (Due today, warning ≤14 days, hidden for Done/Abandoned) | Copy/styling from design; shown only for Planned / In progress goals with a target date (Q-GO-1 closed) | U6, U9 |
| 4 | Milestone progress rounding | Nearest whole % | U6 |
| 5 | Milestone reorder | Drag + design Move up/Move down/Remove | U6 |
| 6 | Tick milestones on detail | Allowed, saves immediately | U7 |
| 7 | Done at 100% | Ask to mark Done; unticking on a Done goal does not change status (A6) | U6, A6 |
| 8 | Completion date | Stored, not shown | U7 |
| 9 | Status/Progress in form | Hidden on New; Edit shows Status chips + slider when no milestones | U7 |
| 10 | Past target date warning | Confirm warning, new EN/AR copy, own decision | U6 |
| 11 | Target date / Area required? | Both optional; Area free text | U7 |
| 12 | Where status changes (GO-04.4) | Edit form Status chips | U7 |
| 13a | Search, filter, sort | Included (favorites only, tags; sort Updated/Title/Target date; no status filter) | U8 |
| 13b | Favorite star list + detail | Included | U8 |
| 13c | Home Goals row + "Goals in progress" | Included | U8 |
| 13d | Recently Deleted screen + 30-day copy | Deferred; D19 copy | U8 |
| 14 | Arabic digits | Western (D15) | U5 |
