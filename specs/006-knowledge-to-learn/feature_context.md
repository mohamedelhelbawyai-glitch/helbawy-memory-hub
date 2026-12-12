# Feature: Knowledge to learn ("To learn") (FEAT-006)

> Short form of the feature context. Behaviour is defined in `spec.md`; structure and contracts in `plan.md` and `contracts/`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | Done (pending device QA) — `WI-0007` Completed 2026-12-12; spec approved (`U12`), plan approved (`U13`), verification approved (`U14`); not committed |
| Version | 1.0.0 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `contracts/file-plan.md`, `checklists/requirements.md`, `tasks.md`, `verification.md` |

Code context (written in Phase 05): `lib/features/learning/learning.md`.

## Overview and scope
The owner saves a topic to learn with Title, Source, What to cover, validated `http://`/`https://` Resource links, Priority (`Low`/`Medium`/`High`, default `Medium`), optional Review on date, and Tags (`KL-01`); views topics across three stage tabs (`To learn`, `Learning`, `Learned`) with counts sorted by Priority (high first) then Review on date (`KL-02`); moves a topic between stages (recording and displaying the stage-change date), saves separate Learning notes, and opens resource links in the device browser (`KL-03`); edits and soft-deletes a topic with a 5-second Undo (`KL-04`); and turns a `Learned` topic into a linked Skill pre-filled from the topic (`KL-05`, Could / Release 3, built in this run per `U4`). Extras chosen in `U6` (non-conflicting with stories): a `"To learn"` row on Home (`HOME-KL`, 5th row below Goals), Filter & sort (`KL-FS`, keeping `KL-02.1` as default), and a favorite star (`KL-FAV`). Stories decide behaviour on every gap or conflict; the Claude design decides visual look and copy (`U5`).

No account, backend or API (`U3`). Out of scope (`spec.md` *Out of Scope*): in-list search and global search (`U6`); `Settings > Recently Deleted` screen and restore after the 5-second Undo (`U6`); swipe-to-delete and multi-select delete; persistent unsaved form/notes drafts across app close (`D18`); showing source learning topics on a skill's detail screen or linking an existing skill without creating a new one; reminders or notifications for Review on dates; backend, sync, sharing or export.

## Key decisions
Full text: `spec.md` *Own Decisions* (`D1`–`D18`), `plan.md` *Own Technical Decisions* (`A1`–`A11`) and *Complexity Tracking* (`E1`–`E6`), `WI-0007` §6.
- `U4` / `D10`–`D12` `KL-05`: moving stage to `Learned` when unlinked offers `"Add as a skill?"` (and `"Add as skill"` stays available on detail while `Learned` and unlinked); pre-fills Skill Name = Title, Skill Notes = Learning notes (falling back to What to cover if empty), Level = `Beginner`; soft-deleted linked skill hides the link and restores on Undo; moving a linked topic back from `Learned` keeps the link stored.
- `U5` / `D1`–`D4` stories over design: three stage tabs (`To learn`, `Learning`, `Learned`) with filter-independent counts; default sort `"Priority, then review date"` (High → Medium → Low, earliest Review on date, undated last, tie-break `updatedAt DESC, id DESC`); list row shows title, priority badge, link count (`learningLinkCount`, Arabic CLDR plurals `D9`/`L3` with Western digits), Review on date (or `"No review date"`), up to 2 tags + `"+N"`, and favorite star; Source sits on detail only.
- `U7` / `D6`–`D8` detail stage & notes: immediate 3-option Stage control on detail (also editable in Edit) recording `"Stage updated {date}"`; Learning notes is separate from What to cover, edited only on detail with `"Save notes"` and Discard guard on Back, Edit, and `"Add as skill"` (`L2`); Edit form preserves Learning notes.
- `D13` / `FR-012` Skills detail and delete are unchanged; only the `"New skill"` flow gains optional pre-fill and created-skill id handoff (`R5-3`, `M1`).
- `D14` delete returns to list, drops tab and Home counts immediately, leaves any linked skill untouched, and shares one 5-second Undo across all five areas.
- `D15` Home's `"Nothing here yet"` shows only when all five areas (`Certificates`, `Notes`, `Skills`, `Goals`, `To learn`) are 0.
- `D16` `Updated at` changes on create, real `"Save changes"`, stage change, saving learning notes, and linking a skill; unchanged on favorite toggle, unchanged Edit save, Undo, or linked skill delete/restore.
- Plan `A1`–`A11`: zero cross-feature imports via `lib/shared/skill_lookup/` and `lib/shared/learning_count/`; `SkillFormCompletion` enum (`A4`); `M1` `_openExisting` dirty check (`A5`); `P-M1` race-safe `SkillPromptRequestListener`; `A9` keyed link rows + `L1` URL validation (`http://` or `https://` with dot host); `A10` `notesSyncVersion`; `P-L2` explicit in-flight guards.
- Plan exceptions `E1`–`E6`: `plan.md` *Complexity Tracking*.

## Dependencies
- **Feature dependencies**: `FEAT-001` (Welcome, Home and App Lock), `FEAT-005` (Skills — `KL-05` lookup & additive New Skill hook).
- **Code**: `lib/core/`; `lib/handlers/database/` (migration 5); `lib/shared/skill_lookup/` (new); `lib/shared/learning_count/` (new); `lib/shared/link_opener/` (reused, `url_launcher: ^6.3.3`); `lib/shared/local_data/`; `lib/shared/widgets/` (zero modifications); `lib/navigation/`.
- **Approved R5 items (`U13`)**: `R5-1`–`R5-6`, listed in `plan.md` *R5 Items Requiring User Approval at Phase 03 Checkpoint*.
- **New pub packages / permissions / native changes**: none (`pubspec.yaml`, `android/`, `ios/` untouched).

## Built (Phase 05)
- Learning module: `lib/features/learning/` (`domain`, `data`, `presentation`); code doc `lib/features/learning/learning.md`.
- Shared contracts: `lib/shared/skill_lookup/` (adapter `lib/features/skills/data/repositories/skill_lookup_impl.dart`), `lib/shared/learning_count/` (`LearningCountImpl`).
- Additive Skills New Skill hook: `lib/features/skills/presentation/{bloc/skill_form_bloc,pages/skill_form_page}.dart` (`SkillPrefill`, `SkillFormCompletion.returnId`, `M1` dirty guard; Skills detail and delete untouched); code doc `lib/features/skills/skills.md`.
- Storage: migration 5 (`_createLearningTopics`) in `lib/handlers/database/app_schema.dart` — tables `learning_topics`, `learning_topic_links`, `learning_topic_tags`; indexes `learning_topics_listing`, `learning_topics_by_skill`.
- Routing & l10n: `/learning`, `/learning/new`, `/learning/:id`, `/learning/:id/edit` (`?created=`, `?offerSkill=`) in `lib/navigation/{app_routes,app_router}.dart`; 44 new EN/AR keys in `lib/l10n/{app_en,app_ar}.arb` (353 keys per file).
- Home `"To learn"` row: `lib/features/home/presentation/{bloc/home_learning_{cubit,state}.dart,widgets/home_learning_row.dart}`, `home_areas_section.dart` (5th row below Goals); code doc `lib/features/home/home.md`, `README.md`.
- Undo & Reset: `LearningTopicDeletionCubit` wired in `lib/app/{app,app_undo_listener,widgets/app_gate,di/service_locator}.dart` (five areas).
- Deviations from `plan.md`: `WI-0007` §6.1 `IM-1` (`LearningTopicLocalDatasource.updateStage` returns `Future<bool>` to avoid spurious `changes` emission on same-stage no-op), `IM-2` (`test/app/goals_flow_test.dart:173` empty Home rows assertion updated 4 → 5).

## Links
- Spec: `specs/006-knowledge-to-learn/spec.md`
- Plan: `specs/006-knowledge-to-learn/plan.md`
- Data model & research: `specs/006-knowledge-to-learn/data-model.md`, `specs/006-knowledge-to-learn/research.md`
- Contracts: `specs/006-knowledge-to-learn/contracts/`
- Tasks & Coverage Matrix: `specs/006-knowledge-to-learn/tasks.md`
- Quickstart: `specs/006-knowledge-to-learn/quickstart.md`
- Code doc: `lib/features/learning/learning.md`
- Verification: `specs/006-knowledge-to-learn/verification.md`

## Verification (Phase 06)
Full report: `specs/006-knowledge-to-learn/verification.md`. Format 670 files, 0 changed; analyze 0 issues; `flutter test --coverage` 1524 passed / 0 failed / 0 skipped; line coverage `lib/features/learning/` 98.1% (domain 98.6%, data 100.0%, presentation 97.7%), `skill_lookup_impl.dart` 100.0%, overall `lib/` 95.3%. Debug APK and iOS `--no-codesign` builds green in Phase 05 (`T100`, not re-run). 107 spec IDs: 97 verified, 8 partial, 2 not verified (all P/N are device/OS-only). UI matrix 16/16 runs + Arabic CLDR link-count plurals pass. 3 LOW findings (none blocking; LOW #3 resolved in Phase 07 by writing this file and `FEAT-006`).

## Open items
Pending device QA (9 items from `verification.md`, accepted as follow-up under `U14`):
1. `SC-001`: end-to-end human timing — add a topic with title, priority, review date, and 2 resource links from Home in under 45 s.
2. `KL-03.3 / KL-03.E8 / FR-003`: tapping a saved resource link opens the full URL in the real Android/iOS external browser (and shows `"Could not open the link."` when no browser handles it).
3. `KL-01.E7 / KL-03.E7`: real device out-of-storage banner with `"Try again"` preserving entries.
4. `FR-009`: OS backup scope (Android Auto Backup / iOS iCloud backup) includes `my_hub.db` learning topics, links, and tags while excluding App lock data.
5. `SC-010`: airplane-mode execution of all non-browser scenarios on Android and iOS.
6. `FR-007 / KL-01.E9 / KL-03.E9 / D18`: App lock hides `To learn` screens, sheets, dialogs, and Undo bar in the OS app switcher and after real OS backgrounding; unlocking returns to the same screen with unsaved form entries and learning notes intact.
7. `SC-009`: visual inspection at 320 px narrow width and 2.0× text scale in Light/Dark × EN/AR for visual clipping, Arabic font shaping, unthemed surfaces, RTL Undo timer bar direction, and list/detail error states at 2.0×.
8. Native install & launch of staging Android APK and signed iOS build on physical Android and iOS devices (`T100` verified debug APK and `--no-codesign` iOS builds only).
9. `quickstart.md` device checks 1–10 on Android and iOS.

Follow-up (project-wide): refresh stale `specs/project_profile.md` via Project Discovery (`U10`).

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 1.0.0 | 2026-12-12 | context-registrar | Phase 07 final feature context: spec (`U12`), plan (`U13`), built & reviewed (`T001`–`T103`), verified (`verification.md`, `U14`), status Done (pending device QA) (`WI-0007`, `T105`) |
