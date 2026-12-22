# Implementation Plan: Search, Recently Deleted and Backup

**Branch**: `005-search-recently-deleted-backup` | **Date**: 2026-12-14 | **Spec**: [spec.md](spec.md) (approved, `U6`; `Q-1`–`Q-3` defaults accepted) | **Work item**: `WI-0006`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md)

## Summary

Four new **shared modules** (`entry_catalog`, `list_query`, `recycle_bin`, `backup`) hold everything that crosses Certificates, Notes and Goals, because Home and Settings may not import features and features may not import each other. One forward-only **migration 4** adds `certificates.is_favorite`. A small shared **change bus** (`DataChanges`) replaces the three private change streams so that restore, purge, backup restore and a star on any type refresh every list, Home and Search. UI: a new `lib/features/search/` (Search page, tag results page), new pages in `lib/features/settings/` (Recently Deleted, Backup, Export, Restore), a Favorites section and a "Search everything" row on Home, one shared Filter-and-sort sheet used by all three lists, tag suggestions in the tag editor, and a star on Certificates. Backup is a password-encrypted, chunked file written and read with the already installed `cryptography` package; a restore is staged completely and applied in one database transaction. No new package, no new permission, no network.

## Technical Context

- **Language/Version**: Dart `^3.13.2`, Flutter (`pubspec.yaml`).
- **Dependencies (all existing)**: `flutter_bloc` ^9.1.2, `equatable`, `go_router` 18.1.5, `get_it` ^9.3.0, `sqflite_common_ffi`, `shared_preferences` (sort choice), `cryptography` ^2.9.0 (backup), `file_picker` ^13.4.1 (pick the backup), `share_plus` ^13.3.1 (OS share sheet), `path_provider`, `path`, `intl`.
- **Storage**: `my_hub.db` schema version 3 → 4; files under `<support>/hub/`; sort choice in shared preferences.
- **Testing**: `flutter_test`; hand-written fakes in `test/support/`; real SQLite (`sqflite_common_ffi`) for data, migration, purge and backup tests; real `cryptography` for codec tests.
- **Platforms**: Android and iOS only.
- **Scale**: one owner, hundreds to a few thousand entries; the search index is held in memory and filtered per keystroke (research R-2).
- **Constraints**: offline (`SC-009`); EN/AR × light/dark × 320 px × 2.0× text; Arabic uses Western digits.

## Constitution Check

`.specify/memory/constitution.md` is an unfilled template and no mistakes log exists, so, as in `003`/`004`, the rule set is `CLAUDE.md`, `.claude/rules/mobile-clean-architecture.md`, `clean-code.md`, `mobile-project-awareness.md`, the profile Rules Digest and workflow §6. Security: the `mobile-security` skill applies to HB-03 (user-chosen secret, encryption, files); its storage and crypto rules were applied (research R-5). **Result: PASS**, with exceptions E1–E5 in *Complexity Tracking*.

| # | Principle | Result | Evidence |
|---|---|---|---|
| C1 | Every string in `app_en.arb` and `app_ar.arb`; no edit of `generated/` | Pass | New keys with both languages in `contracts/ui-and-l10n.md` §5 |
| C2 | Arabic RTL and light/dark checked | Pass | UI matrix test per new screen; quickstart device checks |
| C3 | Per-environment settings in `AppEnvironment`; no secrets | Pass (n/a) | None added; the backup password is never stored |
| C4 | Network logging debug-only | Pass (n/a) | No network |
| C5 | Backend/storage choice asked | Pass | Local SQLite, no backend (`U5`); migration approved below (R5-1) |
| C6 | Dependency direction; domain pure | Pass | New domains import only `core/`; crypto and SQL sit in `data/` |
| C7 | Feature module with `<feature>.md`; domain → data → presentation | Pass | `search.md`; shared modules carry a `README`-style header in `file-plan.md`; order in `tasks` |
| C8 | No cross-feature imports; shared never depends on a feature | Pass | Cross-type work is in `lib/shared/*`; datasources forward to a shared bus instead of being imported (E1) |
| C9 | Entities separate from row models | Pass | `IndexedEntry`, `DeletedEntry`, `BackupManifest` are domain; rows stay in data |
| C10 | One use case per action; one failure style (`Result`/`Failure`) | Pass | 16 use cases (`interfaces.md` §3); new `FailureKind` values only for backup (`interfaces.md` §1) |
| C11 | Existing state library; Cubit vs Bloc rule | Pass | Cubits for data-driven screens; Blocs for the two flows (`State Decision`) |
| C12 | Async screens cover Initial/Loading/Loaded/Empty/Error with the standard error fields | Pass with E3 | `interfaces.md` §5 |
| C13 | Thin pages; extracted widgets; no `_buildX()` | Pass | Widget list in `ui-and-l10n.md` §2 |
| C14 | Design tokens only; no hardcoded colors, sizes, strings, assets | Pass | Existing tokens and icons (`ui-and-l10n.md` §4) |
| C15 | DI through `get_it`; no mutable singleton | Pass | `DataChanges` is a stateless broadcast bus (E2); cubits are factories |
| C16 | Routes in `AppRoutes` | Pass | `ui-and-l10n.md` §1 |
| C17 | Tests per layer, mirrored paths | Pass | Test plan |
| C18 | Reuse before adding | Pass | *Reuse evidence* |
| C19 | New dependency needs approval | Pass | None |
| C20 | Both platforms for native impact | Pass | *Platform Impact* |
| C21 | No generated files or secrets touched | Pass | Only `.arb` sources |
| C22 | Clean code (small functions, no boolean flag params) | Pass | Sealed events/modes (`RestoreMode`), not flags |
| C23 | R1: nothing invented | Pass | Every screen traces to spec scenarios or `D1`–`D24` |
| C24 | R5 items asked before building | Pending user | *R5 Items* below |

## Structure Decision

```text
lib/
├── handlers/database/app_schema.dart              (+ migration 4: certificates.is_favorite)
├── handlers/file_store_handler.dart               (+ additive: list/open/copy-in helpers for backup)
├── shared/
│   ├── local_data/domain/data_changes.dart        (new: change bus, E2)
│   ├── local_data/data/repositories/startup_cleanup.dart   (+ purge of expired deleted entries)
│   ├── entry_catalog/                             (new: cross-type read model)
│   │   ├── domain/{entities,repositories,usecases}
│   │   ├── data/repositories/entry_catalog_impl.dart
│   │   └── presentation/{widgets}                 (EntryRow, GroupedEntryList, HighlightedText)
│   ├── list_query/                                (new: shared sort/filter)
│   │   ├── domain/{entities,repositories,usecases}
│   │   ├── data/repositories/list_sort_repository_impl.dart
│   │   └── presentation/widgets                   (ListSearchField, FilterSortSheet, ActiveFilterChips)
│   ├── recycle_bin/                               (new: Recently Deleted logic)
│   │   ├── domain/{entities,repositories,usecases}
│   │   └── data/repositories/recycle_bin_impl.dart
│   ├── backup/                                    (new: export/restore logic)
│   │   ├── domain/{entities,repositories,usecases}
│   │   └── data/{codec,repositories}              (BackupCipher, BackupContainer, snapshot reader/writer)
│   └── widgets/{tag_editor,tag_pill}.dart         (+ additive: suggestions, onTap)
├── features/
│   ├── search/                                    (new: UI only, like settings)
│   │   ├── search.md
│   │   └── presentation/{bloc,pages,widgets}      (SearchPage, TagResultsPage)
│   ├── settings/presentation/                     (+ RecentlyDeletedPage, BackupPage, ExportBackupPage, RestoreBackupPage, rows)
│   ├── home/presentation/                         (+ SearchEntryRow, HomeFavoritesSection, HomeFavoritesCubit)
│   ├── certificates|notes|goals/                  (favorite on certificates; list query + shared sheet; tag taps; delete wording)
├── navigation/{app_routes,app_router}.dart        (+ routes)
└── app/di/service_locator.dart                    (+ registrations)
```

### Reuse evidence (each file opened)

- `certificate_local_datasource.dart` (`markDeleted`, `unmarkDeleted`, `file_cleanup`): soft delete keeps files and the real `deleted_at` millisecond timestamp → both spec assumptions hold; Restore reuses the column; permanent delete lists the file in `file_cleanup`, which `StartupCleanup` already removes.
- `startup_cleanup.dart`, `local_data_repository_impl.dart`: purge joins `StartupCleanup.run()` (runs once per process before any repository's first read).
- `goal_local_datasource.dart` (`_changes` broadcast stream), `note_local_datasource.dart`, `certificate_local_datasource.dart`: each owns a private stream → replaced by the shared bus (E1/E2).
- `goal_list_query.dart`, `goals_filter_sheet.dart`, `goals_filter_chips.dart`, `goals_search_field.dart`, `goal_sort_label.dart`, `option_row.dart`: Goals already has search, tags, favorites and three sorts → generalized into `lib/shared/list_query/` and Goals consumes them (R5-4).
- `tag_editor.dart`, `tag_pill.dart`: extended additively (suggestions, `onTap`).
- `confirm_dialog.dart` (`showConfirm`, destructive confirm), `app_empty_state.dart`, `stored_data_error.dart`, `inline_problem.dart`, `storage_full_banner.dart`, `saved_snack_bar.dart`, `item_gone.dart`, `swipe_to_delete.dart`: reused as they are.
- `settings_page.dart`, `settings_card.dart`: Recently Deleted and Backup rows join the "// your data" section.
- `home_page.dart`, `home_areas_section.dart`, `home_goals_in_progress_section.dart`: Home gets the search row and the Favorites section by the same pattern.
- `preferences_handler.dart`: stores the sort choice. `file_store_handler.dart` and `pbkdf2_pin_hasher.dart`: reused for files and for the PBKDF2 call style.
- `erase_app_data.dart` / `LocalData.eraseAll`: Reset already removes the database and all files, so Recently Deleted entries and attachments go with it (HB-02.E9) without change.

## State Decision

| Holder | Kind | Reason |
|---|---|---|
| `SearchCubit` | Cubit | Text in, grouped hits out; simple commands (`changed`, `cleared`, `retry`) |
| `TagResultsCubit` | Cubit (param: tag) | One data-driven list |
| `HomeFavoritesCubit` | Cubit | Stream of up to 4 favorites plus the star command, like `HomeGoalsInProgressCubit` |
| `RecentlyDeletedCubit` | Cubit | List plus restore / purge commands with a banner outcome |
| `ExportBackupBloc` | Bloc | Multi-step flow (password, confirm, create, share) with explicit events, traceable states |
| `RestoreBackupBloc` | Bloc | Multi-step flow (pick, password, mode, confirm, run, summary) with blocking and errors |
| Existing `CertificatesListCubit`, `NotesListCubit`, `GoalsListCubit` | Cubits, extended | Take a `ListQuery`; the sort choice is saved through `SaveListSort` |
| `CertificateDetailCubit` | Cubit, extended | Gains `toggleFavorite` |

Contracts: [contracts/interfaces.md](contracts/interfaces.md). UI: [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md) §2.

## Routing

New in the Home branch (tabs shown): `/search`, `/tags/:label`. New in the Settings branch: `/settings/recently-deleted`, `/settings/backup`. New on the root navigator (no tabs, nothing can navigate away while it runs): `/settings/backup/export`, `/settings/backup/restore`. Home opens a search result with `push` so Back returns to Search (`SO-01.E2`). Detail: [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md) §1.

## New Tokens, Routes, Keys

- **Design tokens / assets**: none new; existing icons (`search`, `star`, `starFilled`, `trash`, `archive`/`rotateCcw`, `download`, `upload`, `lock`, `x`) are checked against `AppAssetsIcons` in Phase 05; a missing Lucide icon is added to the registry, not inlined.
- **Routes**: `AppRoutes.search`, `tag(label)`, `recentlyDeleted`, `backup`, `exportBackup`, `restoreBackup`, `entry(type, id)`.
- **Persistence**: migration 4; preference keys `list_sort.certificates`, `list_sort.notes`, `list_sort.goals` (value `field:direction`); no secure-storage key.
- **Endpoints, env vars**: none.
- **Translation keys**: about 75 new keys (EN + AR), 4 changed and reused ones, listed in `contracts/ui-and-l10n.md` §5.

## Platform Impact

- **Android**: no permission, manifest, Gradle or backup-rule change. File picking and sharing use the system document picker and share sheet (no storage permission). Note: Android auto-backup already includes `my_hub.db` (from `004`); unchanged.
- **iOS**: no `Info.plist` key, entitlement or capability. The backup file has a custom extension `.mhbackup`; iOS pickers do not know it, so the picker accepts any file and the app checks the header (`research.md` R-6). Saving to Files comes from the share sheet. **Cannot be verified on this machine beyond a simulator launch; listed as pending device QA.**
- Same Dart code on both; nothing native.

## New Dependencies

None.

## R5 Items (asked at the Phase 03 checkpoint)

| # | What | Why | Alternative (rejected) |
|---|---|---|---|
| R5-1 | Append **migration 4** to `app_schema.dart`: `ALTER TABLE certificates ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1))` | Favorite star on Certificates (`SO-04.E5`, `U4`) | A separate favorites table (a second source of truth for two other types) |
| R5-2 | New shared change bus `lib/shared/local_data/domain/data_changes.dart`; the three datasources use it instead of private streams | Restore, purge, backup restore and stars must refresh Home, Search and all lists without cross-feature imports | Each shared module reaches into three datasources (forbidden import) |
| R5-3 | Four new shared modules: `entry_catalog`, `list_query`, `recycle_bin`, `backup` | Cross-type logic used by Home and Settings (precedent `goal_overview`, `local_data`) | Putting it in Settings (Home needs the catalog) |
| R5-4 | **Non-additive change to Goals**: `GoalSort` becomes the shared `ListSort`; Goals' search field, filter sheet, chips and sort label move to `lib/shared/list_query/` and gain an Area filter and ascending/descending; Goals tabs and approved behaviour stay | One sheet for three lists (`SO-02`, `U4`) | Three copies of the sheet |
| R5-5 | Additive changes to `TagEditor` (suggestions) and `TagPill` (`onTap`) in `lib/shared/widgets/` | `SO-03` | New widgets (duplicates) |
| R5-6 | Delete dialog, snackbar and Undo copy of Certificates, Notes and Goals change (keys renamed or updated) | `HB-02.E1`, `D10` | Leave the old wording (contradicts the design and the 30-day promise) |
| R5-7 | `StartupCleanup.run()` also purges entries deleted 30 days or more ago (needs `Clock`) | `HB-02.4`, `D9` | A second startup hook (ordering risk) |
| R5-8 | Router, `settings_page.dart` rows, Home search row and Favorites section, `forgotBody` text (`D24`) | Entry points | — |
| R5-9 | Certificates: `isFavorite` in entity, row model, datasource, detail cubit, list row and detail star; favorite never changes `updated_at` | `SO-04.E3`, `E5` | — |
| R5-10 | Shared test infrastructure: `app_database_test.dart` (v4), `FakeLocalData`, `AppHarness`, `home_page_test.dart`, `ui_matrix_test.dart`, settings tests | Tests for the changes above | — |
| R5-11 | Additive helpers in `FileStore` (list files under `attachments/`, open a read/write stream, copy in a new attachment folder) | Backup reads and restores files | A second file layer |

## Implementation Slices

One code review of the whole diff at the end of Phase 05 (the user prefers one end review, as in `004`); checks (format, analyze, tests) run after every slice.

- **Slice A (P1): foundation and Search.** Migration 4 and R5-9; `DataChanges` (R5-2); `entry_catalog` domain, data and widgets; `SearchCubit`, `SearchPage`, Home search row; route; Arabic normalization tests.
- **Slice B (P1): Recently Deleted.** `recycle_bin`, purge in `StartupCleanup`, Settings rows and page, delete wording (R5-6), `forgotBody` (D24).
- **Slice C (P2): tags and favorites.** Tag suggestions, tag taps, `TagResultsPage`, certificate star, Home Favorites.
- **Slice D (P2): filter and sort.** `list_query`, Goals migration to it (R5-4), Certificates and Notes queries, sheets, chips, saved sort.
- **Slice E (P2): Backup.** `backup` codec, snapshot, restore engine, Settings pages and Blocs.

## Requirement Map

| Spec | Plan part |
|---|---|
| SO-01.1–.4, E1–E8, FR-001–004 | `entry_catalog`, `SearchCubit`, `SearchPage`, `HighlightedText`, `SearchText` normalizer |
| SO-02.1–.4, E1–E6, FR-005–006 | `list_query`, three list cubits, `FilterSortSheet`, `ActiveFilterChips`, `ListSortRepository` |
| SO-03.1–.2, E1–E5, FR-007–008 | `TagEditor` suggestions via `SuggestTags`, `TagPill.onTap`, `TagResultsCubit`, `/tags/:label` |
| SO-04.1, E1–E5, FR-009 | migration 4, `SetCertificateFavorite`, `HomeFavoritesCubit`, `HomeFavoritesSection` |
| HB-02.1–.4, E1–E9, FR-010–012 | `recycle_bin`, `RecentlyDeletedCubit`, `StartupCleanup` purge, delete copy |
| HB-03.1–.4, E1–E14, FR-013–016 | `backup`, `ExportBackupBloc`, `RestoreBackupBloc`, pages |
| FR-017, FR-018 | `.arb` files; no dependency, permission or network |
| D1–D24 | `research.md` R-1…R-9 and `interfaces.md` |

## Test Plan

Per `.claude/rules/mobile-clean-architecture.md` §9, mirrored under `test/`:

- **Domain (pure unit)**: `SearchText` normalizer (tashkeel, four alef forms, case, mixed text), `SearchEntries` (words, groups, counts, highlight ranges), `SuggestTags`, `ListSort`/query comparators per type, `DaysLeft`, `RestoreMode` rules, merge duplicate key.
- **Data (real SQLite, fake files)**: migration 3 → 4 keeps data; `EntryCatalogImpl`; `RecycleBinImpl` (list, restore, purge removes rows, tags, milestones and lists files; expired purge boundary at exactly 30 days); `BackupCodec` round trip, wrong password, flipped byte in each chunk, truncated file, wrong magic, newer version; snapshot writer/reader; restore engine: Replace, Merge with duplicates, failure injected at each step leaves the database and files unchanged.
- **Presentation (Cubit/Bloc tests with fakes)**: every transition incl. Empty, Error, Retry for each holder; `RestoreBackupBloc` blocks Back while running.
- **Widget tests**: Search page states (idle, results, no matches, error), highlight, Home Favorites and search row, Recently Deleted rows and dialogs, Backup pages, sheet and chips, tag suggestions and tap; each in `en` and `ar`.
- **UI matrix** (`ui_matrix_test.dart`): every new screen, sheet and dialog in light/dark × EN/AR at 320 px and 2.0× text.
- **Flow / integration**: delete → Recently Deleted → restore; export → restore Replace on a fresh database; app start purge.
- **Security checks (`mobile-security`)**: password never logged or stored, no plaintext temp file left after export or restore, file written with random salt and nonce per file.
- Commands: `dart format lib test`, `flutter analyze` (0 issues), `flutter test`.

## Risks

1. **Backup memory and time** with large attachments: mitigated by chunked encryption and file streaming; PBKDF2 cost on low-end phones is measured in Slice E and the iteration count (stored in the header) tuned (R-5).
2. **Search index size** with very large notes: only the first 2,000 characters of a body are indexed (R-2); documented as a limit.
3. **Datasource refactor to the shared bus** touches three working features: protected by their existing tests plus new bus tests.
4. **Goals migration to the shared sheet** is a non-additive change: its behaviour is pinned by the existing Goals tests, which must pass unchanged.
5. **iOS file picking for `.mhbackup`** and Android SAF behaviour can only be checked on devices (pending device QA).
6. **Arabic collation for "Title" sort**: uses simple code-point order lowercased (as Goals today); not locale aware.

## Open Questions

None blocking. For the user at this checkpoint: the 11 R5 items above, the PBKDF2 starting iteration count (200,000, tuned by measurement; not asked as a blocker), and the new Arabic strings in `contracts/ui-and-l10n.md` §5.

## Documentation and Registry Deliverables

`search.md` (feature code context), `feature_context.md` (Phase 03 create; `FEAT-005` in the catalog: `in_progress`), updated `settings.md`, `home.md`, `goals.md`, `notes.md`, `certificates.md` where behaviour changed, `README.md` structure table (new shared modules), `specs/005-.../verification.md` (Phase 06), no API catalog entry (no API).

## Complexity Tracking

| # | Exception | Why needed | Simpler alternative rejected because |
|---|---|---|---|
| E1 | Three working datasources are edited to use one bus | Search, Home Favorites and the three lists must all refresh after any write, restore or purge | Shared modules cannot import features; polling or per-screen reload leaves stale screens |
| E2 | One shared object with a stream (`DataChanges`) registered as a singleton | It holds no data, only emits "something changed" (rule §7: stateless singletons are allowed) | A mutable global state holder |
| E3 | List `Empty`, "no matches" and tab states derived from `Loaded` (as `004` E3); `exception` typed `Object?` | Needs counts and the active query | A separate Empty state would copy the query |
| E4 | Backup container and cipher are written by hand on top of `cryptography` | No archive or streaming-encryption package is installed and a new one needs approval; the format is small | Adding `archive` + a streaming AEAD package (new dependencies) |
| E5 | Domain use cases for pure pass-through reads (`WatchFavorites`, `ListDeletedEntries`) exist | Keeps presentation off repositories (rule §5) | Calling repositories from cubits (forbidden shortcut) |
