# Contracts: file plan (for Phase 05, file by file)

Every new or changed file, with the existing file whose pattern it copies and the slice it belongs to. Signatures: [`interfaces.md`](interfaces.md); UI and strings: [`ui-and-l10n.md`](ui-and-l10n.md); rules and SQL: [`../data-model.md`](../data-model.md). Paths are from the repo root. Actions: **new**, **change**.

Four implementation slices of about 20–25 tasks each (`U1`), grouped by layer and story so each one ends green (`flutter analyze` and `flutter test` pass) and depends only on earlier slices. One `code-reviewer` pass covers the whole diff after slice 4 (`U1`).

| Slice | Content | Stories | Depends on |
|---|---|---|---|
| S1 | Shared contracts, migration 4, Skills domain and data, Certificates lookup adapter | storage for all; rules for SK-01/02/03/04/FS | — |
| S2 | DI, routes, all strings, list + groups + level indicator + favorite, detail (incl. linked section), Home row and reorder | SK-02, SK-FAV, HOME-SK, SK-03.E6–E9 | S1 |
| S3 | Form (new + edit), duplicate warning, certificate picker, links editor | SK-01, SK-04, SK-03.1, SK-03.E1–E5, E10–E12 | S2 |
| S4 | Delete + Undo (app layer), filter and sort, UI matrix, flows, docs | SK-05, SK-FS, edge cases | S3 |

## S1 — storage, domain, data, shared contracts

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S1.1 | `lib/shared/certificate_lookup/domain/entities/certificate_reference.dart` | new | value class; `lib/shared/goal_overview/domain/entities/goal_summary.dart` |
| S1.2 | `lib/shared/certificate_lookup/domain/repositories/certificate_lookup.dart` | new | `lib/shared/certificate_count/domain/certificate_count.dart` |
| S1.3 | `lib/shared/skill_count/domain/skill_count.dart` | new | `lib/shared/note_count/domain/note_count.dart` |
| S1.4 | `lib/features/certificates/data/repositories/certificate_lookup_impl.dart` | new (additive to Certificates) | `certificate_count_impl.dart` |
| S1.5 | `lib/handlers/database/app_schema.dart` | change | append `_createSkills` (data-model §3); `appMigrations = [..., _createGoals, _createSkills]` |
| S1.6 | `lib/features/skills/domain/entities/skill_level.dart`, `skill_text.dart`, `name_order.dart` | new | `goal_progress.dart` (static rules) |
| S1.7 | `lib/features/skills/domain/entities/skill.dart`, `skill_detail.dart` | new | `goals/domain/entities/goal.dart`; `certificates/domain/entities/certificate_detail.dart` |
| S1.8 | `lib/features/skills/domain/entities/skill_draft.dart` | new | `goals/domain/entities/goal_draft.dart` |
| S1.9 | `lib/features/skills/domain/entities/skill_duplicate.dart` | new | sealed result; `shared/goal_overview/domain/entities/goal_due.dart` |
| S1.10 | `lib/features/skills/domain/entities/skill_list_query.dart`, `skill_groups.dart` | new | `goals/domain/entities/goal_list_query.dart` |
| S1.11 | `lib/features/skills/domain/repositories/skill_repository.dart` | new | `goals/domain/repositories/goal_repository.dart` |
| S1.12 | `lib/features/skills/domain/usecases/{load_skills,watch_skills,get_skill,validate_skill,find_duplicate_skill,save_new_skill,update_skill,set_skill_favorite,delete_skill,restore_skill,load_linkable_certificates}.dart` | new | `goals/domain/usecases/*.dart` |
| S1.13 | `lib/features/skills/data/models/skill_row_model.dart` | new | `goals/data/models/goal_row_model.dart` |
| S1.14 | `lib/features/skills/data/datasources/skill_local_datasource.dart` | new | `goals/data/datasources/goal_local_datasource.dart` (all methods, incl. those used in S3/S4) |
| S1.15 | `lib/features/skills/data/repositories/skill_repository_impl.dart` | new | `goal_repository_impl.dart`; merged `changes` |
| S1.16 | `lib/features/skills/data/repositories/skill_count_impl.dart` | new | `goal_count_impl.dart` |
| S1.17 | `test/features/skills/domain/{skill_text,name_order,skill_draft,skill_duplicate,skill_list_query,validate_skill}_test.dart` | new | `test/features/goals/domain/*_test.dart` |
| S1.18 | `test/handlers/database/app_database_test.dart` | change | version 4; tables `skills`, `skills_listing`, `skill_tags`, `skill_certificates`, index `skill_certificates_by_certificate`; v3 → v4 keeps certificates, notes, goals; CHECKs (level, years range, favorite), cascade, link primary key |
| S1.19 | `test/features/skills/data/skill_repository_test.dart` | new | `test/features/goals/data/goal_repository_test.dart`; real `CertificateRepositoryImpl` + `CertificateLookupImpl` on the same temp DB for link hiding |
| S1.20 | `test/features/certificates/data/certificate_lookup_test.dart` | new | `test/features/certificates/...` count tests |
| S1.21 | `test/support/skill_fakes.dart` (`aSkill()`, `aSkillDetail()`, `FakeSkillRepository`, `FakeSkillCount`, `FakeCertificateLookup`) | new | `test/support/goal_fakes.dart` |

## S2 — wiring, list, detail, favorite, Home

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S2.1 | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | change | all 40 keys of ui §5.2 (some used in S3/S4); `flutter gen-l10n` |
| S2.2 | `lib/features/skills/presentation/bloc/skills_list_cubit.dart`, `skills_list_state.dart` | new | `goals_list_cubit.dart` / `_state.dart` (query methods wired in S4; `toggleFavorite` here) |
| S2.3 | `lib/features/skills/presentation/bloc/skill_detail_cubit.dart`, `skill_detail_state.dart` | new | `goal_detail_cubit.dart` (favorite only) |
| S2.4 | `lib/features/skills/presentation/widgets/name_order_of.dart`, `skill_level_label.dart`, `skill_level_indicator.dart`, `skill_favorite_button.dart` | new | `goal_status_label.dart`, `goal_progress_bar.dart`, `goal_favorite_button.dart` |
| S2.5 | `lib/features/skills/presentation/widgets/skill_row.dart`, `skill_group_section.dart`, `skill_group_list.dart` | new | `goal_summary_row.dart` |
| S2.6 | `lib/features/skills/presentation/widgets/skills_skeleton.dart`, `add_skill_button.dart`, `skills_list_view.dart` | new | `goals_skeleton.dart`, `add_goal_button.dart`, `goals_list_view.dart` |
| S2.7 | `lib/features/skills/presentation/pages/skills_list_page.dart` | new | `goals_list_page.dart` |
| S2.8 | `lib/features/skills/presentation/widgets/skill_facts_card.dart`, `skill_level_section.dart`, `linked_certificate_tile.dart`, `skill_linked_certificates_section.dart` | new | `goal_facts_card.dart` |
| S2.9 | `lib/features/skills/presentation/widgets/skill_detail_actions.dart` (star in S2; Edit in S3; Delete in S4), `skill_detail_view.dart` | new | `goal_detail_actions.dart`, `goal_detail_view.dart` |
| S2.10 | `lib/features/skills/presentation/pages/skill_detail_page.dart` | new | `goal_detail_page.dart` |
| S2.11 | `lib/features/home/presentation/bloc/home_skills_cubit.dart`, `home_skills_state.dart`; `widgets/home_skills_row.dart` | new | `home_goals_cubit.dart`, `home_goals_row.dart` |
| S2.12 | `lib/features/home/presentation/widgets/home_areas_section.dart` | change | four cubits, four placeholders, empty only when all four empty, order Certificates, Notes, Skills, Goals (`U13`) |
| S2.13 | `lib/app/di/service_locator.dart` | change | `skills`, `skillCount`, `certificateLookup` params; `CertificateLookup` registration; `_registerSkillData`, `_registerSkillUseCases`, `_registerSkillStateHolders` (S2 holders; S3/S4 add theirs) |
| S2.14 | `lib/navigation/app_routes.dart`, `lib/navigation/app_router.dart` | change | `skills`, `skillNew`, `skill`, `skillEdit`; `/skills` and `/skills/:id` routes; Home `routes: [certificates, notes, skills, goals]`; `HomeSkillsCubit` provider |
| S2.15 | `lib/features/skills/skills.md` | new | `lib/features/goals/goals.md` |
| S2.16 | `test/support/certificate_fakes.dart` (`FakeLocalData` + skills), `test/support/app_harness.dart` (+ skills) | change | as Goals did |
| S2.17 | `test/features/skills/presentation/skills_list_cubit_test.dart`, `skill_detail_cubit_test.dart` | new | `goals_list_cubit_test.dart`, `goal_detail_cubit_test.dart` |
| S2.18 | `test/features/skills/presentation/skills_list_page_test.dart`, `skill_detail_page_test.dart`, `skill_level_indicator_test.dart` | new | `goals_list_page_test.dart`, `goal_detail_page_test.dart`. `AddSkillButton` is checked for presence only; its tap is tested in S3.14, after `/skills/new` exists (S3.11) |
| S2.19 | `test/features/home/home_skills_cubit_test.dart`; `test/features/home/home_page_test.dart` | new / change | four rows in the new order (the Goals row is now below Skills: replaces the "Notes above Goals" assertion), empty only when all four are 0, one error |

## S3 — form, duplicate warning, links

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S3.1 | `lib/shared/widgets/app_date_input.dart` | change, additive | optional `DateTime? latest`; initial date clamped (ui §4) |
| S3.2 | `lib/features/skills/presentation/bloc/skill_form_bloc.dart`, `skill_form_event.dart`, `skill_form_state.dart` | new | `goal_form_bloc.dart` / `_event.dart` / `_state.dart` |
| S3.3 | `lib/features/skills/presentation/bloc/linkable_certificates_cubit.dart`, `linkable_certificates_state.dart` | new | `home_goals_cubit.dart` (states), one-shot read |
| S3.4 | `lib/features/skills/presentation/widgets/skill_level_picker.dart`, `skill_years_stepper.dart` | new | `goal_status_chips.dart` |
| S3.5 | `lib/features/skills/presentation/widgets/certificate_picker_sheet.dart` | new | `goals_filter_sheet.dart` (bottom sheet) |
| S3.6 | `lib/features/skills/presentation/widgets/skill_linked_certificates_editor.dart` | new | — (ui §2) |
| S3.7 | `lib/features/skills/presentation/widgets/skill_duplicate_dialog.dart` | new | `lib/shared/widgets/confirm_dialog.dart` layout |
| S3.8 | `lib/features/skills/presentation/widgets/skill_form_view.dart` | new | `goal_form_view.dart` |
| S3.9 | `lib/features/skills/presentation/pages/skill_form_page.dart` | new | `goal_form_page.dart` |
| S3.10 | `lib/features/skills/presentation/widgets/skill_detail_actions.dart`, `pages/skill_detail_page.dart` | change | Edit button |
| S3.11 | `lib/app/di/service_locator.dart`; `lib/navigation/app_router.dart` | change | `SkillFormBloc`, `LinkableCertificatesCubit`; `/skills/new`, `/skills/:id/edit` |
| S3.12 | `test/shared/widgets/promoted_widgets_test.dart` | change | `AppDateInput(latest:)`: last date, clamped initial date, existing callers unchanged |
| S3.13 | `test/features/skills/presentation/skill_form_bloc_test.dart`, `skill_form_bloc_edit_test.dart`, `linkable_certificates_cubit_test.dart` | new | `goal_form_bloc_test.dart`, `goal_form_bloc_edit_test.dart` |
| S3.14 | `test/features/skills/presentation/skill_form_page_test.dart`, `skill_edit_page_test.dart`, `certificate_picker_sheet_test.dart` | new | `goal_form_page_test.dart`, `goal_edit_page_test.dart`; also tapping `AddSkillButton` on the list opens `/skills/new` (moved from S2) |
| S3.15 | `test/app/skills_flow_test.dart` | new | `test/app/goals_flow_test.dart`: add → list group → detail; duplicate both ways; link two certificates → detail → open certificate → Back; delete a linked certificate → link hidden → certificate Undo → link back |

## S4 — delete and Undo, filter and sort, matrix, docs

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S4.1 | `lib/features/skills/presentation/bloc/skill_deletion_cubit.dart`, `skill_deletion_state.dart` | new | `goal_deletion_cubit.dart` / `_state.dart` |
| S4.2 | `lib/features/skills/presentation/widgets/skill_delete_dialog.dart`; `skill_detail_actions.dart`, `pages/skill_detail_page.dart` (Delete) | new / change | `goal_delete_dialog.dart` |
| S4.3 | `lib/app/app.dart`, `lib/app/app_undo_listener.dart`, `lib/app/widgets/app_gate.dart` | change | interfaces §6 |
| S4.4 | `lib/app/di/service_locator.dart` | change | `SkillDeletionCubit` |
| S4.5 | `lib/features/skills/presentation/widgets/skills_filter_button.dart`, `skills_filter_sheet.dart`, `skills_filter_chips.dart`; `skills_list_view.dart`, `bloc/skills_list_cubit.dart` (query methods) | new / change | `goals_filter_button.dart`, `goals_filter_sheet.dart`, `goals_filter_chips.dart` |
| S4.6 | `lib/features/skills/skills.md`, `lib/features/home/home.md` (Skills row, order), `lib/features/certificates/certificates.md` (lookup adapter, links stored by Skills), `lib/features/goals/goals.md` (Home row now below Skills), `README.md` (feature list, if it lists features) | change | docs |
| S4.7 | `test/features/skills/presentation/skill_deletion_cubit_test.dart`, `skill_delete_ui_test.dart`, `skills_filter_test.dart` (cubit + sheet + chips) | new | `goal_deletion_cubit_test.dart`, `goal_delete_ui_test.dart`, `goals_filter_test.dart` |
| S4.8 | `test/app/skills_delete_flow_test.dart` | new | `test/app/goals_delete_flow_test.dart`: delete with links → certificates unchanged → Undo restores skill and links and opens detail; replaced by a goal/note/certificate delete; across lock; Reset during Undo |
| S4.9 | `test/app/ui_matrix_test.dart` | change | Skills sweep: list (groups, chips), detail (links), form (new/edit, 8 tags, links), filter sheet, picker sheet, duplicate dialog, Home with four rows |

Cross-cutting rule for every slice: no file under `lib/features/skills/` imports `lib/features/certificates/` (or any other feature); Certificates is reached only through `lib/shared/certificate_lookup/`. Grep check in the code-review pass.
