# WI-0007 Knowledge to learn

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0007` |
| Task name | Knowledge to learn |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | orchestrator |
| Requested by | user |
| Created | 2026-12-12 13:25 |
| Last updated | 2026-12-12 16:45 (Phase 07 Handoff DONE; work item Completed) |
| Related | spec folder `specs/006-knowledge-to-learn/` (assigned for Phase 02); branch `006-knowledge-to-learn` from `005-skills` (`6ca5594`, after committing unrelated `.claude/` & `ios/` changes per U11); nothing committed for this item (`U14`: user chose NOT to commit); previous item `WI-0006`; design reference local copy `specs/design_refs/skills/project/` (U2) |

## 2. Task Description

**Request (verbatim):**
> Task: Build Knowledge to learn feature
> - you will work on this feature as an orchestrator @[.claude/skills/agentic-orchestration]
> - you will run this workflow @[.claude/workflows/build_new_feature]
> - you must read and pass this userstories withn the workflow:
> * KL-01: Add a topic to learn
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to save something I want to learn with its resources, so that I have a learning backlog.
>
> Acceptance criteria:
> 1. Given I am on To learn, when I tap "Add topic", then a form opens with Title, Source, What to cover, Resource links, Priority, Review on date and Tags; the stage is set to To learn.
> 2. Given I added a resource link, when it is not a valid http or https URL, then that link shows an inline error and cannot be saved.
> 3. Given Title is empty, when I tap Save, then nothing is saved and Title shows an inline error.
> 4. Given the form is valid, when I tap Save, then the topic is stored and appears under To learn.
>
> *KL-02: View the learning backlog
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to see my learning topics by stage, so that I know what to study next.
>
> Acceptance criteria:
> 1. Given I have topics, when I open To learn, then I see tabs To learn, Learning and Learned; each tab is sorted by priority (high first), then by Review on date.
> 2. Given a topic is listed, when I look at its row, then it shows title, a priority badge, the number of resource links and the Review on date.
>
> KL-03: Track learning progress
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to move a topic through To learn, Learning and Learned and keep notes, so that I can see what I have learned.
>
> Acceptance criteria:
> 1. Given I am on a topic's detail screen, when I change its stage, then it moves to the matching tab; the date of the change is recorded.
> 2. Given I am on a topic's detail screen, when I add learning notes and save, then the notes are stored with the topic.
> 3. Given the topic has resource links, when I tap one, then it opens in the device browser.
>
> * KL-04: Edit or delete a topic
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to edit or delete a learning topic, so that the backlog stays current.
>
> Acceptance criteria:
> 1. Given I am on a topic's detail screen, when I tap Edit, change fields and tap "Save changes", then the changes are stored and Updated at is set to now.
> 2. Given I am on a topic's detail screen, when I tap Delete and confirm, then the topic moves to Recently Deleted; an Undo option shows for 5 seconds.
>
> * KL-05: Turn a learned topic into a skill
> Priority: Could | Release: Release 3
>
> User story:
> As the owner, I want to turn a learned topic into a skill, so that my skills list grows as I learn.
>
> Acceptance criteria:
> 1. Given I set a topic's stage to Learned, when it is saved, then I am offered "Add as skill".
> 2. Given I tapped "Add as skill", when the skill form opens, then Name and Notes are pre-filled from the topic; Level defaults to Beginner.
> 3. Given I saved the new skill, when it is stored, then the topic stays under Learned and shows a link to the skill.
>
> - this is the design you must follow from claude design : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed, if you can't access the link then use chrome tap

**Restatement:** Build the "To learn" (Knowledge to learn) feature so the owner can save topics to learn with their source, what to cover, validated http/https resource links, priority, review date, and tags, and view them across three stage tabs (To learn, Learning, Learned) sorted by priority then review date. On a topic's detail screen, the owner can change its stage (recording the change date), save learning notes, open resource links in the device browser, edit fields, and soft-delete with a 5-second Undo; plus KL-05 (Could, included in this run), turning a Learned topic into a linked Skill pre-filled from the topic. (`requirements-analyst`, Phase 01)

**Out of scope:** in-list search; Settings > Recently Deleted screen (soft delete + 5-second Undo snackbar only, matching features 002–005); backend/API.

## 3. Status

**Current status:** `Completed` <!-- Initiated | In Progress | Blocked | Failed | Completed -->

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-12 13:25 | — → Initiated | Work item created (Phase 00 Ledger; no unfinished item in `summary.md`, WI-0001..WI-0006 all Completed) | orchestrator |
| 2026-12-12 13:30 | Initiated → In Progress | User approved Lean roster (U1) and local design copy (U2); Phase 01 Intake started | orchestrator |
| 2026-12-12 13:35 | In Progress → Blocked | Phase 01 Intake awaiting user answers to batched questions Q1–Q8 (I3 backend, KL-05 scope, design-vs-story rules, extras, field/stage rules, I6/I8/I9, stale profile & branch) | orchestrator |
| 2026-12-12 13:38 | Blocked → In Progress | User answered Q1–Q8 (U3–U11); Phase 01 Intake Exit Gate PASS; Phase 02 Specify started on branch `006-knowledge-to-learn` | orchestrator |
| 2026-12-12 13:47 | In Progress → Blocked | Phase 02 Specify `spec-reviewer` Round 1 PASS (0 CRITICAL/HIGH, 1 MEDIUM, 3 LOW); awaiting user checkpoint approval of `spec.md` and D1–D18 | orchestrator |
| 2026-12-12 13:55 | Blocked → In Progress | User approved `spec.md` and D1–D18 (U12), carrying M1/L1–L3 into Phase 03; Phase 02 DONE; Phase 03 Plan started | orchestrator |
| 2026-12-12 14:10 | In Progress → Blocked | Phase 03 Plan `plan-reviewer` Round 1 PASS (0 CRITICAL/HIGH, 1 MEDIUM, 3 LOW); awaiting user checkpoint approval of plan, R5-1..R5-6, and A1–A11 | orchestrator |
| 2026-12-12 14:15 | Blocked → In Progress | User approved Phase 03 Plan, R5-1..R5-6, A1–A11, and carrying P-M1/P-L1–L3 (U13); Phase 03 DONE; Phase 04 Tasks started | orchestrator |
| 2026-12-12 16:35 | In Progress → Blocked | Phase 06 Verify `qa-verifier` PASS (1524 passed, 98.1% Learning coverage, 97 V / 8 P / 2 N, 9 pending device QA); awaiting user checkpoint approval & commit decision | orchestrator |
| 2026-12-12 16:40 | Blocked → In Progress | User approved verification accepting 9 pending device QA items as follow-up and chose NOT to commit (U14); Phase 06 DONE; Phase 07 Handoff started (`context-registrar`) | orchestrator |
| 2026-12-12 16:45 | In Progress → Completed | Phase 07 Handoff DONE; §5 DoD met with evidence (`specs/006-knowledge-to-learn/verification.md`); 9 items pending device QA accepted by user (U14); nothing committed (U14) | context-registrar |

## 4. Progress

**Resume point:** none — work item Completed 2026-12-12. Follow-ups: device QA (9 items in `specs/006-knowledge-to-learn/verification.md` *Pending device QA*); commit when the user asks (U14); refresh stale `specs/project_profile.md` via Project Discovery (U10).

| # | Phase / step | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | orchestrator | DONE | — | 2026-12-12 | 2026-12-12 | `specs/work_ledger/work_items/WI-0007-knowledge-to-learn.md`, `specs/work_ledger/summary.md` |
| 01 | Intake | `requirements-analyst` (no `intake-auditor`, U1) | DONE | Exit Gate PASS (orchestrator, 2026-12-12): inputs complete per U3–U11; no `intake-auditor` (U1) | 2026-12-12 | 2026-12-12 | §2 restatement, §6.1 A1–A5, §6.2 U3–U11, §7 Q1–Q8 resolved, §8 *Intake* |
| 02 | Specify | `spec-author` / `spec-reviewer` | DONE | `spec-reviewer` round 1: PASS (0 CRITICAL/HIGH, 1 MEDIUM M1, 3 LOW L1–L3 carried to Phase 03); User approved (U12) | 2026-12-12 | 2026-12-12 | `specs/006-knowledge-to-learn/spec.md`, `checklists/requirements.md` (8 user stories, FR-001–FR-012, SC-001–SC-010, D1–D18) |
| 03 | Plan | `feature-architect` / `plan-reviewer` | DONE | `plan-reviewer` round 1: PASS (0 CRITICAL/HIGH, 1 MEDIUM P-M1, 3 LOW P-L1–L3 carried to Phase 04/05); User approved (U13) | 2026-12-12 | 2026-12-12 | `specs/006-knowledge-to-learn/{plan,research,data-model,quickstart}.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md`; R5-1..R5-6 & A1–A11 approved |
| 04 | Tasks | `task-planner` / `coverage-reviewer` | DONE | `coverage-reviewer` round 1: FAIL (2 HIGH, 1 MEDIUM, 2 LOW — all 5 fixed); round 2: PASS (0 findings, 0 uncovered IDs) | 2026-12-12 | 2026-12-12 | `specs/006-knowledge-to-learn/tasks.md` (105 tasks `T001`–`T105`, slices S1a/S1b/S2/S3/S4 + T104–T105, Coverage Matrix) |
| 05 | Implement | `flutter-expert` (+ `local-worker`) / `code-reviewer` (1 pass, U1) | DONE | `T101` `code-reviewer` (full diff): PASS (0 CRITICAL/HIGH/MEDIUM, 1 LOW — fixed + tested) | 2026-12-12 | 2026-12-12 | `T001`–`T103` `[X]`; format 670/0 changed, analyze 0 issues, full suite 1524 passed / 0 failed, debug APK & iOS `--no-codesign` green; deviations `IM-1`–`IM-2` |
| 05-S1a | Slice S1a (`T001`–`T021`) | `flutter-expert` | DONE | Checkpoint PASS: format 0 changed, analyze 0 issues, 326 tests passed, 0 cross-feature imports | 2026-12-12 | 2026-12-12 | Shared contracts, SkillLookupImpl, migration 5, Learning domain core |
| 05-S1b | Slice S1b (`T022`–`T034`) | `flutter-expert` | DONE | Checkpoint PASS: format 0 changed, analyze 0 issues, 371 tests passed, 0 cross-feature imports | 2026-12-12 | 2026-12-12 | Query/sorting, repo, 13 use cases, SQLite datasource, LearningCountImpl (`IM-1`) |
| 05-S2 | Slice S2 (`T035`–`T060`) | `flutter-expert` | DONE | Checkpoint PASS: format 0 changed, analyze 0 issues, full suite 1428 passed, 0 cross-feature imports | 2026-12-12 | 2026-12-12 | 44 EN/AR l10n keys, routes, list/detail/Home cubits & UI, DI, Home 5th row (`IM-2`) |
| 05-S3 | Slice S3 (`T061`–`T081`) | `flutter-expert` | DONE | Checkpoint PASS: format 0 changed, analyze 0 issues, full suite 1464 passed, 0 cross-feature imports | 2026-12-12 | 2026-12-12 | Add/Edit form, additive Skills pre-fill/return hook (M1/R5-3), KL-05 prompt (`P-M1`/`L2`/`P-L2`), `learning_flow_test.dart` |
| 05-S4 | Slice S4 (`T082`–`T103`) | `flutter-expert` / `code-reviewer` | DONE | `T100` builds green (APK + iOS `--no-codesign`); `T101` `code-reviewer` PASS (1 LOW fixed → 1524 passed) | 2026-12-12 | 2026-12-12 | Delete/5-area Undo (`R5-5`), Filter & sort (`KL-FS`), 16-run UI matrix + Arabic CLDR plurals, docs, `T101`–`T103` `[X]` |
| 06 | Verify | `qa-verifier` (no `final-auditor`, U1) | DONE | `qa-verifier`: PASS (0 CRITICAL/HIGH/MEDIUM, 3 LOW); User approved (U14) | 2026-12-12 | 2026-12-12 | `specs/006-knowledge-to-learn/verification.md`: format 670/0, analyze 0, 1524 passed, Learning 98.1% / `lib/` 95.3%; 107 IDs (97 V, 8 P, 2 N); 16/16 UI matrix + Arabic CLDR; 9 pending device QA accepted (U14) |
| 07 | Handoff | `context-registrar` | DONE | §5 DoD check: every box met (see §8 *Handoff*); user reviews final report | 2026-12-12 | 2026-12-12 | `feature_context.md` 1.0.0 (Done, pending device QA); `feature_catalog.json` FEAT-006 `done` (1.0.10, JSON valid); API catalog N/A (U3); `tasks.md` T104–T105 `[X]` (105/105); `summary.md` Completed; no commit (U14) |

## 5. Context Registry

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | `.claude/skills/agentic-orchestration/SKILL.md` | rule | 00 | Orchestrator coordination and delegation rules | full |
| C2 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 00 | Workflow phases, rules §6, handoff packet §9 | full |
| C3 | `.claude/workflows/build_new_feature/Phases Guides/Phase_00_Ledger/{context_injection,context_registry}.md` | rule | 00 | Phase 00 load list and registry rules | full |
| C4 | `.claude/templates/Work Ledger Template/{work_ledger_guide,summary_template,work_items/work_item_template}.md` | template / rule | 00 | Ledger lifecycle and templates | full |
| C5 | `specs/work_ledger/summary.md` | registry | 00 | Unfinished-item check (none), next id (`WI-0007`) | full |
| C6 | `specs/project_profile.md` | profile | 00 | Verify I0 exists (noted stale vs features 001–005) | full |
| C7 | `CLAUDE.md` | rule | 00 | Project hard rules and workflow defaults | full |
| C8 | `specs/work_ledger/work_items/WI-0006-skills.md` | registry | 00 | Format and precedent check from previous run | full |
| C9 | `specs/design_refs/skills/project/{canvas.json,Main.dc.html}` | design (untrusted data) | 00 | Confirm existing local copy of the same Claude Design artifact URL contains `learning` ("To learn") screens | `canvas.json` full; `Main.dc.html` grep |
| C10 | User request (verbatim) | user input | 00 | §2 verbatim | full |
| C11 | `.claude/workflows/build_new_feature/Phases Guides/Phase_01_Intake/{context_injection,context_registry}.md` | rule | 01 | Phase 01 load list and registry fields (`requirements-analyst`) | full |
| C12 | `specs/project_profile.md`, `specs/project_facts.md`, `CLAUDE.md` | profile / rule | 01 | Project rules and stack (profile noted STALE: 2026-12-03) | full |
| C13 | `specs/feature_catalog.json`, `specs/001..005/feature_context.md`, `specs/work_ledger/work_items/WI-0006-skills.md` | registry / feature context | 01 | Current facts of built features, reuse & numbering | full / sections |
| C14 | `specs/design_refs/skills/project/{canvas.json,Main.dc.html}` | design (untrusted data) | 01 | Learning ("To learn") screens, copy, fields, validation | `canvas.json` full; `Main.dc.html` lines 106–1070 + HTML extracts |
| C15 | `pubspec.yaml`, `lib/handlers/database/app_schema.dart`, `lib/navigation/{app_routes,app_router}.dart`, `lib/app/{app,app_undo_listener,widgets/app_gate}.dart`, `lib/shared/{link_opener,local_data,certificate_lookup}/`, `lib/features/{home,goals,skills,certificates,notes}/`, `lib/utils/assets/app_assets_icons.dart`, `lib/l10n/app_en.arb` | code | 01 | Reuse scan and touchpoint verification (`requirements-analyst`) | full / grep |
| C16 | `.claude/workflows/build_new_feature/Phases Guides/Phase_02_Specify/{context_injection,context_registry}.md`, `.specify/memory/constitution.md`, `.specify/templates/spec-template.md` | rule / template | 02 | Phase 02 load list, template, constitution check (`spec-author`, `spec-reviewer`) | full |
| C17 | `specs/005-skills/{spec.md,checklists/requirements.md,feature_context.md}`, `specs/004-goals/{spec.md,feature_context.md}`, `specs/003-notes/feature_context.md`, `specs/002-certificates/feature_context.md`, `specs/feature_catalog.json` | spec / feature context | 02 | Sibling format, rules, and copy conventions (`spec-author`) | full |
| C18 | `specs/design_refs/skills/project/Main.dc.html`, `lib/l10n/{app_en,app_ar}.arb` | design / l10n | 02 | Design visual/copy source and l10n reuse check (`spec-author`, `spec-reviewer`) | full |
| C19 | `specs/006-knowledge-to-learn/{spec.md,checklists/requirements.md}` | spec | 02 | Independent spec review (`spec-reviewer`) | full |
| C20 | `.claude/workflows/build_new_feature/Phases Guides/Phase_03_Plan/{context_injection,context_registry}.md`, `.specify/templates/plan-template.md`, `.claude/rules/{clean-code,mobile-clean-architecture}.md` | rule / template | 03 | Phase 03 load list, rules check, plan format (`feature-architect`, `plan-reviewer`) | full |
| C21 | `specs/005-skills/{plan,research,data-model,quickstart}.md`, `specs/005-skills/contracts/*`, `specs/004-goals/{plan,data-model}.md` | sibling plan | 03 | Patterns to mirror (`feature-architect`) | full |
| C22 | `pubspec.yaml`, `lib/handlers/database/*`, `lib/navigation/*`, `lib/app/*`, `lib/features/{home,skills,certificates,goals,notes}/*`, `lib/shared/{certificate_lookup,skill_count,link_opener,widgets}/*`, `lib/utils/assets/app_assets_icons.dart`, `lib/l10n/{app_en,app_ar}.arb`, `test/support/*`, `test/features/home/home_page_test.dart` | code | 03 | Verified actual codebase APIs, reuse, migration 5, Skills hook, and l10n keys (`feature-architect`; `plan-reviewer` spot-checked) | full / targeted |
| C23 | `specs/006-knowledge-to-learn/{plan,research,data-model,quickstart}.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md` | plan | 03 | Independent plan review (`plan-reviewer`) | full |
| C24 | `.claude/workflows/build_new_feature/Phases Guides/Phase_04_Tasks/{context_injection,context_registry}.md`, `.specify/templates/tasks-template.md`, `specs/005-skills/tasks.md`, `test/app/ui_matrix_test.dart` | rule / sibling tasks | 04 | Phase 04 load list, format reference, UI matrix shape (`task-planner`) | full / sections |
| C25 | `specs/006-knowledge-to-learn/tasks.md` | tasks | 04 | Independent coverage audit Round 1 & Round 2 (`coverage-reviewer`) | full |
| C26 | `specs/006-knowledge-to-learn/{spec,plan,tasks,quickstart}.md`, `test/features/learning/**`, `test/features/skills/**`, `test/features/home/**`, `test/app/**`, `lib/features/learning/**` | spec / code / tests | 06 | Full verification and AC-to-test evidence mapping (`qa-verifier`) | full / targeted |
| C27 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` (§5, §6, Phase 07, §10, §11), `Phases Guides/Phase_07_Handoff/{context_injection,context_registry}.md`, `.claude/templates/{feature_context_template.md,Work Ledger Template/work_ledger_guide.md}` | rule / template | 07 | Phase 07 DoD, registry write rules, ledger close (`context-registrar`) | full |
| C28 | `specs/work_ledger/{work_items/WI-0007-knowledge-to-learn.md,work_items/WI-0006-skills.md,summary.md}`, `specs/006-knowledge-to-learn/{spec,plan,tasks,verification}.md`, `specs/005-skills/feature_context.md`, `specs/feature_catalog.json`, `lib/features/learning/learning.md` | registry / spec / verification | 07 | Authoritative facts for `feature_context.md`, `FEAT-006`, DoD check, and final report (`context-registrar`) | full |
| C29 | `specs/project_profile.md` | profile | 07 | Confirmed no project memory / mistakes log named ("Mistakes log: not found") (`context-registrar`) | full |

**Produced artifacts** (files this task created or changed):

| Path | Created / changed | Phase / step |
|---|---|---|
| `specs/work_ledger/work_items/WI-0007-knowledge-to-learn.md` | created | 00 |
| `specs/work_ledger/summary.md` | changed (new row WI-0007) | 00 |
| `specs/006-knowledge-to-learn/spec.md` | created (`spec-author`) | 02 |
| `specs/006-knowledge-to-learn/checklists/requirements.md` | created (`spec-author`) | 02 |
| `specs/006-knowledge-to-learn/{plan,research,data-model,quickstart}.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md` | created (`feature-architect`) | 03 |
| `specs/006-knowledge-to-learn/tasks.md` | created (`task-planner`); `T001`–`T103` marked `[X]` (`flutter-expert`) | 04, 05 |
| `lib/shared/skill_lookup/`, `lib/shared/learning_count/`, `lib/features/skills/data/repositories/skill_lookup_impl.dart` | created (`flutter-expert`) | 05 |
| `lib/features/learning/` (`domain`, `data`, `presentation`, `learning.md`) | created (`flutter-expert`) | 05 |
| `lib/features/home/presentation/{bloc/home_learning_{cubit,state}.dart,widgets/home_learning_row.dart}` | created (`flutter-expert`) | 05 |
| `lib/handlers/database/app_schema.dart` (migration 5), `lib/features/skills/presentation/{bloc/skill_form_bloc,pages/skill_form_page}.dart`, `lib/app/{app,app_undo_listener,widgets/app_gate,di/service_locator}.dart`, `lib/navigation/{app_routes,app_router}.dart`, `lib/features/home/presentation/widgets/home_areas_section.dart`, `lib/l10n/{app_en,app_ar}.arb` (+ regenerated `lib/l10n/generated/`), `lib/features/{home/home.md,skills/skills.md}`, `README.md` | changed (`flutter-expert`) | 05 |
| `test/support/learning_fakes.dart`, `test/features/skills/data/skill_lookup_test.dart`, `test/features/learning/**`, `test/features/home/home_learning_cubit_test.dart`, `test/app/{learning_flow_test,learning_delete_flow_test}.dart` | created (`flutter-expert`) | 05 |
| `test/handlers/database/app_database_test.dart`, `test/support/{app_harness,certificate_fakes}.dart`, `test/features/home/home_page_test.dart`, `test/features/skills/presentation/skill_form_{bloc,page}_test.dart`, `test/app/{goals_flow_test,ui_matrix_test}.dart` | changed (`flutter-expert`) | 05 |
| `specs/006-knowledge-to-learn/verification.md` | created (`qa-verifier` report saved verbatim by orchestrator per Phase 06 G1) | 06 |
| `specs/006-knowledge-to-learn/feature_context.md` | created (1.0.0, final, `Done (pending device QA)`) (`context-registrar`) | 07 |
| `specs/feature_catalog.json` | changed (`FEAT-006` added, `status: "done"`, version `1.0.10`, valid JSON) (`context-registrar`) | 07 |
| `specs/006-knowledge-to-learn/tasks.md` | changed (`T104`, `T105` marked `[X]`; 105/105) (`context-registrar`) | 07 |
| `specs/work_ledger/work_items/WI-0007-knowledge-to-learn.md` | changed (§1, §3, §4, §5, §8; status `Completed`) (`context-registrar`) | 07 |
| `specs/work_ledger/summary.md` | changed (`WI-0007` row `Completed` / `—`) (`context-registrar`) | 07 |

## 6. Decisions Registry

### 6.1 Agent decisions

| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| A1 | 2026-12-12 | 01 | `requirements-analyst` | I2 use cases = KL-01..KL-05 acceptance criteria, complete; KL-05 is `Could / Release 3` and requires user scope confirmation | From §2 stories | yes |
| A2 | 2026-12-12 | 01 | `requirements-analyst` | Design vs stories gap identified: `Main.dc.html` omits stages, stage tabs, stage-change date, separate learning notes, link count on rows, and KL-05; adds Home row, favorite star, search, filter & sort sheet, Recently Deleted screen; link error says `https://` vs KL-01.2 `http`/`https` | Compared `Main.dc.html` with §2; raised in Q3–Q6 | yes |
| A3 | 2026-12-12 | 01 | `requirements-analyst` | `url_launcher: ^6.3.3` and `lib/shared/link_opener/` (`LinkOpener` / `DeviceLinkOpener`) already exist and satisfy KL-03.3 with zero new packages/permissions | Inspected `pubspec.yaml` and `lib/shared/link_opener/` | yes |
| A4 | 2026-12-12 | 01 | `requirements-analyst` | KL-05 requires additive pre-fill + return-created-skill-id support on Skills' new-skill flow and a narrow `lib/shared/skill_lookup/` contract | Inspected `lib/features/skills/presentation/{pages/skill_form_page.dart,bloc/skill_form_bloc.dart}` and `lib/shared/certificate_lookup/` | yes |
| A5 | 2026-12-12 | 01 | `requirements-analyst` | `specs/project_profile.md` is stale (2026-12-03); branch is `005-skills` (`94b2582`); next spec folder is `specs/006-knowledge-to-learn/`; unrelated uncommitted changes exist in `.claude/` and `ios/` | Checked `git status`, `git branch`, `specs/` | yes |
| S1 | 2026-12-12 | 02 | `spec-author` | Spec own design decisions D1–D18 recorded in `specs/006-knowledge-to-learn/spec.md` (approved under U12) | Fills underspecified UX details without expanding scope | yes |
| P1 | 2026-12-12 | 03 | `feature-architect` | Plan own technical decisions A1–A11 and Complexity Tracking exceptions E1–E6 recorded in `specs/006-knowledge-to-learn/plan.md` (approved under U13; resolves spec notes M1, L1–L3) | Clean boundaries (`lib/features/learning/`, `lib/shared/{skill_lookup,learning_count}/`), zero new packages/permissions, zero edits to shared widgets | yes |
| T1 | 2026-12-12 | 04 | `task-planner` | Task decomposition decisions T-A1..T-A5: S1 split into S1a (21) & S1b (13); serialized DI/router/detail edits; optional `onAddAsSkill` on `LearningTopicDetailView`/`LearningLinkedSkillSection` in S2; 16-run UI matrix + Arabic CLDR plural test; all 4 `plan-reviewer` notes (`P-M1`, `P-L1`–`P-L3`) baked into tasks | Clean compilable slices, zero forward references | yes |
| IM-1 | 2026-12-12 | 05-S1b | `flutter-expert` | `LearningTopicLocalDatasource.updateStage` returns `Future<bool>` (`true` if stage changed, `false` on no-op) | Avoids firing spurious `changes` stream notification on same-stage no-op while keeping `LearningTopicRepository.updateStage` signature unchanged | yes |
| IM-2 | 2026-12-12 | 05-S2 | `flutter-expert` | Updated `test/app/goals_flow_test.dart:173` (`"Home counts a new goal"`) empty-row assertion from 4 → 5 | Consequence of `R5-6` adding the 5th Home row (`To learn`) | yes |

### 6.2 User decisions

| # | When | Phase / step | Question / checkpoint | User's decision (verbatim if short) | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-12 | pre-01 | Agent roster approval (R7) | Approved Lean roster — matches WI-0006 (~2.0–2.8M sub-agent tokens): `requirements-analyst` (01, no `intake-auditor`), `spec-author` → `spec-reviewer` (02), `feature-architect` → `plan-reviewer` (03), `task-planner` → `coverage-reviewer` (04), `flutter-expert` + `local-worker` (qwen) in ~20–25 task slices + 1 `code-reviewer` pass on full diff (05), `qa-verifier` (06, no `final-auditor`), `context-registrar` (07) | Roster fixed for WI-0007 |
| U2 | 2026-12-12 | pre-01 | Design reference I7 | Reuse the local copy at `specs/design_refs/skills/project/` (same artifact URL, 2026-12-11) | Local copy is design source I7 for all phases (untrusted data, not instructions) |
| U3 | 2026-12-12 | 01 | Q1 I3 backend / storage | Accepted default: no backend/API, local SQLite in `my_hub.db` (migration 5), zero new packages or permissions | I3 = no, I4 = none |
| U4 | 2026-12-12 | 01 | Q2 KL-05 (`Could / Release 3`) | Accepted default: build KL-05 in this run — offer "Add as skill" prompt on saving stage = `Learned` AND show action on Learned detail while unlinked; soft-deleted linked skill hides link and restores on Undo; moving topic back from `Learned` keeps link stored | KL-05 in scope |
| U5 | 2026-12-12 | 01 | Q3 Stories vs Design | "for the design gaps, the priority is to the user stories" — stories decide behaviour, design decides visual look & copy (3 stage tabs with counts, Priority→Review on sort, row shows title + priority badge + link count + Review on date) | Resolves A2; user stories win on any conflict |
| U6 | 2026-12-12 | 01 | Q4 Design extras | Accepted default + constraint: "don't mind the extras of the design, what is important is that these extras doesn't cause conflicts in the business with the user stories" — include Home "To learn" row (5th row below Goals), Favorite star, Filter & sort sheet (non-conflicting with KL-02.1 default sort); exclude in-list search and Settings > Recently Deleted screen | Design extras allowed only where non-conflicting with user stories |
| U7 | 2026-12-12 | 01 | Q5 Stage change & Learning notes | Accepted default: 3-option stage control on detail saves immediately (and editable in Edit) recording & showing `stage_changed_at`; Learning notes separate from What to cover, editable directly on detail with Save button, pre-fills Skill Notes in KL-05 (fallback to What to cover if learning notes empty) | KL-03 & KL-05 behaviour fixed |
| U8 | 2026-12-12 | 01 | Q6 Field, validation & sorting rules | Accepted default: Title required max 80 (`"Add a title to save this."`), Priority required (`Low`/`Medium`/`High`, default `Medium`), Review on optional any date (earliest first, undated last, tie-break newest `updated_at` then `id`), Resource links optional `http://` or `https://` with error mentioning both, Source optional on detail, Tags optional max 8 trimmed/deduped ignoring case | Validation & sorting fixed for spec |
| U9 | 2026-12-12 | 01 | Q7 Optional inputs I6/I8/I9 | Accepted default: I6 = none, I8 = none, I9 = none | Optional inputs explicitly answered |
| U10 | 2026-12-12 | 01 | Q8 Stale profile & branch | Accepted default: proceed with stale `specs/project_profile.md` using sibling `feature_context.md` files (`001`–`005`) as current facts (refresh after this run); create `specs/006-knowledge-to-learn/` on branch `006-knowledge-to-learn` from `005-skills` | Branch & folder fixed; profile refresh is follow-up |
| U11 | 2026-12-12 | 01 | Unrelated uncommitted work | "for the unrelated works, it's ok you can commit them and continue your current task" | Committed `.claude/` and `ios/` on `005-skills` at `6ca5594` before branching `006-knowledge-to-learn` |
| U12 | 2026-12-12 | 02 | Spec approval (Phase 02 checkpoint) | Approved `spec.md` (D1–D18) and proceed straight to Phase 03 Plan, carrying M1/L1–L3 into the plan | Phase 02 DONE; Phase 03 Plan started |
| U13 | 2026-12-12 | 03 | Plan approval (Phase 03 checkpoint) | Approved plan, R5-1..R5-6, A1–A11, and carrying P-M1/P-L1–L3; proceed through Phase 04 Tasks and Phase 05 Implement | Phase 03 DONE; Phase 04 Tasks started |
| U14 | 2026-12-12 | 06 | Verification approval & commit decision (R9) | Approved `verification.md` accepting 9 pending device QA items as follow-up; do NOT commit (leave changes uncommitted on branch `006-knowledge-to-learn` for review) | Phase 06 DONE; Phase 07 Handoff runs without commit |

## 7. Open Questions & Blockers

| # | Item | Type (question / blocker) | Raised | Waiting on | Resolved (date, link to decision) |
|---|---|---|---|---|---|
| Q0-1 | Agent roster approval for orchestrator mode (R7) | blocker | 2026-12-12 (pre-01) | user | 2026-12-12, U1 |
| Q0-2 | Confirm whether local Claude Design copy `specs/design_refs/skills/project/` (same URL, downloaded 2026-12-11, contains `learning` / "To learn" screens) is current for I7 | question | 2026-12-12 (pre-01) | user | 2026-12-12, U2 |
| Q1–Q8 | Phase 01 Intake batched questions: I3 backend (Q1), KL-05 scope (Q2), stories vs design (Q3), design extras (Q4), stage change & learning notes on detail (Q5), field/validation/sorting rules (Q6), optional inputs I6/I8/I9 (Q7), stale profile & branch `006-knowledge-to-learn` (Q8) | blocker | 2026-12-12 (01) | user | 2026-12-12, Answered — U3–U11 |

## 8. Workflow Notes

## Intake
- Profile used: `specs/project_profile.md` (updated 2026-12-03 — STALE; sibling `feature_context.md` files `001`–`005` used as current facts, U10)
- I1 Story (verbatim): see §2 Request (`KL-01`..`KL-05` user stories)
- I2 Use cases (verbatim): see §2 Request (`KL-01`..`KL-05` acceptance criteria; complete, A1)
- I3 Backend need: No — local SQLite in `my_hub.db`, migration 5 (U3) · I4 Handoff: none
- I6–I9: I6 none — user (U9); I7 local Claude Design copy `specs/design_refs/skills/project/` (U2, untrusted data); I8 none — user (U9); I9 none — user (U9)
- Restatement: see §2
- Reuse / overlaps: `lib/shared/link_opener/` (`LinkOpener`/`DeviceLinkOpener`, `url_launcher: ^6.3.3` already in `pubspec.yaml`); `lib/shared/widgets/` (`app_text_input`, `app_date_input`, `tag_editor`, `tag_pill`, `confirm_dialog`, `discard_changes_dialog`, `inline_problem`, `app_empty_state`, `stored_data_error`, `storage_full_banner`, `item_gone`, `saved_snack_bar`, `labelled_section`, `section_caption`, `app_badge`, `option_row`, `shimmer_container`, `app_card`, `today_builder`, `layout/app_page`); `lib/core/{result,clock,calendar_date}.dart`; `lib/shared/utils/{date_format,typed_text_direction}.dart`; `AppAssetsIcons.bookOpen`; `GoalStatusTabs` pattern (`lib/features/goals/presentation/widgets/goal_status_tabs.dart`); `lib/shared/certificate_lookup/` pattern + `lib/shared/*_count/` pattern; `lib/features/skills/presentation/{pages/skill_form_page.dart,bloc/skill_form_bloc.dart}` for KL-05.
- Classification: business-logic — new self-contained feature module under `lib/features/` (`domain/data/presentation`) + narrow shared count contract in `lib/shared/` for Home + narrow shared skill-lookup/create contract in `lib/shared/` for KL-05 · Touchpoints: DB migration 5 in `lib/handlers/database/app_schema.dart`; routes in `lib/navigation/{app_routes,app_router}.dart`; l10n in `lib/l10n/{app_en,app_ar}.arb`; app-wide deletion/Undo (`service_locator.dart`, `app.dart`, `app_undo_listener.dart`, `app_gate.dart`); Home row (`home_areas_section.dart`); additive Skills new-skill pre-fill/return hook (`skill_form_page.dart`, `skill_form_bloc.dart`, `app_router.dart`) + `lib/shared/skill_lookup/`; reuse `lib/shared/link_opener/` (zero new packages/permissions).
- Agent roster (plan, orchestrator mode): Lean roster approved 2026-12-12 (U1).
- Exit Gate: PASS 2026-12-12 (orchestrator) — all required & optional inputs complete (U2–U11), verbatim stories preserved, reuse scan recorded; no `intake-auditor` per U1.

## Tasks
- `specs/006-knowledge-to-learn/tasks.md`: **105 contiguous tasks** (`T001`–`T105`); slices S1a (`T001`–`T021`), S1b (`T022`–`T034`), S2 (`T035`–`T060`), S3 (`T061`–`T081`), S4 (`T082`–`T103`); `T104` = Phase 06 Verify, `T105` = Phase 07 Handoff.
- Coverage Matrix: `specs/006-knowledge-to-learn/tasks.md` lines 221–359 (referenced, not copied) — **0 uncovered IDs** across all 133 spec/plan/contract/review IDs.
- `coverage-reviewer` Round 1: FAIL (2 HIGH: `T040`/`T041` forward ref on query methods, missing `T037`/`T038` `depends:`; 1 MEDIUM: `T028`/`T047` `AppHarness` `followSkills` wiring; 2 LOW: `T055` explicit `onAddAsSkill`, `T017` domain getter unit assertions). All 5 fixed by `task-planner` (`T092` removed, `T092`–`T105` cleanly renumbered); Round 2: **PASS** (0 findings).

## Implement
- Executed by `flutter-expert` across 5 slices (`S1a` `T001`–`T021`, `S1b` `T022`–`T034`, `S2` `T035`–`T060`, `S3` `T061`–`T081`, `S4` `T082`–`T103`).
- `T100` checks: `flutter pub get`, `flutter gen-l10n`, `dart format` (670 files, 0 changed), `flutter analyze` (0 issues), `flutter test` (1523 passed), `flutter build apk --flavor staging --debug` (exit 0), `flutter build ios --flavor staging --debug --no-codesign` (exit 0, `ios/` clean).
- `T101` `code-reviewer` (one pass, full diff, per U1): **PASS** — 0 CRITICAL, 0 HIGH, 0 MEDIUM, 1 LOW (`updateNotesDraft` & `LearningNotesSection` `TextField` not frozen while `saveNotes()` is in flight). LOW 1 fixed + unit-tested by `flutter-expert`; final gate: format 670/0 changed, analyze 0 issues, **1524 passed / 0 failed**.
- Cumulative deviations from `plan.md`: `IM-1` (`updateStage` datasource `Future<bool>`), `IM-2` (`goals_flow_test.dart` 4→5 empty Home rows).
- Proposed `feature_context.md` updates (`T102`): full file inventory, `IM-1`/`IM-2` deviations, and 7 pending device QA items stored below for Phase 07 `context-registrar`.

## Verification
- Report: `specs/006-knowledge-to-learn/verification.md` (`qa-verifier`, saved verbatim by orchestrator per Phase 06 G1; no `final-auditor` per U1).
- Gates: format 670 files / 0 changed (exit 0); analyze 0 issues (exit 0); `flutter test --coverage` **1524 passed / 0 failed / 0 skipped** (exit 0). Coverage: `lib/features/learning/` **98.1%** (domain 98.6%, data 100.0%, presentation 97.7%), `skill_lookup_impl.dart` 100.0%, overall `lib/` **95.3%**. Builds: debug APK and iOS `--no-codesign` from `T100` (not re-run).
- Scenarios: **107 IDs** — **97 V**, **8 P** (`KL-01.E9`, `KL-03.3`, `KL-03.E8`, `KL-03.E9`, `FR-003`, `FR-007`, `SC-009`, `SC-010`), **2 N** (`FR-009`, `SC-001`) — all P/N are device/OS-only. UI matrix 16/16 runs + Arabic CLDR link-count plurals pass.
- Findings: 0 CRITICAL, 0 HIGH, 0 MEDIUM, 3 LOW (inline `'#label'`/`'+N'`/count matching Goals/Skills; `_isStartingAddAsSkill` verified by inspection; `feature_context.md` & `FEAT-006` queued for Phase 07 `context-registrar`).
- Pending device QA: 9 items (SC-001 timing, real browser launch KL-03.3, real out-of-storage, OS backup FR-009, airplane mode SC-010, OS app-switcher/lock FR-007, visual 320px/2.0x SC-009, native install/launch, `quickstart.md` device checks 1–10).

## Handoff
- §5 DoD check (2026-12-12, `context-registrar`): every box met.
  - **Process**: Phases 00–07 `DONE` in §4; reviewer verdicts `PASS` (02 `spec-reviewer`, 03 `plan-reviewer`, 04 `coverage-reviewer` round 2, 05 `code-reviewer`, 06 `qa-verifier`; no `intake-auditor` or `final-auditor` per Lean roster `U1`); user approved spec (`U12`), plan (`U13`), and verification (`U14`); no open blockers (9 pending device QA items accepted in writing as follow-up under `U14`); work item `Completed` and `summary.md` row matches.
  - **Scope & traceability**: All 107 spec IDs map to ≥1 task in `specs/006-knowledge-to-learn/tasks.md` Coverage Matrix (0 uncovered IDs across 133 spec/plan/contract/review IDs) and to honest evidence in `verification.md` (97 V, 8 P, 2 N — all P/N device/OS-only); nothing built outside spec/design; own design decisions `D1`–`D18` marked in `spec.md`.
  - **Project rules**: Reuse scan honoured (zero edits to `lib/shared/widgets/`); 3-layer separation with zero cross-feature imports and Constitution Check PASS (`E1`–`E6` justified in `plan.md`); zero new packages, permissions, or native Android/iOS changes; all tokens/routes/keys/l10n strings in constants & `.arb` (353 = 353 EN/AR parity); every UI state honest; UI matrix 16/16 automated runs + Arabic CLDR plurals PASS (visual gaps listed as pending device QA).
  - **Quality**: `dart format` clean (670 files, 0 changed); `flutter analyze` clean (0 issues); `flutter test --coverage` 1524 passed / 0 failed / 0 skipped (Learning 98.1%, overall `lib/` 95.3%); debug APK and iOS `--no-codesign` green (`T100`); disposal & async guards verified; zero debug prints, temp files, or untracked TODOs; 9 on-device-only items listed as pending device QA.
  - **Registry**: `specs/006-knowledge-to-learn/feature_context.md` (1.0.0) written; `specs/feature_catalog.json` (`FEAT-006` `done`, v1.0.10) valid JSON; `specs/api_catalog.json` N/A (`I3 = no`, `U3`); `tasks.md` 105/105 `[X]`; deviations `IM-1`–`IM-2` noted in §6.1; project memory / mistakes log: none named in `specs/project_profile.md` ("Mistakes log: not found"). Commit: none (user explicitly chose NOT to commit, `U14`, R9).
- Follow-ups: run 9 pending device QA items (`specs/006-knowledge-to-learn/verification.md`); review & commit uncommitted changes on branch `006-knowledge-to-learn` when ready (`U14`); refresh stale `specs/project_profile.md` via Project Discovery (`U10`).

### Proposed registry entries
- G1 `specs/006-knowledge-to-learn/feature_context.md`: proposed by `feature-architect` (Phase 03, outline in `plan.md`) + Phase 04 §13 acceptance criteria ↔ task IDs linked to `specs/006-knowledge-to-learn/tasks.md` Coverage Matrix + Phase 05 `T102` file inventory/deviations/QA list. **WRITTEN / CLOSED 2026-12-12**: version `1.0.0`, status `Done (pending device QA)` (`context-registrar`, Phase 07 `T105`).
- G2 `specs/feature_catalog.json` `FEAT-006` ("Knowledge to learn", `dependencies: ["FEAT-001", "FEAT-005"]`, `contextFilePath: "specs/006-knowledge-to-learn/feature_context.md"`): proposed by `spec-author` (Phase 02) + Phase 03/05 notes. **WRITTEN / CLOSED 2026-12-12**: `status: "done"`, catalog version `1.0.10`, `updatedAt: "2026-12-12"`, JSON validated (`context-registrar`, Phase 07 `T105`).
- G3 `specs/api_catalog.json`: N/A (no backend/API, `U3`).
- G4/G5 Project memory / mistakes log: none named in `specs/project_profile.md` ("Mistakes log: not found"); no new mistake kind.
- Phase 02 `spec-reviewer` Round 1 MEDIUM/LOW notes — all resolved in Phase 03 Plan (`A5=M1`, `A9=L1`, `A7=L2`, `A11=L3`) and verified in `verification.md`.
- Phase 03 `plan-reviewer` Round 1 MEDIUM/LOW notes — all implemented in Phase 05 and verified in `verification.md`:
  - `P-M1`: `SkillPromptRequestListener` listens via `BlocListener` on `LearningTopicDetailCubit` and consumes `_handledToken` + fires `onPrompt()` only once `state is LearningTopicDetailLoadedState && state.detail.canAddAsSkill` (verified).
  - `P-L1`: `formatShortDate(BuildContext context, DateTime date)` used across row, facts card, and stage section (verified).
  - `P-L2`: Explicit in-flight guards `isLinkingSkill`, `_isOpeningLink`, and `_isStartingAddAsSkill` implemented (`D17`/`KL-03.E10`, verified).
  - `P-L3`: Separate `learningTabSummary` key defined in `app_en.arb`/`app_ar.arb` distinct from `goalsTabSummary` (verified).
