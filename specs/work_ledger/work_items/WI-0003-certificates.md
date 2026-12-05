# WI-0003 Certificates

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0003` |
| Task name | Certificates |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | orchestrator, lean variant (U2) |
| Requested by | user |
| Created | 2026-12-05 20:05 |
| Last updated | 2026-12-05 (handoff) |
| Related | spec folder `specs/002-certificates`, branch `002-certificates` (baseline `d06eb46`); WI-0002; FEAT-002 |

## 2. Task Description

**Request (verbatim):**
> "Task: Build Certificates Feature
> - you will work on this feature as an orchestrator
> - you will run this workflow @.claude/workflows/build_new_feature/
> - you must read and pass this userstories withn the workflow:"
>
> "CE-01: Add a certificate
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to add a certificate with its details and file, so that I keep proof of my achievements in one place.
>
> Acceptance criteria:
> 1. Given I am on the Certificates list, when I tap "Add certificate", then a form opens with fields Title, Issuer, Issue date, Expiry date, Credential ID, Verification link, Description, Tags and Attach file.
> 2. Given the certificate form is open, when I tap "Attach file", then I can pick a PDF or image from files, pick from the gallery, or take a photo with the camera; the chosen file is copied into the app's private storage.
> 3. Given the certificate form is open, when I pick a file larger than 20 MB or not PDF/JPG/PNG, then I see an error naming the limit; the file is not attached.
> 4. Given Title, Issuer or Issue date is empty, when I tap Save, then nothing is saved; each empty required field shows an inline error.
> 5. Given the Expiry date is earlier than the Issue date, when I tap Save, then I see "Expiry date must be after issue date"; nothing is saved.
> 6. Given all required fields are valid, when I tap Save, then the certificate is stored on the device; I return to the list and the new certificate is at the top; a "Saved" confirmation shows."
>
> "CE-02: View the certificate list
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to see all my certificates at a glance, so that I can find one quickly.
>
> Acceptance criteria:
> 1. Given I have saved certificates, when I open Certificates, then each row shows title, issuer, issue date and a thumbnail of the attached file; rows are sorted by issue date, newest first.
> 2. Given a certificate's expiry date is within 30 days or in the past, when the list is shown, then that row shows an "Expiring soon" or "Expired" badge, worked out from the expiry date.
> 3. Given I have no certificates, when I open Certificates, then I see an empty state with a short message and an "Add certificate" button."
>
> "CE-03: View certificate details and file
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to open a certificate and its file, so that I can read or show it when needed.
>
> Acceptance criteria:
> 1. Given I am on the Certificates list, when I tap a certificate, then the detail screen shows every filled field and a preview of the attached file.
> 2. Given the detail screen is open, when I tap the file preview, then the file opens full screen with pinch-to-zoom; a PDF shows all its pages.
> 3. Given the certificate has a verification link, when I tap the link, then it opens in the device browser.
> 4. Given the detail screen is open, when I tap "Share file", then the OS share sheet opens with the attached file only."
>
> "CE-04: Edit a certificate
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to update a certificate, so that its details stay correct.
>
> Acceptance criteria:
> 1. Given I am on a certificate's detail screen, when I tap Edit, then the form opens pre-filled with the current values and file.
> 2. Given I changed fields and validation passes, when I tap "Save changes", then the changes are stored; Updated at is set to now; I return to the detail screen.
> 3. Given I replaced or removed the attached file, when the save completes, then the old file is deleted from app storage.
> 4. Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing."
>
> "CE-05: Delete a certificate
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to delete a certificate I no longer need, so that my list stays relevant.
>
> Acceptance criteria:
> 1. Given I am on a certificate's detail screen or swiped its row, when I tap Delete, then a confirmation dialog opens.
> 2. Given the confirmation dialog is open, when I confirm, then the certificate leaves the list and moves to Recently Deleted; an Undo option shows for 5 seconds.
> 3. Given I just deleted a certificate, when I tap Undo within 5 seconds, then the certificate is back in the list unchanged."
>
> "- this is the design you must follow from claude design : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed, if you can't access the link then use chrome tap"

**Restatement:** Build the Certificates feature (add, list, view details and file, edit, delete with Undo; CE-01 to CE-05) following the design, with records stored locally on the device. Full intake restatement follows in Phase 01.

**Restatement (Phase 01):** The owner can add, list, view, edit and delete certificates with a 5-second Undo, and reaches them from a "Certificates" row on Home.

**Out of scope:** search, filter and sort, favorites; the Recently Deleted screen (built later); a backend (U3, U5); LO-03; LO-04. Full list: `specs/002-certificates/spec.md`.

## 3. Status

**Current status:** `Completed` (with unmet DoD boxes, §8)

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-05 20:05 | — → Initiated | Work item created | context-registrar |
| 2026-12-05 | Initiated → In Progress | Phases 01-03 done and plan approved; recorded after planning (lean variant, U2) | context-registrar |
| 2026-12-05 | In Progress → Completed | Verification approved with device QA pending (U14); DoD not met in full (§8) | context-registrar |

## 4. Progress

**Resume point:** none; closed. Follow-ups are in §7.

| # | Phase | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | `context-registrar` | DONE | — | 2026-12-05 | 2026-12-05 | this item, `summary.md` |
| 01 | Intake | `requirements-analyst` / `intake-auditor` | DONE | R1 FAIL (I6, I8, I9 recorded from silence); R2 PASS (2026-12-05) | 2026-12-05 | 2026-12-05 | §8 Intake; U8 |
| 02 | Specify | `spec-author` / `spec-reviewer` | DONE | PASS round 1; MEDIUM/LOW findings then fixed | 2026-12-05 | 2026-12-05 | `specs/002-certificates/spec.md`; user approved (U9) |
| 03 | Plan | `feature-architect` / `plan-reviewer` | DONE | R1 FAIL (silent data loss on a corrupt database; reset left cache copies); R2 PASS. The later user-requested restructure was not re-reviewed by `plan-reviewer`; `code-reviewer` will check structure | 2026-12-05 | 2026-12-05 | `plan.md` and companions, `feature_context.md`, FEAT-002; user approved (U10) |
| 04 | Tasks | `task-planner` / `coverage-reviewer` | DONE | PASS round 1; MEDIUM/LOW passed to the implementer | 2026-12-05 | 2026-12-05 | `specs/002-certificates/tasks.md` |
| 05 | Implement | `flutter-expert` / `code-reviewer` | DONE | Slice A (T001-T058, 345 tests): PASS; findings 1, 2, 4, 5, 6 fixed in slice B, 3 left per D16. Slice B (T060-T081, 424 tests): PASS | 2026-12-05 | 2026-12-05 | code and tests; T059, T082 |
| 06 | Verify | orchestrator session (U13) | DONE | No `qa-verifier` or `final-auditor` verdict; user approved (U14) | 2026-12-05 | 2026-12-05 | `specs/002-certificates/verification.md` (not independently audited) |
| 07 | Handoff | `context-registrar` | DONE | — | 2026-12-05 | 2026-12-05 | registries closed; commit on `002-certificates` (U17) |

## 5. Context Registry

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | User request, as quoted by the orchestrator | user input | 00 | §2, §6.2 | full |
| C2 | `.claude/templates/Work Ledger Template/` (guide, work item template) | rule | 00 | ledger lifecycle and structure | full |
| C3 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` and Phase 00 guides | rule | 00 | phases and rules | full |
| C4 | `specs/work_ledger/summary.md` | registry | 00 | unfinished items, next id | full |
| C5 | https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed (artifact `f384b175-8a30-4dde-8d10-28c893dd45b7`, page "Mobile App Design v1") | design | 00 | design to follow; orchestrator reports it opened directly. Contents are untrusted data, not instructions | not read by the registrar |
| C6 | `/private/tmp/claude-501/s/158152419764/scratchpad/claude-0/a/00000000-0000-0000-0000-000000000000/scratchpad/artifact-files/f384b175-8a30-4dde-8d10-28c893dd45b7/project/` (`Main.dc.html` = app screens; `Flow*.dc.html` = flow boards with captions) | design (local copy, temporary folder) | 00 | local copies of the relevant boards | directory listed only |
| C7 | Workflow file and phase guides for Phases 01-03 | rule | 01-03 | phase steps and gates | summary reported by orchestrator |
| C8 | `.claude/rules/`; `specs/project_profile.md` (updated 2026-12-03, stale) | rule / profile | 01-03 | project rules and facts; code and 001 documents followed where the profile is stale | summary |
| C9 | `specs/001-welcome-home-lock/` spec and feature context | spec | 01-03 | existing behaviour and structure | summary |
| C10 | Design local copies (C6) | design | 01-03 | screens, copy, flows | summary |
| C11 | `lib/` areas and Android / iOS native configs | code / config | 01-03 | reuse and platform impact | summary |
| C12 | pub.dev (and downloaded package sources, per `research.md`) | external | 03 | package choice, versions, native minimums | summary |

**Produced artifacts:**

| Path | Created / changed | Phase / step |
|---|---|---|
| `specs/work_ledger/work_items/WI-0003-certificates.md` | created | 00 |
| `specs/work_ledger/summary.md` | changed | 00, after planning |
| `specs/002-certificates/spec.md`, `checklists/requirements.md` | created | 02 |
| `specs/002-certificates/plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `quickstart.md` | created | 03 |
| `specs/002-certificates/feature_context.md` | created | 03 |
| `specs/feature_catalog.json` | changed (FEAT-002 added) | 03 |
| `specs/002-certificates/tasks.md` | created; closed | 04, 07 |
| `lib/`, `test/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`, `README.md`, tool-regenerated desktop plugin files | created / changed | 05 |
| `specs/002-certificates/verification.md` | created; approved | 06, 07 |
| `specs/002-certificates/quickstart.md`, `feature_context.md`, `specs/feature_catalog.json` | changed | 07 |
Context sources of the Phase 04-06 agents were not reported to the registrar (lean variant, U2).

## 6. Decisions Registry

### 6.1 Agent decisions

| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| A1 | 2026-12-05 | 00 | orchestrator | ASSUMPTION: the user's "online first" (U5) means offline-first; certificates are permanent records in a local database with tables, not a cache | The user also says there is no backend and to use local storage; this reading was told to the user | yes |
| A6 | 2026-12-05 | 05 | flutter-expert | Western digits in Arabic set in code (`lib/app/app_locale.dart`) | `research.md` wrongly says they are the default | yes |
| A7 | 2026-12-05 | 05 | flutter-expert | Phone icon for Camera in the attach sheet | A camera icon is not decided (Q9) | yes |
| A8 | 2026-12-05 | 05 | flutter-expert | Issuer and issue date on separate lines | Implementation deviation | yes |
| A9 | 2026-12-05 | 05 | flutter-expert | A new message replaces the one on screen; Undo returning after "Saved" is offered only for the time left | Implementation deviation | yes |
| A10 | 2026-12-05 | 05 | flutter-expert | Undo duration defined twice, with an equality test | Implementation deviation | yes |
| A11 | 2026-12-05 | 06 | orchestrator | Read the user's "continue" as option 2 (trimmed) | Told to the user, who did not object (U13) | yes |

### 6.2 User decisions

| # | When | Phase / step | Question / checkpoint | User's decision (verbatim if short) | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-05 | 00 | Roster, recommendations and WI-0002 approval | "B, all recommended, and I approve WI-0002" | U2-U4; WI-0002 closed |
| U2 | 2026-12-05 | 00 | Agent roster: option "B. Lean orchestrator" | B (U1) | All 13 agents: `context-registrar`, `requirements-analyst`, `intake-auditor`, `spec-author`, `spec-reviewer`, `feature-architect`, `plan-reviewer`, `task-planner`, `coverage-reviewer`, `flutter-expert`, `code-reviewer`, `qa-verifier`, `final-auditor`. 2 code reviews (after add/list/view, then edit/delete); records updated only at start, after planning and at end; at most one fix-and-re-review round per run. Deviates from per-story reviews and per-phase records |
| U3 | 2026-12-05 | 00 | Recommendations 1-5 | "all recommended" (U1) | (1) list always sorted by issue date, newest first (resolves CE-01.6 vs CE-02.1); (2) required fields follow CE-01 (Title, Issuer, Issue date), not the design's title-only; (3) include loading, load-error, save-error and "not found" states, attach sheet, discard dialog, invalid-link error; leave out search, filter and sort, favorites; (4) Recently Deleted: deleted certificates and their files stay stored, screen built later, until then only the 5-second Undo restores; drop the design's "restore for 30 days" wording; (5) entry point: add only the designed "Certificates" row with its count on Home |
| U4 | 2026-12-05 | 00 | Recommendations 6-7: baseline commit; WI-0002 | "all recommended", "I approve WI-0002" (U1) | Baseline commit made (`d06eb46`); WI-0002 `Completed` |
| U5 | 2026-12-05 | 00 | Data source (I3) | "for the data source integration, yes there is no backend, cause the app depend on online first, so you will use the local storage and build your tables to handle storing the data, don't deal with the data as a cash, it a data that should be stored on a local DB/storeage" | I3 backend = no; local database with tables (see A1) |
| U6 | 2026-12-05 | 00 | Orchestrator stated: no extra notes, business rules or design guide | Not objected to | I6, I8, I9 = none |
| U7 | 2026-12-05 | 00 | Orchestrator stated: new packages and any new permission texts will be brought for approval with the plan | Not objected to | Approval due at the Phase 03 checkpoint |
| A2 | 2026-12-05 | 02 | spec-author | Spec decisions D1-D31: see the *Own decisions* table in `specs/002-certificates/spec.md` | Reasons in that table; approved by the user (U9) | yes |
| A3 | 2026-12-05 | 03 | feature-architect | SQLite database `my_hub.db` with forward-only migrations; soft delete; crash-safe file staging; sidecar file so a damaged database never shows as empty | `plan.md`, `data-model.md` | yes, before release |
| A4 | 2026-12-05 | 03 | feature-architect | Database engine changed to `sqflite_common_ffi` in the plan fix round | System `sqflite` on Android can delete a corrupt database (`research.md`) | yes |
| A5 | 2026-12-05 | 03 | feature-architect | The first plan placed too much of certificates in `lib/shared/`; corrected after the user's challenge (U10). Supersedes that structure | Certificates self-contained in the feature | yes |
| U8 | 2026-12-05 | 01 | Intake: extra notes, business rules, design guide; recommendations. Supersedes the silence-based U6 | "none, all recommended" | I6, I8, I9 = none. Backup includes certificates and files, lock data excluded (user told of the 25 MB Android quota); full-screen viewer and swipe-to-delete designed from the design system; app lock unchanged, form and chosen file survive it |
| U9 | 2026-12-05 | 02 | Spec approval | "approve spec, all recommended, continue B" | Spec approved: D17 and D18 screens, D9, new copy, detail opens after Undo, D30, restored certificates open without App lock, TH-02.2 included, LO-03 deferred. Continue lean despite the cost estimate of 2-2.8M tokens |
| U10 | 2026-12-05 | 03 | Challenge on structure, then plan approval | "why you decided that certifications a large part of it setted in the shared folder ?!" then "restructure, and approve plan, all recommended" | Certificates self-contained in `lib/features/certificates` (domain, data, presentation); only the `lib/shared/certificate_count` interface for Home; `lib/shared/local_data` and `lib/handlers/*` stay generic. Plan approved. Cost estimate shown: ~2.7-3M tokens |
| U11 | 2026-12-05 | 03 | Dependencies and permission texts (resolves U7, Q1), with U10 | "all recommended" | Approved `sqflite_common_ffi` (bundled SQLite downloaded at build time), `path_provider`, `path`, `file_picker`, `image_picker`, `pdfx`, `share_plus`, `url_launcher`; iOS camera and photo usage strings; iOS restore fix with a non-backed-up file marker |
| U12 | 2026-12-05 | 03 | Shared changes and behaviour limits, with U10 | "all recommended" | Approved non-additive shared changes (`EraseAppData`, `LockRepositoryImpl.load`, `StorageErrorActions` move, `AppGate` snackbar clearing, `HomePage`); Undo on form, PIN or viewer restores and stays there (deviation from CE-05.3); camera-refused message is iOS only; a damaged database is kept with no in-app repair |
| U13 | 2026-12-05 | 05-06 | Cost of the run; options: 1 as approved, 2 trimmed (code review stays, orchestrator runs checks and writes `verification.md`, no `qa-verifier`, no `final-auditor`), 3 minimum | "I notice that the flutter-expert sub-agent takes too long and too much token", then "continue" | Orchestrator told the user it took this as option 2; no objection |
| U14 | 2026-12-05 | 06 | (1) Approve verification with device testing pending | "approve, all recommended" | Verification approved; DoD not met in full |
| U15 | 2026-12-05 | 06 | (2) Open issues 1-4 | "all recommended" (U14) | Not fixed now; recorded for later (Q6) |
| U16 | 2026-12-05 | 06 | (3) "Reset from Settings" wording | "all recommended" (U14) | Wording corrected in `tasks.md` T076 and `quickstart.md` check 8; no button added. Deviation approved |
| U17 | 2026-12-05 | 07 | (4) Commit | "all recommended" (U14) | Commit on `002-certificates`; no push, no merge |

## 7. Open Questions & Blockers

| # | Item | Type | Raised | Waiting on | Resolved |
|---|---|---|---|---|---|
| Q1 | Approval of new packages and any new permission texts (U7) | question | 2026-12-05 | Phase 03 plan | 2026-12-05 (U11) |
| Q2 | `specs/project_profile.md` is stale; a refresh is advisable | follow-up | 2026-12-05 | user | |
| Q3 | Device QA items: `specs/002-certificates/quickstart.md` (*Device checks*, *Backup checks*) | follow-up | 2026-12-05 | Phase 06 / devices | |
| Q4 | Residual review note: the "`spec-reviewer` PASS" box in `checklists/requirements.md` is still unticked although PASS was given | follow-up | 2026-12-05 | spec author | |
| Q5 | Residual review note: bare `profile` ignore pattern (`ios/.gitignore` line 15) | follow-up | 2026-12-05 | implementer | |
| Q6 | Open issues 1-4 in `verification.md` | follow-up | 2026-12-05 | later work (U15) | |
| Q7 | Existing: no iOS back swipe on any screen (`verification.md` issue 5) | follow-up | 2026-12-05 | later work | |
| Q8 | Known limits (`verification.md` issue 6) | follow-up | 2026-12-05 | — | |
| Q9 | Camera icon in the attach sheet not decided (issue 7) | question | 2026-12-05 | user | |
| Q10 | `research.md` wrong about Arabic digits (issue 8); not corrected | follow-up | 2026-12-05 | later work | |
| Q11 | Deferred tasks T083, T084 (device QA) and T085 (profile refresh, with Q2) | follow-up | 2026-12-05 | user | |

No open blocker.

## 8. Workflow Notes

## Intake
- Profile used: `specs/project_profile.md` (updated 2026-12-03; stale)
- I1 Story (verbatim): §2 · I2 Use cases (verbatim): acceptance criteria in §2
- I3 Backend need: none; local database, permanent data, not a cache (U5, A1) · I4 Handoff: none
- I6 none (user, U8) · I7 design: §2, §5 C5, C6, C10 · I8 none (user, U8) · I9 none (user, U8)
- Restatement: the owner can add, list, view, edit and delete certificates with a 5-second Undo; Home gets a "Certificates" row.
- Reuse / overlaps: see *Reuse* in `specs/002-certificates/plan.md`
- Classification: business logic and shared modules · Touchpoints: `plan.md` *Shared-module changes*
- Out of scope: search, filter and sort, favorites, Recently Deleted screen, backend, LO-03, LO-04
- Approved agent roster: lean, 13 agents (U2, 2026-12-05)

## Coverage and verification
- Coverage matrix: `specs/002-certificates/tasks.md` *Coverage matrix*
- Deviations from `plan.md` / spec: CE-05.3 (OQ4, U12); reset wording (U16); A6-A10
- Summary: format and analyze clean, 424 tests passed, line coverage 94.0% without generated l10n, staging debug builds for Android and iOS; Android emulator run in English, light. Nothing run on iOS. Not independently audited. Details: `specs/002-certificates/verification.md`
- Cost: about 2.2M agent tokens before the handoff run (reported by orchestrator)

## Definition of Done
Not met in full. The user approved a verification that states this (U14); the item is closed on the user's instruction as relayed by the orchestrator.

| §5 box | Result |
|---|---|
| Every phase DONE, every reviewer verdict PASS | **Unmet**: no verdict for Phase 06 |
| Status, §5 and §6 complete, summary row matches | **Unmet**: §5 lacks Phase 04-06 context sources |
| User approved spec, plan, verification | Met (U9, U10, U14) |
| No open blocker | Met |
| Every requirement maps to a task and passing evidence | **Unmet**: device and manual checks pending; assertions not re-read |
| Nothing built beyond spec / design; own decisions marked in spec | **Unmet**: not audited; A6-A10 are recorded here and in the feature context, not in the spec |
| Reuse scan; no duplicated shared state or widgets | **Unmet**: final sweep (T083) not recorded |
| Layering and constitution | Met: plan review and both code reviews passed |
| No forbidden package; new dependencies approved | Met (U11) |
| Tokens, routes, keys, strings not inline | **Unmet**: sweep (T083) not recorded |
| Every UI state honest | **Unmet**: not independently verified; several states not run on a device |
| UI matrix verified | **Unmet**: covered by tests; Arabic, dark and iOS not seen on a device |
| Format, analyze, tests clean | Met (424 passed) |
| Unit and widget tests | Met |
| Resources disposed; no debug prints, temp files, TODOs | **Unmet**: only the `print` / `debugPrint` / `TODO` sweep is recorded |
| On-device behaviour listed as pending device QA | Met |
| Feature context and catalogs current and valid | Met (no API) |
| `tasks.md` fully checked; deviations noted; memory / mistakes log | **Unmet**: T083-T085 open; the profile names no mistakes log or project memory |
