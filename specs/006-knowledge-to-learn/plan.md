# Implementation Plan: Knowledge to learn ("To learn")

**Branch**: `006-knowledge-to-learn` | **Date**: 2026-12-12 | **Spec**: [spec.md](spec.md) (approved, `U12`) | **Work item**: `WI-0007`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md)

## Summary

Learning topics ("To learn") are permanent on-device records in the shared SQLite file `my_hub.db`, added by forward-only migration 5 (`learning_topics`, `learning_topic_links`, `learning_topic_tags`), with soft delete, a favorite star that never touches `updated_at`, and Reset handled by the existing `EraseAppData`. The feature is a self-contained module `lib/features/learning/` (`domain`, `data`, `presentation`) mirroring Goals (stage tabs, immediate detail progress actions) and Skills (priority/tag filters, locale-aware title order, narrow cross-feature lookup). All stage, priority, sorting, URL validation (`L1`), draft, and filter rules are pure Dart in the domain. External links open through the existing `lib/shared/link_opener/`. For `KL-05` ("Turn a learned topic into a skill", `U4`), Learning communicates with Skills strictly through a new narrow shared contract `lib/shared/skill_lookup/` (`SkillReference`, `SkillReferenceLevel`, `SkillPrefill`, `SkillLookup`) backed by an additive `SkillLookupImpl` adapter in Skills' data layer and an additive pre-fill / return-id hook on Skills' New Skill route and form (`M1`, `L2`) — zero cross-feature imports. Home reads the live topic count through `lib/shared/learning_count/` and shows `"To learn"` as the 5th row directly below Goals (`U6`). The app-wide `LearningTopicDeletionCubit` joins `AppUndoListener` and `AppGate` as the 5th area. **No new package, no platform permission, no native change.**

## Technical Context

- **Language/Version**: Dart `^3.13.2`, Flutter (`pubspec.yaml`).
- **Primary dependencies (all existing)**: `flutter_bloc` ^9.1.2 + `equatable` ^3.0.0, `go_router` ^18.1.5, `get_it` ^9.3.0, `sqflite_common_ffi` ^2.4.7, `url_launcher` ^6.3.3 (via `lib/shared/link_opener/`), `intl`, `flutter_localizations`. Flutter widgets: `TabBar`, `SegmentedButton`, `ChoiceChip`, `FilterChip`, `InputChip`, `SwitchListTile`, `showModalBottomSheet`, `showDatePicker`.
- **Storage**: `<support>/hub/db/my_hub.db` via `AppDatabase`, schema version 4 → 5.
- **Testing**: `flutter_test`; hand-written fakes (`test/support/`); real SQLite through `sqflite_common_ffi` for migration 4→5, repository CRUD, and soft-deleted linked skill hiding/Undo tests.
- **Target platforms**: Android and iOS (`CLAUDE.md`); leave `web`, `macos`, `linux`, `windows` untouched.
- **Project type**: mobile app, feature-first clean architecture (`lib/features/<name>/{domain,data,presentation}`).
- **Performance / scale**: single owner, tens to hundreds of topics; list loads all visible topics and filters/sorts in memory (`research.md` R-13).
- **Constraints**: offline only (`SC-010`, except browser handoff); Light/Dark × EN/AR × 320 px × 2.0× text (`SC-009`); Arabic keeps Western digits and CLDR plurals (`L3`).

## Constitution Check

`.specify/memory/constitution.md` is an unfilled template and no mistakes log exists, so, matching `003`–`005`, the constitution is the active project rule set: `CLAUDE.md`, `specs/project_profile.md` Rules Digest (cross-checked against `001`–`005` `feature_context.md`, `U10`), `.claude/rules/mobile-clean-architecture.md`, `.claude/rules/clean-code.md`, the memory rule "only narrow contracts go in `lib/shared`", and workflow §6. **Result: PASS**, with exceptions documented in *Complexity Tracking*.

| # | Principle (source) | Result | Evidence |
|---|---|---|---|
| C1 | Every user-facing string in `app_en.arb` and `app_ar.arb`; never edit `lib/l10n/generated/` (`CLAUDE.md`) | Pass | 44 new keys in EN + AR (`contracts/ui-and-l10n.md` §5.2); 60 reused; `flutter gen-l10n` regenerates |
| C2 | Check Arabic RTL and light/dark for UI (`CLAUDE.md`) | Pass | `ui_matrix_test.dart` Learning sweep (S4.9) + quickstart check 10 |
| C3 | Per-environment settings in `AppEnvironment`; no secrets (`CLAUDE.md`) | Pass (n/a) | No setting, key, or secret added |
| C4 | Network logging debug-only (`CLAUDE.md`) | Pass (n/a) | No network call |
| C5 | Backend/storage not chosen without asking (`CLAUDE.md`) | Pass | User approved on-device SQLite migration 5 (`U3`) |
| C6 | Dependency direction `presentation → domain ← data`; domain imports no Flutter, storage, or JSON (arch §1) | Pass | Learning domain imports only `core/`, `shared/skill_lookup/domain/`, and `shared/link_opener/domain/`; locale order selected in presentation |
| C7 | Feature module with `<feature>.md`; build order domain → data → presentation (arch §2, §10) | Pass | `lib/features/learning/learning.md`; slice order S1 → S2 → S3 → S4 (`file-plan.md`) |
| C8 | No cross-feature imports; shared code never depends on a feature (arch §2) | Pass | Learning reaches Skills only via `shared/skill_lookup/` and `AppRoutes`; Home reaches Learning only via `shared/learning_count/`; Skills never imports Learning. Grep check in review |
| C9 | Narrow shared contracts only, each justified (memory) | Pass | Two narrow contracts: `skill_lookup` (3-field `SkillReference`, 2-field `SkillPrefill`, 2-member read-only `SkillLookup`), `learning_count` (1-member `LearningCount`). No Learning widget or entity in `lib/shared/` |
| C10 | Entities separate from row models; mapping in data (arch §1, §4) | Pass | `LearningTopicRowModel` ↔ `LearningTopic`; `SkillLookupImpl` maps `Skill` → `SkillReference` |
| C11 | One use case per business action; one failure style (`Result`) (arch §3) | Pass | 13 use cases (`interfaces.md` §3); no new `FailureKind` |
| C12 | Existing state library (`flutter_bloc`), Cubit vs Bloc rule, no god holder (arch §5.1, §12) | Pass | Four Cubits, one Bloc; exact split as Goals & Skills (`research.md` R-17) |
| C13 | Async screens cover Initial, Loading, Loaded, Empty, Error; standard error fields (arch §5.1) | Pass with exceptions E2, E6 | `interfaces.md` §5; list Empty derived from Loaded (E2); `exception` typed `Object?` matching `Result` and siblings (E6) |
| C14 | Thin pages; every component its own widget; no `_buildX()` (arch §5.2) | Pass | Named widgets in `ui-and-l10n.md` §2; pages wire `BlocConsumer`, `PopScope`, dialogs, and navigation only |
| C15 | Design tokens only; no hardcoded colors/sizes/strings/assets (arch §6) | Pass | Zero new tokens or assets; `—` and `·` go through l10n keys (`learningNoValue`, `learningRowMeta`, `learningTabSummary`) |
| C16 | DI through `get_it`; interfaces in constructors; no mutable singleton (arch §7) | Pass | `interfaces.md` §7; `LearningTopicDeletionCubit` is a factory owned by `MyHubApp` |
| C17 | Navigation in one place (`AppRoutes` + `app_router.dart`) (arch §8) | Pass | `ui-and-l10n.md` §1; no raw route strings |
| C18 | Tests per layer mirroring source paths (arch §9) | Pass | Test plan below; `file-plan.md` |
| C19 | Reuse before adding; no duplicate component (awareness §5) | Pass with exception E4 | *Reuse evidence* below; zero shared widget edits; feature-local copies of Goals/Skills/Certificates widgets avoid non-additive edits to existing features (E4) |
| C20 | No new dependency without approval (awareness §3, R5) | Pass | Zero new packages |
| C21 | Both platforms checked for native impact (awareness §6–7) | Pass (n/a) | Zero native/manifest/plist/permission/Gradle/Xcode changes |
| C22 | Never touch generated files or secrets (R8) | Pass | Only `.arb` sources change; `flutter gen-l10n` regenerates |
| C23 | Clean code: small functions, intention-revealing names, no boolean flag parameters, minimal duplication (`clean-code.md`) | Pass with exception E5 | `SkillFormCompletion` enum replaces any boolean flag on `SkillFormPage`; `LearningValidation` isolates invalid link rows; pure `LearningTitleOrder` & `isValidWebUrl` avoid refactoring existing features (E5) |
| C24 | R1: no invented screens, fields, rules (workflow §6) | Pass | All fields from `FR-001`; no search, no Recently Deleted screen, no changes to Skills detail/delete (`FR-012`). Own technical decisions listed as A1–A11 |
| C25 | R5: surface migrations, new shared modules, cross-feature/app changes before approval | Pass | R5-1..R5-6 explicitly listed below for Phase 03 user checkpoint |

## Structure Decision

```text
lib/
├── handlers/database/app_schema.dart                      (+ migration 5 _createLearningTopics, R5-1)
├── shared/
│   ├── skill_lookup/domain/                               (new, R5-2)
│   │   ├── entities/skill_reference.dart                  (SkillReferenceLevel, SkillReference)
│   │   ├── entities/skill_prefill.dart                    (SkillPrefill)
│   │   └── repositories/skill_lookup.dart                 (SkillLookup)
│   └── learning_count/domain/learning_count.dart          (new, R5-4)
├── features/
│   ├── learning/
│   │   ├── learning.md
│   │   ├── domain/{entities,repositories,usecases}/
│   │   ├── data/{models,datasources,repositories}/
│   │   └── presentation/{bloc,pages,widgets}/
│   ├── skills/
│   │   ├── data/repositories/skill_lookup_impl.dart       (new adapter, additive, R5-2)
│   │   └── presentation/
│   │       ├── bloc/skill_form_bloc.dart                  (+ optional SkillPrefill?, additive, R5-3)
│   │       └── pages/skill_form_page.dart                 (+ SkillFormCompletion & M1 dirty guard, additive, R5-3)
│   └── home/presentation/
│       ├── bloc/{home_learning_cubit,home_learning_state}.dart
│       └── widgets/home_learning_row.dart, home_areas_section.dart (changed to 5 rows, R5-6)
├── app/{app.dart, app_undo_listener.dart, widgets/app_gate.dart, di/service_locator.dart} (changed, R5-5)
├── navigation/{app_routes.dart, app_router.dart}          (changed)
└── l10n/{app_en.arb, app_ar.arb}                          (changed, +44 keys)
```

Exact file-by-file map with copied patterns: [contracts/file-plan.md](contracts/file-plan.md).

### Reuse evidence (every file opened and verified)

| Existing file opened | Reused for |
|---|---|
| `lib/core/result.dart`, `lib/core/clock.dart` | `Result`/`Failure`/`FailureKind` (no new kind); `Clock` for timestamps, `stageChangedAt`, `today`, and 5 s Undo |
| `lib/handlers/database/app_database.dart`, `app_schema.dart` | Shared `my_hub.db`, forward-only migration list (`appMigrations`), `PRAGMA foreign_keys = ON`, damaged-DB protection |
| `lib/shared/local_data/` (`StartupCleanup`, `LocalDataRepositoryImpl`) | Reset erases `my_hub.db` (all topics, links, tags, deleted topics); zero changes |
| `lib/shared/link_opener/domain/repositories/link_opener.dart` | Browser launch for resource links (`KL-03.3`, `KL-03.E8`) via `OpenLearningLink`; `url_launcher: ^6.3.3` already wired |
| `lib/shared/certificate_lookup/**`, `features/certificates/data/repositories/certificate_lookup_impl.dart` | Pattern for `lib/shared/skill_lookup/` and `SkillLookupImpl` |
| `lib/shared/skill_count/domain/skill_count.dart`, `features/skills/data/repositories/skill_count_impl.dart` | Pattern for `LearningCount` and `LearningCountImpl` |
| `lib/features/skills/domain/repositories/skill_repository.dart`, `data/repositories/skill_repository_impl.dart`, `presentation/{bloc/skill_form_bloc,pages/skill_form_page,widgets/skill_form_view,widgets/skill_duplicate_dialog,widgets/linked_certificate_tile}.dart`, `domain/entities/{skill_draft,skill_level,name_order}.dart` | Verified exact pre-fill initialization (`AppTextInput` `initialValue`), M1 `_openExisting` behaviour, `SkillLookupImpl` source, merged `changes` stream, and linked-item tile pattern |
| `lib/features/goals/presentation/{pages/goals_list_page,pages/goal_detail_page,pages/goal_form_page,widgets/goals_list_view,widgets/goal_status_tabs,widgets/goal_status_request_listener}.dart` | Pattern for 3 stage tabs with counts, tab-selection listener after create, and detail/form flows |
| `lib/features/certificates/domain/usecases/validate_certificate.dart`, `open_verification_link.dart`, `presentation/widgets/{certificate_detail_view,certificate_link_row}.dart` | Verified exact `002` D8 URL validation rule (`L1`) and external link row display/launch |
| `lib/shared/widgets/` (`AppPage`, `CommandHeader`, `AppCard`, `AppBadge`, `AppEmptyState`, `AppIcon`, `AppTextInput`, `AppDateInput`, `FormFieldLabel`, `TagEditor`, `TagPill`, `SectionCaption`, `LabelledSection`, `ShimmerContainer`, `StoredDataError`, `ItemGone`, `StorageFullBanner`, `TodayBuilder`, `savedSnackBar`, `showDiscardChangesDialog`, `showConfirm`, `showDestructiveConfirm`) | Reused **as-is** with zero modifications (`AppDateInput` already allows any calendar date when `latest` is omitted) |
| `lib/app/{app,app_undo_listener,widgets/app_gate,di/service_locator}.dart`, `lib/navigation/{app_routes,app_router}.dart` | Verified 5th deletion cubit extension, DI registration order, and `/skills/new` route builder |
| `lib/features/home/presentation/{widgets/home_areas_section,widgets/home_skills_row,bloc/home_skills_cubit}.dart` | Extended cleanly from 4 rows to 5 rows (`HomeLearningRow` below `HomeGoalsRow`) |
| `lib/utils/assets/app_assets_icons.dart`, `lib/l10n/{app_en,app_ar}.arb`, `pubspec.yaml` | Confirmed `AppAssetsIcons.bookOpen` and all needed icons exist; audited 60 reused vs 44 new keys; verified zero new packages |
| `test/support/{app_harness,certificate_fakes}.dart`, `test/features/home/home_page_test.dart` | Verified test harness wiring and exact Home order/count assertions to extend |

## State Decision

| Holder | Kind | Reason |
|---|---|---|
| `LearningListCubit` | Cubit | Data-driven tabbed list plus simple commands (`selectStage`, query updates, optimistic `toggleFavorite`) — matches `GoalsListCubit` / `SkillsListCubit` |
| `LearningTopicDetailCubit` | Cubit | Single topic with direct actions (star, immediate stage change, learning notes draft & save, link skill, open link) — matches `GoalDetailCubit` + `CertificateDetailCubit` |
| `LearningTopicFormBloc` | Bloc | Multi-field New/Edit form with dynamic keyed link rows, per-row validation, dirty tracking, and Edit-to-detail skill-prompt handoff — matches `SkillFormBloc` / `GoalFormBloc` |
| `LearningTopicDeletionCubit` | Cubit (app-wide) | Soft delete, 5 s Undo surviving navigation and App lock — copy of `SkillDeletionCubit` |
| `HomeLearningCubit` | Cubit | Live count stream for Home — copy of `HomeSkillsCubit` |

Contracts for each holder, repository, and use case: [contracts/interfaces.md](contracts/interfaces.md). UI surfaces: [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md) §2.

## Contracts Summary & Routing

- **Shared**: `SkillLookup.findVisible(id)` / `changes`, `SkillReference`, `SkillReferenceLevel`, `SkillPrefill`; `LearningCount.watch()` (`interfaces.md` §1).
- **Repository**: `LearningTopicRepository` with `list`, `count`, `find` → `LearningTopicDetail`, `create`, `update`, `updateStage`, `updateLearningNotes`, `setLinkedSkill`, `setFavorite`, `delete`, `restore`, merged `changes` (`interfaces.md` §2).
- **Routing**: `/learning` and `/learning/:id` inside Home's shell branch (tabs shown); `/learning/new` and `/learning/:id/edit` on root navigator. New topic returns via `AppRoutes.learningCreated(topicId)` to select `To learn` tab (`D1`). Edit transitioning to `Learned` while unlinked returns via `AppRoutes.learningTopic(id, offerSkillToken: ...)` so `LearningTopicDetailPage` offers `"Add as a skill?"` once (`KL-04.E7`, `KL-05.1`). `"Add as skill"` pushes `/skills/new` with `extra: SkillPrefill(...)` and awaits `int? createdSkillId`. Tapping `// Linked skill` pushes `AppRoutes.skill(id)` so Back returns to topic detail (`KL-05.E5`). `appRedirect` is unchanged.

## New Tokens, Routes, Keys

- **Design tokens / assets**: none new.
- **Routes**: `AppRoutes.learning`, `learningNew`, `learningTopic(id, {offerSkillToken})`, `learningTopicEdit(id)`, `learningCreated(topicId)`, `learningCreatedOf(query)`, `learningOfferSkillOf(query)`.
- **Persistence**: migration 5 tables `learning_topics`, `learning_topic_links`, `learning_topic_tags`, indexes `learning_topics_listing`, `learning_topics_by_skill`. No preference or secure-storage key.
- **Endpoints / env vars**: none.
- **Translation keys**: 44 new keys (EN + AR) and 60 reused (`contracts/ui-and-l10n.md` §5).

## Platform Impact & New Dependencies

- **Platform impact**: None. Zero changes to Android or iOS permissions, `AndroidManifest.xml`, `Info.plist`, entitlements, Gradle, Xcode, notifications, background tasks, or backup rules. `my_hub.db` is already included in OS device backup while App lock stays excluded (`FR-009`).
- **New dependencies**: None (`pubspec.yaml` unchanged; `url_launcher: ^6.3.3` already present via `lib/shared/link_opener/`).

## Resolution of Carried-Over `spec-reviewer` Notes (`U12`, WI-0007 §8)

| Note | Resolution in Plan & Contracts |
|---|---|
| **M1** (`KL-05.E4` Discard prompt on untouched vs edited pre-filled New skill form + Back stack) | `SkillFormBloc` initializes `_opening` to the pre-filled `SkillDraft`, so `isDirty == false` until the user edits a field (`interfaces.md` §1.1, `research.md` R-6). When tapping `"Open existing skill"` on the duplicate warning: if `state.isDirty` is `true` (edited pre-filled form or any normal New/Edit skill form), `showDiscardChangesDialog` asks first; if `state.isDirty` is `false` (untouched pre-filled form, zero user edits), it skips the redundant Discard prompt. In both cases it runs `context.pop()` (returning `null` to topic detail — nothing linked) followed by `router.push(AppRoutes.skill(existingId))`, so Back from the opened existing skill returns directly to `/learning/:id`. |
| **L1** (Explicit URL validation rule for `KL-01.E4` / `FR-003`) | `ValidateLearningTopic.isValidWebUrl` uses the exact `002-certificates` D8 rule (`data-model.md` §2.1, `interfaces.md` §3): trim, reject empty or internal whitespace, require `^https?://` (case-insensitive), require `Uri.tryParse(link)?.host.contains('.') == true`. Blank rows are ignored and dropped on save; invalid non-empty rows produce per-row `invalidLinkKeys` showing `l10n.badLink` only on the invalid row(s). |
| **L2** (Tapping `"Add as skill"` from `KL-05.1` prompt with unsaved learning notes) | Both the `"Add as a skill?"` dialog confirmation and the detail `"Add as skill"` button route through one `_startAddAsSkill(context)` helper (`ui-and-l10n.md` §2, `research.md` R-8). If `state.hasUnsavedNotes` is `true`, it shows `showDiscardChangesDialog(context)` (`KL-03.E6`); `"Keep editing"` stays with unsaved notes intact; `"Discard"` resets the draft via `discardNotesDraft()` and opens `/skills/new` pre-filled from the topic's **saved** learning notes (falling back to `What to cover` if empty). |
| **L3** (Arabic ICU plural keys/forms + final sort tie-breaker) | `learningLinkCount` uses standard CLDR Arabic plural forms (`ui-and-l10n.md` §5.2): `=0{0 روابط}`, `one{رابط واحد}`, `two{رابطان}`, `few{{n} روابط}` (`n % 100` in `3..10`), `many{{n} رابطًا}` (`n % 100` in `11..99`), `other{{n} رابط}` (`n >= 100` with `n % 100` in `0..2`), Western digits, tested for `0, 1, 2, 3, 10, 11, 99, 100, 103, 111`. All four sorts in `LearningListQuery` explicitly break final ties with `updatedAt DESC, id DESC` (`data-model.md` §2.1). |

## R5 Items Requiring User Approval at Phase 03 Checkpoint

| # | What | Why needed | Rejected simpler alternative | Status |
|---|---|---|---|---|
| **R5-1** | Append migration 5 `_createLearningTopics` to `lib/handlers/database/app_schema.dart` (schema v4 → v5: `learning_topics`, `learning_topics_listing`, `learning_topics_by_skill`, `learning_topic_links`, `learning_topic_tags`) | Persist learning topics, links, tags, and optional skill link in `my_hub.db` (`U3`, `FR-005`) | Separate DB file (duplicates Reset, damaged-DB handling, backup) | Approved in principle (`U3`); confirm exact DDL |
| **R5-2** | New narrow shared module `lib/shared/skill_lookup/` (`SkillReference`, `SkillReferenceLevel`, `SkillPrefill`, `SkillLookup`) + additive `SkillLookupImpl` adapter in `lib/features/skills/data/repositories/` + DI registration | `KL-05` reads linked skill live state & passes pre-fill without any cross-feature import (`U4`, arch §2) | Direct SQL join on `skills` table from Learning; cross-feature import (forbidden) | **Needs user approval** |
| **R5-3** | Additive pre-fill & return-id hook on Skills' New Skill flow (`SkillFormBloc` optional `SkillPrefill?`, `SkillFormPage` optional `SkillFormCompletion` + M1 `isDirty` guard on `_openExisting`, `app_router.dart` reading `state.extra as SkillPrefill?` on `/skills/new`) | `KL-05.2`–`KL-05.3`, `KL-05.E3`–`E4` (M1) reuse Skills' form, validation, duplicate check, and certificate linking; existing Skills flows stay byte-identical | Duplicating the entire Skill form inside Learning | **Needs user approval** |
| **R5-4** | New narrow shared module `lib/shared/learning_count/` (`LearningCount`) | Home `"To learn"` row reads live count without importing Learning (`HOME-KL`, `U6`) | Home importing `features/learning/` (forbidden) | **Needs user approval** |
| **R5-5** | Extend app-wide deletion/Undo wiring (`app.dart`, `app_undo_listener.dart`, `widgets/app_gate.dart`, `service_locator.dart`) for 5th cubit `LearningTopicDeletionCubit` (mutual withdrawal, restore navigation, Reset clear) | Single 5-second Undo across all 5 areas (`KL-04.E10`–`E15`, `D14`) | Second Undo listener (fights over `clearSnackBars`); cross-area registry refactor (out of scope, E3) | **Needs user approval** |
| **R5-6** | Extend `HomeAreasSection` (`home_areas_section.dart`), Home router providers, and `home_page_test.dart` to 5 rows (`Certificates`, `Notes`, `Skills`, `Goals`, `To learn`), 5 placeholders, empty only when all 5 are 0 | `HOME-KL.1`–`.4`, `FR-011`, `D15`, `U6` | — (required by `U6`) | Approved by `U6`/`U12`; confirm test update |

## Implementation Slices

Four slices of ~20 tasks each (`U1`), each ending green (`dart format`, `flutter analyze`, `flutter test`), followed by one `code-reviewer` pass on the full diff after S4. Detailed file list: [contracts/file-plan.md](contracts/file-plan.md).

- **S1 — Shared contracts, migration 5, domain & data (~21 tasks).** `lib/shared/skill_lookup/`, `lib/shared/learning_count/`, `SkillLookupImpl`, migration 5, all Learning domain entities/rules/use cases, datasource, repository (with merged `SkillLookup.changes` & soft-delete hiding), unit & SQLite tests.
- **S2 — Wiring, l10n, tabbed list, detail (stage, notes, links, star), Home 5th row (~21 tasks).** All 44 EN/AR strings, DI, list & detail routes, `LearningListCubit`, `LearningTopicDetailCubit`, tabbed list & detail screens (immediate stage toggle, learning notes save & discard guard, external links, read side of `// Linked skill`), Home `"To learn"` row & 5-row `HomeAreasSection`.
- **S3 — Topic form (new + edit) & KL-05 conversion flow (~19 tasks).** `LearningTopicFormBloc`, New & Edit forms with dynamic keyed resource links, additive Skills pre-fill/return hook (`M1`), `"Add as a skill?"` prompt & detail action (`L2`), full app flow tests (`learning_flow_test.dart`).
- **S4 — Delete & Undo, Filter & sort, UI matrix, docs (~16 tasks).** `LearningTopicDeletionCubit`, 5-area `AppUndoListener` / `AppGate` / `MyHubApp`, Filter & sort sheet and chips, delete flow tests, Light/Dark × EN/AR × 320 px × 2.0× UI matrix sweep, code docs.

## Requirement Map

| Spec IDs | Covered by (slice) |
|---|---|
| `KL-01.1`, `KL-01.E1`, `KL-01.E2`, `KL-01.E3`, `FR-001`, `U8` | `LearningTopicDraft`, `LearningLinkDraft`, `LearningTopicFormView`, `LearningPriorityPicker`, `LearningResourceLinksEditor`, `AppDateInput`, `TagEditor` (S1 rules, S3 UI) |
| `KL-01.2`, `KL-01.E4`, `KL-04.E4`, `FR-003`, `L1` | `ValidateLearningTopic` (`isValidWebUrl`, `invalidLinkKeys`), per-row `l10n.badLink` (S1, S3) |
| `KL-01.3`, `KL-04.E4` | `ValidateLearningTopic` (`titleRequired`), `l10n.titleRequired` (S1, S3) |
| `KL-01.4`, `KL-01.E5`, `D1` | `SaveNewLearningTopic`, `insert` transaction, `AppRoutes.learningCreated`, `LearningTabRequestListener`, `savedSnackBar` (S1, S2, S3) |
| `KL-01.E6`, `KL-04.E3` | `PopScope` + `showDiscardChangesDialog` in `LearningTopicFormPage` (S3) |
| `KL-01.E7`, `KL-04.E6` | `StorageFullBanner`, `couldNotSave`, transactional `insert`/`update`, failure mapping (S1, S3) |
| `KL-01.E8`, `KL-03.E10`, `KL-04.E16`, `D17` | `isSaving`, `isSavingStage`, `isSavingNotes`, `_isDeleting`/`_isRestoring`, link-launch / add-skill in-flight guards (S2, S3, S4) |
| `KL-01.E9`, `KL-03.E9`, `FR-007`, `D18` | Route-scoped form bloc & detail cubit preserved across `AppGate` lock/unlock; no persistent drafts table (S2, S3, S4) |
| `KL-02.1`, `KL-02.E1`, `FR-002`, `SC-003`, `L3` | `LearningStageTabs`, `LearningListQuery.countByStage`, `priorityThenReviewDate` sort with `updatedAt DESC, id DESC` tie-break (S1, S2) |
| `KL-02.2`, `KL-02.E2`, `D3`, `D9`, `L3` | `LearningTopicRow`, `LearningPriorityBadge`, `learningLinkCount` (EN + Arabic CLDR plurals), `learningRowMeta`, 2 tags + `+N`, star (S2) |
| `KL-02.E3`, `KL-02.E4`, `D2` | `LearningListView` derived states: empty list (no filter button), empty tab `"{Stage} · 0"` even with filters (S2) |
| `KL-02.E5`, `KL-02.E6`, `KL-02.E8` | `LearningSkeleton` (no Add button), `StoredDataError` with Retry + Reset (S2) |
| `KL-02.E7` | `LearningTopicDetailView`, `LearningTopicFactsCard`, `LearningStageSection`, `LearningLinkedSkillSection`, `LearningResourceLinksSection`, `LearningNotesSection` (S2) |
| `KL-02.E9`, `KL-04.E8`, `KL-05.E10` | `LearningTopicDetailNotFoundState`, `LearningTopicFormNotFoundState`, `ItemGone(backRoute: AppRoutes.learning)` (S2, S3) |
| `KL-02.E10`, `KL-FS.6`, `KL-FS.7`, `D5` | List cubit on `/learning` route keeps tab/filters/sort across detail & form; resets on open from Home (S2, S4) |
| `KL-02.E11`, `FR-006` | `deleted_at IS NULL` in every read and count (S1) |
| `KL-03.1`, `KL-03.E1`–`E4`, `D7`, `SC-005` | `ChangeLearningStage`, `LearningStageChange.dateFor`, `LearningStageSection`, immediate save + revert + preserved `notesDraft` (S1, S2) |
| `KL-03.2`, `KL-03.E5`–`E7`, `D8`, `SC-005` | `SaveLearningNotes`, `LearningNotesSection`, `notesSyncVersion`, `PopScope` & Edit discard guard, `StorageFullBanner` / `couldNotSave` (S1, S2) |
| `KL-03.3`, `KL-03.E8`, `FR-003` | `OpenLearningLink` → `LinkOpener`, `LearningResourceLinkRow` (stripped scheme, LTR), `linkFailed` snackbar (S1, S2) |
| `KL-04.1`, `KL-04.E1`, `KL-04.E2`, `KL-04.E5`, `KL-04.E7`, `D6`, `D16` | `LearningTopicDraft.of`, `UpdateLearningTopic`, Edit `LearningStagePicker`, not-dirty close without write, preserved `learningNotes`/`linkedSkillId`, `offerSkillToken` handoff (S1, S3) |
| `KL-04.2`, `KL-04.E9`–`E16`, `D14`, `SC-006` | `DeleteLearningTopic`, `RestoreLearningTopic`, `LearningTopicDeletionCubit`, `deleteLearningTopicAfterConfirming`, 5-area `AppUndoListener` & `AppGate` (S4) |
| `HOME-KL.1`–`.4`, `FR-011`, `D15` | `LearningCount`, `LearningCountImpl`, `HomeLearningCubit`, `HomeLearningRow` (`bookOpen`), 5-row `HomeAreasSection` (S1, S2) |
| `KL-05.1`–`.3`, `KL-05.E1`–`E11`, `FR-004`, `FR-012`, `D10`–`D13`, `SC-007`, `M1`, `L2` | `SkillLookup`, `SkillLookupImpl`, `SkillPrefill`, additive `SkillFormBloc`/`SkillFormPage` pre-fill + `SkillFormCompletion.returnId` + M1 `_openExisting` dirty guard, `askToAddAsSkill`, `SkillPromptRequestListener`, `_startAddAsSkill` (with L2 unsaved-notes discard check), `LinkSkillToTopic`, `LearningLinkedSkillSection` (S1, S2, S3) |
| `KL-FS.1`–`.7`, `D4`, `D5` | `LearningListQuery`, `LearningTitleOrder`, `tagOptionsOf`, `LearningFilterButton`, `LearningFilterSheet`, `LearningFilterChips` (S1 rules, S4 UI) |
| `KL-FAV.1`–`.3`, `D16` | `LearningFavoriteButton`, `setFavorite` without `updated_at`, optimistic revert (S1, S2) |
| `FR-005`, `FR-008`, `FR-009`, `SC-002`, `SC-008`, `SC-010` | Migration 5, `EraseAppData` unchanged, OS backup unchanged, transactional writes, offline-first flow tests (S1, S3, S4) |
| `FR-010`, `SC-009`, UI matrix | 44 EN/AR keys; `ui_matrix_test.dart` Learning sweep (S2 keys, S4 sweep) |

## Test Plan

| Layer | Tests (paths in `contracts/file-plan.md`) |
|---|---|
| Domain | `keyOf`; `LearningTitleOrder` (Latin vs Arabic first, Arabic folding, "other" bucket, totality/transitivity); `LearningStageChange.dateFor`; `LearningTopicDraft` (80-rune title limit, tags `#`/trim/case-dedupe/8 max/remove, links add/change/remove >1 vs remove sole row clears with new key, `resolvedLinks` drops blank & trims, equality compares link URLs ignoring keys, `of(topic)` seeds 1 empty link when none & excludes `learningNotes`); `ValidateLearningTopic` (`L1`: valid `http://`/`https://` with trim, invalid scheme/no-dot/spaces, blank row ignored, per-row `invalidLinkKeys`, empty/spaces title); `LearningListQuery` (tabs, counts ignoring filters, priority/favorites/tags AND+OR matching, all 4 sorts with dated/undated review dates and `updatedAt DESC, id DESC` tie-breaks [`L3`], `matchCount`, `activeCount`, `cleared`, `tagOptionsOf` merged spelling) |
| Data (`sqflite_common_ffi`) | Schema v5 tables & indexes; v4 → v5 keeps certificates, notes, goals, skills; CHECK constraints (priority, stage, favorite, non-empty link url); cascades & `ON DELETE SET NULL`; atomic `insert` & `update`; `update` preserves `learning_notes`, `linked_skill_id`, `is_favorite`, `created_at` and updates `stage_changed_at` iff stage changed; `updateStage` no-op on same stage; `updateLearningNotes` stores trimmed/null; `setLinkedSkill` updates `linked_skill_id` + `updated_at`; `setFavorite` keeps `updated_at`; soft delete & restore preserve links/tags/notes/skill-link; `find` with real `SkillRepositoryImpl` + `SkillLookupImpl` hides soft-deleted skill and restores on Undo without touching topic `updated_at`; `changes` fires on skill delete/restore/edit; `storageFull` & `storageUnreadable`; `SkillLookupImpl` unit tests |
| State holders | `LearningListCubit` (load, error, retry, tabs, pending stage before load, query methods, star optimistic + revert + guard, stale read dropped). `LearningTopicDetailCubit` (load, error, retry, NotFound, star revert, immediate stage toggle + no-op + revert + preserves unsaved `notesDraft` + `addSkillPromptCount` only when unlinked `Learned`, notes draft/discard/save/trim-sync/storageFull/saveFailed/notFound, `linkSkill` success/notFound/failure, `openLink` failure, live reload on `SkillLookup.changes`). `LearningTopicFormBloc` new & edit (validation per link row, dynamic link add/remove, tags, dirty check, not-dirty edit closes without write, `offerSkillToken` only when stage newly `Learned` while unlinked, `storageFull`/`saveFailed`/`notFound`, double-save guard). `LearningTopicDeletionCubit` (delete, expiry, Undo, Undo failure re-offer, replace, clear, repeat guard). `HomeLearningCubit` (Initial, Loading, Empty, Loaded, Error, retry). `SkillFormBloc` additive pre-fill tests (`isDirty == false` untouched, `isDirty == true` on edit) |
| Widgets | List: 3 tabs + counts, default sort, rows (ellipsis, link count EN + Arabic CLDR 0/1/2/3/10/11/99/100/103/111, Review on vs No review date, priority badge variants, +N tags, star doesn't open), empty list without filter button, empty tab with filters, loading without Add, error with Reset; filter sheet (4 sorts, Show N for selected tab, Clear all, dismiss, merged tags), chips, no matches. Detail: priority badge + caption, facts card with `—`, 3-option Stage control & stage-change caption hidden until changed, resource link rows (stripped scheme, LTR, tap launches), Learning notes save enabled/disabled, storage-full banner, PopScope & Edit discard dialog, `// Linked skill` tile vs `"Add as skill"` button, gone, error. Form: new vs edit (Stage edit-only), per-row link errors, add/remove/clear sole link, Discard dialog only when dirty, storage banner. Skills `SkillFormPage`: pre-filled values, `SkillFormCompletion.returnId` popping id, M1 untouched vs edited `"Open existing skill"`. Home: 5 rows in order, 5 shimmers, empty only when all 5 are 0, error retry |
| App flows | `learning_flow_test.dart`: add → `To learn` tab & sort → stage change + learning notes + browser link → edit → KL-05 prompt & detail action → M1 untouched/edited duplicate → Back from opened existing skill returns to topic detail → L2 unsaved notes discard → soft-delete linked skill hides & Undo restores → move back from Learned keeps link → restart persistence (`SC-002`). `learning_delete_flow_test.dart`: delete linked topic → skill untouched → Undo restores topic/links/notes/link and opens detail → mutual withdrawal across all 5 areas → across App lock → Reset during Undo |
| UI matrix | Learning list (tabs, rows, chips), detail (stage, linked skill, links, learning notes), form (new/edit, multiple links, 8 tags), filter sheet, `"Add as a skill?"` dialog, Home (5 rows): Light & Dark × EN & AR × 320 px × 2.0× text, no overflow, Western digits, Arabic plurals |
| Regression | Full suites of Certificates, Notes, Goals, Skills, and `test/app` stay green |

**Profile DoD checks**: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (full suite with counts reported), `flutter build apk --flavor staging --debug`, and iOS debug build (`--no-codesign`) where toolchain allows. Device-only checks (`quickstart.md`) reported as pending device QA if not run on hardware.

## Risks

- **`AppUndoListener` grows to 5 concrete cubits.** Mitigation: exact same per-area pattern; existing Certificate/Note/Goal/Skill delete flow tests stay green + new 5-area cross-withdrawal tests (Complexity Tracking E3).
- **Additive `SkillFormBloc` / `SkillFormPage` pre-fill hook** touches an existing feature. Mitigation: strictly additive optional parameters with existing defaults; zero changes when `prefill == null`; full Skills test suite + new pre-fill & M1 tests guard behaviour.
- **Controlled `TextEditingController` in `LearningNotesSection`** must never overwrite active typing while still resetting on Discard or post-save trim. Mitigation: explicit `notesSyncVersion` counter bumped only on load/discard/trim, tested in `learning_topic_detail_page_test.dart`.
- **Home 5th row** updates `home_page_test.dart` counts (4 → 5). Mitigation: scoped strictly to adding `HomeLearningRow` below `HomeGoalsRow` (`U6`).

## Own Technical Decisions (A-list, for Phase 03 checkpoint)

| ID | Decision | Why / alternative |
|---|---|---|
| A1 | Feature module `lib/features/learning/` and routes `/learning/*` | Matches `Main.dc.html` `learning` & `$ ls learning/`; concise like siblings |
| A2 | `SkillLookup.findVisible(int id)` reads `SkillRepository.list()` (instead of `find(id)`) | Avoids unnecessary `CertificateLookup` reads from Learning and works seamlessly with `FakeSkillRepository` in `AppHarness` |
| A3 | `SkillReferenceLevel` enum inside `lib/shared/skill_lookup/` instead of moving `SkillLevel` out of Skills | Keeps Skills' domain untouched (additive only); maps cleanly in `SkillLookupImpl` |
| A4 | `SkillFormCompletion { navigate, returnId }` enum on `SkillFormPage` instead of a boolean flag | Clean code rule (no boolean flag parameters); 100% additive default (`navigate`) |
| A5 | Resolve **M1**: `_openExisting` checks `state.isDirty` before showing Discard | Untouched pre-filled New skill form has no user edits to discard (`KL-05.E3`), while edited pre-filled & all normal Skill forms still confirm Discard |
| A6 | Run `"Add as a skill?"` exclusively on `LearningTopicDetailPage` (via `addSkillPromptCount` on detail stage change and `?offerSkill=<token>` after Edit stage change) | One handler; keeps `/learning/:id` underneath `/skills/new` so Back from `"Open existing skill"` always returns to topic detail (`M1`) |
| A7 | Resolve **L2**: both `"Add as a skill?"` dialog and detail `"Add as skill"` button share `_startAddAsSkill(context)` checking `hasUnsavedNotes` → Discard | Consistent with `KL-03.E6`; pre-fills from saved learning notes (fallback `What to cover`) |
| A8 | Return from New topic via `AppRoutes.learningCreated(topicId)` (`/learning?created=<id>`) | Selects `To learn` tab (`D1`) without promoting `LearningStage` to `lib/shared/` |
| A9 | Keyed `LearningLinkDraft(key, url)` + `LearningValidation(titleRequired, invalidLinkKeys)` | Stable controllers when removing middle link rows; per-row inline URL errors (`KL-01.2`, `KL-01.E3`, `KL-01.E4`, `L1`) |
| A10 | `notesSyncVersion` in `LearningTopicDetailLoadedState` for `LearningNotesSection` | Prevents cursor jumps while preserving unsaved notes across stage toggles (`KL-03.E4`) and cleanly syncing on Discard / post-save trim |
| A11 | Learning adds its own keys where sibling keys share wording (`learningNotNow`, `learningTabSummary`, `learningNoValue`, `learningFavoriteAdd/Remove`, `learningNoMatchesBody`, `learningRemoveLink`) | `004` Q1 / `005` A8 precedent: no key name points at another feature |

## Complexity Tracking

| # | Exception | Why needed | Simpler alternative rejected because |
|---|---|---|---|
| E1 | New shared module `lib/shared/skill_lookup/` (`SkillReference`, `SkillReferenceLevel`, `SkillPrefill`, `SkillLookup`) + `SkillLookupImpl` + additive `SkillFormBloc`/`SkillFormPage` hook | `KL-05` requires reading linked skill visibility/name/level and creating a pre-filled skill without cross-feature imports (arch §2) | Direct SQL join on `skills` couples Learning to Skills' schema; duplicating Skill form inside Learning drifts from Skills' validation/duplicate rules |
| E2 | `LearningListCubit` has no separate `Empty` state class; empty list, empty tab, and no-matches derive from `LearningListLoadedState` | All three need tab counts and active query (`KL-02.E3`, `KL-02.E4`, `KL-FS.5`) | Separate Empty state would duplicate `Loaded`'s counts and query (same as Goals E3 & Skills E2) |
| E3 | `AppUndoListener` handles five concrete deletion cubits | Single Undo bar across all five areas (`KL-04.E13`) | Generic deletion registry is a cross-area refactor outside this feature's scope; a second listener fights over `clearSnackBars` (same as Skills E3) |
| E4 | Learning has its own filter sheet, chips, stage tabs, row, link row, and favorite button following Goals/Skills/Certificates layouts | Contents differ (priorities, 4 sorts, 3 stages, link counts) and sibling widgets are feature-local | Promoting and generalizing Goals/Skills/Certificates widgets would be a broad non-additive refactor across 3 existing features (same as Skills E4) |
| E5 | `LearningTitleOrder` and `ValidateLearningTopic.isValidWebUrl` live in Learning's domain rather than refactoring Skills/Certificates/Notes to extract shared helpers | Avoids touching 3 unrelated features' domain & test files for small pure-Dart utilities | Moving `NameOrder` and `_isWebLink` to `lib/core/` touches Skills, Certificates, and Notes outside this feature's scope |
| E6 | Error states type `exception` as `Object?`, not `Exception?` as arch §5.1 example shows | `Failure.exception` in `lib/core/result.dart` and every sibling error state hold `Object?` because SQLite/file errors include `Error` subtypes | Narrowing to `Exception?` would drop `Error` values or diverge from all 4 sibling features (same as Skills E6) |

## Documentation and Registry Deliverables (proposed for Phase 07 `context-registrar`, R11)

- **Phase 03 artifacts (this phase)**: `specs/006-knowledge-to-learn/{plan,research,data-model,quickstart}.md`, `specs/006-knowledge-to-learn/contracts/{interfaces,ui-and-l10n,file-plan}.md`.
- **Proposed `specs/006-knowledge-to-learn/feature_context.md` outline** (§0–§14):
  - §0 Identity: `FEAT-006`, Knowledge to learn ("To learn"), branch `006-knowledge-to-learn`, work item `WI-0007`.
  - §1 Purpose & scope: KL-01..KL-05 + U6 extras (Home 5th row, favorites, filter & sort); out of scope: search, Recently Deleted screen, backend.
  - §2 Architecture: `lib/features/learning/{domain,data,presentation}`, `lib/shared/skill_lookup/`, `lib/shared/learning_count/`, additive Skills New Skill pre-fill/return hook.
  - §3 Persistence: `my_hub.db` migration 5 (`learning_topics`, `learning_topic_links`, `learning_topic_tags`), soft delete + 5 s Undo, Reset via `EraseAppData`.
  - §4 Routes & navigation: `/learning`, `/learning/new`, `/learning/:id`, `/learning/:id/edit`, `?created=`, `?offerSkill=`, KL-05 `push<int>(/skills/new, extra: SkillPrefill)`.
  - §5–§13 Links to `spec.md`, `plan.md`, `data-model.md`, `research.md`, `contracts/*`, `quickstart.md`, `lib/features/learning/learning.md`.
  - §14 Open questions: none (all resolved in U1–U12; Phase 03 R5 checkpoint items R5-1..R5-6).
- **Proposed `specs/feature_catalog.json` (`FEAT-006`) notes**:
  - `id`: `FEAT-006`, `name`: `"Knowledge to learn"`, `dependencies`: `["FEAT-001", "FEAT-005"]`, `contextFilePath`: `"specs/006-knowledge-to-learn/feature_context.md"`.
  - `notes`: Migration 5 (`learning_topics`, `learning_topic_links`, `learning_topic_tags`); narrow shared contracts `lib/shared/skill_lookup/` and `lib/shared/learning_count/`; additive pre-fill/return-id hook on Skills' New Skill flow (KL-05); 5th Home row below Goals; 5th area in `AppUndoListener`/`AppGate`; zero new packages or platform permissions; M1/L1–L3 resolved.
- **Phase 05 code docs**: `lib/features/learning/learning.md` (new), `lib/features/home/home.md`, `lib/features/skills/skills.md`, `README.md` (if it lists features).
