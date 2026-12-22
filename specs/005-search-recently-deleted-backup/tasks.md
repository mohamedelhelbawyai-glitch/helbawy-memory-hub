# Tasks: Search, Recently Deleted and Backup

**Input**: [spec.md](spec.md) (approved `U6`), [plan.md](plan.md) (approved; R5-1…R5-11), [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [contracts/file-plan.md](contracts/file-plan.md), [quickstart.md](quickstart.md)

**Format**: `- [ ] T### [P?] [US#?] description — exact repo-relative path (needs: IDs) · pattern: file to copy`. `[P]` = may run alongside neighbouring `[P]` tasks (different files, every `needs` done). `pattern:` names the existing file whose structure the new one copies. Task IDs are generated and stable; `needs` lists task IDs that must be done first.

**Rules**
- Test tasks come BEFORE the implementation tasks they verify (failing test first).
- Tests use hand-written fakes (`test/support/`), real SQLite through `sqflite_common_ffi` and the real `cryptography` package; test paths mirror `lib/`; app-wide flows live in `test/app/`. No mocking library.
- Every user-facing string comes from `AppLocalizations`; colors, text styles, spacing, sizes and icons come from `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppAssetsIcons`. No new package, permission or native change (a missing Lucide icon is added to the registry and assets, never inlined).
- Never hand-edit `lib/l10n/generated/`, lockfiles or generated plugin files. Run `flutter gen-l10n` after every `.arb` change. Never commit unless the user asks.
- Imports inside `lib/` are relative. `lib/shared/` never imports a feature; features never import each other; Home and Settings use only shared modules (plan C8).
- Checks run at every checkpoint (`dart format lib test`, `flutter analyze` zero issues, `flutter test`), at most 3 fix attempts per check, then stop and ask (R14). **One code review of the whole diff** after Slice E (`TT142`), not per slice.
- The Backup screens have no design (`U3`); they use existing components and are checked against the spec's own decisions.

**User stories** (spec priority): **US1** Search (`SO-01`, P1) · **US2** Recently Deleted (`HB-02`, P1) · **US3** Filter and sort (`SO-02`, P2) · **US4** Tags (`SO-03`, P2) · **US5** Favorites (`SO-04`, P2) · **US6** Backup (`HB-03`, P2).

**Story order note**: slices follow the plan (A Search, B Recently Deleted, C tags and favorites, D filter and sort, E Backup). Each slice ends with a checkpoint that must be green before the next starts. Slices C and D need the catalog and shared widgets from A.

---

# SLICE A — foundation and Search (SO-01), migration 4, change bus

## Phase 1: Setup (strings, routes, entry types)
**Purpose**: Strings, route constants and the shared entry types every later task imports.
- [X] T001 [P] Add the English keys of `contracts/ui-and-l10n.md` §5.1 (search, favorites, list search, filter and sort, sort fields, tag keys) with `@key` descriptions and typed placeholders (`groupHeader` name String + count int; `tagResultsTitle` label String) — `lib/l10n/app_en.arb` (needs: none)
- [X] T002 [P] Add the same keys in Arabic with the approved text of §5.1 (digits stay Western) — `lib/l10n/app_ar.arb` (needs: none)
- [X] T003 Run `flutter gen-l10n` and confirm the new getters exist; do not edit the output — `lib/l10n/generated/ (generated)` (needs: T001, T002)
- [X] T004 Add `enum EntryType { certificate, note, goal }` (declaration order = group order) and `EntryRef(type, id)` with value equality — `lib/shared/entry_catalog/domain/entities/entry_type.dart, entry_ref.dart` (needs: none)
- [X] T005 Write route tests: `AppRoutes.search == '/search'`, `entry(EntryType.goal, 3) == goal(3)` and the same for certificate and note — `test/navigation/app_routes_test.dart` (needs: T004)
- [X] T006 Add `search` and `entry(EntryType, int)` to `AppRoutes` — `lib/navigation/app_routes.dart` (needs: T005) · pattern: existing `goal(id)`

## Phase 2: Foundational (migration 4, change bus, catalog domain and data)
**Purpose**: Storage change, the shared change bus (R5-1, R5-2) and the cross-type read model.
- [X] T007 Extend database tests: schema version 4; `certificates.is_favorite` exists with default 0 and rejects 2; a v3 database with certificate, note and goal rows upgrades to v4 keeping every row — `test/handlers/database/app_database_test.dart` (needs: none)
- [X] T008 Append migration 4 (`ALTER TABLE certificates ADD COLUMN is_favorite ...`, data-model §1); migrations 1–3 untouched (R5-1) — `lib/handlers/database/app_schema.dart` (needs: T007) · pattern: `_createGoals` style
- [X] T009 [P] Write `DataChanges` tests: `notify()` reaches every listener, broadcast, no replay, closes cleanly — `test/shared/local_data/domain/data_changes_test.dart` (needs: none)
- [X] T010 Implement `DataChanges` (broadcast `StreamController<void>`; `changes`, `notify()`) (R5-2) — `lib/shared/local_data/domain/data_changes.dart` (needs: T009)
- [X] T011 Switch the certificate datasource to the shared bus (constructor takes `DataChanges`; its `changes` is the bus; every write calls `notify`); update its tests and repository wiring; existing behaviour unchanged — `lib/features/certificates/data/datasources/certificate_local_datasource.dart` (needs: T010)
- [X] T012 [P] Same for the note datasource — `lib/features/notes/data/datasources/note_local_datasource.dart` (needs: T010)
- [X] T013 [P] Same for the goal datasource — `lib/features/goals/data/datasources/goal_local_datasource.dart` (needs: T010)
- [X] T014 Register `DataChanges` as a singleton and pass it to the three datasources; update `AppHarness` and `FakeLocalData` so existing tests build — `lib/app/di/service_locator.dart, test/support/` (needs: T011, T012, T013)
- [X] T015 [P] Write entity tests: `IndexedEntry` equality, `EntryGroup.count == hits.length` — `test/shared/entry_catalog/domain/entities/entry_group_test.dart` (needs: T004)
- [X] T016 Add `IndexedEntry`, `SearchHit` (ranges as `TextRange`), `EntryGroup` (data-model §2) — `lib/shared/entry_catalog/domain/entities/indexed_entry.dart, search_hit.dart, entry_group.dart` (needs: T015)
- [X] T017 Write `SearchText` tests: lowercase; tashkeel U+064B–U+0652 and U+0670 removed; أ إ آ → ا; `أَحْمَد` equals `احمد`; tatweel and ة/ه are NOT unified; the index map keeps original offsets after removals — `test/shared/entry_catalog/domain/usecases/search_text_test.dart` (needs: none)
- [X] T018 Implement `SearchText.normalize` with an offset map (research R-2, D2) — `lib/shared/entry_catalog/domain/usecases/search_text.dart` (needs: T017)
- [X] T019 Write `SearchEntries` tests: fewer than 2 trimmed characters → no groups; every word must match in title + preview + tags; groups in `EntryType` order with counts; empty groups omitted; highlight ranges map to the shown title/preview; Arabic with and without tashkeel/alef forms; 2,000 entries finish well under 1 second — `test/shared/entry_catalog/domain/usecases/search_entries_test.dart` (needs: T016, T018)
- [X] T020 Implement `SearchEntries` (D1–D4) — `lib/shared/entry_catalog/domain/usecases/search_entries.dart` (needs: T019)
- [X] T021 Add `EntryCatalog` interface (`watchIndex`, `tags`) and the `WatchEntryIndex` use case — `lib/shared/entry_catalog/domain/repositories/entry_catalog.dart, usecases/watch_entry_index.dart` (needs: T016)
- [X] T022 Write `EntryCatalogImpl` tests with real SQLite: three types indexed; deleted entries excluded; preview sources (issuer; first 2,000 characters of a note body; goal area + why it matters); tags attached; re-emits when the bus notifies; `tags()` collapses case-different duplicates — `test/shared/entry_catalog/data/repositories/entry_catalog_impl_test.dart` (needs: T021, T008, T010)
- [X] T023 Implement `EntryCatalogImpl` (data-model §3 index query) — `lib/shared/entry_catalog/data/repositories/entry_catalog_impl.dart` (needs: T022)
- [X] T024 [P] Add `FakeEntryCatalog` (scripted index and failures) for state and widget tests — `test/support/fake_entry_catalog.dart` (needs: T021)
- [X] T025 Register `EntryCatalog`, `SearchEntries`, `WatchEntryIndex`, `SearchCubit` (optional `entryCatalog` argument for tests) — `lib/app/di/service_locator.dart` (needs: T023, T020, T024)

## Phase 3: User Story 1 — Search across everything (P1) · SO-01 🎯 MVP
**Purpose**: Home row, Search page, results with highlight and groups.
- [X] T026 [US1] Write `SearchCubit` tests: starts at the hint; 1 character stays at the hint; 2 characters → Loaded with groups; no hits → Empty (query kept); index error → Error with retry; `cleared()` returns to the hint; list changes re-run the query; fields `message`, `code`, `exception`, `stackTrace`, `isRetryable` — `test/features/search/presentation/bloc/search_cubit_test.dart` (needs: T024, T020)
- [X] T027 [US1] Implement `SearchCubit` and its sealed states — `lib/features/search/presentation/bloc/search_cubit.dart, search_state.dart` (needs: T026) · pattern: `goals_list_cubit.dart`
- [X] T028 [P] [US1] Write `HighlightedText` tests: ranges become emphasized spans from theme colors; empty ranges render plain text; works right-to-left — `test/shared/entry_catalog/presentation/widgets/highlighted_text_test.dart` (needs: T016)
- [X] T029 [US1] Implement `HighlightedText` (theme accent surface token, no hardcoded color) — `lib/shared/entry_catalog/presentation/widgets/highlighted_text.dart` (needs: T028)
- [X] T030 [US1] Write widget tests for `EntryRow` (type label, highlighted title, one-line preview, tags, star), `GroupedEntryList` (header "Certificates · 3"), `EntrySearchField` (clear button), `SearchHint`, `SearchNoMatches` ("No matches" / "Try a different word."), in `en` and `ar` — `test/shared/entry_catalog/presentation/widgets/ and test/features/search/presentation/widgets/` (needs: T029, T003)
- [X] T031 [P] [US1] Implement `EntryRow` — `lib/shared/entry_catalog/presentation/widgets/entry_row.dart` (needs: T030) · pattern: `goal_row` in `shared/goal_overview`
- [X] T032 [US1] Implement `GroupedEntryList` — `lib/shared/entry_catalog/presentation/widgets/grouped_entry_list.dart` (needs: T030, T031)
- [X] T033 [P] [US1] Implement `EntrySearchField` with a clear button ("Clear search") — `lib/shared/entry_catalog/presentation/widgets/entry_search_field.dart` (needs: T030) · pattern: `goals_search_field.dart`
- [X] T034 [P] [US1] Implement `SearchHint` and `SearchNoMatches` (with `AppEmptyState`) — `lib/features/search/presentation/widgets/search_hint.dart, search_no_matches.dart` (needs: T030)
- [X] T035 [US1] Write `SearchPage` tests: idle hint; typing 2 characters shows groups and counts with highlights; no matches; read error with Try again and Reset app; loading placeholders; tapping a result pushes the detail route and Back keeps the text; light/dark × `en`/`ar` — `test/features/search/presentation/pages/search_page_test.dart` (needs: T027, T032, T034, T033)
- [X] T036 [P] [US1] Implement `SearchResultsView` (maps state to widgets) — `lib/features/search/presentation/widgets/search_results_view.dart` (needs: T035)
- [X] T037 [US1] Implement `SearchPage` (provider, field, view; thin) — `lib/features/search/presentation/pages/search_page.dart` (needs: T036, T027) · pattern: `goals_page` wiring
- [X] T038 [US1] Register `/search` in the Home branch; the entry row and results use `push` — `lib/navigation/app_router.dart` (needs: T037, T006)
- [X] T039 [US1] Extend Home tests: a "Search everything" row opens `/search`; present with no data and with data — `test/features/home/presentation/pages/home_page_test.dart` (needs: T038)
- [X] T040 [US1] Implement `HomeSearchRow` and show it at the top of Home — `lib/features/home/presentation/widgets/home_search_row.dart, pages/home_page.dart` (needs: T039)
- [X] T041 [US1] Write the feature code context — `lib/features/search/search.md` (needs: T037)
- [X] T042 **Checkpoint A**: `dart format lib test`, `flutter analyze` (0 issues), `flutter test` all green; existing certificate, note and goal tests pass unchanged except the datasource wiring — `lib/ test/` (needs: T040, T014, T041)

# SLICE B — Recently Deleted (HB-02) and delete wording

## Phase 4: Setup (strings)
- [X] T043 [P] Add English keys of §5.2 and §5.3 (the changed `forgotBody` moves to Slice E) with descriptions; replace the three features' old delete title/body/snackbar keys — `lib/l10n/app_en.arb` (needs: T042)
- [X] T044 [P] Add the same keys in Arabic (approved text); `daysLeft` plural forms checked after generation — `lib/l10n/app_ar.arb` (needs: T042)
- [X] T045 Run `flutter gen-l10n` — `lib/l10n/generated/ (generated)` (needs: T043, T044)

## Phase 5: Foundational (recycle bin domain and data, purge at start)
- [X] T046 [P] [US2] Write `DaysLeft` tests: deleted today → 30; 29 whole days ago → 1; 30 days → purge boundary; never below 1 while listed; local calendar days; clock moved back counts as 0 elapsed (D9) — `test/shared/recycle_bin/domain/usecases/days_left_test.dart` (needs: none)
- [X] T047 [US2] Implement `DaysLeft` using `core/calendar_date.dart` — `lib/shared/recycle_bin/domain/usecases/days_left.dart` (needs: T046)
- [X] T048 [US2] Add `DeletedEntry`, the `RecycleBin` interface and its use cases `WatchDeletedEntries`, `RestoreDeletedEntry`, `DeleteEntryPermanently`, `PurgeExpiredEntries` — `lib/shared/recycle_bin/domain/` (needs: T047)
- [X] T049 [US2] Write `RecycleBinImpl` tests (real SQLite + fake files): lists deleted entries of all three types newest first with title and type; restore clears only `deleted_at` (fields, tags, favorite, Created at, Updated at, file, milestones intact); permanent delete removes the row, tags, milestones and file rows and lists the file in `file_cleanup`; never touches visible entries; purge removes entries deleted 30 days ago or more but not 29 days 23 hours; purge is one transaction (injected failure rolls back); every change notifies the bus — `test/shared/recycle_bin/data/repositories/recycle_bin_impl_test.dart` (needs: T048, T008, T010)
- [X] T050 [US2] Implement `RecycleBinImpl` (data-model §3) — `lib/shared/recycle_bin/data/repositories/recycle_bin_impl.dart` (needs: T049)
- [X] T051 [US2] Extend `StartupCleanup` tests: `run()` also purges expired deleted entries once per process, before the first repository read; a purge failure is not remembered (retry next call); Reset (`reset()`) re-arms it — `test/shared/local_data/data/repositories/startup_cleanup_test.dart` (needs: T050)
- [X] T052 [US2] Make `StartupCleanup` call `PurgeExpiredEntries` (takes it and `Clock`) then remove listed files (R5-7) — `lib/shared/local_data/data/repositories/startup_cleanup.dart` (needs: T051)
- [X] T053 [P] [US2] Add `FakeRecycleBin` — `test/support/fake_recycle_bin.dart` (needs: T048)
- [X] T054 [US2] Register `RecycleBin`, use cases, `RecentlyDeletedCubit`; update `StartupCleanup` construction — `lib/app/di/service_locator.dart` (needs: T050, T052, T053)

## Phase 6: User Story 2 — Recently Deleted (P1) · HB-02 🎯 MVP
- [X] T055 [US2] Write `RecentlyDeletedCubit` tests: Loading → Loaded with rows; Empty; read Error with retry; `restore` shows the "restored" outcome; `deletePermanently` shows "purged"; a failed action keeps the list and sets the banner "Could not do that. Try again."; `dismissBanner` — `test/features/settings/presentation/bloc/recently_deleted_cubit_test.dart` (needs: T053)
- [X] T056 [US2] Implement `RecentlyDeletedCubit` and states — `lib/features/settings/presentation/bloc/recently_deleted_cubit.dart, recently_deleted_state.dart` (needs: T055)
- [X] T057 [US2] Write widget tests: `DeletedEntryTile` (title, type, "N days left" / "1 day left", Restore, Delete permanently), `PurgeDialog` (Cancel or dismiss changes nothing), `RecentlyDeletedPage` (rows, empty, error, banner, toasts; Settings tab stays current), settings page shows the two rows "Recently Deleted" (with help) in the "// your data" section; `en`/`ar`, light/dark — `test/features/settings/presentation/` (needs: T056, T045)
- [X] T058 [US2] Implement `DeletedEntryTile`, `PurgeDialog` (destructive `showConfirm`), `RecentlyDeletedRow`, `DataSectionRows` — `lib/features/settings/presentation/widgets/` (needs: T057)
- [X] T059 [US2] Implement `RecentlyDeletedPage`; add the row to `settings_page.dart`; register `/settings/recently-deleted` and `AppRoutes.recentlyDeleted` — `lib/features/settings/presentation/pages/recently_deleted_page.dart, settings_page.dart, navigation/app_router.dart, app_routes.dart` (needs: T058)
- [X] T060 [US2] Update the delete-dialog and Undo-snackbar tests of Certificates, Notes and Goals to the new wording (title, body, confirm, snackbar) in `en` and `ar` — `test/features/{certificates,notes,goals}/presentation/` (needs: T045)
- [X] T061 [P] [US2] Use the new keys in the certificate delete dialog and snackbar — `lib/features/certificates/presentation/widgets/certificate_delete_dialog.dart` (needs: T060)
- [X] T062 [P] [US2] Same for notes — `lib/features/notes/presentation/widgets/note_delete_dialog.dart` (needs: T060)
- [X] T063 [P] [US2] Same for goals — `lib/features/goals/presentation/widgets/goal_delete_dialog.dart` (needs: T060)
- [X] (done in Slice E, when Backup exists) T064 [P] [US2] Test the forgot-PIN dialog and Welcome/Lock texts show the new `forgotBody` ending in both languages — `test/features/app_lock/presentation/` (needs: T045)
- [X] T065 [US2] Write a flow test: delete a certificate with a file, wait out Undo → it is in Recently Deleted → Restore returns it with its file; delete a note → Delete permanently erases it; Reset app erases deleted entries and files (HB-02.E9) — `test/app/recently_deleted_flow_test.dart` (needs: T059, T061, T062, T063)
- [X] T066 **Checkpoint B**: format, analyze (0 issues), full test suite green — `lib/ test/` (needs: T065, T064, T054)

# SLICE C — tags and favorites (SO-03, SO-04)

## Phase 7: User Story 4 — Tag entries (P2) · SO-03
- [X] T067 [P] [US4] Write `SuggestTags` and `ResolveTag` tests: contains-match ignoring case, excludes tags already on the entry, at most 5, existing spelling wins on Enter, up to 8 unique tags still enforced by the forms — `test/shared/entry_catalog/domain/usecases/suggest_tags_test.dart` (needs: T042)
- [X] T068 [US4] Implement `SuggestTags` and `ResolveTag` — `lib/shared/entry_catalog/domain/usecases/suggest_tags.dart, resolve_tag.dart` (needs: T067)
- [X] T069 [US4] Write tests: `TagEditor` shows suggestions as the owner types and tapping one adds it; Enter adds the typed text; `TagPill.onTap` fires and keeps the old look when null — `test/shared/widgets/tag_editor_test.dart, tag_pill_test.dart` (needs: T068, T003)
- [X] T070 [US4] Add `suggestions` to `TagEditor` and `onTap` to `TagPill` (additive, R5-5) — `lib/shared/widgets/tag_editor.dart, tag_pill.dart` (needs: T069)
- [X] T071 [US4] Feed suggestions and `ResolveTag` into the certificate form (bloc + page); update its tests — `lib/features/certificates/presentation/bloc/certificate_form_bloc.dart, widgets/` (needs: T070, T068, T025)
- [X] T072 [P] [US4] Same for the note form — `lib/features/notes/presentation/bloc/note_form_bloc.dart, widgets/` (needs: T070, T068, T025)
- [X] T073 [P] [US4] Same for the goal form — `lib/features/goals/presentation/bloc/goal_form_bloc.dart, widgets/` (needs: T070, T068, T025)
- [X] T074 [US4] Write `TagResultsCubit` tests (Loading, Loaded groups, Empty "No matches", Error, ignore case, updates when an entry changes) and `TagResultsPage` widget tests (title `#label`, groups, tap opens the entry, Back returns; `en`/`ar`) — `test/features/search/presentation/` (needs: T024, T032)
- [X] T075 [US4] Implement `FindEntriesByTag`, `TagResultsCubit`, `TagResultsPage`; add `AppRoutes.tag(label)` and the `/tags/:label` route — `lib/shared/entry_catalog/domain/usecases/find_entries_by_tag.dart, features/search/presentation/bloc/tag_results_cubit.dart, pages/tag_results_page.dart, navigation/` (needs: T074)
- [X] T076 [US4] Extend list-row, detail and search-result tests: tapping a tag pushes `/tags/:label` — `test/features/{certificates,notes,goals}/presentation/ and test/shared/entry_catalog/` (needs: T075)
- [X] T077 [P] [US4] Make tags tappable in certificate list rows and detail — `lib/features/certificates/presentation/widgets/` (needs: T076)
- [X] T078 [P] [US4] Same for notes — `lib/features/notes/presentation/widgets/` (needs: T076)
- [X] T079 [P] [US4] Same for goals (rows, detail, Home rows through `shared/goal_overview`) — `lib/features/goals/presentation/widgets/, shared/goal_overview/presentation/` (needs: T076)
- [X] T080 [US4] Make tags in `EntryRow` (Search and tag results) tappable — `lib/shared/entry_catalog/presentation/widgets/entry_row.dart` (needs: T076)

## Phase 8: User Story 5 — Mark favorites (P2) · SO-04
- [X] T081 [US5] Write tests: certificate entity and row model carry `isFavorite`; datasource `setFavorite` changes only `is_favorite` (not `updated_at`); `SetCertificateFavorite`; `CertificateDetailCubit.toggleFavorite`; Fake repository updated — `test/features/certificates/` (needs: T008)
- [X] T082 [US5] Add `isFavorite` to `Certificate`, row model, datasource and repository; add `SetCertificateFavorite`; add `toggleFavorite` to `CertificateDetailCubit`; register in DI — `lib/features/certificates/ and app/di/service_locator.dart` (needs: T081) · pattern: `set_note_favorite.dart`
- [X] T083 [US5] Write widget tests: star on certificate detail (labels "Add to favorites"/"Remove from favorites") and on list rows; `en`/`ar` — `test/features/certificates/presentation/` (needs: T082, T003)
- [X] T084 [US5] Add the star to certificate detail and rows — `lib/features/certificates/presentation/widgets/` (needs: T083) · pattern: `goal_favorite_button.dart`
- [X] T085 [US5] Write `WatchFavorites` and `HomeFavoritesCubit` tests: top 4 by Updated at newest first across types; Empty; Error; a star elsewhere re-emits; deleted favorite leaves, restored returns — `test/shared/entry_catalog/ and test/features/home/presentation/bloc/` (needs: T024)
- [X] T086 [US5] Implement `WatchFavorites` and `HomeFavoritesCubit`; register in DI — `lib/shared/entry_catalog/domain/usecases/watch_favorites.dart, features/home/presentation/bloc/home_favorites_cubit.dart` (needs: T085) · pattern: `home_goals_in_progress_cubit.dart`
- [X] T087 [US5] Write `HomeFavoritesSection` and Home tests: rows with type, empty text "Tap the star on any entry to keep it here.", error row, tap pushes detail; position in Home; `en`/`ar` — `test/features/home/presentation/` (needs: T086, T003)
- [X] T088 [US5] Implement `HomeFavoritesSection` and wire it into `HomePage` (order from the design, research R-10) — `lib/features/home/presentation/widgets/home_favorites_section.dart, pages/home_page.dart` (needs: T087)
- [X] T089 **Checkpoint C**: format, analyze (0 issues), full test suite green — `lib/ test/` (needs: T071, T072, T073, T077, T078, T079, T080, T084, T088, T075)

# SLICE D — filter and sort (SO-02)

## Phase 9: User Story 3 — Filter and sort a list (P2) · SO-02
**Purpose**: Shared sheet, saved sort, and the three list queries (R5-4).
- [X] T090 [P] [US3] Write `ListSort` tests and comparator tests: title (case-insensitive), created, updated, `date` with null last in both directions, ties by title then id, ascending and descending — `test/shared/list_query/domain/list_sort_test.dart` (needs: T089)
- [X] T091 [US3] Add `SortField`, `SortDirection`, `ListSort`, `ListId` and the comparator helper — `lib/shared/list_query/domain/entities/` (needs: T090)
- [X] T092 [US3] Write `ListSortRepositoryImpl` tests with a fake preferences store: save then load per list; unknown or missing value → null; each list is separate; Reset clears it — `test/shared/list_query/data/repositories/list_sort_repository_impl_test.dart` (needs: T091)
- [X] T093 [US3] Implement `ListSortRepository`, `LoadListSort`, `SaveListSort` and the repository over `PreferencesHandler` (keys `list_sort.*` in one mapping); register in DI — `lib/shared/list_query/` (needs: T092)
- [X] T094 [US3] Update `GoalListQuery` tests: `GoalSort` replaced by `ListSort`; Area filter (any-of); existing tab, search, favorites and tag behaviours unchanged; default order stays recently updated — `test/features/goals/domain/entities/goal_list_query_test.dart` (needs: T091)
- [X] T095 [US3] Change `GoalListQuery` to `ListSort? sort` and `Set<String> areas`; delete `GoalSort` — `lib/features/goals/domain/entities/goal_list_query.dart` (needs: T094)
- [X] T096 [P] [US3] Write `CertificateListQuery` tests: search (title, issuer, tags), favorites, tags, status set (valid, expiring, expired), sorts incl. expiry date with null last, default order unchanged when sort is null — `test/features/certificates/domain/entities/certificate_list_query_test.dart` (needs: T091)
- [X] T097 [P] [US3] Implement `CertificateListQuery` — `lib/features/certificates/domain/entities/certificate_list_query.dart` (needs: T096)
- [X] T098 [P] [US3] Write `NoteListQuery` tests: search (title, body, tags), favorites, tags, note type set, sorts title/created/updated only, default unchanged — `test/features/notes/domain/entities/note_list_query_test.dart` (needs: T091)
- [X] T099 [P] [US3] Implement `NoteListQuery` — `lib/features/notes/domain/entities/note_list_query.dart` (needs: T098)
- [X] T100 [US3] Move the Goals widget tests with the widgets and extend them: `ListSearchField`, `FilterSortButton`, `FilterSortSheet` (Sort by + direction, Favorites only, own group, Tags, Clear all, Show; "Clear all" disabled when nothing set), `ActiveFilterChips` ("Remove filter", "Clear all"), `SortFieldLabel`; `en`/`ar` — `test/shared/list_query/presentation/widgets/` (needs: T091, T003)
- [X] T101 [US3] `git mv` the Goals search field, filter button, filter sheet, filter chips and sort label into `lib/shared/list_query/presentation/widgets/`, make them type-agnostic (config: own-field group label and options, available sort fields), keep Goals visuals (R5-4) — `lib/shared/list_query/presentation/widgets/` (needs: T100)
- [X] T102 [US3] Update `GoalsListCubit` and Goals list page tests: query with `ListSort`, areas; loads the saved sort at start and saves on change; Goals tabs and approved behaviour unchanged — `test/features/goals/presentation/` (needs: T095, T093, T101)
- [X] T103 [US3] Wire Goals list cubit and page to the shared sort, query and widgets; delete the old Goals widget files — `lib/features/goals/presentation/` (needs: T102)
- [X] T104 [P] [US3] Write tests for `CertificatesListCubit` (query, saved sort) and the certificates list page: search field and "Filter and sort" shown only when entries exist; chips; "No matches" with Clear all; sort kept — `test/features/certificates/presentation/` (needs: T097, T093, T101)
- [X] T105 [P] [US3] Wire the certificates list to the query, saved sort and shared widgets — `lib/features/certificates/presentation/` (needs: T104)
- [X] T106 [P] [US3] Same tests for `NotesListCubit` and the notes list page (3 sort fields; Type filter) — `test/features/notes/presentation/` (needs: T099, T093, T101)
- [X] T107 [P] [US3] Wire the notes list to the query, saved sort and shared widgets — `lib/features/notes/presentation/` (needs: T106)
- [X] T108 [US3] Write a flow test: pick a sort on each list, rebuild the app (new harness on the same preferences), the same sort is applied; filters and search reset when opened from Home — `test/app/list_sort_flow_test.dart` (needs: T103, T105, T107)
- [X] T109 **Checkpoint D**: format, analyze (0 issues), full test suite green (Goals tests pass unchanged apart from the moved widgets) — `lib/ test/` (needs: T108)

# SLICE E — Backup (HB-03)

## Phase 10: Setup and file store (strings, helpers)
- [X] T110 [P] Add English keys of §5.4 with descriptions and change `forgotBody` to the design wording (D24) and typed placeholders (`restoreSummaryLine` count int + type String; `restoreSkippedLine`, `restoreAttachmentsLine` count int) — `lib/l10n/app_en.arb` (needs: T109)
- [X] T111 [P] Add the same keys in Arabic (approved text) — `lib/l10n/app_ar.arb` (needs: T109)
- [X] T112 Run `flutter gen-l10n` — `lib/l10n/generated/ (generated)` (needs: T110, T111)
- [X] T113 [US6] Write `FileStore` tests for the new helpers: list attachment paths, open read and write streams, create a new attachment folder; paths stay inside `attachments/` — `test/handlers/file_store_handler_test.dart` (needs: T109)
- [X] T114 [US6] Add the helpers to `FileStore` (additive, R5-11) — `lib/handlers/file_store_handler.dart` (needs: T113)

## Phase 11: Foundational — domain, codec, snapshot, restore engine
- [X] T115 [P] [US6] Write tests: `ValidateBackupPassword` (fewer than 8 → tooShort; mismatch → mismatch; ok), `BackupSummary` totals — `test/shared/backup/domain/` (needs: T109)
- [X] T116 [US6] Add `RestoreMode` (sealed `ReplaceAll`, `MergeEntries`), `BackupSession`, `BackupSummary`, `BackupPasswordProblem`, `ValidateBackupPassword`, and the `BackupRepository`, `BackupSharing`, `BackupFilePicker` interfaces; add the new `FailureKind` values — `lib/shared/backup/domain/, core/result.dart` (needs: T115)
- [X] T117 [US6] Write `BackupCipher` tests with the real `cryptography` package: round trip across chunk boundaries (0 bytes, 1 byte, exactly 1 MiB, 3 MiB); wrong password fails authentication; a flipped byte in the header and in each chunk fails; dropped, reordered or truncated chunks fail; two exports of the same data differ (random salt and nonce); iterations are read from the header — `test/shared/backup/data/codec/backup_cipher_test.dart` (needs: T116)
- [X] T118 [US6] Implement `BackupCipher` (PBKDF2-HMAC-SHA256, AES-256-GCM, chunk nonce and AAD per research R-5) — `lib/shared/backup/data/codec/backup_cipher.dart` (needs: T117)
- [X] T119 [US6] Write `BackupContainer` tests: header read and write; wrong magic → not a backup; format version above 1 → newer version; plaintext stream with manifest and files round trips; path with `..` or absolute is rejected — `test/shared/backup/data/codec/backup_container_test.dart` (needs: T118)
- [X] T120 [US6] Implement `BackupContainer` — `lib/shared/backup/data/codec/backup_container.dart` (needs: T119)
- [X] T121 [US6] Write `BackupSnapshotReader` tests (real SQLite): manifest holds the 8 tables' visible rows only, no deleted entries, no drafts, no cleanup list; attachments listed; empty database gives an empty manifest — `test/shared/backup/data/repositories/backup_snapshot_reader_test.dart` (needs: T120, T008)
- [X] T122 [US6] Implement `BackupSnapshotReader` in one read transaction — `lib/shared/backup/data/repositories/backup_snapshot_reader.dart` (needs: T121)
- [X] T123 [US6] Write `BackupRestoreEngine` tests (real SQLite, fake files): Replace gives exactly the backup's rows with new ids and rewritten file paths, old files listed for removal, drafts cleared; Merge keeps device data, adds the rest, skips (type, lower title, created_at) duplicates, counts restored and skipped; a v3 manifest (no `is_favorite`) restores with 0; failure injected at every step (file move, each table insert, commit) leaves rows and files exactly as before and removes moved files and staging; storage-full maps to `backupStorageFull` — `test/shared/backup/data/repositories/backup_restore_engine_test.dart` (needs: T122)
- [X] T124 [US6] Implement `BackupRestoreEngine` (stage, validate, move files, one transaction, notify the bus) — `lib/shared/backup/data/repositories/backup_restore_engine.dart` (needs: T123)
- [X] T125 [US6] Write `BackupRepositoryImpl` integration tests: export then open then apply on a fresh database reproduces all data and files (SC-006); wrong password changes nothing; no plaintext copy remains in transient or staging folders after success and failure; the password never appears in an error message or log — `test/shared/backup/data/repositories/backup_repository_impl_test.dart` (needs: T124, T114)
- [X] T126 [US6] Implement `BackupRepositoryImpl` (`export`, `open`, `apply`, `discard`) and the device `BackupSharing` (share_plus) and `BackupFilePicker` (file_picker, any file type, copy to transient) gateways; add fakes in `test/support/` — `lib/shared/backup/data/repositories/` (needs: T125)
- [X] T127 Add the use cases `ExportBackup`, `ShareBackup`, `PickBackupFile`, `OpenBackup`, `RestoreBackup`, `DiscardBackupSession` and register everything in DI (optional fakes for tests) — `lib/shared/backup/domain/usecases/, app/di/service_locator.dart` (needs: T126)
- [X] T128 [US6] Measure the PBKDF2 time of the chosen iteration count on a low-end Android device or the slowest available runner and record it in `research.md` R-5; keep 200,000 unless it exceeds about 3 seconds, then lower it (the header stores the number) — `lib/shared/backup/data/codec/backup_cipher.dart, specs/005-search-recently-deleted-backup/research.md` (needs: T118)

## Phase 12: User Story 6 — Back up and restore (P2) · HB-03
**Purpose**: Own design (U3): built from existing components.
- [X] T129 [US6] Write `ExportBackupBloc` tests: Editing → problems under fields (tooShort, mismatch) and Create disabled; valid → Creating → share sheet → Shared; storage full and other failures → Failed with the right kind; password cleared when leaving — `test/features/settings/presentation/bloc/export_backup_bloc_test.dart` (needs: T127)
- [X] T130 [US6] Implement `ExportBackupBloc` with sealed events and states — `lib/features/settings/presentation/bloc/export_backup_bloc.dart, export_backup_event.dart, export_backup_state.dart` (needs: T129)
- [X] T131 [US6] Write `RestoreBackupBloc` tests: pick → AskingPassword; cancelled pick stays Idle; wrong password → error and retry (no attempt limit); not-a-backup and newer-version errors; ChoosingMode → Replace asks ReplaceConfirmed first; Merge goes straight to Restoring; Restoring blocks back; success → Done with summary; failure → Failed and data unchanged; session always discarded — `test/features/settings/presentation/bloc/restore_backup_bloc_test.dart` (needs: T127)
- [X] T132 [US6] Implement `RestoreBackupBloc` with sealed events and states — `lib/features/settings/presentation/bloc/restore_backup_bloc.dart, restore_backup_event.dart, restore_backup_state.dart` (needs: T131)
- [X] T133 [US6] Write widget tests (`en`/`ar`, light/dark, 320 px, 2.0× text): `BackupPage` two action cards; `BackupPasswordFields` with the no-recovery line and error texts; `ExportBackupPage`; `RestoreBackupPage` steps (pick, password, mode, replace confirm dialog, progress with back blocked, summary lines, error views); `BackupErrorView` storage-full variant; Settings shows the "Backup" row below "Recently Deleted" — `test/features/settings/presentation/` (needs: T130, T132, T112)
- [X] T134 [US6] Implement `BackupActionCard`, `BackupPasswordFields`, `RestorePasswordStep`, `RestoreModeStep`, `ReplaceConfirmDialog`, `RestoreProgress`, `RestoreSummary`, `BackupErrorView` with existing tokens only — `lib/features/settings/presentation/widgets/` (needs: T133)
- [X] T135 [US6] Implement `BackupPage`, `ExportBackupPage`, `RestoreBackupPage`; add the Backup row to Settings; register `/settings/backup` (Settings branch) and `/settings/backup/export`, `/settings/backup/restore` (root navigator); add the route constants — `lib/features/settings/presentation/pages/, navigation/app_router.dart, app_routes.dart, settings page` (needs: T134)
- [X] T136 [US6] Write a flow test: export from a populated app, change data, restore with Replace and again with Merge through the UI with fake gateways; wrong password; app lock engages during Backup and the page returns after unlock — `test/app/backup_flow_test.dart` (needs: T135)
- [X] T137 **Checkpoint E**: format, analyze (0 issues), full test suite green — `lib/ test/` (needs: T136, T128)

# FINAL — polish, docs, review, verify, registry

## Phase 13: Polish and cross-cutting
- [X] T138 Add every new screen, sheet and dialog (Search idle/results/no matches, tag results, Home favorites, filter sheet, Recently Deleted incl. purge dialog, Backup, Export, Restore steps and dialogs) to the UI matrix: light/dark × `en`/`ar`, 320 px, 2.0× text; fix clipping — `test/app/ui_matrix_test.dart` (needs: T137)
- [X] T139 Add a test (or checklist line in `quickstart.md`) that every new flow works with the network layer unused and no new permission or package in `pubspec.yaml`, `AndroidManifest.xml`, `Info.plist` — `test/app/offline_flows_test.dart` (needs: T137) — **done by** `git diff 094328f -- pubspec.yaml pubspec.lock android ios …` (empty), recorded in `verification.md` §1
- [X] T140 Update feature docs and registry: `settings.md`, `home.md`, `goals.md`, `notes.md`, `certificates.md`, `README.md` structure table (four shared modules, `features/search`), `feature_context.md` — `lib/features/*/*.md, README.md, specs/005-search-recently-deleted-backup/feature_context.md` (needs: T137)
- [X] T141 Run `dart format lib test`, `flutter analyze` (zero issues), `flutter test` with counts; fix up to 3 attempts per check, then stop and report — `lib/ test/` (needs: T138, T139)
- [X] T142 Code review of the whole diff: re-read it from disk as `code-reviewer` (solo; correctness, security of the backup code, tests, dependencies, the Goals move); record findings; fix CRITICAL/HIGH (max 2 rounds) — `specs/005-search-recently-deleted-backup/reviews/code_review_r1.md` (needs: T141)
- [X] T143 Phase 06: run the app (simulator/MCP where available), every scenario and `quickstart.md` step, fill the UI matrix, write `verification.md` with evidence and the pending device QA list (iOS picker and share sheet, Android SAF, PBKDF2 timing, real 30-day purge, large attachments) — `specs/005-search-recently-deleted-backup/reviews/code_review_r1.md` (needs: T142) — **verification.md written; the app was built for Android and iOS but not launched; waiting for user approval**
- [ ] T144 Phase 07: registry and memory — catalog `done`, feature context, work item closed, `summary.md`, final report; commit only if the user asks — `specs/005-search-recently-deleted-backup/reviews/code_review_r1.md` (needs: T143)

## Dependencies & Execution Order

- Slice A (T001–T042) blocks everything: the change bus, migration 4 and the catalog are shared.
- Slice B needs A. Slice C needs A (catalog, `EntryRow`) and B only for the shared DI file. Slice D needs C (tag widgets) and the shared widgets of A. Slice E needs D only for DI and Settings wiring; its domain, codec and engine tasks (TT113 onward) could start earlier but are kept in order to keep one review.
- Checkpoints: T042, T066, T089, T109, T137.
- No dependency cycle: every `needs` points to a lower task ID (checked by the generator).

## Coverage Matrix

| Requirement / scenario | Task IDs |
|---|---|
| `D1` | T019, T020, T022, T023 |
| `D2` | T017, T018 |
| `D3` | T019, T020, T032 |
| `D4` | T019, T020, T028, T029 |
| `D6` | T046, T047 |
| `D7` | T049 |
| `D8` | T049 |
| `D9` | T046, T049, T051 |
| `D10` | T060 |
| `D11` | T055 |
| `D12` | T094, T096, T098 |
| `D13` | T090, T094, T096, T098 |
| `D14` | T092, T093 |
| `D15` | T067 |
| `D16` | T074 |
| `D17` | T121 |
| `D18` | T115, T125, T128, T129 |
| `D19` | T123 |
| `D20` | T123 |
| `D21` | T117, T119, T131 |
| `D22` | T123 |
| `D23` | T057, T058, T059, T133, T135 |
| `D24` | T043, T044, T064 |
| `E5` | T048 |
| `FR-001` | T019, T020, T025, T041, T140 |
| `FR-002` | T019, T020 |
| `FR-003` | T017, T018 |
| `FR-004` | T030, T034 |
| `FR-005` | T100, T101 |
| `FR-006` | T090, T091, T092, T093 |
| `FR-007` | T067, T068, T070 |
| `FR-008` | T074, T075 |
| `FR-009` | T007, T008, T081, T082, T085 |
| `FR-010` | T009, T010, T011, T012, T013, T014, T048, T050, T054 |
| `FR-011` | T048, T050, T052 |
| `FR-012` | T043, T044, T060, T061, T062, T063 |
| `FR-013` | T116, T117, T118, T121, T126, T127 |
| `FR-014` | T116, T123, T126, T127 |
| `FR-015` | T117, T119 |
| `FR-016` | T123, T124 |
| `FR-017` | T001, T002, T003, T043, T044, T045, T110, T111, T112, T138 |
| `FR-018` | T014, T127, T139, T144 |
| `HB-02.1` | T046, T047, T048, T049, T050, T055, T056, T057, T058, T059 |
| `HB-02.2` | T048, T049, T050, T055, T056, T065 |
| `HB-02.3` | T048, T049, T050, T055, T056, T065 |
| `HB-02.4` | T046, T048, T049, T050, T051, T052 |
| `HB-02.E1` | T043, T044, T060, T061, T062, T063 |
| `HB-02.E2` | T046, T049, T057 |
| `HB-02.E3` | T055, T057 |
| `HB-02.E4` | T055, T057, T058 |
| `HB-02.E5` | T055, T057 |
| `HB-02.E6` | T049, T065 |
| `HB-02.E7` | T053, T055 |
| `HB-02.E8` | T057, T059 |
| `HB-02.E9` | T065 |
| `HB-03.1` | T113, T114, T117, T118, T121, T122, T125, T126, T129, T130, T136 |
| `HB-03.2` | T119, T123, T124, T125, T126, T131, T132, T136 |
| `HB-03.3` | T117, T118, T123, T125, T131, T132, T136 |
| `HB-03.4` | T113, T123, T124, T131, T132 |
| `HB-03.E1` | T110, T133, T134, T135 |
| `HB-03.E2` | T115, T116, T129, T130, T133, T134 |
| `HB-03.E3` | T125, T126, T129, T135 |
| `HB-03.E4` | T121, T122 |
| `HB-03.E5` | T119, T120, T131, T133 |
| `HB-03.E6` | T119, T120, T131, T133 |
| `HB-03.E7` | T116, T131, T133, T134 |
| `HB-03.E8` | T131, T133, T134 |
| `HB-03.E9` | T123 |
| `HB-03.E10` | T123, T131, T133, T134 |
| `HB-03.E11` | T131, T133, T134 |
| `HB-03.E12` | T123, T129, T133 |
| `HB-03.E13` | T133, T135, T136 |
| `HB-03.E14` | T121, T122 |
| `Q-3` | T121 |
| `R5-4` | T094 |
| `R5-5` | T069 |
| `R5-6` | T060 |
| `R5-7` | T051 |
| `R5-9` | T081 |
| `R5-11` | T113, T114 |
| `SC-001` | T019, T143 |
| `SC-002` | T017, T018 |
| `SC-003` | T089, T108, T143 |
| `SC-004` | T049, T065, T143 |
| `SC-005` | T019, T143 |
| `SC-006` | T123, T125, T128, T136, T143 |
| `SC-007` | T117, T123, T125, T137, T142, T143 |
| `SC-008` | T035, T042, T057, T066, T087, T100, T109, T133, T138, T141 |
| `SC-009` | T139 |
| `SO-01.1` | T004, T016, T019, T020, T021, T026, T027, T035, T036, T037, T039, T040 |
| `SO-01.2` | T019, T020, T028, T029, T031, T035 |
| `SO-01.3` | T017, T018, T019 |
| `SO-01.4` | T001, T026, T027, T030, T034, T035 |
| `SO-01.E1` | T001, T019, T026, T030, T034 |
| `SO-01.E2` | T005, T006, T035, T037, T038 |
| `SO-01.E3` | T022, T023 |
| `SO-01.E4` | T026, T030, T033 |
| `SO-01.E5` | T015, T019, T030, T032 |
| `SO-01.E6` | T022, T024, T026, T035 |
| `SO-01.E7` | T019, T026 |
| `SO-01.E8` | T035, T037 |
| `SO-02.1` | T094, T095, T096, T097, T098, T099, T100, T101, T102, T103, T104, T105, T106, T107 |
| `SO-02.2` | T090, T091, T094, T095, T096, T097, T098, T099, T100, T101, T102, T103, T104, T105, T106, T107 |
| `SO-02.3` | T100, T101, T103, T104, T105, T106, T107 |
| `SO-02.4` | T092, T093, T102, T103, T104, T105, T106, T107, T108 |
| `SO-02.E1` | T104, T106 |
| `SO-02.E2` | T100, T101 |
| `SO-02.E3` | T104, T106 |
| `SO-02.E4` | T100, T101 |
| `SO-02.E5` | T102, T103, T104, T106, T108 |
| `SO-02.E6` | T094, T095, T102, T103 |
| `SO-03.1` | T067, T068, T069, T070, T071, T072, T073 |
| `SO-03.2` | T074, T075, T076, T077, T078, T079 |
| `SO-03.E1` | T022, T067, T068, T069 |
| `SO-03.E2` | T067, T071, T072, T073 |
| `SO-03.E3` | T074, T075 |
| `SO-03.E4` | T074 |
| `SO-03.E5` | T069, T076, T077, T078, T079, T080 |
| `SO-04.1` | T081, T082, T083, T084, T085, T086, T087, T088 |
| `SO-04.E1` | T085, T086, T087, T088 |
| `SO-04.E2` | T083, T085 |
| `SO-04.E3` | T081, T082 |
| `SO-04.E4` | T049, T065, T085 |
| `SO-04.E5` | T007, T008, T081, T082, T083, T084 |

Own decisions are covered through the scenarios that cite them (the `D#` rows above list the tasks that realize them); `D14` is in `d_repo`, `D17`–`D22` in Slice E, `D24` in the forgot-PIN tasks.
