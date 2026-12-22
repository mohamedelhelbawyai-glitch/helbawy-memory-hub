# Tasks: Skills

**Input**: [spec.md](spec.md) (approved U14), [plan.md](plan.md) (approved U15; R5-1…R5-6, A1–A10, Q1–Q3 U15), [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md) · **Work item**: `WI-0006` · **Branch**: `005-skills`

**Format**: `- [ ] T### [P?] [US#?] description — exact repo-relative path (needs: IDs) · pattern: file to copy`. `[P]` = may run alongside neighbouring `[P]` tasks (different files, every `needs` done). `pattern:` names the existing file whose structure the new file copies (`contracts/file-plan.md`); "—" means no sibling pattern, follow the contract row named in the task. Setup, foundational and polish tasks carry no story label.

**Rules**
- Test tasks come BEFORE the implementation tasks they verify (write the failing test first, then the implementation).
- One file per task wherever possible; a task that touches several files names them all.
- Tests use hand-written fakes (`test/support/`) and real SQLite through `sqflite_common_ffi`; test paths mirror `lib/`; app-wide flows live in `test/app/`. No mocking library.
- Every user-facing string comes from `AppLocalizations`; colors, text styles, spacing, sizes and icons come from `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppAssetsIcons`. No new token, asset, package, permission or native change (plan *New Dependencies*, *Platform Impact*).
- Never hand-edit `lib/l10n/generated/`, lockfiles or generated plugin files. Run `flutter gen-l10n` after every `.arb` change. Never commit unless the user asks.
- Imports inside `lib/` are relative. No file under `lib/features/skills/` imports `lib/features/certificates/` (or any other feature); Certificates is reached only through `lib/shared/certificate_lookup/`; Home reaches Skills only through `lib/shared/skill_count/`; `lib/shared/` never imports a feature (plan C6, C8, C9).
- **Slices (U1, U16)**: S1 (split into **S1a** and **S1b** per the plan's Phase 04 note), **S2**, **S3**, **S4** follow `contracts/file-plan.md`. Each slice ends with a checkpoint task that must be green (format + analyze + the slice's tests) before the next slice starts. There is ONE `code-reviewer` task, on the whole diff, at the end of Phase 05 (T105), and ONE registry task at the end of Phase 05 (T107); no per-slice review or registry task.

**User stories** (spec priority): **US1** Add a skill (`SK-01`, P1) · **US2** View skills (`SK-02`, P1) · **US3** Edit a skill (`SK-04`, P1) · **US4** Delete a skill (`SK-05`, P1) · **US6** Skills on Home (`HOME-SK`, P1) · **US5** Link certificates (`SK-03`, P3) · **US7** Filter and sort (`SK-FS`, P3) · **US8** Favorite (`SK-FAV`, P3).

**Story order note**: the slices follow the plan's layer order (storage → read UI → form → delete and filter), so stories span slices: US2, US6, US8 and the read side of US5 land in S2; US1, US3 and the write side of US5 in S3; US4 and US7 in S4. Each story has its own checkpoint line where its last task lands.

---

# SLICE S1a — shared contracts, migration 4, Skills domain entities

**Purpose**: The two narrow shared contracts (R5-2, R5-3), the Certificates lookup adapter, schema v4 (R5-1) and the pure-Dart rules every story uses.

- [X] T001 [P] Add `CertificateReference` (`id`, `title`, `issuer`; value equality) (interfaces §1) — `lib/shared/certificate_lookup/domain/entities/certificate_reference.dart` (needs: none) · pattern: `lib/shared/goal_overview/domain/entities/goal_summary.dart`
- [X] T002 Add `abstract interface class CertificateLookup { Stream<void> get changes; Future<Result<List<CertificateReference>>> listVisible(); }` — `lib/shared/certificate_lookup/domain/repositories/certificate_lookup.dart` (needs: T001) · pattern: `lib/shared/certificate_count/domain/certificate_count.dart`
- [X] T003 [P] Add `abstract interface class SkillCount { Stream<Result<int>> watch(); }` — `lib/shared/skill_count/domain/skill_count.dart` (needs: none) · pattern: `lib/shared/note_count/domain/note_count.dart`
- [X] T004 Write `CertificateLookupImpl` tests on a temp DB with the real `CertificateRepositoryImpl`: `listVisible` maps id, title, issuer of non-deleted certificates only; a soft-deleted certificate is absent and is back after restore; `changes` fires on create, delete and restore; a damaged DB → failure (`SK-03.E1`, `SK-03.E7`, `SK-03.E8`, `FR-012`) — `test/features/certificates/data/certificate_lookup_test.dart` (needs: T002) · pattern: `test/features/certificates/data/certificate_delete_test.dart`
- [X] T005 Implement `CertificateLookupImpl(CertificateRepository)`: `changes` forwards `CertificateRepository.changes`, `listVisible` maps `list()`; no Certificates screen, use case or state holder changes (R5-2, `FR-012`, `D14`) — `lib/features/certificates/data/repositories/certificate_lookup_impl.dart` (needs: T004) · pattern: `lib/features/certificates/data/repositories/certificate_count_impl.dart`
- [X] T006 [P] Extend database tests: schema version 4 with tables `skills`, `skill_tags`, `skill_certificates` and indexes `skills_listing`, `skill_certificates_by_certificate`; **v3 → v4 upgrade keeps certificate, note and goal rows**; CHECKs reject a bad level, years outside 0–60, favorite not 0/1; link primary key rejects a second identical pair; deleting a skill row cascades to tags and links; damaged file still `storageUnreadable` (`FR-005`, `FR-008`, `SK-03.E11`, `SC-002`) — `test/handlers/database/app_database_test.dart` (needs: none) · pattern: the v3 group in the same file
- [X] T007 Append migration 4 `_createSkills` with the SQL of data-model §3 and set `appMigrations = [_createCertificates, _createNotes, _createGoals, _createSkills]`; migrations 1–3 untouched (R5-1) — `lib/handlers/database/app_schema.dart` (needs: T006) · pattern: `_createGoals` in the same file
- [X] T008 [P] Add `enum SkillLevel { beginner, intermediate, advanced }` with `filledSegments => index + 1` and `static const segments = 3` (`D7`) — `lib/features/skills/domain/entities/skill_level.dart` (needs: none) · pattern: `lib/features/goals/domain/entities/goal_progress.dart`
- [X] T009 [P] Write `keyOf` tests: trims outer spaces, lower-cases Latin, leaves Arabic letters, "Programming" == " programming" (`U7`, `U8`, `D24`, `SK-02.E2`, `SC-003`) — `test/features/skills/domain/skill_text_test.dart` (needs: none) · pattern: `test/features/goals/domain/goal_progress_test.dart`
- [X] T010 Implement `String keyOf(String text)` — `lib/features/skills/domain/entities/skill_text.dart` (needs: T009) · pattern: `lib/features/goals/domain/entities/goal_progress.dart`
- [X] T011 [P] Write `NameOrder` tests: Latin vs Arabic bucket first per order; hamza / alef variants, taa marbuta and alef maqsura folded; case ignored; "other" bucket (digits, punctuation, emoji, other scripts) after both scripts in both orders; equal keys compare 0; totality and transitivity over a mixed sample sorted twice (`D1`, `D2`, `SK-02.E1`, Q1/U15) — `test/features/skills/domain/name_order_test.dart` (needs: none) · pattern: `test/features/goals/domain/goal_progress_test.dart`
- [X] T012 Implement `enum NameOrder { latinFirst, arabicFirst }` with `int compare(String a, String b)` (data-model §2.1) — `lib/features/skills/domain/entities/name_order.dart` (needs: T010, T011) · pattern: — (data-model §2.1)
- [X] T013 Add `Skill` (every field of data-model §2; value equality; `copyWith(isFavorite:)`) and `SkillDetail` (`skill`, `linkedCertificates`) — `lib/features/skills/domain/entities/skill.dart`, `lib/features/skills/domain/entities/skill_detail.dart` (needs: T001, T008) · pattern: `lib/features/goals/domain/entities/goal.dart`, `lib/features/certificates/domain/entities/certificate_detail.dart`
- [X] T014 Write `SkillDraft` tests: defaults Beginner and 0 years (`SK-01.E1`); `limitName` 80 runes (EN, AR, emoji); years ±1 clamped 0–60 with `canIncreaseYears` / `canDecreaseYears` (`D3`); tags trim, drop one leading `#`, ignore empty, case-duplicate (`D24`) and 9th, `withoutTag`; `withLinkedCertificates` one entry per id (`D10`), `withoutLinkedCertificate` (`SK-03.E3`); `SkillDraft.of(detail)` copies every field and visible links (`SK-04.E1`); `unlinkedSince` keeps links absent from the opening set (`SK-03.E12`); `nameChangedSince` trims (`FR-003`); `resolvedForSave` trims name, category, notes; equality treats links as an id set in any order, and a links-only change is unequal (`SK-03.E10`, `SK-04.E2`) — `test/features/skills/domain/skill_draft_test.dart` (needs: T013) · pattern: `test/features/goals/domain/goal_draft_test.dart`
- [X] T015 Implement `SkillDraft` (`maxNameLength`, `maxTags`, `maxYears`, `limitName`, `of`, `withTag`, `withoutTag`, years methods and getters, link methods, `linkedCertificateIds`, `unlinkedSince`, `nameChangedSince`, `resolvedForSave`, equality) — `lib/features/skills/domain/entities/skill_draft.dart` (needs: T010, T014) · pattern: `lib/features/goals/domain/entities/goal_draft.dart`
- [X] T016 [P] Write `ValidateSkill` tests: empty and spaces-only name → `nameRequired`; any name → none (`SK-01.2`, `SK-04.E4`) — `test/features/skills/domain/validate_skill_test.dart` (needs: T015) · pattern: `test/features/goals/domain/validate_goal_test.dart`
- [X] T017 Implement `ValidateSkill` and `enum SkillError { nameRequired }` — `lib/features/skills/domain/usecases/validate_skill.dart` (needs: T016) · pattern: `lib/features/goals/domain/usecases/validate_goal.dart`
- [X] T018 [P] Write `SkillDuplicates.find` tests: match after trim and case ("  dart and FLUTTER " vs "Dart and Flutter", `SK-01.E6`); `excludingId` never matches itself (`SK-04.E5`); deleted skills are absent from the input (`SK-01.E5`); several matches → most recent `updatedAt`, ties higher id (`D5`); none → `NoDuplicate` (`SC-004`) — `test/features/skills/domain/skill_duplicate_test.dart` (needs: T013) · pattern: `test/features/goals/domain/goal_progress_test.dart`
- [X] T019 Implement sealed `DuplicateCheck`, `NoDuplicate`, `DuplicateOf(skillId)` and `SkillDuplicates.find` — `lib/features/skills/domain/entities/skill_duplicate.dart` (needs: T010, T018) · pattern: `lib/shared/goal_overview/domain/entities/goal_due.dart`
- [X] T020 **Checkpoint S1a**: `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/features/skills/domain test/handlers/database test/features/certificates` green (migration and adapter changed no certificate behaviour) — whole project (needs: T003, T005, T007, T012, T017, T019)

---

# SLICE S1b — list rules, repository contract, use cases, fakes, data

**Purpose**: Grouping, ordering and filter rules, the repository with link hiding (A1–A3), and the test fakes the UI slices use. Starts after T020.

- [X] T021 [P] Write `SkillListQuery` tests: `matches` levels any-of, tags any-of by key (`D24`), favorites only, all three combined (`SK-FS.2`); `groupsOf` groups by `keyOf(category)` (`SK-02.E2`, `SC-003`), heading = trimmed category of the most recently updated skill (`D1`), groups by `NameOrder`, "No category" last (`SK-02.E1`), empty groups hidden; `nameAToZ` inside a group with ties updatedAt desc then id desc (`SK-02.E3`, `D2`); `lastUsed` newest first, missing last, ties by name (`SK-FS.3`, `D2`); `matchCount` (`SK-FS.1`); `activeCount` (`SK-FS.4`); `cleared`, `withoutLevel`, `withoutTag`, `withoutFavoritesOnly`, `withDefaultSort`; `tagOptionsOf` merges case variants with the most recent spelling, ordered by `NameOrder` (`SK-FS.1`, `D24`) — `test/features/skills/domain/skill_list_query_test.dart` (needs: T012, T013) · pattern: `test/features/goals/domain/goal_list_query_test.dart`
- [X] T022 Implement `SkillSort`, `SkillListQuery`, `SkillTagOption` and `SkillGroup` — `lib/features/skills/domain/entities/skill_list_query.dart`, `lib/features/skills/domain/entities/skill_groups.dart` (needs: T021) · pattern: `lib/features/goals/domain/entities/goal_list_query.dart`
- [X] T023 Add the `SkillRepository` interface of interfaces §2 — `lib/features/skills/domain/repositories/skill_repository.dart` (needs: T013, T015) · pattern: `lib/features/goals/domain/repositories/goal_repository.dart`
- [X] T024 [P] Implement the read use cases `LoadSkills`, `WatchSkills`, `GetSkill` (interfaces §3) — `lib/features/skills/domain/usecases/load_skills.dart`, `watch_skills.dart`, `get_skill.dart` (needs: T023) · pattern: `lib/features/goals/domain/usecases/load_goals.dart`, `watch_goals.dart`, `get_goal.dart`
- [X] T025 [P] Implement the write use cases `SaveNewSkill` (`create(draft.resolvedForSave())`), `UpdateSkill` (`update(id, draft.resolvedForSave(), unlinked: draft.unlinkedSince(opening))`), `SetSkillFavorite`, `DeleteSkill` (`undoWindow = 5 s`), `RestoreSkill` — `lib/features/skills/domain/usecases/save_new_skill.dart`, `update_skill.dart`, `set_skill_favorite.dart`, `delete_skill.dart`, `restore_skill.dart` (needs: T023) · pattern: `lib/features/goals/domain/usecases/save_new_goal.dart`, `update_goal.dart`, `set_goal_favorite.dart`, `delete_goal.dart`, `restore_goal.dart`
- [X] T026 [P] Implement `LoadLinkableCertificates(CertificateLookup)` (visible certificates; order applied in presentation) — `lib/features/skills/domain/usecases/load_linkable_certificates.dart` (needs: T002) · pattern: `lib/features/goals/domain/usecases/load_goals.dart`
- [X] T027 Add `aSkill()`, `aSkillDetail()`, `FakeSkillRepository` (in-memory, change stream, per-method failure injection, records `unlinked`), `FakeSkillCount`, `FakeCertificateLookup` — `test/support/skill_fakes.dart` (needs: T002, T003, T023) · pattern: `test/support/goal_fakes.dart`
- [X] T028 Add a `FindDuplicateSkill` group: `DuplicateOf` / `NoDuplicate` from `list()`, `excludingId` passed through, a `list()` failure stays a failure (`SK-01.E12`) — `test/features/skills/domain/skill_duplicate_test.dart` (needs: T019, T027) · pattern: the `SkillDuplicates` group in the same file
- [X] T029 Implement `FindDuplicateSkill(SkillRepository)` — `lib/features/skills/domain/usecases/find_duplicate_skill.dart` (needs: T028) · pattern: `lib/features/goals/domain/usecases/load_goals.dart`
- [X] T030 Write repository tests on `sqflite_common_ffi` with the real `CertificateRepositoryImpl` + `CertificateLookupImpl` on the same temp DB: create stores fields, tags in order and links in one transaction, kept after reopen (`SK-01.4`, `SC-002`); list order `updated_at DESC, id DESC`, deleted absent (`SK-02.E13`, `FR-006`); `find` returns only links whose certificate is visible, hides a soft-deleted certificate's link and shows it after its restore with `updated_at` unchanged (`SK-03.2`, `SK-03.E7`, `SK-03.E8`, `SC-006`, `D14`); a certificate linked to two skills shows on both (`SK-03.E11`); `update` sets fields, tags and `updated_at`, removes only `unlinked`, keeps hidden links, `created_at` and favorite (`SK-04.1`, `SK-03.E12`, `D19`); `update` of a deleted skill → `notFound` (`SK-04.E8`); `setFavorite` keeps `updated_at` (`SK-FAV.2`); `delete` hides from list and count and keeps tags and links; `restore` brings every value and link back unchanged (`SK-05.1`, `SK-05.E3`, `SK-05.E4`); `find` of a deleted skill → `notFound` (`SK-02.E11`); lookup failure in `find` → `storageUnreadable`; `ENOSPC` / `SQLITE_FULL` → `storageFull`, other write errors → `saveFailed` (`SK-01.E9`, `SK-04.E6`); damaged DB → `storageUnreadable` (`SK-02.E8`); `changes` fires on skill writes and on certificate delete and restore (A2); certificates' rows never written by Skills (`FR-012`); `SkillCountImpl.watch` emits now and after each change, latest read wins (`HOME-SK.1`, `HOME-SK.3`) — `test/features/skills/data/skill_repository_test.dart` (needs: T005, T007, T023) · pattern: `test/features/goals/data/goal_repository_test.dart`
- [X] T031 Implement `SkillRowModel` (`levelNames`, `newRowOf`, `rowOf`, `skillOf`; empty trimmed text → null; date `yyyy-MM-dd`) — `lib/features/skills/data/models/skill_row_model.dart` (needs: T013, T015) · pattern: `lib/features/goals/data/models/goal_row_model.dart`
- [X] T032 Implement `MissingSkill` and `SkillLocalDatasource` with every method of data-model §3.2 (incl. `update`, `markDeleted`, `unmarkDeleted` used by S3/S4), each write in one transaction, links with `INSERT OR IGNORE` — `lib/features/skills/data/datasources/skill_local_datasource.dart` (needs: T007, T031) · pattern: `lib/features/goals/data/datasources/goal_local_datasource.dart`
- [X] T033 Implement `SkillRepositoryImpl(datasource, CertificateLookup, StartupCleanup, Clock)` with `_read` / `_write` / `_failureKindOf` / `_isOutOfStorage`, `find` filtering links by `listVisible()`, and the merged `changes` stream that cancels both sources (A1, A2) — `lib/features/skills/data/repositories/skill_repository_impl.dart` (needs: T002, T030, T032) · pattern: `lib/features/goals/data/repositories/goal_repository_impl.dart` + stream pattern of `certificate_count_impl.dart`
- [X] T034 Implement `SkillCountImpl(SkillRepository)` — `lib/features/skills/data/repositories/skill_count_impl.dart` (needs: T003, T033) · pattern: `lib/features/goals/data/repositories/goal_count_impl.dart`
- [X] T035 **Checkpoint S1b**: `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/features/skills test/features/certificates test/handlers` green — whole project (needs: T022, T024, T025, T026, T029, T033, T034)

---

# SLICE S2 — strings, wiring, list, detail, favorite, Home row and order

**Purpose**: All 40 strings, DI, routes, the grouped list with level indicator and star, the detail screen with linked certificates (read side of US5), and the Home row in the new order (U13). Starts after T035.

### Setup

- [X] T036 [P] Add the 40 new English keys of `contracts/ui-and-l10n.md` §5.2, each with an `@key` description and typed placeholders (`skillLevelSemantics` level String; `skillYears` n int with `=0`/`one`/`other`; `skillDuplicateBody` name String), exact spec copy (`FR-010`, `D18`, `D23`) — `lib/l10n/app_en.arb` (needs: none) · pattern: existing `goal*` keys in the same file
- [X] T037 [P] Add the same 40 keys in Arabic with the approved text, `skillYears` with `zero`/`one`/`two`/`few`/`many`/`other` forms ("0 سنة", "سنة واحدة", "سنتان", "{n} سنوات", "{n} سنة") (`D22`, U14) and Western-digit placeholders — `lib/l10n/app_ar.arb` (needs: none) · pattern: existing `goal*` keys in the same file
- [X] T038 Run `flutter gen-l10n` and confirm the 40 getters exist; do not edit the output — `lib/l10n/generated/` (generated) (needs: T036, T037)
- [X] T039 [P] Add route constants `skills`, `skillNew`, `skill(id)`, `skillEdit(id)` (ui §1) — `lib/navigation/app_routes.dart` (needs: none) · pattern: `goals`, `goal(id)` constants in the same file
- [X] T040 Let `FakeLocalData` take `FakeSkillRepository? skills` and erase it on reset (`FR-008`) — `test/support/certificate_fakes.dart` (needs: T027) · pattern: the `goals` parameter in the same file

### State holders

- [X] T041 [P] [US2] Write `SkillsListCubit` tests: Initial → Loading → Loaded; read failure → Error, never empty, `load()` retries (`SK-02.E8`); background reload keeps `query` and `actionFailureCount`; stale read dropped; `toggleFavorite` optimistic, per-id guard, revert + `actionFailureCount` on failure, order unchanged (`SK-FAV.1`–`.3`); subscription cancelled on close — `test/features/skills/presentation/skills_list_cubit_test.dart` (needs: T027) · pattern: `test/features/goals/presentation/goals_list_cubit_test.dart`
- [X] T042 [US2] Implement `SkillsListState` (Initial, Loading, Loaded with `skills`, `query`, `actionFailureCount`, `isEmpty`, `groupsIn`, `tagOptionsIn`; Error with the standard fields) and `SkillsListCubit` with `load` and `toggleFavorite` (query methods come in T095) — `lib/features/skills/presentation/bloc/skills_list_state.dart`, `lib/features/skills/presentation/bloc/skills_list_cubit.dart` (needs: T022, T024, T025, T041) · pattern: `lib/features/goals/presentation/bloc/goals_list_state.dart`, `goals_list_cubit.dart` (no tabs, no search)
- [X] T043 [P] [US2] Write `SkillDetailCubit` tests: Loading → Loaded; Error → retry → Loaded (`SK-02.E10`); NotFound on first read and when a re-read finds the skill gone (`SK-02.E11`); re-read on a `WatchSkills` event fired by a certificate change shows / hides the link (`SK-03.E7`, `SK-03.E8`, `SC-006`); re-read keeps `actionFailureCount`; `toggleFavorite` optimistic + revert (`SK-FAV.1`, `SK-FAV.3`) — `test/features/skills/presentation/skill_detail_cubit_test.dart` (needs: T027) · pattern: `test/features/goals/presentation/goal_detail_cubit_test.dart`
- [X] T044 [US2] Implement `SkillDetailState` (Initial, Loading, NotFound, Loaded with `detail`, `actionFailureCount`; Error with the standard fields) and `SkillDetailCubit` (`load`, `toggleFavorite`) — `lib/features/skills/presentation/bloc/skill_detail_state.dart`, `lib/features/skills/presentation/bloc/skill_detail_cubit.dart` (needs: T024, T025, T043) · pattern: `lib/features/goals/presentation/bloc/goal_detail_state.dart`, `goal_detail_cubit.dart` (favorite only)
- [X] T045 [P] [US6] Write `HomeSkillsCubit` tests: Initial, Loading, Empty at 0, Loaded(n), Error and retry, drops on delete and rises on Undo (`HOME-SK.1`, `HOME-SK.3`, `HOME-SK.4`) — `test/features/home/home_skills_cubit_test.dart` (needs: T027) · pattern: `test/features/home/home_goals_cubit_test.dart`
- [X] T046 [US6] Implement `HomeSkillsState` and `HomeSkillsCubit(SkillCount)` — `lib/features/home/presentation/bloc/home_skills_state.dart`, `lib/features/home/presentation/bloc/home_skills_cubit.dart` (needs: T003, T045) · pattern: `lib/features/home/presentation/bloc/home_goals_cubit.dart`, `home_goals_state.dart`
- [X] T047 Register Skills in DI: optional `skills`, `skillCount`, `certificateLookup` parameters; `CertificateLookup` in `_registerCertificateData`; `_registerSkillData`, `_registerSkillUseCases` (all classes of interfaces §3), `_registerSkillStateHolders` with `SkillsListCubit`, `SkillDetailCubit` (`factoryParam<int>`), `HomeSkillsCubit` (S3/S4 add theirs) (interfaces §7) — `lib/app/di/service_locator.dart` (needs: T005, T017, T024, T025, T026, T029, T033, T034, T042, T044, T046) · pattern: `_registerGoalData` / `_registerGoalUseCases` / `_registerGoalStateHolders` in the same file
- [X] T040b Let the app harness pass `skills`, `skillCount` and `certificateLookup` fakes into `registerDependencies` (parameters added by T047) — `test/support/app_harness.dart` (needs: T040, T047) · pattern: the `goals` parameter in the same file

### List and detail UI

- [X] T048 [P] [US2] Write `SkillLevelIndicator` tests: Beginner 1/3, Intermediate 2/3, Advanced 3/3 filled; fills from the right in Arabic; semantics "Level: Beginner" (EN and AR) (`SK-02.E4`, `D7`) — `test/features/skills/presentation/skill_level_indicator_test.dart` (needs: T038) · pattern: `test/features/goals/presentation/goals_list_page_test.dart`
- [X] T049 [US2] Implement `nameOrderOf(context)`, `skillLevelLabel`, `SkillLevelIndicator` and `SkillFavoriteButton` (tooltips `skillFavoriteAdd` / `skillFavoriteRemove`, never opens the row; `[US8]`) (ui §2 list) — `lib/features/skills/presentation/widgets/name_order_of.dart`, `skill_level_label.dart`, `skill_level_indicator.dart`, `skill_favorite_button.dart` (needs: T008, T012, T038, T048) · pattern: `lib/shared/goal_overview/presentation/widgets/goal_progress_bar.dart`, `goal_status_label.dart`, `goal_favorite_button.dart`
- [X] T050 [US2] Write list page tests: groups with `// category` headings A to Z, "No category" last, case-merged group (`SK-02.1`, `SK-02.E1`, `SK-02.E2`); rows A to Z inside a group (`SK-02.E3`); row shows name on one line with ellipsis, `skillYears` ("1 year", "3 years", none for 0), indicator, up to 2 tags + "+N", star, no category (`SK-02.E5`, `D8`); star toggles without opening the detail and a failure shows "Could not save. Try again." (`SK-FAV.1`–`.3`); empty state `$ ls skills/ → 0` with Add and no "Filter and sort" (`SK-02.E6`); loading placeholders without Add (`SK-02.E7`); read error with Try again and Reset app, never the empty state (`SK-02.E8`); `AddSkillButton` present (tap tested in T072); row tap opens the detail and Back keeps the list (`SK-02.2`, `SK-02.E12`); deleted skills never shown (`SK-02.E13`) — `test/features/skills/presentation/skills_list_page_test.dart` (needs: T040b, T042, T049) · pattern: `test/features/goals/presentation/goals_list_page_test.dart`
- [X] T051 [US2] Implement `SkillRow`, `SkillGroupSection` (heading `Semantics(header: true)`, 1 line, `typedTextDirection`) and `SkillGroupList` — `lib/features/skills/presentation/widgets/skill_row.dart`, `skill_group_section.dart`, `skill_group_list.dart` (needs: T039, T049, T050) · pattern: `lib/shared/goal_overview/presentation/widgets/goal_summary_row.dart`
- [X] T052 [US2] Implement `SkillsSkeleton`, `AddSkillButton` and `SkillsListView` (loading, error, empty, groups; filter button, chips and no-matches added in T098) — `lib/features/skills/presentation/widgets/skills_skeleton.dart`, `add_skill_button.dart`, `skills_list_view.dart` (needs: T051) · pattern: `lib/features/goals/presentation/widgets/goals_skeleton.dart`, `add_goal_button.dart`, `goals_list_view.dart`
- [X] T053 [US2] Implement the thin `SkillsListPage` (`CommandHeader('ls skills/')`, `SkillsListView`, `actionFailureCount` → `couldNotSave`) — `lib/features/skills/presentation/pages/skills_list_page.dart` (needs: T052) · pattern: `lib/features/goals/presentation/pages/goals_list_page.dart` (no tabs, no search)
- [X] T054 [US2] Write detail page tests: top bar with star and caption, full name, tags, card with `// Category` / `// Years of experience` / `// Last used` and "—" for empty or 0 (`SK-02.E9`, `D9`); `// Level` indicator plus level name (`D7`); Notes only when filled; `// Linked certificates` with title and issuer A to Z, hidden when none (`SK-02.2`, `SK-03.E6`, `SK-03.E7`, `D13`); tapping a certificate pushes its detail and Back returns to the skill (`SK-03.E6`); a gone certificate shows the Certificates "This item is gone" (`SK-03.E9`); loading, read error, and "This item is gone" with "Back to list" (`SK-02.E10`, `SK-02.E11`); star on detail (`SK-FAV.1`) — `test/features/skills/presentation/skill_detail_page_test.dart` (needs: T040b, T044, T049) · pattern: `test/features/goals/presentation/goal_detail_page_test.dart`
- [X] T055 [US5] Implement `SkillFactsCard`, `SkillLevelSection`, `LinkedCertificateTile` (`context.push(AppRoutes.certificate(id))`) and `SkillLinkedCertificatesSection` (ordered by `nameOrderOf`) — `lib/features/skills/presentation/widgets/skill_facts_card.dart`, `skill_level_section.dart`, `linked_certificate_tile.dart`, `skill_linked_certificates_section.dart` (needs: T049, T054) · pattern: `lib/features/goals/presentation/widgets/goal_facts_card.dart`
- [X] T056 [US2] Implement `SkillDetailActions` (star only; Edit in T081, Delete in T089) and `SkillDetailView` — `lib/features/skills/presentation/widgets/skill_detail_actions.dart`, `skill_detail_view.dart` (needs: T055) · pattern: `lib/features/goals/presentation/widgets/goal_detail_actions.dart`, `goal_detail_view.dart`
- [X] T057 [US2] Implement the thin `SkillDetailPage` (`BlocConsumer`, `ItemGone(backRoute: AppRoutes.skills)`, `StoredDataError`, `couldNotSave` listener) — `lib/features/skills/presentation/pages/skill_detail_page.dart` (needs: T056) · pattern: `lib/features/goals/presentation/pages/goal_detail_page.dart`

### Home (U13 amends `004` HOME-GO.1)

- [X] T058 [US6] Change Home page tests: four rows in the order Certificates, Notes, **Skills**, Goals (replaces the "Notes directly above Goals" assertion, U13); Skills row counts "No items yet" / "1 item" / "N items" and opens Skills (`HOME-SK.1`); "Nothing here yet" only when all four are 0 (`HOME-SK.2`, `D16`); four placeholders while loading and one read error retrying all (`HOME-SK.4`) — `test/features/home/home_page_test.dart` (needs: T040b, T046) · pattern: current groups in the same file
- [X] T059 [US6] Implement `HomeSkillsRow` (`zap` icon, `skillsTitle`, `itemCount`) and change `HomeAreasSection` to watch four cubits, four placeholders, one error retrying all four, empty banner only when all four are empty, rows Certificates, Notes, Skills, Goals (R5-6) — `lib/features/home/presentation/widgets/home_skills_row.dart`, `lib/features/home/presentation/widgets/home_areas_section.dart` (needs: T046, T058) · pattern: `lib/features/home/presentation/widgets/home_goals_row.dart`; current code in `home_areas_section.dart`
- [X] T060 Add `/skills` (with `SkillsListCubit..load()`) and `/skills/:id` (`SkillDetailCubit`, `ValueKey(id)`) in the Home branch, Home `routes: [certificates, notes, skills, goals]`, and the `HomeSkillsCubit..load()` provider; `appRedirect` unchanged (ui §1, `D17`, `SK-FS.6`) — `lib/navigation/app_router.dart` (needs: T039, T047, T053, T057, T059) · pattern: the Goals routes and `HomeGoalsCubit` provider in the same file
- [X] T061 [P] Create the feature context file (purpose, flows, decisions D1–D24 / A1–A10, layers, shared contracts, status "S2 built") — `lib/features/skills/skills.md` (needs: T060) · pattern: `lib/features/goals/goals.md`
- [X] T062 **Checkpoint S2**: `flutter gen-l10n` · `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/features/skills test/features/home test/app` green (Home order change and harness changes keep Certificates, Notes and Goals flows green) — whole project (needs: T038, T060, T061)

**Checkpoint US2 (View, P1)**: list, groups, rows and detail done (T041–T057, T060). **Checkpoint US6 (Home, P1)**: T045, T046, T058–T060; count after delete / Undo is re-checked in T091. **Checkpoint US8 (Favorite, P3)**: star on row and detail (T049, T041–T044, T050, T054) with storage rule T030; restart persistence in T082.

---

# SLICE S3 — form, duplicate warning, certificate picker, links

**Purpose**: New and Edit forms with level segments, years stepper, last-used limit (R5-4), tags, the duplicate flow (D5, D6) and the links editor with the certificate picker (write side of US5). Starts after T062.

- [X] T063 [US1] Extend shared-widget tests: `AppDateInput(latest:)` uses `latest` as the picker's last date; a stored value after `latest` opens the picker on `latest` without throwing (`SK-04.E9`, `D4`); callers without `latest` keep 2200-12-31 (Certificates, Goals unchanged) — `test/shared/widgets/promoted_widgets_test.dart` (needs: none) · pattern: the `AppDateInput` group in the same file
- [X] T064 [US1] Add optional `DateTime? latest` to `AppDateInput` with the clamped initial date; additive, no other caller changes (R5-4) — `lib/shared/widgets/app_date_input.dart` (needs: T063) · pattern: current code in the same file
- [X] T065 [P] [US1] Write `SkillFormBloc` new-skill tests: starts Editing with Beginner, 0 years (`SK-01.E1`); name limited to 80; level, years ±1 clamped, last used set / clear, tags, links linked / unlinked events (`SK-01.E2`, `SK-03.E2`, `SK-03.E3`); empty name Save → `nameRequired` + `rejectedSaveCount`, nothing saved (`SK-01.2`); duplicate → `duplicateQuestionCount + 1` with `duplicateSkillId`, nothing saved (`SK-01.3`); `SaveConfirmed` saves without a check (`SK-01.E3`); no duplicate → `Saved(isNew: true)` (`SK-01.4`); duplicate read failure → `saveFailed`, entries kept (`SK-01.E12`); `storageFull` / `saveFailed` → Editing with entries and counters (`SK-01.E9`, `SC-007`); second Save, Save anyway or field events while saving (also during the check) ignored (`SK-01.E10`, `D21`, A6) — `test/features/skills/presentation/skill_form_bloc_test.dart` (needs: T027) · pattern: `test/features/goals/presentation/goal_form_bloc_test.dart`
- [X] T066 [P] [US3] Write `SkillFormBloc` edit tests: load fills every field and visible links (`SK-04.E1`); NotFound; LoadError → `SkillFormStartedEvent` again → Editing; not dirty Save → `Closed`, no write (`SK-04.E2`); links-only change is dirty and saves (`SK-03.E10`); name unchanged → no duplicate check; renamed → check with `excludingId` (`SK-04.E5`); cleared name → `nameRequired` (`SK-04.E4`); `unlinked` set passed to the repository keeps hidden links (`SK-03.E12`); `notFound` on save → `NotFound` (`SK-04.E8`); save failure keeps entries (`SK-04.E6`); Saved → `isNew: false` (`SK-04.1`, `SK-04.E7`) — `test/features/skills/presentation/skill_form_bloc_edit_test.dart` (needs: T027) · pattern: `test/features/goals/presentation/goal_form_bloc_edit_test.dart`
- [X] T067 [US1] Implement the form events (interfaces §5.3, `enum SkillTextField`) and states (`Loading`, `NotFound`, `LoadError.from`, `Editing` with every field, `Saved`, `Closed`) — `lib/features/skills/presentation/bloc/skill_form_event.dart`, `lib/features/skills/presentation/bloc/skill_form_state.dart` (needs: T015, T017, T019) · pattern: `lib/features/goals/presentation/bloc/goal_form_event.dart`, `goal_form_state.dart`
- [X] T068 [US1] Implement `SkillFormBloc` (new and edit paths, validation, duplicate check under `isSaving`, Save anyway, save outcomes, opening draft kept for `UpdateSkill`) — `lib/features/skills/presentation/bloc/skill_form_bloc.dart` (needs: T024, T025, T029, T065, T066, T067) · pattern: `lib/features/goals/presentation/bloc/goal_form_bloc.dart` (duplicate question instead of past-date / done questions)
- [X] T069 [P] [US5] Write `LinkableCertificatesCubit` tests: Initial → Loading → Loaded; Empty when none (`SK-03.E4`); Error and retry (`SK-03.E5`); reloads on each `load()` (A4) — `test/features/skills/presentation/linkable_certificates_cubit_test.dart` (needs: T027) · pattern: `test/features/home/home_goals_cubit_test.dart`
- [X] T070 [US5] Implement `LinkableCertificatesState` and `LinkableCertificatesCubit` — `lib/features/skills/presentation/bloc/linkable_certificates_state.dart`, `lib/features/skills/presentation/bloc/linkable_certificates_cubit.dart` (needs: T026, T069) · pattern: `lib/features/home/presentation/bloc/home_goals_cubit.dart`
- [X] T071 Register `SkillFormBloc` (`factoryParam<int?>`) and `LinkableCertificatesCubit` (factory) in `_registerSkillStateHolders` — `lib/app/di/service_locator.dart` (needs: T047, T068, T070) · pattern: the Goals form registration in the same file
- [X] T072 [US1] Write new-form page tests: tapping `AddSkillButton` opens "New skill" with every field, optional markers and "n / 80" (`SK-01.1`, `SK-01.E1`, `SK-01.E2`); level segments; "Less" disabled at 0, "More" at 60 (`D3`); last-used picker ends today, "Clear date" (`D4`); tags up to 8 with "Up to 8 tags." (`D24`); name error inline (`SK-01.2`); duplicate dialog title and body with the name, dismiss stays with entries, "Save anyway" saves, "Open existing skill" → "Discard your changes?" → Discard pops the form and opens the existing skill, Back returns to the list; Keep editing stays (`SK-01.3`, `SK-01.E3`, `SK-01.E4`, `D5`, `D6`); dialog closes on first tap (`SK-01.E10`); saved → list with "Saved" (`SK-01.E7`); discard question only when dirty on Cancel, Back and system back (`SK-01.E8`); storage-full banner with Try again and entries kept, other failure snack bar (`SK-01.E9`) — `test/features/skills/presentation/skill_form_page_test.dart` (needs: T040b, T068, T070) · pattern: `test/features/goals/presentation/goal_form_page_test.dart`
- [X] T073 [P] [US3] Write edit-page tests: Edit from detail opens "Edit skill" filled (`SK-04.E1`); "Save changes" → detail with "Saved" (`SK-04.1`, `SK-04.E7`); unchanged Back / Cancel / Save → detail without asking (`SK-04.E2`); Back with changes → Discard / Keep editing (`SK-04.2`, `SK-04.E3`); renamed to another skill → duplicate flow, "Open existing skill" → Back returns to the edited skill (`SK-04.E5`, `D6`); gone on save → "This item is gone" (`SK-04.E8`); stored future Last used kept (`SK-04.E9`) — `test/features/skills/presentation/skill_edit_page_test.dart` (needs: T068, T070) · pattern: `test/features/goals/presentation/goal_edit_page_test.dart`
- [X] T074 [P] [US5] Write picker sheet tests: "Link certificates" lists visible certificates A to Z with issuer and checkbox, already-linked ticked (`SK-03.E1`); "Done" returns exactly the ticked set, dismiss returns null (`SK-03.E2`); empty "No certificates yet" + body, nothing pickable (`SK-03.E4`); loading shimmer, error "Could not open your memories" with Try again only (`SK-03.E5`, A9); "Done" ignores repeated taps (`D21`) — `test/features/skills/presentation/certificate_picker_sheet_test.dart` (needs: T070) · pattern: `test/features/goals/presentation/goals_filter_test.dart` (sheet parts)
- [X] T075 [US1] Implement `SkillLevelPicker` (`SegmentedButton`, labels wrap to 2 lines) and `SkillYearsStepper` (Less / More, ≥ touch target) — `lib/features/skills/presentation/widgets/skill_level_picker.dart`, `skill_years_stepper.dart` (needs: T038, T049, T072) · pattern: `lib/features/goals/presentation/widgets/goal_status_chips.dart`
- [X] T076 [US5] Implement `showCertificatePicker(context, linked:)` sheet (ui §2 form) — `lib/features/skills/presentation/widgets/certificate_picker_sheet.dart` (needs: T049, T070, T074) · pattern: `lib/features/goals/presentation/widgets/goals_filter_sheet.dart`
- [X] T077 [US5] Implement `SkillLinkedCertificatesEditor` (rows A to Z by title (A7) with "Remove link", "Link certificate" opens the picker) — `lib/features/skills/presentation/widgets/skill_linked_certificates_editor.dart` (needs: T076) · pattern: — (ui §2 form)
- [X] T078 [US1] Implement `askAboutDuplicate` and `enum SkillDuplicateChoice` (dialog styled like `confirm_dialog.dart`) — `lib/features/skills/presentation/widgets/skill_duplicate_dialog.dart` (needs: T038, T072) · pattern: `lib/shared/widgets/confirm_dialog.dart`
- [X] T079 [US1] Implement `SkillFormView` (banner, Name, Category, level, years, `AppDateInput(latest: today)`, Notes, `TagEditor`, links editor, Save / Save changes disabled while saving, Cancel) — `lib/features/skills/presentation/widgets/skill_form_view.dart` (needs: T064, T075, T077, T078) · pattern: `lib/features/goals/presentation/widgets/goal_form_view.dart`
- [X] T080 [US1] Implement the thin `SkillFormPage(clock:)` (`PopScope` + discard, duplicate flow with pop then push (A5), Saved / Closed / NotFound / LoadError handling) — `lib/features/skills/presentation/pages/skill_form_page.dart` (needs: T079) · pattern: `lib/features/goals/presentation/pages/goal_form_page.dart`
- [X] T081 [US3] Add the Edit action to `SkillDetailActions` and wire `context.go(AppRoutes.skillEdit(id))` in `SkillDetailPage` — `lib/features/skills/presentation/widgets/skill_detail_actions.dart`, `lib/features/skills/presentation/pages/skill_detail_page.dart` (needs: T057, T073) · pattern: `goal_detail_actions.dart`, `goal_detail_page.dart`
- [X] T082 [US1] Write Skills app flows: Home → Skills → add → appears in its group → detail (`SK-01.4`, `SC-001`); duplicate both ways (`SK-01.3`, `SC-004`); form entries survive background and App lock, lost on close (`SK-01.E11`, `FR-007`, `D20`); link two certificates → detail lists them → open one → Back to skill (`SK-03.1`, `SK-03.E6`); delete a linked certificate → link hidden, skill Updated at unchanged → certificate Undo → link back (`SK-03.2`, `SK-03.E7`, `SK-03.E8`, `SC-006`); edit and save while the certificate is deleted, then its Undo → link still there (`SK-03.E12`); simulated restart keeps every field, tag, favorite and link (`SC-002`, `SK-FAV.1`); all offline (`SC-009`) — `test/app/skills_flow_test.dart` (needs: T080, T081) · pattern: `test/app/goals_flow_test.dart`
- [X] T083 Add `/skills/new` (declared before `:id`) and `/skills/:id/edit` on the root navigator with `SkillFormBloc` and `LinkableCertificatesCubit` providers (ui §1) — `lib/navigation/app_router.dart` (needs: T060, T071, T080, T082) · pattern: the Goals form routes in the same file
- [X] T084 **Checkpoint S3**: `dart format lib test` · `flutter analyze` (zero issues) · `flutter test test/features/skills test/shared/widgets test/app` and `flutter test test/features/certificates test/features/goals` green (`AppDateInput` change) — whole project (needs: T083)

**Checkpoint US1 (Add, P1)**: T063–T068, T072, T075, T078–T080, T082, T083. **Checkpoint US3 (Edit, P1)**: T066, T073, T081, T083. **Checkpoint US5 (Links, P3)**: read side T030, T043, T054, T055; write side T069, T070, T074, T076, T077; flow T082.

---

# SLICE S4 — delete and Undo, filter and sort, UI matrix, docs, Phase 05 close

**Purpose**: Soft delete with the shared 5-second Undo across four areas (R5-5), the filter sheet and chips (U11, U12), the UI matrix, docs, final checks, the single code review and the single registry record. Starts after T084.

### Delete and Undo (US4)

- [X] T085 [P] [US4] Write `SkillDeletionCubit` tests: delete → Pending with deadline (5 s); failure → `deleteFailureCount + 1` (`SK-05.E7`); expire → Idle (`SK-05.E5`); Undo → Restored; Undo failure → fresh 5 s with `undoFailureCount + 1` (`SK-05.E7`); a new delete replaces the offer (`SK-05.E6`); `clear` (`SK-05.E8`); repeat delete / Undo while running ignored (`SK-05.E10`, `D21`) — `test/features/skills/presentation/skill_deletion_cubit_test.dart` (needs: T027) · pattern: `test/features/goals/presentation/goal_deletion_cubit_test.dart`
- [X] T086 [US4] Implement `SkillDeletionState` and `SkillDeletionCubit` — `lib/features/skills/presentation/bloc/skill_deletion_state.dart`, `lib/features/skills/presentation/bloc/skill_deletion_cubit.dart` (needs: T025, T085) · pattern: `lib/features/goals/presentation/bloc/goal_deletion_state.dart`, `goal_deletion_cubit.dart`
- [X] T087 [US4] Write delete UI tests: Delete opens "Move to Recently Deleted?" with the 5-second body, destructive confirm and Cancel; Cancel / dismiss deletes nothing (`SK-05.E1`); confirm returns to the list without the skill, emptied group gone (`SK-05.E2`); last skill → empty state (`SK-05.E9`) — `test/features/skills/presentation/skill_delete_ui_test.dart` (needs: T057, T086) · pattern: `test/features/goals/presentation/goal_delete_ui_test.dart`
- [X] T088 [US4] Implement `deleteSkillAfterConfirming(context, skillId)` — `lib/features/skills/presentation/widgets/skill_delete_dialog.dart` (needs: T086, T087) · pattern: `lib/features/goals/presentation/widgets/goal_delete_dialog.dart`
- [X] T089 [US4] Add the Delete action to `SkillDetailActions` and wire it in `SkillDetailPage` (confirm, then `context.go(AppRoutes.skills)`) — `lib/features/skills/presentation/widgets/skill_detail_actions.dart`, `lib/features/skills/presentation/pages/skill_detail_page.dart` (needs: T081, T088) · pattern: `goal_detail_actions.dart`, `goal_detail_page.dart` Note: Delete works in the running app only after T092 provides `SkillDeletionCubit`; the US4 checkpoint covers this.
- [X] T090 [US4] Register `SkillDeletionCubit` (factory) — `lib/app/di/service_locator.dart` (needs: T071, T086) · pattern: the `GoalDeletionCubit` registration in the same file
- [X] T091 [US4] Write Skills delete flows: delete a skill with two links → list, group and Home count drop; both certificates unchanged in Certificates (`SK-05.1`, `SK-05.E2`, `SK-05.E3`, `HOME-SK.3`, `FR-012`); "Moved to Recently Deleted" + Undo within 5 s → skill and both links back unchanged and its detail opens (`SK-05.E4`, `SC-005`, `D15`); 5 s pass → gone everywhere (`SK-05.E5`); a goal, note or certificate delete replaces the Undo and the reverse (`SK-05.E6`); lock during Undo hides it and it is offered after unlock (`SK-05.E6`, `FR-007`); failed delete / Undo message (`SK-05.E7`); Reset during Undo erases skills, tags and links and removes the offer (`SK-05.E8`, `FR-008`) — `test/app/skills_delete_flow_test.dart` (needs: T089, T090) · pattern: `test/app/goals_delete_flow_test.dart`
- [X] T092 [US4] Provide `SkillDeletionCubit` in `MyHubApp` (closed in `dispose`) and clear it on erase in `AppGate` (interfaces §6) — `lib/app/app.dart`, `lib/app/widgets/app_gate.dart` (needs: T090, T091) · pattern: the `GoalDeletionCubit` lines in the same files
- [X] T093 [US4] Extend `AppUndoListener` to four cubits: Skills offer, `_undo` / `_expire` for all four, mutual withdrawal, restored skill opens its detail when browsing Skills, delete-failure listener; certificate, note and goal behaviour unchanged (R5-5, A10) — `lib/app/app_undo_listener.dart` (needs: T092) · pattern: the Goals branches in the same file

**Checkpoint US4 (Delete, P1)**: `flutter test test/features/skills test/app` green (T085–T093).

### Filter and sort (US7)

- [X] T094 [P] [US7] Write filter and sort tests (cubit + sheet + chips): sheet shows `// Sort by` "Name A to Z" (default) and "Last used", "Favorites only", `// Level` three chips, `// Tags` merged `#tag` chips hidden when no tag, "Show N" live, "Clear all"; no "Recently updated"; dismiss changes nothing (`SK-FS.1`, `D18`, `D24`); levels / tags / favorites combine and hide empty groups (`SK-FS.2`); Last used sort inside groups, undated last (`SK-FS.3`); "Filter and sort (N)" and chips with "Remove filter" and "Clear all" (`SK-FS.4`); "No matches" with the Skills body and "Clear all" clearing filters and sort (`SK-FS.5`, `D23`); detail Back keeps them, reopening from Home resets them (`SK-FS.6`, `SK-02.E12`, `D17`) — `test/features/skills/presentation/skills_filter_test.dart` (needs: T042, T060) · pattern: `test/features/goals/presentation/goals_filter_test.dart`
- [X] T095 [US7] Add `applyQuery`, `removeLevel`, `removeTag`, `removeFavoritesOnly`, `resetSort`, `clearAll` to `SkillsListCubit` (interfaces §5.1) — `lib/features/skills/presentation/bloc/skills_list_cubit.dart` (needs: T094) · pattern: the query methods of `goals_list_cubit.dart`
- [X] T096 [P] [US7] Implement `showSkillsFilterSheet(context, skills:, query:, order:)` — `lib/features/skills/presentation/widgets/skills_filter_sheet.dart` (needs: T022, T094) · pattern: `lib/features/goals/presentation/widgets/goals_filter_sheet.dart`
- [X] T097 [US7] Implement `SkillsFilterButton` and `SkillsFilterChips` — `lib/features/skills/presentation/widgets/skills_filter_button.dart`, `skills_filter_chips.dart` (needs: T095, T096) · pattern: `lib/features/goals/presentation/widgets/goals_filter_button.dart`, `goals_filter_chips.dart`
- [X] T098 [US7] Add the filter button, chips (when `activeCount > 0`) and the No matches state (`skillsNoMatchesBody`, `Clear all` → `clearAll`) to `SkillsListView`; empty state still hides the button (`SK-02.E6`) — `lib/features/skills/presentation/widgets/skills_list_view.dart` (needs: T052, T097) · pattern: current code in the same file

**Checkpoint US7 (Filter and sort, P3)**: `flutter test test/features/skills` green (T094–T098).

### Polish, docs, DoD, Phase 05 close

- [X] T099 Extend the UI matrix with a Skills group: list (groups, rows, chips), empty and no-matches, detail with linked certificates, new and edit forms with 8 tags and links, level segments and stepper, filter sheet, picker sheet, duplicate and delete dialogs, Undo line, Home with four rows; light / dark × EN / AR × 320 px × 2.0× text; no overflow, clipping or unthemed surface; level fills from the right and chevrons mirror in Arabic; Western digits, Arabic month names and year forms "0 سنة", "سنة واحدة", "سنتان", "3 سنوات", "11 سنة" (`SC-008`, `FR-010`, `D22`, UI matrix edge case) — `test/app/ui_matrix_test.dart` (needs: T083, T093, T098) · pattern: the goals group in the same file
- [X] T100 [P] Update the feature context file: delete and Undo, filter and sort, links, status "done (pending review)" — `lib/features/skills/skills.md` (needs: T099) · pattern: `lib/features/goals/goals.md`
- [X] T101 [P] Update Home docs (Skills row, four-row order Certificates, Notes, Skills, Goals; empty only when all four are 0) and the Goals doc (Home row now directly below Skills, U13) — `lib/features/home/home.md`, `lib/features/goals/goals.md` (needs: T099) · pattern: current text in the same files
- [X] T102 [P] Note the `CertificateLookupImpl` adapter and that links are stored by Skills (certificate screens unchanged) in the Certificates doc; add Skills to the README feature list, data note and structure table (`lib/shared/certificate_lookup/`, `lib/shared/skill_count/`) — `lib/features/certificates/certificates.md`, `README.md` (needs: T099) · pattern: the Goals entries in the same files
- [X] T103 DoD self-check (read-only greps; fix in the owning file and re-run its tests): `grep -rn "features/certificates" lib/features/skills` returns nothing and no other cross-feature import from Skills; `lib/shared/` imports no feature; Home imports Skills only via `shared/skill_count/`; domain imports no Flutter, `sqflite` or JSON; no inline user-facing strings, colors, font sizes or asset paths; every controller, subscription and timer closed (`SkillDeletionCubit`, cubits, sheet state); no `print` / `debugPrint`, temp files or untracked TODO; no `_buildX()` beyond one-liners; `pubspec.yaml`, `android/`, `ios/` and `lib/l10n/generated/` not hand-edited — `lib/`, `test/` (needs: T100, T101, T102)
- [X] T104 **Checkpoint S4 / final Phase 05 checks**: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` full suite with exact pass / fail counts (Certificates, Notes, Goals and `test/app` must stay green), `flutter build apk --flavor staging --debug`, and `flutter build ios --flavor staging --debug --no-codesign` where the toolchain allows (R14: at most 3 fix attempts per check) — whole project (needs: T103)
- [X] T105 Run `code-reviewer` once on the whole Phase 05 diff (S1a–S4; U1); fix CRITICAL / HIGH findings (R14, at most 2 rounds) and re-run T104 after fixes; MEDIUM / LOW listed for the work item — whole branch diff (needs: T104)
- [X] T106 Propose (do not write, R11) the registry entries for `context-registrar`: `specs/005-skills/feature_context.md` updates (status, files built, deviations from `plan.md`, pending device QA), `FEAT-005` status, `WI-0006` §6.1 deviations and §8 coverage matrix — returned in the Phase 05 report (needs: T105)
- [X] T107 `context-registrar` records Phase 05 once (U16): `WI-0006` §4 / §5 / §6 / §8, `specs/005-skills/feature_context.md`, `specs/feature_catalog.json` (`FEAT-005` stays `in_progress`), `specs/work_ledger/summary.md` row — `specs/work_ledger/work_items/WI-0006-skills.md`, `specs/005-skills/feature_context.md`, `specs/feature_catalog.json`, `specs/work_ledger/summary.md` (needs: T106)

**Phase 05 exit**: all tasks `[X]`, T104 green, T105 with no open CRITICAL / HIGH, T107 recorded.

---

# After Phase 05 (not part of the slices)

- [X] T108 Phase 06 verification (`qa-verifier`): map every spec ID to passing evidence; record UI matrix cells verified by T099 and any not covered; run the `quickstart.md` device checks or list them as **pending device QA** (incl. `SC-001` timing, real out-of-storage, OS backup scope `FR-009`, airplane mode `SC-009`, App lock in the app switcher `FR-007`); state "no platform change" for Android and iOS — `specs/005-skills/verification.md` (needs: T107)
- [X] T109 Phase 07 handoff (`context-registrar`): `FEAT-005` → `done`, `WI-0006` status `Completed`, `summary.md` row, project profile refresh noted as follow-up (spec intake `I0`) — `specs/005-skills/feature_context.md`, `specs/feature_catalog.json`, `specs/work_ledger/work_items/WI-0006-skills.md`, `specs/work_ledger/summary.md` (needs: T108)

---

## Dependencies & Execution Order

- **S1a** (`T001`–`T020`): `T001` → `T002` → `T004` → `T005`; `T006` → `T007`; `T009` → `T010`; `T011` + `T010` → `T012`; `T001` + `T008` → `T013` → `T014` → `T015` → `T016` → `T017`; `T013` → `T018` → `T019`; → `T020`.
- **S1b** (`T021`–`T035`, blocked on `T020`): `T021` → `T022`; `T023` → `T024`, `T025`; `T026`; `T023` → `T027` → `T028` → `T029`; `T030` → (`T031` → `T032`) → `T033` → `T034`; → `T035`.
- **S2** (`T036`–`T062`, blocked on `T035`): strings `T036`/`T037` → `T038`; `T039`; `T040`; holders `T041`–`T046`; DI `T047` → harness `T040b`; UI `T048` → `T049` → `T050` → `T051` → `T052` → `T053`; `T054` → `T055` → `T056` → `T057`; Home `T058` → `T059`; router `T060`; doc `T061`; → `T062`.
- **S3** (`T063`–`T084`, blocked on `T062`): `T063` → `T064`; `T065`/`T066` + `T067` → `T068`; `T069` → `T070`; `T071`; page tests `T072`–`T074`; widgets `T075`–`T079` → `T080`; `T081`; `T082` → `T083` → `T084`.
- **S4** (`T085`–`T107`, blocked on `T084`): delete `T085` → `T086` → `T087` → `T088` → `T089`; `T090` → `T091` → `T092` → `T093`; filter `T094` → `T095`/`T096` → `T097` → `T098`; polish `T099` → `T100`/`T101`/`T102` → `T103` → `T104` → `T105` → `T106` → `T107`.
- Files touched by more than one task are serialized through `needs`: `lib/app/di/service_locator.dart` (`T047` → `T071` → `T090`), `lib/navigation/app_router.dart` (`T060` → `T083`), `skill_detail_actions.dart` / `skill_detail_page.dart` (`T056`/`T057` → `T081` → `T089`), `skills_list_cubit.dart` (`T042` → `T095`), `skills_list_view.dart` (`T052` → `T098`), `skill_duplicate_test.dart` (`T018` → `T028`), `lib/features/skills/skills.md` (`T061` → `T100`), `lib/features/goals/goals.md` (`T101` only), `home_areas_section.dart` (`T059` only), `home_page_test.dart` (`T058` only).
- No dependency cycle. `[P]` is only set on tasks whose files no open task touches.

**Slice sizes**: S1a 20 · S1b 15 · S2 28 · S3 22 · S4 23 · after Phase 05: 2 · **total 110**.

---

## Coverage Matrix

| Requirement / scenario / decision | Task IDs |
|---|---|
| `SK-01.1` | T036, T037, T072, T075, T079, T080, T083 |
| `SK-01.2` | T016, T017, T065, T072, T079 |
| `SK-01.3` | T018, T019, T028, T029, T065, T068, T072, T078, T080, T082 |
| `SK-01.4` | T030, T065, T068, T082 |
| `SK-01.E1` | T014, T065, T072 |
| `SK-01.E2` | T014, T015, T063, T064, T065, T072, T075, T079 |
| `SK-01.E3` | T065, T068, T072, T078 |
| `SK-01.E4` | T072, T078, T080 |
| `SK-01.E5` | T018, T030 |
| `SK-01.E6` | T009, T018 |
| `SK-01.E7` | T072, T080, T082 |
| `SK-01.E8` | T072, T080 |
| `SK-01.E9` | T030, T033, T065, T072, T079 |
| `SK-01.E10` | T065, T068, T072, T079 |
| `SK-01.E11` | T082, T083 |
| `SK-01.E12` | T028, T029, T065 |
| `SK-02.1` | T021, T022, T050, T051 |
| `SK-02.2` | T030, T050, T054, T055 |
| `SK-02.E1` | T011, T012, T021, T050, T051 |
| `SK-02.E2` | T009, T021, T050 |
| `SK-02.E3` | T021, T050 |
| `SK-02.E4` | T008, T048, T049, T099 |
| `SK-02.E5` | T050, T051 |
| `SK-02.E6` | T050, T052, T087, T098 |
| `SK-02.E7` | T050, T052 |
| `SK-02.E8` | T030, T041, T050, T052 |
| `SK-02.E9` | T054, T055, T056 |
| `SK-02.E10` | T043, T054, T057 |
| `SK-02.E11` | T030, T043, T054, T057 |
| `SK-02.E12` | T050, T060, T094 |
| `SK-02.E13` | T030, T050 |
| `SK-04.1` | T030, T066, T068, T073 |
| `SK-04.2` | T073, T080 |
| `SK-04.E1` | T014, T066, T073 |
| `SK-04.E2` | T014, T066, T073, T080 |
| `SK-04.E3` | T073, T080 |
| `SK-04.E4` | T016, T066 |
| `SK-04.E5` | T018, T066, T073 |
| `SK-04.E6` | T030, T066 |
| `SK-04.E7` | T066, T073, T080 |
| `SK-04.E8` | T030, T066, T073, T080 |
| `SK-04.E9` | T063, T064, T073 |
| `SK-05.1` | T030, T086, T089, T091 |
| `SK-05.E1` | T087, T088 |
| `SK-05.E2` | T087, T089, T091 |
| `SK-05.E3` | T030, T091 |
| `SK-05.E4` | T030, T091, T093 |
| `SK-05.E5` | T085, T091 |
| `SK-05.E6` | T085, T091, T093 |
| `SK-05.E7` | T085, T091, T093 |
| `SK-05.E8` | T040, T040b, T085, T091, T092 |
| `SK-05.E9` | T087 |
| `SK-05.E10` | T085, T086 |
| `SK-03.1` | T065, T076, T077, T082 |
| `SK-03.2` | T030, T082 |
| `SK-03.E1` | T004, T074, T076 |
| `SK-03.E2` | T065, T074, T076, T077 |
| `SK-03.E3` | T014, T065, T077 |
| `SK-03.E4` | T069, T074, T076 |
| `SK-03.E5` | T069, T074, T076 |
| `SK-03.E6` | T054, T055, T082 |
| `SK-03.E7` | T004, T030, T043, T054, T082 |
| `SK-03.E8` | T004, T030, T043, T082 |
| `SK-03.E9` | T054 |
| `SK-03.E10` | T014, T066 |
| `SK-03.E11` | T006, T030 |
| `SK-03.E12` | T014, T030, T066, T082 |
| `HOME-SK.1` | T030, T045, T058, T059, T060 |
| `HOME-SK.2` | T058, T059 |
| `HOME-SK.3` | T030, T045, T091 |
| `HOME-SK.4` | T045, T058, T059 |
| `SK-FS.1` | T021, T094, T096 |
| `SK-FS.2` | T021, T094, T096 |
| `SK-FS.3` | T021, T094 |
| `SK-FS.4` | T021, T094, T095, T097 |
| `SK-FS.5` | T094, T095, T098 |
| `SK-FS.6` | T060, T094 |
| `SK-FAV.1` | T041, T043, T049, T050, T054, T082 |
| `SK-FAV.2` | T030, T041, T050 |
| `SK-FAV.3` | T041, T043, T050 |
| `FR-001` | T006, T007, T014, T015 |
| `FR-002` | T021, T022 |
| `FR-003` | T014, T018, T019 |
| `FR-004` | T030, T033 |
| `FR-005` | T006, T007, T030 |
| `FR-006` | T030, T050 |
| `FR-007` | T082, T091 |
| `FR-008` | T006, T040, T040b, T091 |
| `FR-009` | T108 (device / OS scope; no code change) |
| `FR-010` | T036, T037, T038, T099 |
| `FR-011` | T045, T046, T058, T059 |
| `FR-012` | T004, T005, T030, T091 |
| `SC-001` | T082, T108 |
| `SC-002` | T006, T030, T082 |
| `SC-003` | T009, T021 |
| `SC-004` | T018, T082 |
| `SC-005` | T091 |
| `SC-006` | T030, T043, T082 |
| `SC-007` | T065, T066, T074 |
| `SC-008` | T099, T108 |
| `SC-009` | T082, T108 |
| `D1`, `D2` | T011, T012, T021 |
| `D3` | T014, T072, T075 |
| `D4` | T063, T064, T072 |
| `D5`, `D6` | T018, T072, T073, T078, T080 |
| `D7` | T008, T048, T049 |
| `D8`, `D9` | T050, T054 |
| `D10`–`D12` | T014, T074, T076, T077 |
| `D13`, `D14` | T030, T054, T055 |
| `D15`, `D16` | T058, T091, T093 |
| `D17` | T060, T094 |
| `D18`, `D23` | T036, T037, T094 |
| `D19` | T030, T066 |
| `D20`, `D21` | T065, T082, T085 |
| `D22` | T037, T099 |
| `D24` | T009, T014, T021, T094 |
| `U13` (Home order, amends `004` HOME-GO.1) | T058, T059, T060, T101 |
| Plan A1–A10 | A1/A2 T030, T033; A3 T014, T066; A4 T069; A5 T080; A6 T065; A7 T077; A8 T036; A9 T074; A10 T093 |
| R5-1 … R5-6 | R5-1 T006–T007; R5-2 T001–T005, T047; R5-3 T003, T034, T046; R5-4 T063–T064; R5-5 T092–T093; R5-6 T058–T059 |
| Edge: cross-feature import grep | T103 |
| UI matrix (light/dark × EN/AR, 320 px, 2.0× text) | T099, T108 |
| Docs (`skills.md`, `home.md`, `goals.md`, `certificates.md`, `README.md`) | T061, T100, T101, T102 |
| Registry (`feature_context.md`, `feature_catalog.json`, `WI-0006`, `summary.md`) | T106, T107, T109 |
| DoD checks (gen-l10n, format, analyze, full suite, builds, DoD sweep, code review, verification) | T020, T035, T038, T062, T084, T103, T104, T105, T108 |
