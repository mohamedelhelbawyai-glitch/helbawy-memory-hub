# Implementation Plan: Skills

**Branch**: `005-skills` | **Date**: 2026-12-11 | **Spec**: [spec.md](spec.md) (approved, `U14`) | **Plan**: approved (`U15`; `plan-reviewer` round 1 PASS) | **Work item**: `WI-0006`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md)

## Summary

Skills are permanent on-device records in the shared SQLite file `my_hub.db`, added by forward-only migration 4 (`skills`, `skill_tags`, `skill_certificates`), with soft delete, a favorite that never touches `updated_at`, and Reset handled by the existing `EraseAppData`. The feature is a new module `lib/features/skills/` (`domain`, `data`, `presentation`) mirroring Goals. Grouping, ordering, duplicate, tag and filter rules are pure Dart in the domain. Skills reads certificates only through a new narrow, read-only shared contract `lib/shared/certificate_lookup/` (id, title, issuer), implemented by an adapter in the Certificates data layer; Home reads the count through `lib/shared/skill_count/`. Link rows live in `skill_certificates`, owned by Skills; a link is hidden while its certificate is soft-deleted by filtering against the lookup's visible certificates, and is never written when a certificate is deleted or restored. The app-wide `SkillDeletionCubit` joins `AppUndoListener` and `AppGate`. Home shows four rows: Certificates, Notes, Skills, Goals (`U13`). **No new package, no platform permission, no native change.**

## Technical Context

- **Language/Version**: Dart `^3.13.2`, Flutter (`pubspec.yaml`).
- **Primary dependencies (all existing)**: `flutter_bloc` ^9.1.2 + `equatable` ^3.0.0, `go_router` ^18.1.5, `get_it` ^9.3.0, `sqflite_common_ffi` ^2.4.7, `intl`, `flutter_localizations`. Flutter widgets: `SegmentedButton`, `CheckboxListTile`, `ChoiceChip`, `FilterChip`, `InputChip`, `SwitchListTile`, `showModalBottomSheet`, `showDatePicker`.
- **Storage**: `<support>/hub/db/my_hub.db` via `AppDatabase`, schema version 3 → 4.
- **Testing**: `flutter_test`; hand-written fakes (`test/support/`); real SQLite through `sqflite_common_ffi` for data, migration and link-hiding tests.
- **Target platforms**: Android and iOS (`CLAUDE.md`); nothing for `web`, `macos`, `linux`, `windows`.
- **Project type**: mobile app, feature-first clean architecture (`lib/features/<name>/{domain,data,presentation}`).
- **Performance / scale**: one owner, tens to hundreds of skills and certificates; the list loads all visible skills and groups in memory (research R-8).
- **Constraints**: offline only (`SC-009`); EN/AR × light/dark × 320 px × 2.0× text; Arabic uses Western digits.

## Constitution Check

`.specify/memory/constitution.md` is an unfilled template and no mistakes log exists, so, as in `003` and `004`, the constitution is the set of project rules: `CLAUDE.md`, `.claude/rules/mobile-clean-architecture.md`, `.claude/rules/clean-code.md`, `.claude/rules/mobile-project-awareness.md`, the memory rule "only narrow contracts go in `lib/shared`", and workflow §6. **Result: PASS**, with the exceptions recorded under *Complexity Tracking*.

| # | Principle (source) | Result | Evidence |
|---|---|---|---|
| C1 | Every user-facing string in `app_en.arb` and `app_ar.arb`; never edit `lib/l10n/generated/` (`CLAUDE.md`) | Pass | 40 new keys with both languages, `contracts/ui-and-l10n.md` §5.2; `flutter gen-l10n` regenerates |
| C2 | Check Arabic RTL and light/dark for UI (`CLAUDE.md`) | Pass | `ui_matrix_test.dart` Skills sweep (S4.9); quickstart check 13 |
| C3 | Per-environment settings in `AppEnvironment`; no secrets | Pass (n/a) | No setting, key or secret |
| C4 | Network logging debug-only | Pass (n/a) | No network call |
| C5 | Backend/storage not chosen without asking (`CLAUDE.md`) | Pass | User chose on-device SQLite, migration 4 (`U3`) |
| C6 | Dependency direction `presentation → domain ← data`; domain imports no Flutter, storage or JSON (arch §1) | Pass | Skills domain imports only `core/` and `shared/certificate_lookup/domain/`; `NameOrder` is chosen from the locale in presentation |
| C7 | Feature module with `<feature>.md`; build order domain → data → presentation (arch §2, §10) | Pass | `lib/features/skills/skills.md`; slice order in `file-plan.md` |
| C8 | No cross-feature imports; shared code never depends on a feature (arch §2) | Pass | Skills reaches Certificates only via `shared/certificate_lookup/`; Home via `shared/skill_count/`; `lib/app`, `lib/navigation` and DI compose features, as today. Grep check in review |
| C9 | Narrow shared contracts only, each justified (memory) | Pass | Two contracts, each read-only and needed by a second module: `CertificateLookup` (3 fields, 2 members), `SkillCount` (1 member). No Skills widget or entity in `lib/shared` |
| C10 | Entities separate from row models; mapping in data (arch §1, §4) | Pass | `SkillRowModel` ↔ `Skill`; `CertificateLookupImpl` maps `Certificate` → `CertificateReference` |
| C11 | One use case per business action; one failure style (`Result`) (arch §3) | Pass | 11 use cases (`interfaces.md` §3); no new `FailureKind` |
| C12 | Existing state library, Cubit vs Bloc rule, no god holder (arch §5.1, §12) | Pass | Five Cubits, one Bloc; same split as Goals (research R-18) |
| C13 | Async screens cover Initial, Loading, Loaded, Empty, Error; standard error fields (arch §5.1) | Pass with exceptions E2, E6 | `interfaces.md` §5; list Empty derived from Loaded; `exception` typed `Object?` (E6) |
| C14 | Thin pages; every component its own widget; no `_buildX()` (arch §5.2) | Pass | ~30 named widgets in `ui-and-l10n.md` §2; pages wire `BlocConsumer`, `PopScope`, navigation only |
| C15 | Design tokens only (arch §6) | Pass | No new token or asset; `—` goes through `skillNoValue` |
| C16 | DI through `get_it`; interfaces in constructors; no mutable singleton (arch §7) | Pass | `interfaces.md` §7; `SkillDeletionCubit` is a factory owned by `MyHubApp` |
| C17 | Navigation in one place (arch §8) | Pass | `AppRoutes` + `app_router.dart` (`ui-and-l10n.md` §1) |
| C18 | Tests per layer; mirror source paths (arch §9) | Pass | Test plan below; `file-plan.md` |
| C19 | Reuse before adding; no duplicate component (awareness §5) | Pass with exception E4 | *Reuse evidence* below; the filter sheet, row and dialog are Skills-specific copies of Goals patterns, not shared copies (E4) |
| C20 | No new dependency without approval (awareness §3, R5) | Pass | None |
| C21 | Both platforms checked for native impact (awareness §6–7) | Pass (n/a) | No permission, plist, manifest, Gradle, Xcode or backup-rule change |
| C22 | Never touch generated files or secrets (R8) | Pass | Only `.arb` sources change |
| C23 | Clean code: small functions, intention-revealing names, no boolean flag parameters, no duplication | Pass | Increase/decrease events instead of a direction flag; `NameOrder` enum instead of an `arabicFirst` flag; `keyOf` is the single case rule |
| C24 | R1: no invented screens, fields, rules | Pass | Fields from `FR-001`; no search, no Recently Deleted screen, nothing on certificate screens. Own plan decisions listed as A-items below |
| C25 | R5: ask before migration, new shared module, non-additive shared change | Pass | R5-1…R5-6 approved (`U3`, `U13`, `U15`) |

## Structure Decision

```text
lib/
├── handlers/database/app_schema.dart                 (+ migration 4 _createSkills)
├── shared/
│   ├── certificate_lookup/domain/                     (new, R5-2)
│   │   ├── entities/certificate_reference.dart
│   │   └── repositories/certificate_lookup.dart
│   ├── skill_count/domain/skill_count.dart            (new, R5-3)
│   └── widgets/app_date_input.dart                    (+ optional latest, R5-4)
├── features/
│   ├── skills/
│   │   ├── skills.md
│   │   ├── domain/{entities,repositories,usecases}/
│   │   ├── data/{models,datasources,repositories}/
│   │   └── presentation/{bloc,pages,widgets}/
│   ├── certificates/data/repositories/certificate_lookup_impl.dart   (new adapter, additive)
│   └── home/presentation/
│       ├── bloc/{home_skills_cubit,home_skills_state}.dart
│       └── widgets/home_skills_row.dart, home_areas_section.dart (changed, R5-6)
├── app/{app.dart, app_undo_listener.dart, widgets/app_gate.dart, di/service_locator.dart}   (changed, R5-5)
├── navigation/{app_routes.dart, app_router.dart}      (changed)
└── l10n/{app_en.arb, app_ar.arb}                      (changed)
```

The exact list of files, each with the file it copies, is [contracts/file-plan.md](contracts/file-plan.md).

### Reuse evidence (each file opened)

| Existing code | Reused for |
|---|---|
| `lib/core/result.dart`, `lib/core/clock.dart` | `Result`/`Failure`/`FailureKind` (no new kind); `Clock` for timestamps, today and the 5 s Undo |
| `lib/handlers/database/app_database.dart`, `app_schema.dart` | Shared `my_hub.db`, migration list, `PRAGMA foreign_keys = ON`, damaged-file protection |
| `lib/shared/local_data/` (`StartupCleanup`, `eraseAll` deletes the file) | Reset erases skills, deleted skills, tags and links; no change |
| `lib/shared/certificate_count/`, `features/certificates/data/repositories/certificate_count_impl.dart` | Shape of the new `certificate_lookup` contract and its adapter |
| `lib/shared/note_count/`, `lib/shared/goal_overview/domain/repositories/goal_count.dart`, `goal_count_impl.dart` | `SkillCount` + `SkillCountImpl` |
| `features/certificates/domain/repositories/certificate_repository.dart` (`changes`, `list`) | Source of the lookup; its `changes` already fires on delete and restore |
| `features/goals/**` (repository impl, datasource, row model, list query, draft, list/detail/form/deletion holders, filter sheet, chips, button, skeleton, delete dialog, form page) | Copied patterns, file by file (`file-plan.md`) |
| `lib/shared/widgets/` `AppPage`, `CommandHeader`, `AppCard`, `AppEmptyState`, `AppIcon`, `AppTextInput`, `AppDateInput`, `FormFieldLabel`, `TagEditor`, `TagPill`, `SectionCaption`, `LabelledSection`, `ShimmerContainer`, `StoredDataError`, `InlineProblem`, `ItemGone`, `StorageFullBanner`, `TodayBuilder`, `savedSnackBar`, `showDiscardChangesDialog`, `showDestructiveConfirm` | Used as is (`AppDateInput` with one additive parameter) |
| `lib/shared/utils/{date_format,typed_text_direction}.dart` | Dates with Western digits; mixed-direction text |
| `lib/app/app_undo_listener.dart`, `widgets/undo_message.dart`, `widgets/app_gate.dart` | One Undo offer across four areas; erase clears offers |
| `lib/features/home/**` (`HomeGoalsCubit`, `HomeGoalsRow`, `HomeAreasSection`) | Skills count cubit and row are copies; areas section extended to four |
| `lib/utils/style/theme/form_themes.dart` (segmented button, chip, checkbox), `surface_themes.dart` (bottom sheet), `app_dimensions.dart`, `app_assets_icons.dart` (`zap`, `link`, `award`, …) | Level control, chips, picker, segments; every icon already registered |

No duplicate: the date input, tag editor, dialogs and error widgets exist once (shared); the Undo listener stays single; certificates are read through one contract.

## State Decision

| Holder | Kind | Reason |
|---|---|---|
| `SkillsListCubit` | Cubit | Data-driven list plus simple commands (query, star) — like `GoalsListCubit` |
| `SkillDetailCubit` | Cubit | One skill plus one command (star) — like `GoalDetailCubit` |
| `SkillFormBloc` | Bloc | Multi-field form with an async duplicate check, a confirm step and save outcomes — like `GoalFormBloc` |
| `LinkableCertificatesCubit` | Cubit | One read for the picker sheet with loading, empty and error states |
| `SkillDeletionCubit` | Cubit, app-wide | Delete, 5 s offer, Undo surviving navigation and lock — copy of `GoalDeletionCubit` |
| `HomeSkillsCubit` | Cubit | Count stream — copy of `HomeGoalsCubit` |

Contracts for each holder, repository and use case: [contracts/interfaces.md](contracts/interfaces.md). UI surfaces: [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md) §2.

## Contracts summary

- **Shared**: `CertificateLookup.listVisible()` / `changes`; `SkillCount.watch()` (interfaces §1).
- **Repository**: `SkillRepository` with `list`, `count`, `find` → `SkillDetail`, `create`, `update(id, draft, unlinked:)`, `setFavorite`, `delete`, `restore`, merged `changes` (interfaces §2).
- **UI surfaces**: list (groups, rows, level indicator, filter sheet and chips, empty, no matches, loading, error), detail (facts, level, notes, linked certificates, gone), form (fields, level segments, years stepper, last used, tags, links editor, picker sheet, duplicate dialog, discard, storage banner), Home row (ui §2).

## Routing

`/skills` and `/skills/:id` in the Home branch (tabs shown); `/skills/new` and `/skills/:id/edit` on the root navigator, as Goals. A linked certificate opens with `push` so Back returns to the skill. "Open existing skill" pops the form, then pushes the existing skill (`D6`, research R-12). `appRedirect` unchanged.

## New Tokens, Routes, Keys

- **Design tokens / assets**: none new.
- **Routes**: `AppRoutes.skills`, `skillNew`, `skill(id)`, `skillEdit(id)`.
- **Persistence**: migration 4 tables `skills`, `skill_tags`, `skill_certificates`, indexes `skills_listing`, `skill_certificates_by_certificate`. No preference or secure-storage key.
- **Endpoints, env vars**: none.
- **Translation keys**: 40 new keys (EN + AR) and 51 reused, listed in `contracts/ui-and-l10n.md` §5.

## Platform Impact

None. No Android or iOS permission, `AndroidManifest.xml`, `Info.plist`, entitlement, Gradle, Xcode, notification, background or backup-rule change. `my_hub.db` is already in device backup (`FR-009`). Both platforms run the same Dart code.

## New Dependencies

None.

## R5 Items (for the user checkpoint)

| # | What | Why | Alternative (rejected) | Status |
|---|---|---|---|---|
| R5-1 | Append migration 4 `_createSkills` to `app_schema.dart` (schema v4) | Store skills with the app's data (`U3`, `FR-005`) | Separate DB file | Approved by `U3` |
| R5-2 | New shared module `lib/shared/certificate_lookup/` (`CertificateReference`, `CertificateLookup`) + adapter `CertificateLookupImpl` in Certificates' data layer and its DI registration (additive; no Certificates behaviour change) | `SK-03` must read certificates without a cross-feature import (`U4`) | Skills SQL joining the `certificates` table; exposing `CertificateRepository` in shared | Approved (`U15`) |
| R5-3 | New shared module `lib/shared/skill_count/` | Home Skills count without importing Skills (`HOME-SK`) | Home importing Skills | Approved (`U15`) |
| R5-4 | Additive optional `latest` on shared `AppDateInput` (initial date clamped) | Last used ends at today (`D4`) and a stored later date must not crash the picker (`SK-04.E9`) | A Skills copy of the date input | Approved (`U15`) |
| R5-5 | `lib/app/app.dart`, `app_undo_listener.dart`, `widgets/app_gate.dart`: fourth deletion cubit; mutual withdrawal; restored skill opens its detail; erase clears the skill offer | One Undo across areas (`SK-05.E6`, `SK-05.E8`, `D15`) | A second listener | Approved (`U15`) |
| R5-6 | Home: `HomeAreasSection` reads four counts in the order Certificates, Notes, Skills, Goals; `home_page_test.dart` order assertion changes | `HOME-SK.1`–`.4`, `D16`, `U13` (amends `004` HOME-GO.1) | — | Approved by `U13` |

## Amendment to `004` HOME-GO.1 (`U13`): who changes what

| Artifact | Change | Owner (when) |
|---|---|---|
| `lib/features/home/presentation/widgets/home_areas_section.dart` | Skills row between Notes and Goals | `flutter-expert`, slice S2 (S2.12) |
| `test/features/home/home_page_test.dart` | "Notes directly above Goals" becomes "Notes above Skills above Goals"; four rows; empty only when all four are 0 | `flutter-expert`, slice S2 (S2.19) |
| `lib/features/home/home.md`, `lib/features/goals/goals.md` | Home order note | `flutter-expert`, slice S4 (S4.6) |
| `specs/004-goals/spec.md` HOME-GO.1 | Dated amendment note: "Goals is directly below Skills (U13, WI-0006)"; the approved text is not rewritten | `context-registrar`, Phase 03 registry step (R11) |
| `specs/004-goals/feature_context.md` | Same note under Home | `context-registrar`, Phase 03 registry step |

## Implementation Slices

**Note for Phase 04**: check that S4 comes out at about 20–25 tasks; if S1 runs over, split it (for example S1a shared contracts, migration and domain; S1b data and data tests).

Four slices of about 20–25 tasks, each ending green; one `code-reviewer` pass on the whole diff after S4 (`U1`). Details and file lists: `file-plan.md`.

- **S1 — storage, domain, data, shared contracts.** Every rule, the migration, the lookup adapter and the repository with link hiding, all unit- and SQLite-tested before any UI. *Why first*: every R5 storage and shared change lands in one reviewable step, and later slices only consume it.
- **S2 — wiring, list, detail, favorite, Home.** DI, routes, all strings, grouped list with level indicator and star, detail with linked certificates (read side of `SK-03`), Home row and order (`U13`).
- **S3 — form, duplicate warning, links.** New and edit forms, years stepper, last-used limit, tags, duplicate flow, certificate picker, links editor; app flow for add and links.
- **S4 — delete and Undo, filter and sort, polish.** Deletion cubit and app-layer Undo, filter sheet and chips, UI matrix sweep, delete flow, docs.

## Requirement Map

| Spec IDs | Covered by (slice) |
|---|---|
| `SK-01.1`, `SK-01.E1`, `SK-01.E2`, `FR-001`, `D3`, `D24` | `SkillFormView`, `SkillLevelPicker`, `SkillYearsStepper`, `AppDateInput(latest:)`, `TagEditor`, `SkillDraft` rules (S1 rules, S3 UI) |
| `SK-01.2`, `SK-04.E4`, `U7` | `ValidateSkill`, `SkillFormBloc` errors, `nameRequired` (S1, S3) |
| `SK-01.3`, `SK-01.E3`–`E6`, `SK-04.E5`, `FR-003`, `U8`, `D5`, `D6` | `SkillDuplicates.find`, `FindDuplicateSkill`, `duplicateQuestionCount`, `askAboutDuplicate`, pop + push navigation (S1, S3) |
| `SK-01.4`, `SK-01.E7` | `SaveNewSkill`, `insert` transaction, Saved → list + `savedSnackBar` (S1, S3) |
| `SK-01.E8`, `SK-04.2`, `SK-04.E3` | `PopScope` + `showDiscardChangesDialog` (S3) |
| `SK-01.E9`, `SK-04.E6` | `StorageFullBanner`, `couldNotSave`, failure mapping in `SkillRepositoryImpl` (S1, S3) |
| `SK-01.E10`, `SK-05.E10`, `D21` | `isSaving` guard (incl. during the duplicate check); dialog closes on first tap; `SkillDeletionCubit` `_isDeleting` / `_isRestoring` (S3, S4) |
| `SK-01.E11`, `D20` | Form bloc on the route; `AppGate` keeps the route under the lock; no drafts table (S3) |
| `SK-01.E12` | `FindDuplicateSkill` failure → `saveFailed` (S1, S3) |
| `SK-02.1`, `SK-02.E1`–`E3`, `FR-002`, `D1`, `D2`, `SC-003` | `keyOf`, `NameOrder`, `SkillListQuery.groupsOf`, `SkillGroupSection` (S1, S2) |
| `SK-02.E4`, `D7` | `SkillLevelIndicator` + semantics (S2) |
| `SK-02.E5`, `D8` | `SkillRow` (S2) |
| `SK-02.E6`, `SK-02.E7`, `SK-02.E8` | `SkillsListView` derived states, `SkillsSkeleton`, `StoredDataError` (S2) |
| `SK-02.2`, `SK-02.E9`, `D9`, `D13`, `SK-03.E6` | `SkillDetailView`, `SkillFactsCard`, `SkillLevelSection`, `SkillLinkedCertificatesSection`, push to certificate (S2) |
| `SK-02.E10`, `SK-02.E11`, `SK-04.E8` | `SkillDetailNotFoundState`, `SkillFormNotFoundState`, `ItemGone(backRoute: AppRoutes.skills)` (S2, S3) |
| `SK-02.E12`, `SK-FS.6`, `D17` | List cubit on the `/skills` route (S2) |
| `SK-02.E13`, `FR-006` | `deleted_at IS NULL` in every read and count (S1) |
| `SK-04.1`, `SK-04.E1`, `SK-04.E7`, `D19` | `SkillDraft.of`, `UpdateSkill`, `update` transaction, Saved → detail (S1, S3) |
| `SK-04.E2` | Not dirty → `SkillFormClosedState`, no write (S3) |
| `SK-04.E9`, `D4` | `AppDateInput(latest: today)` with clamped initial date; stored value kept (S3) |
| `SK-05.1`, `SK-05.E1`–`E10`, `D15`, `SC-005` | `DeleteSkill`, `RestoreSkill`, `SkillDeletionCubit`, `deleteSkillAfterConfirming`, `AppUndoListener`, `AppGate` (S4) |
| `SK-05.E3`, `FR-012`, `D14` | Links stored only by Skills; certificates never written (S1); flow test (S4) |
| `SK-03.1`, `SK-03.E1`–`E5`, `D10`–`D12` | `LinkableCertificatesCubit`, `CertificatePickerSheet`, `SkillLinkedCertificatesEditor`, form events (S3) |
| `SK-03.2`, `SK-03.E7`, `SK-03.E8`, `U9`, `FR-004`, `SC-006` | Lookup filter in `find`, merged `changes` (S1); detail refresh (S2) |
| `SK-03.E9` | Existing Certificates gone screen (S2) |
| `SK-03.E10` | Links in draft equality and `updated_at` (S1, S3) |
| `SK-03.E11` | Primary key `(skill_id, certificate_id)`, many-to-many (S1) |
| `SK-03.E12` | `unlinkedSince(opening)` (S1) |
| `HOME-SK.1`–`.4`, `FR-011`, `D16`, `U13` | `HomeSkillsCubit`, `HomeSkillsRow`, `HomeAreasSection`, `SkillCountImpl` (S2) |
| `SK-FS.1`–`.5`, `U11`, `U12`, `D18`, `D23`, `D24` | `SkillListQuery`, `tagOptionsOf`, `SkillsFilterSheet`, `SkillsFilterChips`, cubit query methods (S1 rules, S4 UI) |
| `SK-FAV.1`–`.3` | `SkillFavoriteButton`, `setFavorite` without `updated_at`, optimistic revert (S1, S2) |
| `FR-005`, `FR-008`, `FR-009`, `SC-002` | Migration 4, `EraseAppData` unchanged, backup scope (S1) |
| `FR-007` | Existing `AppGate` / privacy cover hide every route and sheet (S2–S4; flow test across lock S4) |
| `FR-010`, `SC-008`, UI matrix edge case, `D22` | 40 EN/AR keys; `ui_matrix_test.dart` Skills sweep (S2 keys, S4 sweep) |
| `SC-001`, `SC-004`, `SC-007`, `SC-009` | Flow tests and quickstart device checks (S3, S4) |
| Edge cases (offline, empty, loading, errors, storage full, item gone, deleted certificate, duplicates, lock, app closed, permission, accounts, reset, boundaries, repeated taps) | Rows above; permission and accounts n/a |

## Test Plan

| Layer | Tests (paths in `file-plan.md`) |
|---|---|
| Domain | `keyOf` (spaces, case, Arabic); `NameOrder` (Latin vs Arabic first per order, hamza/taa marbuta/alef maqsura folding, case, ties; "other" bucket (digits, punctuation, emoji, other scripts) after both scripts in both orders; totality and transitivity over a mixed sample sorted twice); `SkillDraft` (80-char name in runes, years clamp 0/60 and `canIncrease`/`canDecrease`, tags: `#`, trim, case duplicate `D24`, 9th, removal; links set semantics, `unlinkedSince`, `nameChangedSince`, equality with links in another order, `resolvedForSave`); `ValidateSkill`; `SkillDuplicates.find` (trim/case, self excluded, deleted absent, several matches → most recent, none); `SkillListQuery` (levels any-of, tags any-of by key, favorites, combined, `groupsOf` heading spelling = most recent, `No category` last, both sorts with ties and missing dates, empty groups hidden, `matchCount`, `activeCount`, `cleared`, `tagOptionsOf` merged spelling) |
| Data (`sqflite_common_ffi`) | Schema v4 tables and index; v3 → v4 keeps certificates, notes, goals; CHECKs (level, years range, favorite); link primary key and cascades; create with tags and links in one transaction; `find` hides links of a soft-deleted certificate and shows them after its restore without changing `updated_at`; `update` removes only unlinked links and keeps hidden ones; `update` keeps `created_at` and favorite; `setFavorite` keeps `updated_at`; delete hides from list and count, keeps tags and links; restore returns everything unchanged; `find` of a deleted skill → `notFound`; lookup failure → `storageUnreadable`; out of storage → `storageFull`; damaged DB → `storageUnreadable`; `changes` fires on certificate delete and restore; `CertificateLookupImpl` maps visible certificates only |
| State holders | `SkillsListCubit`: load, error, retry, query methods, star optimistic + revert + guard, stale read dropped, reload keeps query. `SkillDetailCubit`: Loading → Error → retry → Loaded, not found after delete, re-read on certificate change, star revert. `SkillFormBloc` new: validation, name limit, years, tags, links, duplicate → question, Save anyway, duplicate read failure, storage full, save failed, double Save ignored (also during the check), field events ignored while saving. Edit: load, not found, LoadError → retry (`SkillFormStartedEvent` again) → Editing, not dirty → Closed, links-only change is dirty, name unchanged → no check, renamed → check excluding self, `notFound` on save, unlinked set passed. `LinkableCertificatesCubit`: loading, loaded, empty, error, retry. `SkillDeletionCubit`: delete, failure count, expiry, Undo, Undo failure re-offer, replace, clear, repeat delete ignored. `HomeSkillsCubit`: Initial, Loading, Empty, Loaded, Error, retry |
| Widgets | List: groups and headings, rows (ellipsis, years variants, indicator segments and semantics, +N tags, star does not open), empty without filter button, loading without Add, error with Reset; filter sheet (Show N, Clear all, dismiss, tags hidden when none, merged chips), chips and removal, no matches. Detail: facts with "—", level name, notes, linked section hidden when none, tap pushes certificate and Back returns, gone, error. Form: new vs edit titles and fields, stepper limits, date picker last date, discard only when dirty, duplicate dialog three outcomes, open-existing navigation for New and Edit, storage banner, picker sheet states and Done/dismiss, Remove link. Home: four rows in order, empty only when all zero, one error |
| App flows | Add → group → detail; duplicate both ways; links → certificate → Back; certificate delete hides link, its Undo restores it; delete skill with links → certificates unchanged → Undo restores skill and links and opens detail; Undo replaced across areas; Undo across lock; Reset during Undo erases skills; restart keeps every field, tag, favorite and link (`SC-002`) |
| UI matrix | Skills list (groups, chips), detail (links), form (new/edit, 8 tags, links), filter sheet, picker sheet, duplicate dialog, Home: light / dark × EN / AR × 320 px × 2.0× text, no overflow, Western digits, Arabic year forms |
| Regression | Full suites of Certificates, Notes, Goals and `test/app` stay green (Undo listener, Home order, `AppDateInput`) |

**Profile DoD checks**: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (full suite, counts reported), `flutter build apk --flavor staging --debug` and an iOS debug build without codesign where the toolchain allows. UI matrix by `ui_matrix_test.dart`; cells not covered listed in `verification.md`. Device-only checks (`quickstart.md`) reported as pending device QA if not run.

## Risks

- **Undo listener grows to four cubits.** Mitigation: same per-area pattern; existing certificate, note and goal delete flow tests must stay green; new cross-area replacement tests. A generic registry is noted as a follow-up (E3).
- **Merged `changes` stream** re-reads the Skills list on every certificate write. Cheap at this scale; the detail needs it (`SC-006`).
- **`NameOrder` is an approximation of collation** (Q1). Covered by unit tests on the cases the spec names.
- **Home order change** touches an approved `004` test; the change is limited to the order assertion and the fourth row (`U13`).

## Own Decisions (A-list, for the user checkpoint)

| ID | Decision | Why / alternative |
|---|---|---|
| A1 | Links are stored by Skills (`skill_certificates`) and hidden by filtering against `CertificateLookup.listVisible()`, never by writing on certificate delete | `U9`, `D14`; R-2, R-4 |
| A2 | `SkillRepository.changes` also emits on certificate changes, so an open skill detail updates live | `SC-006`, `SK-03.E8`; R-14 |
| A3 | Save removes only links the owner removed in the form (`unlinkedSince`) | `SK-03.E12`; R-6 |
| A4 | Picker reads certificates each time it opens, through its own Cubit | R-13 |
| A5 | "Open existing skill" pops the form, then pushes the existing skill | `D6`; R-12 |
| A6 | The duplicate check runs while `isSaving` is true (Save disabled) | `D21`; R-10 |
| A7 | Linked certificates are ordered A to Z by title in the form list too (spec orders the sheet and the detail) | Consistency; one ordering rule |
| A8 | Skills adds its own keys where Goals/Notes keys have the same text (`skillSaveAnyway`, `skillFavoriteAdd/Remove`, `skillNoValue`) | `004` Q1 precedent: no key name points at another area |
| A9 | The picker's read error shows "Could not open your memories" with "Try again" only (no Reset inside a sheet) | `SK-03.E5` names only "Try again" |
| A10 | `AppUndoListener` extended concretely rather than refactored into a registry | Scope; E3 |

## Open Questions (all resolved by the user, `U15`, 2026-12-11)

| # | Question | Proposed default |
|---|---|---|
| Q1 | `D1` asks for the app language's collation, but no collation package exists in the project. Accept `NameOrder` (case-insensitive, Arabic letter variants folded, the app language's script first, then code-point order), or approve adding a collation package (R5 dependency)? | Resolved (`U15`): `NameOrder`, no package; "other" bucket added for a total order |
| Q2 | Approve the R5 items R5-2 (`shared/certificate_lookup` + Certificates adapter), R5-3 (`shared/skill_count`), R5-4 (`AppDateInput.latest`), R5-5 (Undo listener and gate)? | Approved (`U15`) |
| Q3 | Approve the own decisions A1–A10, in particular A7 (form list ordered A to Z) and A9 (no Reset in the picker error)? | Approved (`U15`) |

## Documentation and Registry Deliverables

- Phase 03 (this phase): `specs/005-skills/{plan,research,data-model,quickstart}.md`, `specs/005-skills/contracts/{interfaces,ui-and-l10n,file-plan}.md`.
- Proposed for `context-registrar` (R11): `specs/005-skills/feature_context.md`; `specs/feature_catalog.json` entry `FEAT-005` `planned → in_progress`; `WI-0006` §4/§5/§6.1; the `004` amendment notes (table above).
- Phase 05 code docs: `lib/features/skills/skills.md` (new), `lib/features/home/home.md`, `lib/features/certificates/certificates.md`, `lib/features/goals/goals.md`, `README.md` if it lists features.

## Complexity Tracking

| # | Exception | Why needed | Simpler alternative rejected because |
|---|---|---|---|
| E1 | A new shared module `certificate_lookup` and a Certificates adapter for a Skills story | Skills may not import Certificates, but must list and show certificates (`SK-03`) | Skills SQL reading the `certificates` table: couples Skills to another feature's table layout and delete column; widening `certificate_count` into a lookup: mixes two contracts |
| E2 | The Skills list has no separate `Empty` state class; "no skills" and "no matches" derive from `SkillsListLoadedState` | Both need the query and the full list to render (`SK-02.E6`, `SK-FS.5`) | A separate Empty state would carry the query anyway, duplicating Loaded (same as Goals E3) |
| E3 | `AppUndoListener` handles four concrete cubits | One snack bar across areas (`SK-05.E6`) | A generic deletion registry is a cross-area refactor outside this feature's scope; a second listener fights over `clearSnackBars` |
| E4 | Skills has its own filter sheet, chips, row and favorite button following Goals' layout instead of shared ones | Contents differ (levels, two sorts, groups, segments) and Goals' widgets are feature-local | Promoting Goals' widgets to shared and generalising them: a non-additive change to Goals for little gain |
| E6 | Error states type `exception` as `Object?`, not `Exception?` as rule §5.1 shows | `Failure.exception` in `lib/core/result.dart` and every sibling error state hold `Object?`, because SQLite and file errors are not always `Exception` subtypes | Narrowing to `Exception?` would need casts or drop `Error` values in the repository mapping and diverge from Certificates, Notes and Goals |
| E5 | Skills-specific `NameOrder` instead of the code-point order Goals uses | `D1` asks for the app language's order including mixed scripts | Code-point order puts Latin before Arabic in the Arabic UI |
