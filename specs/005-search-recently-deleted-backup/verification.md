# Verification: Search, Recently Deleted and Backup (WI-0006)

**Date**: 2026-12-14 · **Verifier**: solo (author re-reading evidence from disk; no independent `qa-verifier` or `final-auditor`, as chosen by the user in `U1`) · **Branch**: `005-search-recently-deleted-backup`, nothing committed.

## 1. Automated gates (with output)

| Gate | Command | Result |
|---|---|---|
| Format | `dart format --output=none --set-exit-if-changed lib test` | 641 files, 0 changed, exit 0 |
| Analyze | `flutter analyze` | No issues found, exit 0 |
| Tests | `flutter test --coverage` | **1,483 passed, 0 failed** (baseline before this work: 988) |
| Android | `flutter build apk --debug --flavor staging` | built `app-staging-debug.apk` |
| iOS | `flutter build ios --debug --simulator --no-codesign --flavor staging` | built `Runner.app` (build only; the app was not launched) |
| No new package, permission or native change | `git diff 094328f --stat -- pubspec.yaml pubspec.lock android ios macos web linux windows` | empty |

**Coverage** (line, from `coverage/lcov.info`): `shared/entry_catalog` 98.3%, `shared/list_query` 97.9%, `shared/recycle_bin` 92.1%, `shared/backup` 95.3%, `features/search` 97.9%, `features/settings` 97.4%; the new modules together 96.9% (1,892 of 1,952 lines). Files under 80%: `toString` methods and trivial value classes, and the two device gateways (`device_backup_sharing`, `device_backup_file_picker`) that only call the real plugins.

## 2. Acceptance criteria and evidence

Test files are under `test/`. "UI" = widget or flow test through the real app with fakes; "SQL" = real SQLite.

| Story | Criterion | Evidence |
|---|---|---|
| SO-01 | 1 groups and counts as you type | `shared/entry_catalog/domain/usecases/search_entries_test` (groups, counts, min 2 chars, 2,000 entries under 1 s), `features/search/presentation/pages/search_page_test` (UI, en/ar × light/dark), `features/search/search_flow_test` |
| | 2 highlight | `search_entries_test` (ranges), `shared/entry_catalog/presentation/widgets/search_widgets_test` (`HighlightedText`) |
| | 3 Arabic tashkeel and alef forms | `search_text_test`, `search_entries_test` (Arabic cases, highlight offsets), `search_page_test` |
| | 4 "No matches" / "Try a different word." | `search_page_test` (story wording), `ui_matrix_search_delete_backup_test` |
| SO-02 | 1 filter by tags, favorites, own field | `shared/list_query/presentation/filter_sort_widgets_test`, `features/{certificates,notes,goals}/domain/*list_query_test`, `test/app/list_filter_sort_flow_test`, `goals_filter_test` |
| | 2 sort fields and directions | `list_query_domain_test`, the three `*list_query_test`, `filter_sort_widgets_test` |
| | 3 chips and Clear all | `filter_sort_widgets_test`, `list_filter_sort_flow_test`, `goals_filter_test` |
| | 4 sort kept | `shared/list_query/data/list_sort_repository_impl_test`, `*_list_sort_test` (cubits), `list_filter_sort_flow_test` (kept after restart) |
| SO-03 | 1 suggestions, Enter creates | `suggest_tags` tests (`tag_usecases_test`), `shared/widgets/tag_editor_test`, `test/app/tag_suggestions_flow_test` (all three real forms) |
| | 2 tag tap shows all entries | `find_entries_by_tag_test`, `tag_results_cubit_test`, `test/app/tag_results_flow_test` |
| SO-04 | 1 star, Favorites on Home | `certificate_repository_test` (SQL), `certificate_detail_cubit_test`, `certificate_detail_page_test`, `watch_favorites_test`, `home_favorites_cubit_test`, `home_favorites_section_test` |
| HB-02 | 1 list with type and days left | `recycle_bin_impl_test` (SQL), `recently_deleted_cubit_test`, `recently_deleted_page_test` (en/ar), `test/app/recently_deleted_flow_test` |
| | 2 Restore with data and files | `recycle_bin_impl_test`, `delete_and_restore_test` (real goal repository) |
| | 3 Delete permanently erases entry and files | `recycle_bin_impl_test`, `recently_deleted_page_test` (confirmation) |
| | 4 30 days, at app start | `startup_cleanup_purge_test`, `recycle_bin_impl_test` (29 d 23 h vs 30 d) |
| HB-03 | 1 export, one encrypted file, share sheet | `backup_repository_impl_test` (round trip; no plaintext on disk), `export_backup_bloc_test`, `test/app/backup_flow_test` |
| | 2 restore, Replace or Merge, summary | `backup_restore_engine_test` (SQL, files), `restore_backup_bloc_test`, `backup_flow_test` |
| | 3 wrong password or damaged file | `backup_archive_test` (flip every byte, cut at every length, drop, swap, append), `backup_repository_impl_test`, `backup_flow_test` |
| | 4 failure partway writes nothing | `backup_restore_engine_test` (failure at the 2nd file move, at the last table, unlisted file, wrong value kind; rows and files unchanged), `delete_and_restore_test` |

All edge scenarios (`.E1`…) are covered by the tasks in `tasks.md` *Coverage Matrix*; every FR and SC has a task and the tests above.

## 3. Success criteria

| SC | Evidence |
|---|---|
| SC-001 find in under 15 s | not timed with a person; the flow takes two taps and typing (**pending device QA**) |
| SC-002 Arabic pairs return the same results | `search_text_test`, `search_entries_test` |
| SC-003 favorites, tags and sort survive | repository, cubit and restart tests above |
| SC-004 restore identical, purge leaves nothing | `recycle_bin_impl_test`, `delete_and_restore_test` |
| SC-005 2,000 entries under 1 s | `search_entries_test` (matching only; index reads not timed, review finding 1) |
| SC-006 export then restore identical | `backup_repository_impl_test` |
| SC-007 nothing partly written | `backup_restore_engine_test`, `backup_archive_test` |
| SC-008 layouts | UI matrix below |
| SC-009 offline | no network code or package added (`git diff` above); every flow test runs with no network layer |

## 4. UI matrix

`test/app/ui_matrix_search_delete_backup_test.dart`: 4 screens groups × light/dark × English/Arabic × text 1.0 and 2.0 at 320 × 568 = 32 cases, all pass (a clipped or overflowing layout fails them). Covers Search idle, results and no matches, tag results, Home Favorites and search row, the filter and sort sheet and chips on all three lists, Recently Deleted with the purge dialog and failure banner, Backup, Export (both password errors) and Restore (wrong password, mode step, Replace dialog, summary). The existing matrix still passes. Page tests also run `en`/`ar` × light/dark for Search, Recently Deleted and the shared sheet.

| Cell | State |
|---|---|
| Light / Dark × LTR / RTL, small width, large text | verified (above) |
| Offline | verified (no network use) |
| Empty, error with retry | verified (Search, tag results, Home, Recently Deleted, lists, Export, Restore) |
| Permission denied | not applicable (no new permission) |
| Real device rendering and fonts | not verified |

## 5. Pending device QA (not run here)

1. iOS: the app was only built, not launched; the backup file picker (iOS cannot filter `.mhbackup`, so any file is accepted) and "Save to Files" from the share sheet.
2. Android: the system document picker and share sheet; saving the file to Downloads or Drive.
3. iPad: the share sheet may need a position origin (review finding 3).
4. Backup speed and memory with real attachments (tens of MB) and the key-derivation time on a low-end Android phone (measured on a development Mac: about 1 s for 200,000 iterations, 10 MB/s encryption, `research.md` R-5).
5. The real 30-day purge on a device (the clock change on the device, then restart); here proven with an injected clock and real SQLite.
6. App lock while Search, Backup, Export or Restore are open (relock and unlock return to the same page): covered by the router's existing relock behaviour, not re-run per page.
7. `quickstart.md` checks 1–13 on a device, in particular 7 (30-day purge), 8 (share sheet) and 12 (app lock).
8. Device backup (OS-level) scope for the new transient files: static check only.

## 6. Open items and findings

- Review `code_review_r1.md`: PASS, no CRITICAL or HIGH; two MEDIUM (index re-reads, purge uses the device clock) and five LOW accepted.
- Deviations from the plan: `WI-0006` §6.1 `IM1`–`IM26`.
- Honest limits: Backup screens have no Claude design (`U3`); the independent agent review and audit were not run (solo mode, `U1`).
