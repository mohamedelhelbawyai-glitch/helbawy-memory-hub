# WI-0004 Notes

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0004` |
| Task name | Notes |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | orchestrator (lean variant) |
| Requested by | user |
| Created | 2026-12-09 09:31 |
| Last updated | 2026-12-09 (post-plan) |
| Related | spec folder `specs/003-notes`, branch `003-notes` (baseline `8567884`); `FEAT-003` |

## 2. Task Description

**Request (verbatim):**
> Task: Build Notes Feature: 
> - run this workflow @[.claude/workflows/build_new_feature/build_new_feature_workflow.md] to build the feature
> - userstories : 
> * NO-01: Write a note
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to write a note quickly, so that I capture a thought before I forget it.
>
> Acceptance criteria:
> 1. Given I am on Notes, when I tap "Add note", then an editor opens with the cursor in Title, and fields Body, Type and Tags.
> 2. Given I typed in Body, when I select text, then I can apply heading, bold, italic, bulleted list, numbered list and link.
> 3. Given Title and Body are both empty, when I leave the editor, then nothing is saved and no empty note is created.
> 4. Given I typed a body but no title, when I save, then the note is saved with the body's first line, up to 60 characters, as its title.
> 5. Given I am typing a note, when the app is closed or sent to the background, then the draft is kept; it is shown again when I return.
>
> * NO-02: View the notes list
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to browse my notes, so that I can reread them.
>
> Acceptance criteria:
> 1. Given I have notes, when I open Notes, then each row shows title, a 2-line body preview and the last updated date; rows are sorted by updated date, newest first.
> 2. Given some notes are pinned, when the list is shown, then pinned notes appear above the rest under a "Pinned" heading.
> 3. Given I have no notes, when I open Notes, then I see an empty state with an "Add note" button.
>
> NO-03: Read a note
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to open a note in a clean reading view, so that it is easy to read.
>
> Acceptance criteria:
> 1. Given I am on the Notes list, when I tap a note, then I see the formatted body, its tags, and its created and updated dates.
> 2. Given the note body contains a link, when I tap the link, then it opens in the device browser.
> 3. Given I am reading a note, when I tap Pin, then the note is marked pinned and shows in the Pinned group of the list.
>
> * NO-04: Edit a note
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to edit a note, so that I can add to it or fix it.
>
> Acceptance criteria:
> 1. Given I am reading a note, when I tap Edit or tap into the body, then the note becomes editable with its formatting kept.
> 2. Given I changed the note, when I tap Save or Back, then the changes are stored and Updated at is set to now.
> 3. Given I changed the note, when I tap Cancel, then I am asked to Discard or Keep editing.
>
> * NO-05: Delete notes
> Priority: Must | Release: MVP
>
> User story:
> As the owner, I want to delete notes I no longer need, so that my notes stay tidy.
>
> Acceptance criteria:
> 1. Given I am reading a note or swiped its row, when I tap Delete and confirm, then the note moves to Recently Deleted; an Undo option shows for 5 seconds.
> 2. Given I long-pressed a note in the list, when I select several notes, tap Delete and confirm once, then all selected notes move to Recently Deleted together; one Undo restores all of them.
>
> - this is the claude design : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed
> - you must follow the claude design 
> - this task you will work with it as orchestrator

**Restatement:** The owner can write, format (6 constructs with `Write`/`Preview`), browse, favorite (`★`/`☆`), read (with external links and `Created`/`Updated` dates), edit (`Back` auto-saves, `Cancel` prompts Discard), and delete (swipe or long-press multi-select with a single 5-second Undo) local notes in SQLite (`my_hub.db`), with auto-saved `new` and per-note `edit` drafts surviving backgrounding, App lock, and restart, and reach Notes from a `Notes` row on Home.

**Out of scope:** Search (`$ Search in this list`, `$ Search everything`), `Filter and sort`, Home Quick Add (`+` tab, `Add something new`), Home `// Favorites` and `// Recently updated` sections, `Settings > Recently Deleted` screen (30-day auto-expiry / permanent deletion UI), Pin / `"Pinned"` heading (replaced by Favorite star per `U5`), file/image attachments, `LO-03`, `LO-04`, and backend/remote sync (`U2`). Full list: `specs/003-notes/spec.md`.

## 3. Status

**Current status:** `Completed` <!-- Initiated | In Progress | Blocked | Failed | Completed -->

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-09 09:31 | — → Initiated | Work item created (Phase 00 Ledger; no unfinished Notes item in `summary.md`) | context-registrar |
| 2026-12-09 | Initiated → In Progress | Phases 01-03 done and plan + R5 items approved; recorded after planning (lean variant U3) | context-registrar |
| 2026-12-09 | In Progress → Completed | Phase 07 Handoff: all 54 tasks done; `flutter analyze` no issues; `flutter test` 625 passed, 0 failed; `flutter build apk --debug --flavor staging` OK; `flutter build ios --debug --no-codesign --flavor staging` OK; `verification.md` automated checks PASS (device QA NOT RUN, see §8) | context-registrar |

> `Blocked` = waiting on the user or an external input (name it under §7). `Failed` = stopped and will not continue as is (say why and what would be needed). `Completed` = the workflow's DoD (or the task's done criteria) is met with evidence.

## 4. Progress

**Resume point:** None. Work item completed; only optional device QA (§8) remains for the user.

| # | Phase / step | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | `context-registrar` | DONE | — | 2026-12-09 09:31 | 2026-12-09 09:31 | `specs/work_ledger/work_items/WI-0004-notes.md`, `specs/work_ledger/summary.md` |
| 01 | Intake | `requirements-analyst` / `intake-auditor` | DONE | PASS (2026-12-09, no findings) | 2026-12-09 | 2026-12-09 | §8 Intake; U4-U9 |
| 02 | Specify | `spec-author` / `spec-reviewer` | DONE | PASS (2026-12-09, 2 LOW: NO-05.E1 cancel-only wording, D10 banner Discard/tie-break) | 2026-12-09 | 2026-12-09 | `specs/003-notes/spec.md`, `checklists/requirements.md`; user approved (U10) |
| 03 | Plan | `feature-architect` / `plan-reviewer` | DONE | PASS (2026-12-09, 1 MEDIUM: parameterize AppTextInput & ItemGone on promotion; 3 LOW: plan.md l10n count 36/43, quickstart Reset wording, FormatApplied cursor sync) | 2026-12-09 | 2026-12-09 | `plan.md` + companions, `feature_context.md`, `FEAT-003`; user approved plan & R5 (U11) |
| 04 | Tasks | `task-planner` / `coverage-reviewer` | DONE | not recorded | 2026-12-09 | 2026-12-09 | `specs/003-notes/tasks.md` (54 tasks, T001-T054) |
| 05 | Implement | `flutter-expert` (+ `local-worker`) / `code-reviewer` | DONE | Slice A FAIL then fixed; Slice B PASS (0 CRITICAL/HIGH) | 2026-12-09 | 2026-12-09 | All 54 tasks done. Slice A (1 HIGH draft written after save began, 3 MEDIUM, 3 LOW): fixed HIGH, MEDIUM (unreadable draft overwritten, NoteCount stale ordering, `dart:ui` import in data layer), LOW (unguarded `firstWhere`); accepted LOW `IN()` chunking, LOW constraint-code to `notFound` mapping, DI draft-notify glue. Slice B (2 MEDIUM: failed Undo dropped when superseded, delete finishing after Reset): fixed with regression test; accepted LOW: an edit draft is dropped when its note is deleted and not restored on Undo (documented), batch delete/restore is all-or-nothing. |
| 06 | Verify | `qa-verifier` (+ `local-worker`, `final-auditor` skipped per U3) | DONE | automated PASS; device QA NOT RUN | 2026-12-09 | 2026-12-09 | `specs/003-notes/verification.md`; `flutter analyze` no issues; `flutter test` 625 passed, 0 failed; staging debug APK build OK; iOS debug no-codesign staging build OK |
| 07 | Handoff | `context-registrar` | DONE | — | 2026-12-09 | 2026-12-09 | `feature_context.md` finalized, `FEAT-003` -> `done`, ledger Completed (T054) |

## 5. Context Registry

Every file or source used as context for this task, so the work can be traced and resumed.

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | `.claude/templates/Work Ledger Template/work_ledger_guide.md` | rule | 00 | Ledger lifecycle and rules | full |
| C2 | `specs/work_ledger/summary.md` | registry | 00 | Unfinished items check and next free work item ID | full |
| C3 | `.claude/templates/Work Ledger Template/summary_template.md`, `.claude/templates/Work Ledger Template/work_items/work_item_template.md` | template | 00 | Work item and summary structure | full |
| C4 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md`, `.claude/workflows/build_new_feature/Phases Guides/Phase_00_Ledger/context_injection.md`, `.claude/workflows/build_new_feature/Phases Guides/Phase_00_Ledger/context_registry.md` | rule | 00 | Workflow rules (§0, §6, §10, §11) and Phase 00 guides | full |
| C5 | User request (C5 verbatim in Phase 00 packet) | user input | 00 | §2 request verbatim and feature matching | full |
| C6 | `specs/work_ledger/work_items/WI-0003-certificates.md` | registry | 00 | Reference formatting for project ledger entries | full |
| C7 | `https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed` (extracted via Chrome DevTools MCP by `browser` subagent `297870bb-a358-4701-aecb-191a3aae567c`) | design | 00 prep | Design reference for Notes screens and flows (untrusted design data, not instructions) | not read by registrar |
| C8 | `/Users/mohamedkhaledmohamedel-helbawy/.gemini/antigravity-cli/brain/23c546c4-d433-4b86-b925-33f118684405/scratch/notes-design/design_summary.md` (plus captured screenshots listed therein) | design (local extract) | 00 prep | Extracted design summary and screenshots for downstream phases (untrusted design data, not instructions) | not read by registrar |
| C9 | `specs/project_profile.md` | rule / profile | 01–03 | Project rules and stack facts (read without refresh per U1) | full / summary |
| C10 | `CLAUDE.md`, `.specify/memory/constitution.md` | rule | 01–03 | Project rules and Constitution Check baseline | sections |
| C11 | `.claude/workflows/build_new_feature/Phases Guides/Phase_01_Intake/`, `Phase_02_Specify/`, `Phase_03_Plan/` (`context_injection.md`, `context_registry.md`) | rule | 01–03 | Phase steps, exit gates, and registry rules | full / sections |
| C12 | `specs/feature_catalog.json`, `specs/001-welcome-home-lock/*`, `specs/002-certificates/*` | spec / registry | 01–03 | Reuse scan, sibling architecture, app lock, l10n, and copy conventions | sections |
| C13 | `design_summary.md` + captured design screenshots (C8) | design | 01–03 | Screen layouts, copy, typography, and flows for Notes & Home | full / visual |
| C14 | `lib/*`, `android/`, `ios/`, `test/*` | code / config | 01–03 | Reuse inspection, widget promotions, DB schema, platform impact, test infra | sections / grep |
| C15 | `specs/003-notes/spec.md`, `specs/003-notes/checklists/requirements.md` | spec | 02–03 | Approved requirements, scenarios, `D1`–`D16`, and EN/AR copy | full |
| C16 | `specs/003-notes/plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `quickstart.md` | plan / contracts | 03 | Technical architecture, SQLite v2 schema, interfaces, UI/l10n contracts, test & QA plan | full |

**Produced artifacts** (files this task created or changed):

| Path | Created / changed | Phase / step |
|---|---|---|
| `specs/work_ledger/work_items/WI-0004-notes.md` | created; updated | 00, 03 (post-plan) |
| `specs/work_ledger/summary.md` | changed | 00, 03 (post-plan) |
| `specs/003-notes/spec.md`, `specs/003-notes/checklists/requirements.md` | created | 02 |
| `specs/003-notes/plan.md`, `specs/003-notes/research.md`, `specs/003-notes/data-model.md`, `specs/003-notes/contracts/interfaces.md`, `specs/003-notes/contracts/ui-and-l10n.md`, `specs/003-notes/quickstart.md` | created | 03 |
| `specs/003-notes/feature_context.md` | created | 03 (post-plan) |
| `specs/feature_catalog.json` | changed (`FEAT-003` added, `in_progress`; then `done`) | 03 (post-plan), 07 |
| `specs/003-notes/tasks.md` | created; all 54 tasks checked | 04, 05 |
| `specs/003-notes/verification.md` | created by `qa-verifier` | 06 |
| `specs/003-notes/feature_context.md` | finalized (status Completed) | 07 |
| `lib/features/notes/**` (incl. `lib/features/notes/notes.md`) | created | 05 |
| `lib/shared/note_count/`, `lib/shared/link_opener/`, `lib/shared/utils/`, promoted shared widgets in `lib/shared/widgets/` | created / promoted from `features/certificates/` | 05 |
| `lib/app/app_undo_listener.dart`, `lib/app/widgets/undo_message.dart` | created (replace certificate-specific listener/message) | 05 |
| `test/**` (notes, shared, app, home, database tests) | created / updated | 05 |
| `lib/features/home/home.md`, `lib/features/certificates/certificates.md`, `README.md` | updated | 05 |
| Workspace side effects (not Notes work, not committed): untracked `ios/Podfile`, `ios/Podfile.lock`, `macos/Podfile`; modified `ios/Runner.xcodeproj/project.pbxproj`, `ios/Flutter/*.xcconfig`, `macos/Flutter/*.xcconfig` | build side effects | 06 |

## 6. Decisions Registry

### 6.1 Agent decisions
Decisions an agent made without asking the user (defaults, choices between options, assumptions).

| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| D1 | 2026-12-09 | 02 | `spec-author` | List ordering with Favorite star: strictly `Updated at` newest first (`NO-02.1`), tie-broken by most recently created; toggling `★`/`☆` does not reorder or group under "Pinned". | Matches `NO-02.1` and Claude `Browse` design (`spec.md` D1); approved in U10. | yes |
| D2 | 2026-12-09 | 02 | `spec-author` | 2-line plain-text body preview strips Markdown markers and maps `[label](url)` -> `label`; empty body omits preview area. | Keeps raw syntax out of list rows while fulfilling `NO-02.1` & `U6` (`spec.md` D2); approved in U10. | yes |
| D3 | 2026-12-09 | 02 | `spec-author` | Auto-title extraction: first non-whitespace body line with leading Markdown markers stripped, trimmed, capped at 60 characters on character boundaries without `...`. | Fulfils `NO-01.4` & `U7` cleanly across EN/AR/emoji (`spec.md` D3); approved in U10. | yes |
| D4 | 2026-12-09 | 02 | `spec-author` | Non-empty Title with empty Body saves; both empty/whitespace-only shows `"Add a title or write something to save this."` on `Save` or closes unsaved on leaving New note. | Design's `"Add a title to save this."` conflicted with `NO-01.4` (`spec.md` D4); approved in U10. | yes |
| D5 | 2026-12-09 | 02 | `spec-author` | Edit note: clearing Title only auto-generates Title via D3; clearing both Title and Body is blocked with `"Add a title or write something to save this."` (never deletes existing note). | Prevents accidental data loss (`spec.md` D5); approved in U10. | yes |
| D6 | 2026-12-09 | 02 | `spec-author` | 6-button formatting toolbar operates on selection or cursor/current line; Link opens prompt for `http://`/`https://` URL (valid host with dot, no spaces) + optional label. | Design omitted link modal and no-selection fallback (`spec.md` D6); approved in U10. | yes |
| D7 | 2026-12-09 | 02 | `spec-author` | Reading view displays `Created D MMM YYYY · Updated D MMM YYYY` below tags (or title if no tags) before body, with Western digits (`0-9`) and Arabic month names in AR. | Design omitted dates; mandated by `U6` & `NO-03.1` (`spec.md` D7); approved in U10. | yes |
| D8 | 2026-12-09 | 02 | `spec-author` | Link tap in Reading view opens device browser (`NO-03.2`) and never enters edit mode; non-link body tap enters Edit mode focused in Body (`NO-04.1`); top-bar Edit icon opens Edit ready for Title/Body. | Prevents `NO-03.2` and `NO-04.1` tap collision (`spec.md` D8); approved in U10. | yes |
| D9 | 2026-12-09 | 02 | `spec-author` | `Back` (`<` / system back) auto-saves changes when valid (`NO-04.2`, New non-empty uses D3) and closes cleanly if empty/unchanged; `Cancel` is secondary action and prompts `"Discard your changes?"` when dirty. | Unifies `Back` save with explicit `Cancel` discard (`U7`, `spec.md` D9); approved in U10. | yes |
| D10 | 2026-12-09 | 02 | `spec-author` | New-note (`'new'`) and per-note Edit (`'edit:<id>'`) drafts tracked independently; background/lock resumes open editor; restart opens Home and shows `"Unsaved draft"` banner (`Continue` / `Discard`) at top of Notes. | Avoids colliding drafts and preserves `001` Home-first launch (`spec.md` D10); approved in U10. | yes |
| D11 | 2026-12-09 | 02 | `spec-author` | Swipe-to-delete reuses Certificates' start-side swipe revealing one `Delete` action; single row open at a time; disabled in multi-select. | Mandated by `U8` (`spec.md` D11); approved in U10. | yes |
| D12 | 2026-12-09 | 02 | `spec-author` | Long-press enters multi-select (`1 selected`), switches top bar (`×`, `{count} selected`, `Delete`); disables `Add note`, star toggles, swipe, and opening notes while active. | Design omitted multi-select UI (`NO-05.2`, `U8`, `spec.md` D12); approved in U10. | yes |
| D13 | 2026-12-09 | 02 | `spec-author` | Single/batch delete dialogs omit Settings/30-day promise; 5 s Undo restores batch/single notes unchanged and stays on current screen; consecutive deletes replace Undo; timer runs across navigation/lock; failed Undo re-offers Undo for 5 s. | Aligns with `U9` & `002` safety guarantees (`spec.md` D13); approved in U10. | yes |
| D14 | 2026-12-09 | 02 | `spec-author` | Home `Notes` row sits below `Certificates`; `"Nothing here yet"` hides when Certificates >= 1 OR Notes >= 1. | Coordinates empty banner across both areas (`spec.md` D14); approved in U10. | yes |
| D15 | 2026-12-09 | 02 | `spec-author` | Tags: up to 8 unique trimmed tags (case-sensitive, leading `#` stripped); reuse `002` error messages & Western digits (`0-9`) + Arabic months; Reset erases all notes (including soft-deleted) and drafts. | Aligns with `001` & `002` conventions (`spec.md` D15); approved in U10. | yes |
| D16 | 2026-12-09 | 02 | `spec-author` | Concurrency guard ignores duplicate taps on `Save`, `Save changes`, `Delete`, or `Undo` while in flight. | Prevents duplicate creations/deletions (`spec.md` D16); approved in U10. | yes |
| A1 | 2026-12-09 | 03 | `feature-architect` | Zero-dependency custom pure-Dart `NoteMarkdown` parser/extractor + `NoteMarkdownView` for the 6 constructs (`plan.md`, `research.md`). | Avoids new packages, preserves full `TapGestureRecognizer` control for D8, reversible within `features/notes/`. | yes |
| A2 | 2026-12-09 | 03 | `feature-architect` | `note_drafts` table in `my_hub.db` (`draft_key` PK `'new'`/`'edit:<id>'` + nullable `note_id` FK `ON DELETE CASCADE`, `tags_json`) with coalescing single-flight writer + lifecycle flush; `deleteMany` clears edit drafts atomically; `close()` never writes drafts (protects Reset). | Prevents SQLite write races, orphan drafts (`NO-05.E9`), and zombie drafts after Reset (`data-model.md`, `plan.md`). | yes |
| A3 | 2026-12-09 | 03 | `feature-architect` | Promote `LinkOpener` + 13 generic UI widgets/utils from `features/certificates/` to `lib/shared/`, unify `AppUndoListener` + `UndoMessage` + `AppGate` Reset clearing, add `star-filled.svg`. | Avoids cross-feature imports & UI duplication; R5 items approved via U11. | yes |
| A4 | 2026-12-09 | 03 | `feature-architect` | `setFavorite` updates only `is_favorite` (never `updated_at`), preserving `NO-02.E6` order; `NoteDetailView` link tap wins gesture arena over body tap-to-edit (`?focus=body`). | Guarantees list stability (`NO-02.E6`) and link-vs-edit separation (`D8`). | yes |
| A5 | 2026-12-09 | 03 | `feature-architect` | State choices: `HomeNotesCubit`, `NotesListCubit`, `NoteDetailCubit`, `NoteDeletionCubit` as Cubits; `NoteFormBloc` as Bloc. | Matches `flutter-state-management-selector` and `002-certificates` patterns (`plan.md`). | yes |
| A6 | 2026-12-09 | 05 | orchestrator | Unified `AppUndoListener`: one Undo offer at a time; a new delete in one area clears the other's offer. | Single 5-second Undo surface across Certificates and Notes. | yes |
| A7 | 2026-12-09 | 05 | orchestrator | Edits are ignored while a save runs; no draft write after save starts. | Fixes Slice A HIGH (draft written after save began). | yes |
| A8 | 2026-12-09 | 05 | orchestrator | An unreadable stored draft is never overwritten in-session. | Fixes Slice A MEDIUM; avoids silent data loss. | yes |
| A9 | 2026-12-09 | 05 | orchestrator | Back = save when there are changes, clean leave otherwise; Cancel asks only when there are changes. | Consistent with `D9`. | yes |
| A10 | 2026-12-09 | 05 | orchestrator | Home areas section shows one `StoredDataError` and retries both cubits. | Avoids duplicate error panels. | yes |

### 6.2 User decisions
Answers, approvals, rejections and choices made by the user.

| # | When | Phase / step | Question / checkpoint | User's decision (verbatim if short) | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-09 | 00 (pre-Phase 01) | I0 Project Profile refresh vs existing | User instructed to read existing `specs/project_profile.md` without running a refresh. | Use existing `specs/project_profile.md` read-only without refreshing it. |
| U2 | 2026-12-09 | 00 (pre-Phase 01) | I3 Backend need / data source | "yes it's Local data source" | No backend; local SQLite `my_hub.db`. |
| U3 | 2026-12-09 | 00 (pre-Phase 01) | Agent roster approval (R7) | Approved orchestrator lean variant roster: `context-registrar` (`neon` low / `flash`, batched ledger updates: start, after plan, handoff); `requirements-analyst` + `intake-auditor` (`neon` low / `flash`); `spec-author` (`hydrogen` high / `pro`) + `spec-reviewer` (`neon` low / `flash`); `feature-architect` (`hydrogen` high / `pro`) + `plan-reviewer` (`hydrogen` high / `pro`); `task-planner` + `coverage-reviewer` (`neon` low / `flash`); Phase 05 Option 1 (`qwen` / `local-worker` drafts code/summaries when Ollama is running, reviewed/applied by `flutter-expert` [`neon` low / `inherit`]; `code-reviewer` [`hydrogen` high / `pro`] in 2 slices: Slice A DB/domain/list/add/draft/read, Slice B edit/delete/multi-select/Home/polish); Phase 06 lean (`qa-verifier` [`neon` low / `flash`] + `qwen` [`local-worker`] digests, skipping `final-auditor`). | Sub-agents authorized under R7 for the run; batched ledger updates; 2 code-review slices; `final-auditor` skipped in Phase 06. |
| U4 | 2026-12-09 | 01 | Optional inputs `I6` extra notes, `I8` logic guide, `I9` design guide | `none` | `I6`, `I8`, `I9` recorded as `none`. |
| U5 | 2026-12-09 | 01 | Pin / "Pinned" heading (`NO-02.2`, `NO-03.3`) vs Claude design Favorite star (`★`/`☆`) | `"follow calude design"` (use Favorite star toggle without "Pinned" heading) | Overrides `NO-02.2` and `NO-03.3` with Favorite star toggle on list rows and reading view; list stays ordered by `Updated at` (`D1`). |
| U6 | 2026-12-09 | 01 | 2-line body preview (`NO-02.1`) & Created/Updated dates (`NO-03.1`) omitted in design | Approved keeping both styled with the existing design system | List rows show 2-line plain-text preview (`D2`); reading view shows `Created` & `Updated` dates (`D7`). |
| U7 | 2026-12-09 | 01 | Blank title auto-generation (`NO-01.4`), Back-save vs Cancel-discard (`NO-04.2`/`NO-04.3`), and draft auto-save (`NO-01.5`) | Approved | Blank title auto-generates up to 60 chars (`D3`, typed limit 80); Back auto-saves, Cancel prompts Discard (`D9`); drafts auto-save across background/close (`D10`). |
| U8 | 2026-12-09 | 01 | Swipe-to-delete & multi-select batch delete (`NO-05.1`, `NO-05.2`) | Approved | Reuse Certificates' `SwipeToDelete` (`D11`) and build multi-select + single 5-second Undo in monochrome design system (`D12`, `D13`). |
| U9 | 2026-12-09 | 01 | Home `Notes` row & deferring extra design surfaces | Approved | Add Home `Notes` row below `Certificates`; defer Search, Filter & sort, Home Quick Add / `+` tab / Favorites / Recently updated, and `Settings > Recently Deleted` screen out of MVP. |
| U10 | 2026-12-09 | 02 | Phase 02 Spec checkpoint (`spec.md`, `D1`–`D16`, New/Changed Copy) | `"approve"` | `spec.md` approved; Phase 02 complete; unlocked Phase 03 Plan. |
| U11 | 2026-12-09 | 03 | Phase 03 Plan checkpoint (`plan.md` + companions + all 5 R5 items) | `"approved the plan"` | `plan.md`, SQLite migration 2, `LinkOpener` & 13 shared UI promotions, `AppUndoListener`/`AppGate` refactor, Home row/banner coordination, and test infra updates approved; unlocked Phase 04 Tasks. |

## 7. Open Questions & Blockers

| # | Item | Type (question / blocker) | Raised | Waiting on | Resolved (date, link to decision) |
|---|---|---|---|---|---|
| Q1 | Optional inputs `I6`, `I8`, `I9` | question | 2026-12-09 (01) | user | 2026-12-09 (U4) |
| Q2 | Pin / `"Pinned"` heading vs Claude design Favorite star | question | 2026-12-09 (01) | user | 2026-12-09 (U5) |
| Q3 | 2-line body preview & reading view dates | question | 2026-12-09 (01) | user | 2026-12-09 (U6) |
| Q4 | Auto-title, Back-save vs Cancel-discard, draft auto-save | question | 2026-12-09 (01) | user | 2026-12-09 (U7) |
| Q5 | Swipe-to-delete & multi-select batch delete | question | 2026-12-09 (01) | user | 2026-12-09 (U8) |
| Q6 | Home `Notes` row & design deferrals | question | 2026-12-09 (01) | user | 2026-12-09 (U9) |
| R1 | Spec review 2 LOW notes: `NO-05.E1` cancel-only wording; `D10` banner Discard/tie-break clarity | follow-up (review note) | 2026-12-09 (02) | Phase 04/05 | 2026-12-09 (resolved in Phase 05) |
| R2 | Plan review 1 MEDIUM + 3 LOW notes (parameterize `AppTextInput` & `ItemGone`, l10n count, Reset wording, `FormatApplied` cursor sync) | follow-up (review note) | 2026-12-09 (03) | Phase 04/05 | 2026-12-09 (resolved in Phase 05) |

No open blockers. Device QA not run (see §8) is a follow-up for the user, not a blocker.

## 8. Workflow Notes *(optional)*

## Intake
- Profile used: `specs/project_profile.md` (updated 2026-12-03, read without refresh per U1; code and `002-certificates` followed where profile is stale)
- I1 Story (verbatim): §2 (`NO-01`–`NO-05`, "Build Notes Feature")
- I2 Use cases (verbatim): Acceptance criteria `NO-01.1`–`NO-05.2` in §2
- I3 Backend need: none ("yes it's Local data source", U2; local SQLite `my_hub.db`, permanent data) · I4 Handoff: none (N/A)
- I6–I9: `I6` none (user, U4) · `I7` Claude design (`C7`, `C8`) overridden/reconciled per U5–U9 · `I8` none (user, U4) · `I9` none (user, U4)
- Restatement: The owner writes, formats (heading, bold, italic, bulleted list, numbered list, link), browses, favorites (`★`/`☆`), reads, edits (`Back` auto-saves, `Cancel` prompts Discard), and deletes (swipe or long-press multi-select with a single 5-second Undo) local notes with auto-saved `new`/`edit` drafts, and reaches Notes from a `Notes` row on Home.
- Reuse / overlaps: `lib/core/` (`Result`, `Failure`, `Clock`), `lib/handlers/database/app_database.dart` + `app_schema.dart`, `lib/shared/local_data/` (`EraseAppData`), `lib/app/app_locale.dart` (`useWesternDigits`), `lib/utils/assets/app_assets_icons.dart`, `lib/shared/widgets/` (`AppPage`, `CommandHeader`, `AppEmptyState`, `AppBadge`, `AppIcon`, `ShimmerContainer`, `StoredDataError`, `SectionCaption`, `showDestructiveConfirm`), `lib/features/certificates/` (`LinkOpener` + 13 generic UI widgets/utils promoted to `lib/shared/`), `lib/app/certificate_undo_listener.dart` + `certificate_undo_message.dart` -> `app_undo_listener.dart` + `undo_message.dart`, `lib/features/home/`.
- Classification: business-logic + UI + shared-module promotions · Touchpoints: `my_hub.db` schema v2, `lib/shared/` promotions, `lib/shared/note_count/`, `lib/app/` (`App`, `AppUndoListener`, `AppGate`, `service_locator`), `lib/navigation/` (`AppRoutes`, `app_router`), `lib/features/home/`, `lib/l10n/` (`app_en.arb`, `app_ar.arb`), `assets/icons/star-filled.svg`.
- Approved agent roster: lean orchestrator, 13+ roles per U3 (2026-12-09).

## Coverage matrix summary (Phase 04 to 06)
- 54 of 54 tasks in `specs/003-notes/tasks.md` done. Stories `NO-01` to `NO-05` and Home `HOME-NO` implemented across `lib/features/notes/**`, shared promotions, `AppUndoListener`, and Home; per-requirement detail is in `specs/003-notes/verification.md`.

## Verification summary (Phase 06)
- `flutter analyze`: no issues. `flutter test`: 625 passed, 0 failed. `flutter build apk --debug --flavor staging`: OK. `flutter build ios --debug --no-codesign --flavor staging`: OK.
- `verification.md` (qa-verifier): automated checks PASS. Device QA NOT RUN: force-kill mid-edit, device browser launch for links, OS backup/restore, physical device run, Undo timing across a real suspend, toolbar keyboard behaviour.
- Code reviews: Slice A FAIL then fixed; Slice B PASS (see §4 row 05). Accepted known behaviours: edit draft dropped on note delete and not restored by Undo; batch delete/restore all-or-nothing.
- Subagents used: `code-reviewer` x2, `qa-verifier`, `context-registrar`. Drafted via qwen (`local-worker`): Home cubit/state/row, notes list state, skeleton, draft banner, markdown view (patched), detail view (patched), format toolbar, deletion state/cubit, detail state, form event/state, `notes.md`. qwen failed verification and the orchestrator wrote instead: notes list cubit, type badge/selector, note row, list view, detail cubit logic, form bloc, pages, link dialog, several tests.
