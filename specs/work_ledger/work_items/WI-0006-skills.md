# WI-0006 Skills

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0006` |
| Task name | Skills |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | orchestrator |
| Requested by | user |
| Created | 2026-12-11 |
| Last updated | 2026-12-11 (Phases 06 and 07 DONE, recorded in one registrar run per U16; work item Completed) |
| Related | spec folder `specs/005-skills/`; branch `005-skills`, created from `004-goals` at `094328f` (Goals committed at `e2c9d20`); nothing committed for this item (U17: no commit requested); design copy `specs/design_refs/skills/project/`; previous item `WI-0005` |

## 2. Task Description

**Request (verbatim):**
> Task: Build Skills feature
> - you will work on this feature as an orchestrator
> - you will run this workflow @.claude/workflows/build_new_feature/
> - you must read and pass this userstories withn the workflow:
>
> SK-01: Add a skill
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to record a skill and my level in it, so that I have an up-to-date view of what I can do.
>
> Acceptance criteria:
> 1. Given I am on Skills, when I tap "Add skill", then a form opens with Name, Category, Level, Years of experience, Last used, Notes and Tags.
> 2. Given Name is empty, when I tap Save, then nothing is saved and Name shows an inline error.
> 3. Given a skill with the same name already exists, ignoring case, when I tap Save, then I am warned; I can open the existing skill or save anyway.
> 4. Given the form is valid, when I tap Save, then the skill is stored and appears in the list.
>
> SK-02: View skills
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to see my skills grouped by category, so that I understand my strengths.
>
> Acceptance criteria:
> 1. Given I have skills, when I open Skills, then skills are grouped by category; each row shows the name and the level as a 3-step indicator.
> 2. Given I am on the Skills list, when I tap a skill, then I see every field and any linked certificates; tapping a linked certificate opens it.
>
> SK-03: Link certificates to a skill
> Priority: Could | Release: Release 3
>
> User story:
> As the owner, I want to link a skill to the certificates that prove it, so that evidence sits next to the skill.
>
> Acceptance criteria:
> 1. Given I am editing a skill, when I tap "Link certificate", then I can pick one or more saved certificates; they show on the skill's detail screen.
> 2. Given a linked certificate is deleted, when I open the skill, then the link is gone and the skill is otherwise unchanged.
>
> SK-04: Edit a skill
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to update a skill's level and details, so that it reflects my growth.
>
> Acceptance criteria:
> 1. Given I am on a skill's detail screen, when I tap Edit, change fields and tap "Save changes", then the changes are stored and Updated at is set to now.
> 2. Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing.
>
> SK-05: Delete a skill
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to delete a skill, so that my list stays accurate.
>
> Acceptance criteria:
> 1. Given I am on a skill's detail screen, when I tap Delete and confirm, then the skill moves to Recently Deleted; its certificate links are removed and the certificates remain; an Undo option shows for 5 seconds.
>
> - this is the design you must follow from claude design : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed, if you can't access the link then use chrome tap

**Restatement:** The owner records skills, each with a Name (required), Category, Level, Years of experience, Last used, Notes and Tags. Skills are listed grouped by category, and each row shows a 3-step level indicator. The owner can view, edit (with a Discard or Keep editing guard) and delete a skill. Delete is a soft delete to Recently Deleted with a 5-second Undo. A Could story links a skill to saved certificates as evidence; a linked certificate opens from the skill's detail screen. (requirements-analyst, Phase 01)

**Out of scope:** search; the Recently Deleted screen (as in FEAT-002/003/004: "moves to Recently Deleted" = soft delete + 5 s Undo); backend/API.

## 3. Status

**Current status:** `Completed` <!-- Initiated | In Progress | Blocked | Failed | Completed -->

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-11 | — → Initiated | Work item created (Phase 00 Ledger; no unfinished item in `summary.md`, all of WI-0001..WI-0005 Completed) | context-registrar |
| 2026-12-11 | Initiated → In Progress | Phase 01 Intake DONE (inputs complete per U3–U10); Phase 02 Specify started | context-registrar |
| 2026-12-11 | In Progress → Completed | Phase 07 Handoff DONE; §5 DoD met with evidence (`specs/005-skills/verification.md`); 8 items pending device QA, accepted by the user under U17; nothing committed (U17) | context-registrar |

> `Blocked` = waiting on the user or an external input (name it under §7). `Failed` = stopped and will not continue as is (say why and what would be needed). `Completed` = the workflow's DoD (or the task's done criteria) is met with evidence.

## 4. Progress

**Resume point:** none — work item Completed 2026-12-11. Follow-ups: device QA (`specs/005-skills/verification.md` *Pending device QA*); commit when the user asks; Project Profile refresh (U10).

| # | Phase / step | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | `context-registrar` | DONE | — | 2026-12-11 | 2026-12-11 | `specs/work_ledger/work_items/WI-0006-skills.md`, `specs/work_ledger/summary.md` |
| 01 | Intake | `requirements-analyst` (no intake-auditor, U1) | DONE | Exit Gate PASS (orchestrator, 2026-12-11): inputs complete per U3–U10; no intake-auditor (U1) | 2026-12-11 | 2026-12-11 | §2 restatement, §6.1 A1–A4, §6.2 U3–U10, §7 Q1–Q8, §8 *Intake* |
| 02 | Specify | `spec-author` / `spec-reviewer` | DONE | `spec-reviewer` round 1: PASS, 0 CRITICAL/HIGH, 2 MEDIUM (M1 Arabic 0-years form missing; M2 tag case rule undefined), 4 LOW (L1 tags rule source should be [Design] not U7; L2 "Remove link" design string reused with a new meaning, so new copy and its own key; L3 empty Tags section + mixed-script category order; L4 SC-006 vague wording, D23 row out of order); all fixed by `spec-author` after approval. User approved (U14) | 2026-12-11 | 2026-12-11 | `specs/005-skills/spec.md`, `specs/005-skills/checklists/requirements.md`: 8 user stories (US1 SK-01, US2 SK-02, US3 SK-04, US4 SK-05, US5 SK-03 P3, US6 HOME-SK, US7 SK-FS filter and sort, US8 SK-FAV), FR-001–FR-012, SC-001–SC-009, decisions D1–D24 |
| 03 | Plan | `feature-architect` / `plan-reviewer` | DONE | `plan-reviewer` round 1: PASS, 0 CRITICAL/HIGH, 2 MEDIUM (M1 missing Error/Retry tests for detail cubit, `HomeSkillsCubit` and form edit load error; M2 `NameOrder` undefined for non-Latin/non-Arabic characters), 4 LOW (L1 S2 `AddSkillButton` tap before the S3 route exists; L2 `exception: Object?` not in Complexity Tracking; L3 uneven slices, re-check S4/S1 in Phase 04; L4 optional index on `skill_certificates.certificate_id`); all fixed by `feature-architect` after approval. User approved (U15) | 2026-12-11 | 2026-12-11 | `specs/005-skills/plan.md`, `research.md` (R-1..R-21), `data-model.md`, `quickstart.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md`; Constitution Check C1–C25 PASS (constitution is an unfilled template, so checked against the rules files); exceptions E1–E5; slices S1–S4; 40 new l10n keys, 51 reused; no new dependency, permission or native change |
| 04 | Tasks | `task-planner` / `coverage-reviewer` | DONE | `coverage-reviewer` round 1: FAIL, 1 HIGH (T040 used DI parameters that only T047 creates; fixed by splitting into T040 and T040b), 1 LOW (note on T089); round 2: PASS | 2026-12-11 | 2026-12-11 | `specs/005-skills/tasks.md`: 110 tasks (T001–T109 plus T040b); slices S1a T001–T020, S1b T021–T035, S2 T036–T062 (+T040b), S3 T063–T084, S4 T085–T107; T108 = Phase 06, T109 = Phase 07; decisions T-A1–T-A3; coverage matrix §8 *Tasks* |
| 05 | Implement | `flutter-expert` (+ `local-worker` / qwen) / `code-reviewer` (one pass at the end, U1) | DONE | T105 `code-reviewer` (one pass, whole diff): PASS, 0 CRITICAL/HIGH; MEDIUM 1 fixed, LOW 2 accepted, LOW 3 fixed (§8 *Implement*) | 2026-12-11 | 2026-12-11 | After the review fixes: format clean, analyze 0 issues, full suite 1278 passed / 0 failed; deviations IM-1–IM-30; recorded once (U16, T107) |
| 05-S1a | Slice S1a (T001–T020) | `flutter-expert` + qwen3.5:9b via `local-worker` | DONE | Checkpoint: analyze 0 issues, 272 module tests; orchestrator re-ran analyze, cross-feature grep and suite | 2026-12-11 | 2026-12-11 | §5 produced artifacts |
| 05-S1b | Slice S1b (T021–T035) | `flutter-expert` (resumed) + qwen | DONE | Checkpoint: 319 module tests; orchestrator re-ran analyze, cross-feature grep and suite | 2026-12-11 | 2026-12-11 | Interrupted by the Claude 5-hour usage limit; resumed with no lost work |
| 05-S2 | Slice S2 (T036–T062, T040b) | `flutter-expert` (resumed) + qwen | DONE | Checkpoint: full suite 1144; orchestrator re-ran analyze, cross-feature grep and suite | 2026-12-11 | 2026-12-11 | §5 produced artifacts |
| 05-S3 | Slice S3 (T063–T084) | `flutter-expert` (resumed) + qwen | DONE | Checkpoint: full suite 1219; orchestrator re-ran analyze, cross-feature grep and suite | 2026-12-11 | 2026-12-11 | §5 produced artifacts |
| 05-S4 | Slice S4 (T085–T107) | `flutter-expert` (resumed) + qwen | DONE | Checkpoint: full suite 1277, debug APK and iOS no-codesign builds; orchestrator re-ran analyze, cross-feature grep and suite | 2026-12-11 | 2026-12-11 | §5 produced artifacts; T105 review fixes then 1278 passed |
| 06 | Verify | `qa-verifier` (no `final-auditor`, U1) | DONE | `qa-verifier`: no CRITICAL/HIGH/MEDIUM, 1 LOW (inline `'#label'` in `skills_filter_chips.dart:47`, same pattern as Goals; accepted). No `final-auditor` (U1). User approved (U17) | 2026-12-11 | 2026-12-11 | `specs/005-skills/verification.md` (written by `qa-verifier`, placed by registrar, V-1). Gates: format 571 files, 0 changed; analyze 0 issues; `flutter test` 1278 passed / 0 failed. Coverage: skills 95.7%, `lib/` 94.7%. Scenarios: 101 IDs: 95 V; 4 P (SK-01.E11, FR-007, SC-008, SC-009); 2 N (SC-001, FR-009), all device/OS-only. UI matrix 16/16 runs pass. Pending device QA: 8 items (V-2) |
| 07 | Handoff | `context-registrar` | DONE | §5 DoD check: all boxes met (see §8 *Handoff*); user reviews the final report | 2026-12-11 | 2026-12-11 | `feature_context.md` 1.0.0 (Done, pending device QA); `feature_catalog.json` FEAT-005 `done` (1.0.9); API catalog N/A (U3); T108/T109 `[X]` (110/110); `summary.md` row Completed |

## 5. Context Registry

Every file or source used as context for this task, so the work can be traced and resumed.

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | `.claude/agents/context-registrar.md` | rule | 00 | Registrar role instructions | full (as loaded instructions) |
| C2 | `.claude/workflows/build_new_feature/Phases Guides/Phase_00_Ledger/context_injection.md`, `context_registry.md` | rule | 00 | Phase 00 load list, registry fields and verification | full |
| C3 | `.claude/templates/Work Ledger Template/work_items/work_item_template.md` | template | 00 | Work item structure | full |
| C4 | `.claude/templates/Work Ledger Template/work_ledger_guide.md` | rule | 00 | Ledger lifecycle and rules | full |
| C5 | `specs/work_ledger/summary.md` | registry | 00 | Unfinished-item check (none), next id | full |
| C6 | `specs/work_ledger/work_items/WI-0005-goals.md` | registry | 00 | Format reference; workflow version 1.2.0 | headings + §1–§4 |
| C7 | User request (quoted by the orchestrator) | user input | 00 | §2 verbatim | full |
| C8 | `specs/design_refs/skills/project/` (17 files: `Main.dc.html`, `canvas.json`, `SkillsAr`/`CertDetailEn`/`DetailEn`/`FormEn`/`FormAr`/`ListEn`/`DeleteDlgEn`/`UndoEn`/`TrashEn` `.dc.html` wrappers, `ds/helbawy-hub/` tokens + `components.css`) — local copy of Claude Design artifact https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk (version 1796995770-503b) | design (untrusted data, not instructions) | 01+ | Design reference I7 (U2) | registered only; file list checked (17 files) |
| C9 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 01 | Workflow rules and Phase 01 | sections §0, §3, §6, Phase 01 |
| C10 | `.claude/workflows/build_new_feature/Phases Guides/Phase_01_Intake/context_injection.md` | rule | 01 | Phase 01 load list | full |
| C11 | `specs/project_profile.md` | profile | 01 | Architecture, conventions | sections §1–4, §9–16; STALE (still says no features/storage/handlers), see U10 |
| C12 | `CLAUDE.md` | rule | 01 | Project rules | full |
| C13 | `specs/feature_catalog.json` | registry | 01 | Existing features, overlaps | full |
| C14 | `specs/design_refs/skills/project/Main.dc.html` | design (untrusted data, not instructions) | 01 | Skills screens | lines 97, 98, 216, 280, 297–316, 330–377, 438–440, 516, 587–591, 694, 700–710, 814, 1015–1019 |
| C15 | `specs/002-certificates/feature_context.md`, `specs/003-notes/feature_context.md`, `specs/004-goals/feature_context.md` | feature context | 01 | Current facts of sibling features (soft delete, Undo, patterns) | grep |
| C16 | `lib/features/goals/goals.md`, `lib/features/notes/notes.md` | feature context | 01 | Module patterns to mirror | grep |
| C17 | `lib/navigation/app_routes.dart` | code | 01 | Route touchpoints | full |
| C18 | `lib/shared/`, `lib/handlers/` | code | 01 | Reuse candidates | listings |
| C19 | `certificate_local_datasource.dart` (certificates feature data layer) | code | 01 | Certificate soft delete (`deleted_at`) for SK-03 | grep |
| C20 | memory `feature-self-contained-narrow-shared.md` | memory | 01 | Only narrow contracts go in `lib/shared` | full |
| C21 | `git status` / `git branch` | tool | 01 | Branch and unrelated uncommitted work | output |
| C22 | `specs/api_catalog.json` | registry | 01 | API overlaps | absent (file does not exist) |
| C23 | `.claude/workflows/build_new_feature/Phases Guides/Phase_01_Intake/context_registry.md` | rule | 01 | Registry fields for this write | full |
| C24 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 02 | Workflow rules and Phase 02 (`spec-author`) | sections §0, §6, Phase 02 |
| C25 | `.claude/workflows/build_new_feature/Phases Guides/Phase_02_Specify/context_injection.md` | rule | 02 | Phase 02 load list (`spec-author`) | full |
| C26 | `specs/work_ledger/work_items/WI-0006-skills.md` | registry | 02 | Intake results and user decisions (`spec-author`) | full |
| C27 | `.specify/memory/constitution.md` | rule | 02 | Project constitution (`spec-author`) | full; unfilled template, so no constraints |
| C28 | `specs/004-goals/spec.md`, `specs/004-goals/checklists/requirements.md` | spec | 02 | Format and sibling rules (`spec-author`) | full |
| C29 | `specs/002-certificates/feature_context.md`, `specs/004-goals/feature_context.md`; `specs/003-notes/feature_context.md` | feature context | 02 | Current sibling facts (`spec-author`) | 002/004 full; 003 grep |
| C30 | `specs/feature_catalog.json` | registry | 02 | Existing features (`spec-author`) | full |
| C31 | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | code | 02 | Existing copy and keys (`spec-author` grep; `spec-reviewer` `app_en.arb`) | grep |
| C32 | `specs/design_refs/skills/project/Main.dc.html` | design (untrusted data, not instructions) | 02 | Skills screens (`spec-author`, `spec-reviewer`) | lines 97–98, 280, 375–377, 438–440, 516, 560–591, 694, 700–710, 814 |
| C33 | `specs/005-skills/spec.md`, `specs/005-skills/checklists/requirements.md` | spec | 02 | Spec review (`spec-reviewer`) | full |
| C34 | `.claude/workflows/build_new_feature/Phases Guides/Phase_02_Specify/context_registry.md` | rule | 02 | Registry fields for this write | full |
| C35 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 03 | Workflow rules and Phase 03 (`feature-architect`) | sections §0, §6, Phase 03 |
| C36 | `.claude/workflows/build_new_feature/Phases Guides/Phase_03_Plan/context_injection.md` | rule | 03 | Phase 03 load list (`feature-architect`) | full |
| C37 | `specs/work_ledger/work_items/WI-0006-skills.md` | registry | 03 | User and agent decisions (`feature-architect`) | §6 |
| C38 | `specs/005-skills/spec.md` | spec | 03 | Behaviour to plan (`feature-architect`) | full |
| C39 | `specs/004-goals/` plan set (`plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/`) | plan | 03 | Format and sibling patterns (`feature-architect`) | as given by the architect |
| C40 | `lib/handlers/database/app_schema.dart`, `app_database.dart` | code | 03 | Migration 4 (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C41 | Certificates repository, datasource and entity; `lib/shared/certificate_count` contract and its impl | code | 03 | `certificate_lookup` design (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C42 | Goals repository impl, datasource and draft | code | 03 | Patterns to mirror (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C43 | `lib/navigation/app_routes.dart`, `app_router.dart` | code | 03 | Routes (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C44 | `home_areas_section.dart`, `home_page_test.dart` | code | 03 | Home row and U13 order (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C45 | `lib/app/app_undo_listener.dart`, `lib/app/app.dart`, `app_gate.dart`, `erase_app_data.dart`, `service_locator.dart` | code | 03 | Deletion cubit, Undo, reset, erase, DI wiring (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C46 | Shared widgets `tag_editor`, `app_date_input`, `confirm_dialog`, `inline_problem`, `stored_data_error`; icon keys; `app_dimensions.dart` | code | 03 | Reuse (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C47 | `pubspec.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | code | 03 | Dependencies, l10n keys (`feature-architect`; `plan-reviewer` spot check) | as given by the architect |
| C48 | `specs/design_refs/skills/project/Main.dc.html` | design (untrusted data, not instructions) | 03 | Skills screens (`feature-architect`) | skills parts |
| C49 | `specs/005-skills/` plan set | plan | 03 | Plan review (`plan-reviewer`) | full |
| C50 | `.claude/workflows/build_new_feature/Phases Guides/Phase_03_Plan/context_registry.md`; `specs/004-goals/feature_context.md`; `specs/feature_catalog.json` | rule / registry | 03 | Registry fields and formats for this write (`context-registrar`) | full |
| C51 | `specs/005-skills/tasks.md` | tasks | 05 | Task list and slices (`flutter-expert`) | full |
| C52 | `specs/005-skills/plan.md`, `data-model.md`, `contracts/*` | plan | 05 | Structure and contracts to build (`flutter-expert`) | as given by the orchestrator |
| C53 | Goals and Certificates mirror files named in `tasks.md` (`pattern:` entries) | code | 05 | Patterns to mirror (`flutter-expert`) | as given by the orchestrator |
| C54 | `.claude/skills/agentic-orchestration/SKILL.md` section "Local Model (qwen)"; `local-worker` SKILL.md | rule | 05 | qwen briefs and acceptance check | section / full |
| C55 | `.claude/workflows/build_new_feature/Phases Guides/Phase_04_Tasks/context_registry.md`, `Phase_05_Implement/context_registry.md` | rule | 04, 05 | Registry fields for this write (`context-registrar`, T107) | full |
| C56 | `.claude/workflows/build_new_feature/Phases Guides/Phase_06_Verify/context_injection.md`; `build_new_feature_workflow.md` §5, §6, Phase 06 | rule | 06 | Verify load list, DoD and rules (`qa-verifier`) | as reported by the verifier |
| C57 | `specs/005-skills/spec.md`, `tasks.md`, `quickstart.md`, `feature_context.md` | spec | 06 | IDs to map, device checks, open items (`qa-verifier`) | as reported by the verifier |
| C58 | `specs/004-goals/verification.md` | verification | 06 | Report format (`qa-verifier`) | as reported by the verifier |
| C59 | `specs/feature_catalog.json` | registry | 06 | Feature status (`qa-verifier`) | as reported by the verifier |
| C60 | `test/features/skills/`, `test/features/home/`, `test/app/` (incl. `ui_matrix_test.dart`), `test/support/skill_fakes.dart` | code | 06 | Evidence for the AC-to-test mapping (`qa-verifier`) | as reported by the verifier |
| C61 | `.claude/workflows/build_new_feature/Phases Guides/Phase_06_Verify/context_registry.md`, `Phase_07_Handoff/context_injection.md`, `Phase_07_Handoff/context_registry.md`; workflow §5, Phase 07, §10, §11; `work_ledger_guide.md` | rule | 06, 07 | Registry fields, DoD and close (`context-registrar`) | relevant sections / full |
| C62 | `specs/project_profile.md` | profile | 07 | Project memory / mistakes log names (none named: "Mistakes log: not found") | grep |

**Produced artifacts** (files this task created or changed):

| Path | Created / changed | Phase / step |
|---|---|---|
| `specs/work_ledger/work_items/WI-0006-skills.md` | created | 00 |
| `specs/work_ledger/summary.md` | changed (new row WI-0006) | 00 |
| `specs/work_ledger/work_items/WI-0006-skills.md` | changed (§2, §3, §4, §5, §6, §7, §8) | 01 |
| `specs/work_ledger/summary.md` | changed (WI-0006 row: In Progress, Phase 02 Specify) | 01 |
| `specs/005-skills/spec.md` | created (`spec-author`) | 02 |
| `specs/005-skills/checklists/requirements.md` | created (`spec-author`) | 02 |
| `specs/work_ledger/work_items/WI-0006-skills.md` | changed (§1, §4, §5, §6, §7, §8) | 02 |
| `specs/work_ledger/summary.md` | changed (WI-0006 row: Phase 03 Plan) | 02 |
| `specs/005-skills/plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `contracts/file-plan.md` | created (`feature-architect`) | 03 |
| `specs/005-skills/feature_context.md` | created (0.1.0) | 03 |
| `specs/feature_catalog.json` | changed (FEAT-005 added, `in_progress`; version 1.0.7) | 03 |
| `specs/004-goals/spec.md` | changed (U13 amendment note at HOME-GO.1) | 03 |
| `specs/004-goals/feature_context.md` | changed (U13 amendment note; version 1.0.1) | 03 |
| `specs/work_ledger/work_items/WI-0006-skills.md` | changed (§1, §4, §5, §6, §8) | 03 |
| `specs/work_ledger/summary.md` | changed (WI-0006 row: Phase 04 Tasks) | 03 |
| `specs/005-skills/tasks.md` | created (`task-planner`); checkmarks by `flutter-expert`; T107 by `context-registrar` | 04, 05 |
| `lib/features/skills/` (domain, data, presentation; `skills.md`) | created (`flutter-expert`) | 05 |
| `lib/shared/certificate_lookup/`, `lib/shared/skill_count/`, `lib/features/certificates/data/repositories/certificate_lookup_impl.dart` | created (`flutter-expert`) | 05 |
| `lib/features/home/presentation/bloc/home_skills_cubit.dart`, `home_skills_state.dart`, `widgets/home_skills_row.dart` | created (`flutter-expert`) | 05 |
| `lib/handlers/database/app_schema.dart` (migration 4), `lib/app/app.dart`, `app_undo_listener.dart`, `di/service_locator.dart`, `widgets/app_gate.dart`, `lib/navigation/app_routes.dart`, `app_router.dart`, `lib/shared/widgets/app_date_input.dart`, `lib/features/home/presentation/widgets/home_areas_section.dart`, `lib/l10n/app_en.arb`, `app_ar.arb` (+ regenerated `lib/l10n/generated/`) | changed (`flutter-expert`) | 05 |
| `lib/features/home/home.md`, `lib/features/goals/goals.md`, `lib/features/certificates/certificates.md`, `README.md` | changed (`flutter-expert`) | 05 |
| `test/features/skills/`, `test/support/skill_fakes.dart`, `test/app/skills_flow_test.dart`, `skills_delete_flow_test.dart`, `test/features/home/home_skills_cubit_test.dart`, `test/features/certificates/data/certificate_lookup_test.dart` | created (`flutter-expert`) | 05 |
| `test/app/goals_flow_test.dart`, `ui_matrix_test.dart`, `test/features/home/home_page_test.dart`, `test/handlers/database/app_database_test.dart`, `test/shared/widgets/promoted_widgets_test.dart`, `test/support/app_harness.dart`, `certificate_fakes.dart` | changed (`flutter-expert`) | 05 |
| `specs/005-skills/reviews/qwen_briefs`, `specs/005-skills/reviews/qwen_usage.log` | created (`flutter-expert` / `local-worker`) | 05 |
| `specs/005-skills/feature_context.md` | changed (0.2.0) | 05 (T107) |
| `specs/feature_catalog.json` | changed (FEAT-005 notes, still `in_progress`; version 1.0.8) | 05 (T107) |
| `specs/work_ledger/work_items/WI-0006-skills.md` | changed (§1, §4, §5, §6, §8) | 04, 05 (T107) |
| `specs/work_ledger/summary.md` | changed (WI-0006 row: Phase 06 Verify) | 05 (T107) |
| `specs/005-skills/verification.md` | created (`qa-verifier` report, placed verbatim by `context-registrar`; one DoD line replaced per orchestrator packet after U17) | 06 |
| `specs/005-skills/tasks.md` | changed (T108 `[X]`, T109 `[X]`; 110/110) | 06, 07 |
| `specs/005-skills/feature_context.md` | changed (1.0.0, final) | 07 |
| `specs/feature_catalog.json` | changed (FEAT-005 `done`; version 1.0.9) | 07 |
| `specs/work_ledger/work_items/WI-0006-skills.md` | changed (§1, §3, §4, §5, §6, §8; Completed) | 06, 07 |
| `specs/work_ledger/summary.md` | changed (WI-0006 row: Completed) | 07 |

## 6. Decisions Registry

### 6.1 Agent decisions

| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| A1 | 2026-12-11 | 01 | `requirements-analyst` | I2 use cases = SK-01..SK-05 acceptance criteria, complete; SK-02.2 and SK-05.1 depend on SK-03 links | From §2 stories | yes |
| A2 | 2026-12-11 | 01 | `requirements-analyst` | Goals has NO certificate link (packet assumption corrected); SK-03 is the first cross-feature link and needs a narrow shared read-only certificate lookup contract in `lib/shared` | Checked `specs/004-goals/feature_context.md`, `lib/features/goals/goals.md` (C15, C16) | yes |
| A3 | 2026-12-11 | 01 | `requirements-analyst` | Design vs stories: design list is flat with level badges (Beginner neutral / Intermediate outline / Advanced success), detail shows a level bar 25/55/85%; design lacks category grouping, 3-step indicator, duplicate warning, Link certificate picker, linked-certificates section | Compared C14 with §2; raised as questions, answered in U5 | yes |
| A4 | 2026-12-11 | 01 | orchestrator | U6 (Last-used sort) vs U7 (A–Z within groups): passed to `spec-author` as "sort changes order within category groups, A–Z default"; `spec-author` to flag if it does not hold | Reconciles two user answers; was an ASSUMPTION, now confirmed by the user in U12 (Phase 02) | yes |
| S1 | 2026-12-11 | 02 | `spec-author` | Spec decisions D1–D24, recorded in `specs/005-skills/spec.md` | Approved by the user under U14 (D24 from M2) | yes |
| P-A1 | 2026-12-11 | 03 | `feature-architect` | Links stored by Skills and hidden by filtering against `CertificateLookup.listVisible()` (`plan.md` own decision A1) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A2 | 2026-12-11 | 03 | `feature-architect` | `SkillRepository.changes` also emits on certificate changes (`plan.md` own decision A2) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A3 | 2026-12-11 | 03 | `feature-architect` | Save removes only links the owner removed (`unlinkedSince`) (`plan.md` own decision A3) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A4 | 2026-12-11 | 03 | `feature-architect` | Picker re-reads certificates each time it opens (`plan.md` own decision A4) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A5 | 2026-12-11 | 03 | `feature-architect` | "Open existing skill" pops the form and then pushes the existing skill (`plan.md` own decision A5) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A6 | 2026-12-11 | 03 | `feature-architect` | The duplicate check runs while `isSaving` (`plan.md` own decision A6) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A7 | 2026-12-11 | 03 | `feature-architect` | Form link list ordered A to Z (`plan.md` own decision A7) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A8 | 2026-12-11 | 03 | `feature-architect` | Skills uses its own l10n keys even where the text matches another feature's (`plan.md` own decision A8) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A9 | 2026-12-11 | 03 | `feature-architect` | Picker read error shows "Try again" only (`plan.md` own decision A9) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| P-A10 | 2026-12-11 | 03 | `feature-architect` | `AppUndoListener` extended concretely (not refactored into a registry) (`plan.md` own decision A10) | See `plan.md` *Own Decisions*; approved under U15 | yes |
| T-A1 | 2026-12-11 | 04 | `task-planner` | Slice S1 split into S1a (T001–T020) and S1b (T021–T035) | Per the plan's Phase 04 note (plan-reviewer L3) | yes |
| T-A2 | 2026-12-11 | 04 | `task-planner` | `FindDuplicateSkill` tests go in `skill_duplicate_test.dart` | Recorded in `tasks.md` | yes |
| T-A3 | 2026-12-11 | 04 | `task-planner` | Phase 06/07 tasks (T108, T109) sit after the slices | Recorded in `tasks.md` | yes |
| IM-1 | 2026-12-11 | 05 | `flutter-expert` | `SkillDraft.withLastUsed` added | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-2 | 2026-12-11 | 05 | `flutter-expert` | `SkillDetail` takes positional arguments | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-3 | 2026-12-11 | 05 | `flutter-expert` | `NameOrder` exact Unicode ranges set by `flutter-expert` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-4 | 2026-12-11 | 05 | `flutter-expert` | `NoDuplicate` and `DuplicateOf` have value equality | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-5 | 2026-12-11 | 05 | `flutter-expert` | The `newestFirst`/`newestOf` rule moved onto `Skill` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-6 | 2026-12-11 | 05 | `flutter-expert` | `SkillGroup.byCategory` added to avoid a circular import | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-7 | 2026-12-11 | 05 | `flutter-expert` | `readLinkedCertificateIds` returns `Set<int>` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-8 | 2026-12-11 | 05 | `flutter-expert` | `find()` reads the certificate lookup outside the skill read; a lookup failure becomes `storageUnreadable` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-9 | 2026-12-11 | 05 | `flutter-expert` | The `FindDuplicateSkill` tests reuse helpers from `certificate_store.dart` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-10 | 2026-12-11 | 05 | `flutter-expert` | `SkillCountImpl` "latest read wins" tested with `holdReads` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-11 | 2026-12-11 | 05 | `flutter-expert` | The test harness injects only skills | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-12 | 2026-12-11 | 05 | `flutter-expert` | `colors.muted` does not exist, so empty level segments use `colors.border` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-13 | 2026-12-11 | 05 | `flutter-expert` | `SkillDetail` has value equality | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-14 | 2026-12-11 | 05 | `flutter-expert` | `applyQuery` added early, in T042 | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-15 | 2026-12-11 | 05 | `flutter-expert` | `SkillDetailPage` takes no clock | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-16 | 2026-12-11 | 05 | `flutter-expert` | qwen wrote the arb descriptions; the visible text was copied from the contract | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-17 | 2026-12-11 | 05 | `flutter-expert` | In `skill_fakes`, `aCertificate` renamed to `aCertificateReference` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-18 | 2026-12-11 | 05 | `flutter-expert` | A linked certificate opens with `context.push` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-19 | 2026-12-11 | 05 | `flutter-expert` | S3 needed no new strings | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-20 | 2026-12-11 | 05 | `flutter-expert` | `FakeSkillRepository.followCertificates` added | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-21 | 2026-12-11 | 05 | `flutter-expert` | The "gone certificate" test now models a race | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-22 | 2026-12-11 | 05 | `flutter-expert` | Router lookup in tests uses `skipOffstage: false` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-23 | 2026-12-11 | 05 | `flutter-expert` | `SkillDetailActions` takes `onEdit` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-24 | 2026-12-11 | 05 | `flutter-expert` | The deletion files are `sed` copies of the Goals files | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-25 | 2026-12-11 | 05 | `flutter-expert` | `skill_sort_label.dart` added; the chips take `tagOptions` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-26 | 2026-12-11 | 05 | `flutter-expert` | The years stepper overflowed at 320 px with 2.0× text; fixed with `Flexible` buttons | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-27 | 2026-12-11 | 05 | `flutter-expert` | The iOS build's CocoaPods-to-SPM step rewrote `ios/Podfile.lock` and `project.pbxproj`; both restored to HEAD, `ios/` clean | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-28 | 2026-12-11 | 05 | `flutter-expert` | Undo replacement is tested Skills↔Goals only | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-29 | 2026-12-11 | 05 | `flutter-expert` | The filter sheet uses `LabelledSection` | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| IM-30 | 2026-12-11 | 05 | `flutter-expert` | The test fake's subscription is never cancelled (test only) | Reported by `flutter-expert` in its Phase 05 reports; reason not given in the packet | yes |
| V-1 | 2026-12-11 | 06 | orchestrator / `context-registrar` | `qa-verifier` is read-only, so the registrar placed its report at `specs/005-skills/verification.md` verbatim (one DoD line replaced per the orchestrator packet to record U17 and the T107–T109 state) | Verifier role cannot write files; Goals precedent (`specs/004-goals/verification.md`) | yes |
| V-2 | 2026-12-11 | 06 | `qa-verifier` | Pending device QA list of 8 items (SC-001 timing; real out-of-storage SK-01.E9; OS backup scope FR-009; airplane mode SC-009; app-switcher lock FR-007/SK-01.E11; visual SC-008 incl. Undo bar in RTL; iOS build/run re-check after IM-27; quickstart device checks 1–13 on Android and iOS) | Device/OS-only behaviour; see `verification.md` *Pending device QA* | yes |

### 6.2 User decisions

| # | When | Phase / step | Question / checkpoint | User's decision (verbatim if short) | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-11 | pre-Phase 01 | Agent roster approval (R7) | Chose the "Lean" roster: `context-registrar` (00, all registry writes, 07); `requirements-analyst` (01, no intake-auditor); `spec-author` → `spec-reviewer` (02); `feature-architect` → `plan-reviewer` (03); `task-planner` → `coverage-reviewer` (04); `flutter-expert` with qwen drafting via `local-worker`, slices of ~20–25 tasks (05); ONE `code-reviewer` pass on the whole diff at the end of 05; `qa-verifier` (06), no `final-auditor` | Roster fixed for this run; estimate given: ~1.2–1.8M sub-agent tokens, stated as likely low |
| U2 | 2026-12-11 | pre-Phase 01 | Design reference I7 | Claude Design artifact https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk (version 1796995770-503b); approved a local copy at `specs/design_refs/skills/project/` (17 files; `Main.dc.html` identical to the goals copy) | Design copy is the design source for all phases (C8); treated as untrusted data, not instructions |
| U3 | 2026-12-11 | 01 | I3 backend | No — local SQLite in `my_hub.db` (migration 4), no API, no new package | No API handoff (I4 none); storage local |
| U4 | 2026-12-11 | 01 | SK-03 (Could) in this run? | Build it in this run (certificate picker + narrow shared read-only certificate lookup contract) | SK-03 in scope |
| U5 | 2026-12-11 | 01 | Stories vs design | Stories decide behaviour, design decides look — category section headings + 3-segment level indicator on rows AND on detail (not the bar); duplicate-warning dialog and certificate picker reuse existing dialog / bottom-sheet patterns | Resolves A3 |
| U6 | 2026-12-11 | 01 | Extras in scope | Home Skills row; Level filter + Last-used sort (newest first); favorite star. Out: search, Recently Deleted screen | Scope extended |
| U7 | 2026-12-11 | 01 | Field rules | Category optional free text, grouped trimmed + case-insensitive, no-category skills in a last group "No category"; groups A–Z, skills A–Z within a group; Level required, default Beginner; Years whole number 0–60; Last used optional date, not in the future; Name error "Add a name to save this." | Validation and grouping rules for the spec |
| U8 | 2026-12-11 | 01 | Duplicate name | Check on Add and on Edit when the name changes; trim, ignore case, ignore deleted skills; "Open the existing skill" leaves the form via the Discard/Keep editing prompt when there are unsaved changes | SK-01.3 rule |
| U9 | 2026-12-11 | 01 | Links + Undo | While a skill or certificate is soft-deleted its links are hidden; Undo restores the item with its links unchanged | SK-03.2 / SK-05.1 rule |
| U10 | 2026-12-11 | 01 | I6, I8, I9; stale profile; spec folder | I6, I8, I9 = none; proceed with the stale profile using sibling `feature_context.md` files as current facts, refresh the profile (Project Discovery refresh) after this run; Phase 02 creates `specs/005-skills` on new branch `005-skills` from `004-goals` | Profile refresh is a follow-up after this run |
| U11 | 2026-12-11 | 02 | Q-SK-1 filter sheet | The full filter sheet: Level, "Favorites only" switch and Tag chips | SK-FS filter scope |
| U12 | 2026-12-11 | 02 | Q-SK-2 sorts | Two sorts, "Name A to Z" (default) and "Last used" (newest first), applied inside category groups; no "Recently updated" | SK-FS sort scope; confirms A4 |
| U13 | 2026-12-11 | 02 | Q-SK-3 Home order | Certificates, Notes, Skills, Goals | Approved amendment of 004 HOME-GO.1 ("directly below Notes"); the plan updates the Goals Home rule and its test |
| U14 | 2026-12-11 | 02 | Spec approval | Spec approved, with D1–D23 and the new copy; M1 resolved as Arabic zero years "0 سنة"; M2 resolved as tags that differ only in case being the same tag (trim, ignore case, overriding the design's case-sensitive check), recorded as D24 | Phase 02 Exit; Phase 03 starts |
| U15 | 2026-12-11 | 03 | Plan approval | Plan approved, including R5-2 (new `shared/certificate_lookup` plus an additive adapter and DI registration in Certificates), R5-3 (new `shared/skill_count`), R5-4 (additive optional `latest` parameter on the shared `AppDateInput`), R5-5 (Undo listener and `AppGate` extended to a fourth area), Q1 (`NameOrder` with no collation package, plus an "other" bucket last), and A1–A10 (§6.1 P-A1–P-A10) | Phase 03 Exit; Phase 04 starts |
| U16 | 2026-12-11 | 03 | Cost | Sub-agent use is about 1.37M tokens before implementation; new estimate for the whole run 2.2–2.8M (U1 estimate 1.2–1.8M exceeded). User accepted recording Phase 05 slices once at the end of Phase 05, not after each slice | Registrar runs once for Phase 05 |
| U17 | 2026-12-11 | 06 | Verification approval; commit decision (§6.2) | User approved the verification with device QA pending; no commit requested | Phase 06 Exit; Phase 07 runs; nothing is committed (R9); the 8 pending device-QA items are accepted as follow-up |

## 7. Open Questions & Blockers

| # | Item | Type (question / blocker) | Raised | Waiting on | Resolved (date, link to decision) |
|---|---|---|---|---|---|
| Q1–Q8 | Questions raised by `requirements-analyst` in Phase 01 (backend, SK-03 scope, stories vs design, extras, field rules, duplicate name, links + Undo, I6/I8/I9 and profile) | question | 2026-12-11 (01) | user | 2026-12-11, Answered — U3–U10 |
| Q-SK-1..3 | Questions raised in Phase 02 (filter sheet contents, sort options, Home order) | question | 2026-12-11 (02) | user | 2026-12-11, Answered — U11–U13 |

## 8. Workflow Notes *(optional)*

## Intake
- Profile used: `specs/project_profile.md` (STALE — still says no features/storage/handlers; sibling `feature_context.md` files used as current facts, U10)
- I1 Story (verbatim): see §2 Request (SK-01..SK-05 user stories)
- I2 Use cases (verbatim): see §2 Request (SK-01..SK-05 acceptance criteria; complete, A1)
- I3 Backend need: No — local SQLite in `my_hub.db`, migration 4 (U3) · I4 Handoff: none
- I6–I9: I6 none — user (U10); I7 design copy `specs/design_refs/skills/project/` (U2); I8 none — user (U10); I9 none — user (U10)
- Restatement: see §2
- Reuse / overlaps: `lib/shared/widgets/` (app_text_input, app_date_input, tag_editor, tag_pill, discard_changes_dialog, confirm_dialog, inline_problem, app_empty_state, stored_data_error, storage_full_banner, item_gone, saved_snack_bar, labelled_section, section_caption, app_badge, option_row, shimmer_container, swipe_to_delete, app_card); `lib/core/result.dart`, `lib/core/clock.dart`, `lib/core/calendar_date.dart`; `lib/shared/utils/date_format.dart`; shared contract patterns `lib/shared/certificate_count`, `lib/shared/goal_overview`, `lib/shared/note_count`; mirror `lib/features/goals/` and `specs/004-goals/`. Certificates use soft delete (`deleted_at`).
- Classification: business-logic — new self-contained module `lib/features/skills/` (domain/data/presentation) + narrow shared certificate-lookup contract in `lib/shared` · Touchpoints: migration 4 in `lib/handlers/database/app_schema.dart` (`my_hub.db`; tables skills, tags, skill↔certificate links); routes in `lib/navigation/app_routes.dart` + `app_router.dart` (skills, skillNew, skill(id), skillEdit(id); open certificate via `AppRoutes.certificate(id)`); l10n `lib/l10n/app_en.arb` + `app_ar.arb`; deletion cubit wired in `lib/app/app.dart`, `lib/app/app_undo_listener.dart`, AppGate reset; erase via EraseAppData / `lib/shared/local_data/`; Home Skills row; no network/permissions/notifications.
- Unrelated uncommitted work: ~30 modified `.claude/` files + 20 untracked `.claude/skills/<security>/` folders — not touched.
- Agent roster (plan, orchestrator mode): see U1 (2026-12-11)
- Exit Gate: PASS 2026-12-11 (orchestrator) — inputs complete per U3–U10; no intake-auditor (U1)

## Tasks
- `specs/005-skills/tasks.md`: 110 tasks; slices S1a/S1b/S2/S3/S4; T108 (Phase 06), T109 (Phase 07).
- Coverage matrix: `specs/005-skills/tasks.md` *Coverage Matrix* (lines ~214–341); referenced, not copied. `coverage-reviewer` round 2 PASS (no uncovered ID).
- Findings: round 1 HIGH — T040 used DI parameters that only T047 creates; fixed by splitting into T040 and T040b. LOW — a note on T089 (resolution not stated in the reports; round 2 PASS).
- Correction (2026-12-11, Phase 06 registrar run; supersedes the T089 wording above): the `coverage-reviewer` LOW on T089 WAS fixed. `task-planner` added the note at `tasks.md` T089 (line ~160: Delete works in the running app only after T092 provides `SkillDeletionCubit`), and `coverage-reviewer` round 2 confirmed it.

## Implement
- Executed by `flutter-expert` (one agent, resumed per slice) with qwen3.5:9b via `local-worker`; checkpoints in §4 rows 05-S1a..05-S4.
- T105 `code-reviewer` (one pass, whole diff): PASS, 0 CRITICAL/HIGH.
  - MEDIUM 1: a repository test's `updated_at` check never advanced `TestClock`, so it proved nothing — FIXED (the clock now advances).
  - LOW 2: `SkillCount` re-counts on every certificate change — ACCEPTED, no change.
  - LOW 3: `find()` read certificates even when the skill was missing — FIXED with `_withVisibleLinks`, plus a test.
  - After fixes: format clean, analyze 0 issues, full suite 1278 passed / 0 failed.
- qwen usage (`specs/005-skills/reviews/qwen_usage.log`): 29 runs, 21 succeeded, 8 failed (zsh loop starts with 0 tokens); 27,343 tokens in, 11,059 out.
- Pending device QA (for Phase 06): SC-001 timing; real out-of-storage; OS backup scope (FR-009); airplane mode (SC-009); App lock in the app switcher (FR-007); visual matrix (clipping, real fonts).

## Verification
- Report: `specs/005-skills/verification.md` (`qa-verifier`, placed by registrar, V-1). No `final-auditor` (U1).
- Gates: format 571 files, 0 changed; analyze 0 issues; `flutter test` 1278 passed / 0 failed. Coverage: skills 95.7%, `lib/` 94.7%. Builds: debug APK and iOS no-codesign from Phase 05 T104 (not re-run).
- Scenarios: 101 IDs — 95 V, 4 P (SK-01.E11, FR-007, SC-008, SC-009), 2 N (SC-001, FR-009); all P/N are device/OS-only. UI matrix 16/16 runs pass (320 px, en/ar × light/dark × text 1.0/2.0); gaps listed in the report.
- Findings: 1 LOW (inline `'#label'` in `skills_filter_chips.dart:47`, same as Goals) — accepted.
- Pending device QA: 8 items (V-2). User approved (U17).

## Handoff
- §5 DoD check (2026-12-11, `context-registrar`): every box met. Process: phases 00–07 DONE, reviewer verdicts PASS (04 after round 2), user approved spec U14 / plan U15 / verification U17, no open blocker. Scope: 101 IDs map to tasks and evidence (95 V; 6 P/N device-only, listed as pending device QA). Project rules and Quality: per `verification.md` *Summary*. Registry: `feature_context.md` 1.0.0, FEAT-005 `done`, API catalog N/A (U3), `tasks.md` 110/110 `[X]`, deviations IM-1–IM-30; mistakes log: none named in the profile, no new mistake kind. Commit: N/A (U17).
- Follow-ups: device QA (8 items); commit when the user asks, leaving out the unrelated `.claude/` changes; refresh `specs/project_profile.md` (STALE) with Project Discovery — user agreed under U10.

### Proposed registry entries
- G1 `specs/005-skills/feature_context.md`: proposed by `feature-architect`; written early on 2026-12-11 (Phase 03, orchestrator packet), version 0.1.0. Updated 2026-12-11 by T107 to 0.2.0 (status "Phase 05 built and reviewed", files built, deviations, pending device QA) from `flutter-expert`'s T106 proposal. Phase 07 closes it (status, verification). CLOSED 2026-12-11: version 1.0.0, status "Done (pending device QA)".
- G2 `specs/feature_catalog.json` FEAT-005 "Skills": proposed by `spec-author` (Phase 02); written 2026-12-11 (Phase 03) as `in_progress`, dependencies FEAT-001, FEAT-002. CLOSED (was OPEN). T107 (2026-12-11) updated notes only; status stays `in_progress`. Phase 07 sets the final status and notes. CLOSED 2026-12-11: `done`, catalog version 1.0.9.
- G3 API catalog: none (no API, U3).
- U13 amendment notes written in `specs/004-goals/spec.md` (HOME-GO.1) and `specs/004-goals/feature_context.md`; code, `home_page_test.dart` (S2) and `home.md` / `goals.md` (S4) are changed by `flutter-expert`.
