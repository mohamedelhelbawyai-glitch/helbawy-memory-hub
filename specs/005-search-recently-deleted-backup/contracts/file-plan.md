# Contracts: File plan (build order)

Build order inside each slice: tokens/keys/routes → domain → data → state → widgets → pages → wiring → tests. Tests mirror source paths under `test/`. "M" = modify, "N" = new.

## Slice A: foundation and Search (SO-01)
- M `handlers/database/app_schema.dart` (migration 4); M `test/handlers/database/app_database_test.dart` (v4, keeps v3 data).
- N `shared/local_data/domain/data_changes.dart`; M `features/{certificates,notes,goals}/data/datasources/*_local_datasource.dart` (use the bus); M `app/di/service_locator.dart`.
- N `shared/entry_catalog/domain/{entities/{entry_type,entry_ref,indexed_entry,search_hit,entry_group}.dart, repositories/entry_catalog.dart, usecases/{search_text,search_entries,find_entries_by_tag,watch_entry_index,watch_favorites,suggest_tags,resolve_tag}.dart}`.
- N `shared/entry_catalog/data/repositories/entry_catalog_impl.dart`.
- N `shared/entry_catalog/presentation/widgets/{entry_row,grouped_entry_list,highlighted_text,entry_search_field}.dart`.
- N `features/search/{search.md, presentation/{bloc/{search_cubit,search_state}.dart, pages/search_page.dart, widgets/{search_hint,search_no_matches,search_results_view}.dart}}`.
- M `navigation/{app_routes,app_router}.dart`; N `features/home/presentation/widgets/home_search_row.dart`; M `home_page.dart`.
- Tests: `test/shared/entry_catalog/**`, `test/features/search/**`, Home test.

## Slice B: Recently Deleted (HB-02)
- N `shared/recycle_bin/domain/{entities/deleted_entry.dart, repositories/recycle_bin.dart, usecases/{watch_deleted_entries,restore_deleted_entry,delete_entry_permanently,purge_expired_entries,days_left}.dart}`; N `shared/recycle_bin/data/repositories/recycle_bin_impl.dart`.
- M `shared/local_data/data/repositories/startup_cleanup.dart` (purge, `Clock`).
- N settings pages/widgets for Recently Deleted (see `ui-and-l10n.md` §2); M `settings_page.dart`; M router.
- M delete dialogs and snackbar keys of the three features; M `forgotBody` (en/ar).
- Tests: `test/shared/recycle_bin/**`, `startup_cleanup_test.dart`, settings tests, updated delete-dialog tests.

## Slice C: tags and favorites (SO-03, SO-04)
- M `shared/widgets/{tag_editor,tag_pill}.dart`; N use of `SuggestTags`/`ResolveTag` in the three form blocs (M `certificate_form_bloc`, `note_form_bloc`, `goal_form_bloc`) and pages.
- N `features/search/presentation/{bloc/tag_results_cubit.dart, pages/tag_results_page.dart}`.
- M three detail pages and list rows (tags tappable).
- Certificates favorite: M entity, row model, datasource, repository, N `domain/usecases/set_certificate_favorite.dart`, M `certificate_detail_cubit.dart`, detail page star, list row star.
- N `features/home/presentation/{bloc/home_favorites_cubit.dart, widgets/home_favorites_section.dart}`; M `home_page.dart`.
- Tests for each.

## Slice D: filter and sort (SO-02)
- N `shared/list_query/{domain/{entities/{list_sort,list_id}.dart, repositories/list_sort_repository.dart, usecases/{load_list_sort,save_list_sort}.dart}, data/repositories/list_sort_repository_impl.dart, presentation/widgets/{list_search_field,filter_sort_button,filter_sort_sheet,active_filter_chips,sort_field_label}.dart}`.
- M Goals: `goal_list_query.dart` (ListSort, areas), `goals_list_cubit.dart`, list page widgets switch to shared ones; delete `goals_search_field/filter_button/filter_sheet/filter_chips/goal_sort_label` after moving (tests move with them).
- N `features/certificates/domain/entities/certificate_list_query.dart`, `features/notes/domain/entities/note_list_query.dart`; M the two list cubits and pages.
- Tests: query unit tests per type, sheet and chips widget tests, saved-sort round trip.

## Slice E: Backup (HB-03)
- N `shared/backup/domain/{entities/{backup_session,backup_summary,restore_mode,backup_password_problem}.dart, repositories/{backup_repository,backup_sharing,backup_file_picker}.dart, usecases/*.dart}`.
- N `shared/backup/data/{codec/{backup_cipher,backup_container}.dart, repositories/{backup_repository_impl,backup_snapshot_reader,backup_restore_engine,device_backup_sharing,device_backup_file_picker}.dart}`; M `handlers/file_store_handler.dart` (R5-11).
- N settings pages, widgets and Blocs (`export_backup_bloc`, `restore_backup_bloc`); M Settings rows; M router.
- Tests: codec (round trip, tamper at every chunk, truncation, header errors), restore engine (Replace, Merge, injected failure at every step), Blocs, widgets.

## Cross-cutting
- M `l10n/app_en.arb`, `app_ar.arb`; run `flutter gen-l10n`.
- M `test/support/{fake_local_data,app_harness}` and fakes for the new interfaces; M `test/ui_matrix_test.dart`.
- N docs: `features/search/search.md`; update `settings.md`, `home.md`, `goals.md`, `notes.md`, `certificates.md`, `README.md` structure table.
