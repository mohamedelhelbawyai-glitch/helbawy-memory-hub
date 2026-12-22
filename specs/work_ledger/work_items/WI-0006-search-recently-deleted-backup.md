# WI-0006 Search, Recently Deleted and Backup

## 1. Identity

| Field | Value |
|---|---|
| ID | `WI-0006` |
| Task name | Search, Recently Deleted and Backup |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | solo |
| Requested by | user |
| Created | 2026-12-14 |
| Last updated | 2026-12-14 |
| Related | spec folder: assigned in Phase 02; branch at start `004-goals` (HEAD `094328f`); previous item `WI-0005` |

## 2. Task Description

**Request (verbatim):**
> Task: Build Search Feature + Recently Deleted and backup part
> - you must follow claude design
> - you must work solo not as orchestrator
> - you will work following this workflow : @.claude/workflows/build_new_feature/
> - here is the design link : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed
> - here is the user-stories: SO-01 (Search across everything), SO-02 (Filter and sort a list), SO-03 (Tag entries), SO-04 (Mark favorites), HB-02 (Restore from Recently Deleted), HB-03 (Back up and restore)
> - note: that this "Recently Deleted and backup" part is not a feature as itself

The full acceptance criteria of the six stories are kept verbatim in §8 *Intake summary*.

**Restatement:** The owner gets one Search box on Home that finds entries across Certificates, Notes and Goals (grouped by type with counts, matches highlighted, Arabic-normalized). Every list gets one Filter and Sort sheet, tags that can be suggested and tapped to see all entries with that tag, and a star that fills a Favorites section on Home. Deleted entries wait 30 days in Settings > Recently Deleted where they can be restored or erased for good, and Settings > Backup exports one password-encrypted file with all entries and attachments and restores it (Replace all data or Merge) without ever leaving partial data. Done means all six stories' acceptance criteria pass with evidence, in light and dark and in English and Arabic.

**Out of scope:** Skills and Knowledge types (not built; Search is made so they plug in later, U2); backend, accounts, sync, cloud backup; automatic or scheduled backups; anything the six stories do not state.

## 3. Status

**Current status:** `Blocked` <!-- Initiated | In Progress | Blocked | Failed | Completed -->

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-14 | — → Initiated | Work item created (Phase 00; no unfinished item, WI-0001..WI-0005 Completed) | solo |
| 2026-12-14 | Initiated → In Progress | Phase 01 Intake started | solo |
| 2026-12-14 | In Progress → Blocked | Phase 02 spec written; waiting for the user's checkpoint (`Q-1`–`Q-3`, own decisions `D1`–`D24`) | solo |

| 2026-12-14 | Blocked → In Progress | Spec and plan approved (`U6`, `U7`); Phase 04 Tasks done | solo |

| 2026-12-14 | In Progress → Blocked | Phases 05 and 06 done; `verification.md` written; waiting for the user's approval of the verification (Phase 06 checkpoint) before Phase 07 | solo |

## 4. Progress

**Resume point:** Phase 06 user checkpoint: present `specs/005-search-recently-deleted-backup/verification.md` (1,483 tests green, builds pass, pending device QA list). On approval run Phase 07: catalog `done`, feature context, `summary.md` `Completed`, final report; commit only if the user asks.

| # | Phase / step | Owner (agent) | Status | Reviewer verdict | Started | Finished | Outcome / evidence |
|---|---|---|---|---|---|---|---|
| 00 | Ledger | solo | DONE | — | 2026-12-14 | 2026-12-14 | this file + `summary.md` row |
| 01 | Intake | solo | DONE | self-check (no auditor asked) | 2026-12-14 | 2026-12-14 | §8 Intake summary |
| 02 | Specify | solo | DONE (user approved) | self re-read: no CRITICAL/HIGH | 2026-12-14 | | `specs/005-search-recently-deleted-backup/spec.md`, `checklists/requirements.md` |
| 03 | Plan | solo | DONE (user approved `U7`) | self re-read, no CRITICAL/HIGH | 2026-12-14 | | `plan.md`, `research.md`, `data-model.md`, `contracts/*`, `quickstart.md`, `feature_context.md` |
| 04 | Tasks | solo | DONE | self gate: every FR, SC and scenario has a task (generator check), no cycle | 2026-12-14 | 2026-12-14 | `tasks.md` (144 tasks, Coverage Matrix inside) |
| 05 | Implement | solo | DONE | self code review PASS (`reviews/code_review_r1.md`) | 2026-12-14 | 2026-12-14 | 142 of 144 tasks `[X]` (T144 registry waits for approval); 1,483 tests green |
| 06 | Verify | solo | BLOCKED (user checkpoint) | self re-read, no independent auditor | 2026-12-14 | | `verification.md` |
| 07 | Handoff | solo | TODO (after approval) | | | | |

## 5. Context Registry

| # | Source (path / URL / tool) | Type | Used in phase / step | Why it was used | Read how |
|---|---|---|---|---|---|
| C1 | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` | rule | 00 | workflow | full |
| C2 | `specs/project_profile.md` | rule | 01 | project facts | full |
| C3 | `specs/work_ledger/summary.md`, `WI-0005-goals.md` | registry | 00, 01 | next id, intake format | full / sections |
| C4 | `specs/feature_catalog.json`, `specs/004-goals/feature_context.md` | registry | 01 | reuse scan | full |
| C5 | Claude design `https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk` (`canvas.json`, `SearchEn`, `FilterEn`, `TrashEn`, `DeleteDlgEn`, `UndoEn`, `FlowSearch`, `FlowDelete`, `HomeEn`, `SettingsEnDark`, `SettingsArDark`, `AppV1`) | design | 01 | design reference | full / grep |
| C6 | `pubspec.yaml`, `lib/` tree, `lib/handlers/database/app_schema.dart` | code | 01 | reuse scan | sections |

**Produced artifacts:**

| Path | Created / changed | Phase / step |
|---|---|---|
| `specs/work_ledger/work_items/WI-0006-search-recently-deleted-backup.md` | created | 00 |
| `specs/work_ledger/summary.md` | row + counters | 00 |
| `specs/005-search-recently-deleted-backup/spec.md`, `checklists/requirements.md` | created (branch `005-search-recently-deleted-backup` created from `004-goals`) | 02 |
| `specs/design_refs/search/project/*.dc.html` (11 files) | copied from the design | 02 |
| `specs/005-.../{plan,research,data-model,quickstart,feature_context}.md`, `contracts/{interfaces,ui-and-l10n,file-plan}.md` | created | 03 |
| `specs/feature_catalog.json` | FEAT-005 `in_progress` | 03 |
| `specs/005-.../tasks.md` | created (144 tasks, generated by a script kept in the scratchpad); Slices A–C marked [X] | 04, 05 |
| `lib/shared/local_data/domain/data_changes.dart`, `lib/shared/entry_catalog/**`, `lib/features/search/**`, `lib/features/home/presentation/widgets/home_search_row.dart`, migration 4 in `app_schema.dart`, 8 keys in both `.arb`, DI, router, `AppRoutes`, 3 repositories, tests under `test/` | created / changed | 05 Slice A |

## 6. Decisions Registry

### 6.1 Agent decisions
| # | When | Phase / step | Agent | Decision | Reason / alternatives rejected | Reversible? |
|---|---|---|---|---|---|---|
| A1 | 2026-12-14 | 00 | solo | One work item and one spec folder for all six stories | User note: Recently Deleted and Backup "is not a feature as itself" | yes |
| A2 | 2026-12-14 | 02 | solo | Spec folder `005-search-recently-deleted-backup`; branch created from `004-goals` (uncommitted `.claude` edits carried over, nothing committed) | Next free number; `004` precedent | yes |
| A3 | 2026-12-14 | 02 | solo | Spec review done as one short re-read from disk, not a full loop | Saved preference: one end review, runs are costly | yes |
| A5 | 2026-12-14 | 03 | solo | Four shared modules plus a `DataChanges` bus instead of cross-feature imports; PBKDF2 start 200,000 iterations tuned by measurement; chunked AES-GCM (1 MiB); picker accepts any file | Plan research R-1..R-9 | yes |
| IM1 | 2026-12-14 | 05 | solo | The change bus is injected into the three **repository** classes (optional `changes:` argument), not the datasources, because the broadcast streams lived in `*_repository_impl.dart` | Plan R-1 named the datasources by mistake; the optional argument keeps all existing repository tests unchanged | yes |
| IM2 | 2026-12-14 | 05 | solo | `EntryCatalog` exposes `index()` plus `changes` (like the sibling repositories) and `WatchEntryIndex` builds the stream | Matches existing patterns; contract `watchIndex` changes shape only | yes |
| IM3 | 2026-12-14 | 05 | solo | Domain uses its own `MatchRange` instead of Flutter `TextRange`; `IndexedEntry` caches normalized text lazily | Domain must not import Flutter | yes |
| IM4 | 2026-12-14 | 05 | solo | Slice A adds only the 8 Search keys; filter, sort and tag keys come in the slices that use them. `listSearchHint`, `listNoMatchesTitle`, `listFavoritesOnly`, `listClearAll`, `listSortBy` already exist and are reused | Avoids unused keys; fewer new strings | yes |
| IM5 | 2026-12-14 | 05 | solo | `SearchCubit.load()` does not await the old subscription's `cancel()` | Awaiting it hangs under widget-test fake async (found by a failing test) | yes |
| IM6 | 2026-12-14 | 05 | solo | `notes_list_page_test` "shows placeholders while reading" now scrolls to the Notes row first | The new Home Search row pushes it below the test screen | yes |
| IM7 | 2026-12-14 | 05 | solo | Delete dialogs, Undo snackbar title and confirm already said "Move to Recently Deleted"; only `deleteBody` (en, ar) changed, so tasks for per-feature wording keys became one key change; existing tests reference the key and pass | Found by reading `app_en.arb`; less churn | yes |
| IM8 | 2026-12-14 | 05 | solo | `forgotBody` (D24) moved from Slice B to Slice E and reverted for now | An existing test forbids the backup sentence and it would be untrue before Backup exists | yes |
| IM9 | 2026-12-14 | 05 | solo | `DaysLeft` is `DeletedEntry.daysLeftAt(now)` on the entity, not a use case; `RecycleBin` has `list()` + `changes` (like sibling repositories); no `PurgeExpiredEntries` use case: `StartupCleanup` calls `DeletedEntryStore.purgeOlderThan` directly | Simpler, same behaviour, tested | yes |
| IM10 | 2026-12-14 | 05 | solo | Purge failure at start (an `Exception`) is swallowed and retried next start so reading is never blocked; `Error`s still propagate | Safety of owner's access to data (D9) | yes |
| IM11 | 2026-12-14 | 05 | solo | Delete permanently removes the file right away (`StartupCleanup.removeListedFiles`) as well as listing it for the next start | HB-02.3 "entry and its files are erased" | yes |
| IM12 | 2026-12-14 | 05 | solo | The tag source is an app-wide lazy `AllTagsCubit` (provided in `MyHubApp`) and `AllTags` derives the tags from the entry index; no `EntryCatalog.tags()` | One provider covers all five form routes; no interface change; a failed read only means no suggestions | yes |
| IM13 | 2026-12-14 | 05 | solo | `TagEditor` resolves existing spelling itself (`ResolveTag`) so the three form blocs are untouched; the forms use a new `SuggestingTagEditor` wrapper | Less churn, same behaviour in all forms | yes |
| IM14 | 2026-12-14 | 05 | solo | Every real tag in rows, details, search and tag results is an `OpenTagPill` (shared widget that pushes `AppRoutes.tag`); the "+N" pills stay plain | One place for tag taps | yes |
| IM15 | 2026-12-14 | 05 | solo | Certificates get the star on the detail screen only (matches `SO-04.1`); no star on certificate list rows | Story asks for detail; rows would be extra UI without design | yes |
| IM16 | 2026-12-14 | 05 | solo | Home Favorites sits right under the Search row (design order); two existing tests now scroll to the Notes / Certificates row first | Layout got longer | yes |
| IM17 | 2026-12-14 | 05 | solo | Shared `ListFilters` (favorites, tags, own set, sort) is the one filter value of all three queries; `GoalListQuery`, `CertificateListQuery`, `NoteListQuery` compose it. Goals cubit methods `applyQuery/removeTag/removeFavoritesOnly/resetSort` became `applyFilters`; 3 Goals test files ported (helper `goalQuery`) | One sheet and one chip row for three lists | yes |
| IM18 | 2026-12-14 | 05 | solo | Direction defaults: Title and the type's own date start ascending, Created and Updated start descending; switching field keeps the direction | Natural defaults (A to Z, soonest first, newest first) | yes |
| IM19 | 2026-12-14 | 05 | solo | The sort is kept on the device and also restored after "Clear all" is forgotten (Clear removes the saved value); Goals 'opening from Home resets everything' became 'resets search and filters, keeps the sort' per D14 | Spec D14 | yes |
| IM20 | 2026-12-14 | 05 | solo | Removed the unused strings `listSortUpdated` and `listSortTitle`; Goals detail strings unchanged | Dead copy | yes |
| IM21 | 2026-12-14 | 05 | solo | The restore engine does not run `StartupCleanup.run()`; `BackupRepositoryImpl.open` runs it before staging | The cleanup clears `staging/` on its first run and would have wiped a freshly staged backup (found by a failing test) | yes |
| IM22 | 2026-12-14 | 05 | solo | Key-derivation limits in the header: iterations at most 5,000,000, chunk size at most 64 MiB, else "not a backup" | A flipped header byte made the KDF run for minutes (test timeout) | yes |
| IM23 | 2026-12-14 | 05 | solo | Default chunk size 256 KiB (plan: 1 MiB); writer and reader yield between chunks | Dart encryption is slow; keeps the UI drawing | yes |
| IM24 | 2026-12-14 | 05 | solo | A certificate file the database lists but the device lost is left out of the backup (row dropped), not a failure | Certificates already tolerate a missing file | yes |
| IM25 | 2026-12-14 | 05 | solo | `AppTextInput` gets an additive `isObscured`; Retry events on both backup blocs only act in their Failed state (found by a failing test: Retry reset a running restore) | Passwords must be hidden; flow integrity | yes |
| IM26 | 2026-12-14 | 05 | solo | The picked backup copy is not deleted after opening (a wrong password needs it for the retry); transient storage is cleared at the next export and every start; `forgotBody` (D24) changed in Slice E; iPad share needs a position origin (not set; phones only) | Spec HB-03.E3, D24 | yes |
| A4 | 2026-12-14 | 02 | solo | Own decisions `D1`–`D24` and Q-1..Q-3 defaults, listed in the spec | HB-03 has no design (`U3`); stories leave fields and rules open | yes |

### 6.2 User decisions
| # | When | Phase / step | Question / checkpoint | User's decision | Effect |
|---|---|---|---|---|---|
| U1 | 2026-12-14 | 00 | Execution mode | "work solo not as orchestrator" | no sub-agents; each reviewer step is a separate re-read from disk |
| U2 | 2026-12-14 | 01 | Search scope: only 3 of the "five types" exist | "Existing 3 types (Recommended)" | Search covers Certificates, Notes, Goals; built so more types plug in |
| U3 | 2026-12-14 | 01 | HB-03 has no Backup screen in the design | "Build from siblings (Recommended)" | Backup pages use existing Settings rows, dialogs and fields; each is marked an own design decision in the spec for approval |
| U4 | 2026-12-14 | 01 | Scope of SO-02..SO-04 | "Yes, all 3 types (Recommended)" | Shared filter/sort sheet, tag suggestions, tag tap and Favorites on Home for Certificates, Notes and Goals |
| U5 | 2026-12-14 | 01 | I2, I3, I6, I8, I9 | "None, defaults OK (Recommended)" | I2 = the acceptance criteria; I3 = no backend; I6, I8, I9 = none; no new packages |
| U7 | 2026-12-14 | 03 | Plan checkpoint | "approved, go ahead with tasks" | Plan, R5-1…R5-11 and the new Arabic strings approved; Phase 04 started |
| U6 | 2026-12-14 | 02 | Spec checkpoint | "approved, go ahead with the plan" | Spec, D1–D24 and defaults Q-1 (story wording), Q-2 (skip duplicates), Q-3 (deleted entries not backed up) approved |

## 7. Open Questions & Blockers

| # | Item | Type | Raised | Waiting on | Resolved |
|---|---|---|---|---|---|
| Q1 | Four intake questions (search scope, Backup design, scope of SO-02..04, optional inputs) | question | 2026-12-14 | user | 2026-12-14, `U2`-`U5` |
| Q3 | (resolved) Spec checkpoint: `Q-1` search wording, `Q-2` Merge duplicates, `Q-3` deleted entries in backup, plus `D1`–`D24` | question | 2026-12-14 | user | |
| Q2 | Design link anchor `#page-d6d518ab63ed` matches no page id in `canvas.json` (pages: `page-1`, `assets`, `v1`) | note | 2026-12-14 | — | Boards named in §5 C5 are used; no action needed unless the user meant a newer version |

## 8. Workflow Notes

### Intake summary (Phase 01)

**Inputs:** I0 profile present but stale (dated 2026-12-03, says "no features"; four features exist; `feature_context.md` files used instead). I1 = six stories below (verbatim). I2 = their acceptance criteria. I3 = no. I4 = n/a. I5 = this repo. I6, I8, I9 = none. I7 = Claude design link (boards in §5 C5).

**Stories (verbatim, acceptance criteria numbered as given):**
- **SO-01 Search across everything** (Should, Release 2): As the owner, I want one search box over all my data, so that I can find anything without remembering where I saved it. (1) On Home, typing at least 2 characters shows results from all five types as I type, grouped by type with a count per group. (2) Matching words are highlighted in the title or preview. (3) Arabic matching ignores diacritics (tashkeel); alef forms (ا أ إ آ) are one letter. (4) Nothing matches: "No matches" and "Try a different word."
- **SO-02 Filter and sort a list** (Should, Release 2): As the owner, I want to filter and sort each list, so that I can narrow down what I see. (1) On any type's list, Filter offers tags, favorites and that type's own fields (status, area, level, priority). (2) Sort by title, created date, updated date or the type's date field, ascending or descending. (3) Active filters show as a row of chips with "Clear all". (4) The sort order is kept when I come back to that list.
- **SO-03 Tag entries** (Should, Release 2): As the owner, I want to add tags to any entry, so that I can group related things across types. (1) In any entry form, typing in Tags suggests existing tags; Enter creates a new tag. (2) Tapping a tag shows all entries with that tag across all types.
- **SO-04 Mark favorites** (Could, Release 3): As the owner, I want to star important entries, so that I reach them fast. (1) Tapping the star on an entry's detail screen marks it favorite; it appears in the Favorites section on Home.
- **HB-02 Restore from Recently Deleted** (Should, Release 2): As the owner, I want deleted entries kept for a while, so that I can recover a mistake. (1) Settings > Recently Deleted lists deleted entries with their type and the days left. (2) Restore returns the entry to its list with all its data and files. (3) "Delete permanently" and confirm erases the entry and its files, unrecoverable. (4) An entry deleted 30 days is erased when the app next opens.
- **HB-03 Back up and restore** (Should, Release 3): As the owner, I want to export a backup and restore it, so that I don't lose everything if I change or lose my phone. (1) Settings > Backup > Export with a backup password creates one encrypted file with all entries and attachments, saved or shared through the OS share sheet. (2) Restore: pick the file, enter its password, choose Replace all data or Merge, see a summary of what was restored. (3) Wrong password or damaged file: a clear error, current data unchanged. (4) A restore that fails partway writes no partial data.

**Classification:** shared module, cross-cutting (touches Certificates, Notes, Goals, Home, Settings, database, file store, app start). Business logic plus UI; no network.

**Touchpoints:** routes (search, tag results, Recently Deleted, Backup pages); Settings rows (Recently Deleted, Backup); Home (Search entry, Favorites section); the three list pages (shared filter/sort sheet, chips); the three forms (tag suggestions) and details (tag tap, star); persistence (sort order kept per list; certificates have no favorite column; 30-day purge on app open; backup of database and private files); permissions: none expected (share sheet and file picker packages are installed, no new platform permission); no new package (`cryptography`, `file_picker`, `share_plus` exist).

**Reuse scan (what exists):**
- Soft delete `deleted_at` on `certificates`, `notes`, `goals`; per-type delete use cases and 5-second Undo cubits (`CertificateDeletionCubit`, `NoteDeletionCubit`, `GoalDeletionCubit`) wired in `MyHubApp` / `AppUndoListener`; `file_cleanup` table and `file_store_handler.dart` for attachment files. No Recently Deleted screen, restore or purge exists.
- Tags: tables `certificate_tags`, `note_tags`, `goal_tags`; shared `tag_editor.dart`, `tag_pill.dart`. No suggestions, no tag-results screen.
- Favorites: `is_favorite` on `notes` and `goals` only (`set_note_favorite`, `set_goal_favorite`, `goal_favorite_button.dart`). `certificates` has none (needs migration 4, R5). No Favorites section on Home.
- Search / filter / sort: Goals only (`goals_search_field.dart`, `goals_filter_sheet.dart`, `goals_filter_chips.dart`, `goal_list_query.dart`, `goal_sort_label.dart`); Notes and Certificates lists have no search, filter or sort (checked 2026-12-14 with grep over `lib/features/notes` and `lib/features/certificates`; correction of an earlier wrong line). Sort order is not persisted anywhere. Only Goals has these, so `U4` means two new lists plus a shared sheet.
- Shared widgets: `option_row.dart`, `confirm_dialog.dart` (`showConfirm`), `swipe_to_delete.dart`, `AppEmptyState`, `TitledComponent`, `AppBadge`. Settings: `settings_page.dart`, `settings_card.dart`, `choice_setting.dart`.
- Storage: shared SQLite `my_hub.db`, migrations list in `lib/handlers/database/app_schema.dart` (3 now; this work adds 4); `preferences_handler.dart`; `secure_storage_handler.dart`. Erase-all: `EraseAppData`.
- Packages already in `pubspec.yaml` and enough for Backup: `cryptography`, `file_picker`, `share_plus`, `path_provider`.

**Design (Claude design, boards in §5 C5):** found: Search (idle, results, no results; light, dark, Arabic), Filter and sort sheet, Recently Deleted (list, restored toast, purge confirm, empty), delete dialog "Move to Recently Deleted?" with 30-day wording, Undo snackbar, Settings rows "Recently Deleted", Home, tag chips. **Not found: any Backup screen** (grep of `AppV1.dc.html` for "backup" returns nothing) → built from sibling components per `U3`. Design-wording note: the design's delete dialog already says items are restorable for 30 days; Goals spec D19 had kept that wording out of scope, so the delete dialogs of all three types need their wording checked in the spec.

**Overlaps / risks to carry into the spec:**
1. "Five types" vs three (`U2`). 2. Certificates favorite needs migration 4 and a shared-module change (R5, approval at plan checkpoint). 3. Backup must include attachment files and the database; Replace vs Merge needs a rule for id clashes (own design decision for the spec). 4. Restore atomicity (HB-03.4) and wrong-password behavior need a design that never writes partially. 5. Does Merge keep entries deleted in the backup and in the app? (spec question). 6. Home "Favorites" and "Search" entry look: design `HomeEn` is the source; check in Phase 02. 7. Existing Goals/Notes search and filter must keep their approved behavior (`U4`).

**Phase 01 gate (solo self-check, re-read from disk):** all required inputs present; stories match the user's words (nothing added); reuse scan recorded; no contradiction left open except Q2 (informational). → DONE.

### Coverage matrix (Phase 04)
In `specs/005-search-recently-deleted-backup/tasks.md` *Coverage Matrix*: all 18 FR, 9 SC and every `SO-xx`/`HB-xx` scenario map to at least one task.

### Verification summary (Phase 06)
In `specs/005-search-recently-deleted-backup/verification.md`: format 0 changed / 641, analyze 0 issues, 1,483 passed / 0 failed, coverage of the new modules 96.9%, Android and iOS debug builds pass, no package, permission or native change, UI matrix 32 cases pass. Pending device QA: 8 items listed there.

### Proposed registry entries
None yet.
