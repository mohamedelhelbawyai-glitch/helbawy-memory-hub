# Contracts: file plan (for Phase 04/05, file by file)

Every new or changed file, with the existing file whose pattern it copies and the slice it belongs to. Signatures: [`interfaces.md`](interfaces.md); UI and strings: [`ui-and-l10n.md`](ui-and-l10n.md); rules and SQL: [`../data-model.md`](../data-model.md). Paths are from the repo root. Actions: **new**, **change**.

Four implementation slices of ~20 tasks each (`U1`), grouped by layer and story so each slice ends green (`flutter analyze` and `flutter test` pass) and depends only on earlier slices. One `code-reviewer` pass covers the whole diff after Slice S4 (`U1`).

| Slice | Content | Stories | Depends on |
|---|---|---|---|
| S1 | Shared contracts (`skill_lookup`, `learning_count`), migration 5, Skills lookup adapter, Learning domain & data + unit/SQLite tests | Storage for all; rules for KL-01..05, KL-FS | — |
| S2 | DI, routes, all 44 strings, tabbed list + favorite, detail (stage, learning notes, resource links, linked skill read), Home 5th row | KL-02, KL-03, KL-FAV, HOME-KL, KL-05.E5–E9 (read) | S1 |
| S3 | Topic form (new + edit, dynamic resource links), additive Skills pre-fill/return hook (M1), KL-05 prompt & conversion flow (L2) | KL-01, KL-04.1/E1–E8, KL-05 | S2 |
| S4 | Delete + Undo (app layer 5th cubit), Filter & sort sheet/chips, UI matrix sweep, flows, docs | KL-04.2/E9–E16, KL-FS, edge cases | S3 |

## S1 — shared contracts, migration 5, domain & data (~21 tasks)

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S1.1 | `lib/shared/skill_lookup/domain/entities/skill_reference.dart` | new | `lib/shared/certificate_lookup/domain/entities/certificate_reference.dart` (+ `SkillReferenceLevel`) |
| S1.2 | `lib/shared/skill_lookup/domain/entities/skill_prefill.dart` | new | immutable value class (`name`, `notes`) |
| S1.3 | `lib/shared/skill_lookup/domain/repositories/skill_lookup.dart` | new | `lib/shared/certificate_lookup/domain/repositories/certificate_lookup.dart` |
| S1.4 | `lib/shared/learning_count/domain/learning_count.dart` | new | `lib/shared/skill_count/domain/skill_count.dart` |
| S1.5 | `lib/features/skills/data/repositories/skill_lookup_impl.dart` | new (additive to Skills) | `lib/features/certificates/data/repositories/certificate_lookup_impl.dart` |
| S1.6 | `lib/handlers/database/app_schema.dart` | change | append `_createLearningTopics` (data-model §3); `appMigrations = [..., _createSkills, _createLearningTopics]` |
| S1.7 | `lib/features/learning/domain/entities/learning_stage.dart`, `learning_priority.dart`, `learning_text.dart`, `learning_title_order.dart`, `learning_stage_change.dart` | new | `skills/domain/entities/{skill_level,skill_text,name_order}.dart`; `goals/domain/entities/goal_completion.dart` |
| S1.8 | `lib/features/learning/domain/entities/learning_topic.dart`, `learning_topic_detail.dart` | new | `skills/domain/entities/{skill,skill_detail}.dart` |
| S1.9 | `lib/features/learning/domain/entities/learning_link_draft.dart`, `learning_topic_draft.dart` | new | `goals/domain/entities/{goal_milestone_draft,goal_draft}.dart` |
| S1.10 | `lib/features/learning/domain/entities/learning_list_query.dart` | new | `goals/domain/entities/goal_list_query.dart` + `skills/domain/entities/skill_list_query.dart` |
| S1.11 | `lib/features/learning/domain/repositories/learning_topic_repository.dart` | new | `skills/domain/repositories/skill_repository.dart` |
| S1.12 | `lib/features/learning/domain/usecases/{load_learning_topics,watch_learning_topics,get_learning_topic,validate_learning_topic,save_new_learning_topic,update_learning_topic,change_learning_stage,save_learning_notes,link_skill_to_topic,set_learning_topic_favorite,delete_learning_topic,restore_learning_topic,open_learning_link}.dart` | new | `skills/domain/usecases/*.dart`; `certificates/domain/usecases/{validate_certificate,open_verification_link}.dart` |
| S1.13 | `lib/features/learning/data/models/learning_topic_row_model.dart` | new | `skills/data/models/skill_row_model.dart` |
| S1.14 | `lib/features/learning/data/datasources/learning_topic_local_datasource.dart` | new | `skills/data/datasources/skill_local_datasource.dart` |
| S1.15 | `lib/features/learning/data/repositories/learning_topic_repository_impl.dart` | new | `skills/data/repositories/skill_repository_impl.dart` (merged `changes` with `SkillLookup.changes`) |
| S1.16 | `lib/features/learning/data/repositories/learning_count_impl.dart` | new | `skills/data/repositories/skill_count_impl.dart` |
| S1.17 | `test/features/learning/domain/{learning_text,learning_title_order,learning_stage_change,learning_topic_draft,validate_learning_topic,learning_list_query}_test.dart` | new | `test/features/skills/domain/*_test.dart` |
| S1.18 | `test/handlers/database/app_database_test.dart` | change | version 5; tables `learning_topics`, `learning_topic_links`, `learning_topic_tags`, indexes; v4 → v5 keeps certificates, notes, goals, skills; CHECKs (priority, stage, favorite, non-empty url), cascades, `ON DELETE SET NULL` |
| S1.19 | `test/features/learning/data/learning_topic_repository_test.dart` | new | `test/features/skills/data/skill_repository_test.dart`; real `SkillRepositoryImpl` + `SkillLookupImpl` on same temp DB for soft-deleted skill hiding & Undo restore |
| S1.20 | `test/features/skills/data/skill_lookup_test.dart` | new | `test/features/certificates/data/certificate_lookup_test.dart` |
| S1.21 | `test/support/learning_fakes.dart` (`aLearningTopic()`, `aLearningTopicDetail()`, `FakeLearningTopicRepository`, `FakeLearningCount`, `FakeSkillLookup`) | new | `test/support/skill_fakes.dart` |

## S2 — wiring, l10n, list, detail (stage, notes, links, star), Home (~21 tasks)

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S2.1 | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | change | all 44 new keys of ui §5.2; run `flutter gen-l10n` |
| S2.2 | `lib/features/learning/presentation/bloc/learning_list_cubit.dart`, `learning_list_state.dart` | new | `goals_list_cubit.dart` + `skills_list_cubit.dart` |
| S2.3 | `lib/features/learning/presentation/bloc/learning_topic_detail_cubit.dart`, `learning_topic_detail_state.dart` | new | `goal_detail_cubit.dart` + `certificate_detail_cubit.dart` |
| S2.4 | `lib/features/learning/presentation/widgets/learning_title_order_of.dart`, `learning_labels.dart`, `learning_priority_badge.dart`, `learning_favorite_button.dart` | new | `skills/presentation/widgets/{name_order_of,skill_level_label,skill_favorite_button}.dart` |
| S2.5 | `lib/features/learning/presentation/widgets/learning_stage_tabs.dart`, `learning_tab_request_listener.dart`, `learning_topic_row.dart` | new | `goals/presentation/widgets/{goal_status_tabs,goal_status_request_listener}.dart`; `skills/presentation/widgets/skill_row.dart` |
| S2.6 | `lib/features/learning/presentation/widgets/learning_skeleton.dart`, `add_topic_button.dart`, `learning_list_view.dart` | new | `goals/presentation/widgets/{goals_skeleton,add_goal_button,goals_list_view}.dart` (filter button/chips wired in S4) |
| S2.7 | `lib/features/learning/presentation/pages/learning_list_page.dart` | new | `goals/presentation/pages/goals_list_page.dart` |
| S2.8 | `lib/features/learning/presentation/widgets/learning_topic_facts_card.dart`, `learning_stage_section.dart`, `learning_resource_link_row.dart`, `learning_resource_links_section.dart` | new | `skills/presentation/widgets/skill_facts_card.dart`; `certificates/presentation/widgets/certificate_link_row.dart` |
| S2.9 | `lib/features/learning/presentation/widgets/learning_notes_section.dart`, `learning_linked_skill_section.dart` | new | controlled `TextEditingController` synced on `notesSyncVersion`; `skills/presentation/widgets/linked_certificate_tile.dart` |
| S2.10 | `lib/features/learning/presentation/widgets/learning_topic_detail_actions.dart`, `learning_topic_detail_view.dart` | new | `skill_detail_actions.dart` (star in S2; Edit in S3; Delete in S4), `skill_detail_view.dart` |
| S2.11 | `lib/features/learning/presentation/pages/learning_topic_detail_page.dart` | new | `goal_detail_page.dart` + `PopScope` unsaved-notes guard |
| S2.12 | `lib/features/home/presentation/bloc/home_learning_cubit.dart`, `home_learning_state.dart`; `widgets/home_learning_row.dart` | new | `home_skills_cubit.dart`, `home_skills_row.dart` (`AppAssetsIcons.bookOpen`) |
| S2.13 | `lib/features/home/presentation/widgets/home_areas_section.dart` | change | 5 cubits, 5 placeholders, empty only when all 5 empty, order Certificates, Notes, Skills, Goals, To learn (`U6`) |
| S2.14 | `lib/app/di/service_locator.dart` | change | `skillLookup`, `learningTopics`, `learningCount` params; `SkillLookup` registration; `_registerLearningData`, `_registerLearningUseCases`, `_registerLearningStateHolders` (S2 holders) |
| S2.15 | `lib/navigation/app_routes.dart`, `lib/navigation/app_router.dart` | change | `learning`, `learningNew`, `learningTopic`, `learningTopicEdit`, `learningCreated`; `/learning` and `/learning/:id` routes; Home `routes: [certificates, notes, skills, goals, learning]`; `HomeLearningCubit` provider |
| S2.16 | `lib/features/learning/learning.md` | new | `lib/features/skills/skills.md` |
| S2.17 | `test/support/certificate_fakes.dart` (`FakeLocalData` + learning), `test/support/app_harness.dart` (+ learning following skills) | change | as Skills did |
| S2.18 | `test/features/learning/presentation/learning_list_cubit_test.dart`, `learning_topic_detail_cubit_test.dart` | new | `goals_list_cubit_test.dart`, `goal_detail_cubit_test.dart` |
| S2.19 | `test/features/learning/presentation/learning_list_page_test.dart`, `learning_topic_detail_page_test.dart` | new | `goals_list_page_test.dart`, `goal_detail_page_test.dart` (incl. Arabic link-count plurals 0/1/2/3/10/11/99/100/103/111) |
| S2.20 | `test/features/home/home_learning_cubit_test.dart`; `test/features/home/home_page_test.dart` | new / change | 5 rows in order Certificates, Notes, Skills, Goals, To learn; 5 placeholders; empty only when all 5 are 0; unreadable learning error |

## S3 — topic form (new + edit) & KL-05 ("Turn learned topic into a skill") (~19 tasks)

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S3.1 | `lib/features/learning/presentation/bloc/learning_topic_form_bloc.dart`, `learning_topic_form_event.dart`, `learning_topic_form_state.dart` | new | `skill_form_bloc.dart` / `_event.dart` / `_state.dart` |
| S3.2 | `lib/features/learning/presentation/widgets/learning_priority_picker.dart`, `learning_stage_picker.dart` | new | `skills/presentation/widgets/skill_level_picker.dart` |
| S3.3 | `lib/features/learning/presentation/widgets/learning_resource_links_editor.dart` | new | keyed dynamic URL rows (`KL-01.E3`, `KL-01.E4`) |
| S3.4 | `lib/features/learning/presentation/widgets/learning_topic_form_view.dart` | new | `skill_form_view.dart` |
| S3.5 | `lib/features/learning/presentation/pages/learning_topic_form_page.dart` | new | `skill_form_page.dart` |
| S3.6 | `lib/features/learning/presentation/widgets/learning_add_as_skill_dialog.dart`, `skill_prompt_request_listener.dart` | new | `goals/presentation/widgets/{goal_questions,goal_status_request_listener}.dart` |
| S3.7 | `lib/features/skills/presentation/bloc/skill_form_bloc.dart` | change (additive, R5-3) | optional `SkillPrefill? prefill` initializing `_opening` when `skillId == null` |
| S3.8 | `lib/features/skills/presentation/pages/skill_form_page.dart` | change (additive, R5-3, M1) | `SkillFormCompletion onSaved = SkillFormCompletion.navigate`; `_openExisting` checks `state.isDirty` before `showDiscardChangesDialog` |
| S3.9 | `lib/features/learning/presentation/widgets/learning_topic_detail_actions.dart`, `pages/learning_topic_detail_page.dart` | change | wire Edit button (with unsaved-notes Discard check), `"Add as a skill?"` dialog, `SkillPromptRequestListener`, and `_startAddAsSkill` (with L2 unsaved-notes Discard check & `push<int>` → `linkSkill`) |
| S3.10 | `lib/app/di/service_locator.dart`; `lib/navigation/app_router.dart` | change | `LearningTopicFormBloc`; update `SkillFormBloc` factoryParam2 (`SkillPrefill?`); `/learning/new`, `/learning/:id/edit`; `/skills/new` reads `state.extra as SkillPrefill?` |
| S3.11 | `test/features/learning/presentation/learning_topic_form_bloc_test.dart`, `learning_topic_form_bloc_edit_test.dart` | new | `skill_form_bloc_test.dart`, `skill_form_bloc_edit_test.dart` |
| S3.12 | `test/features/learning/presentation/learning_topic_form_page_test.dart`, `learning_topic_edit_page_test.dart` | new | `skill_form_page_test.dart`, `skill_edit_page_test.dart` (incl. `AddTopicButton` navigation to `/learning/new`) |
| S3.13 | `test/features/skills/presentation/skill_form_bloc_test.dart`, `skill_form_page_test.dart` | change (additive) | tests for `SkillPrefill` (`isDirty == false` untouched, `isDirty == true` after edit, `SkillFormCompletion.returnId` popping id, M1 untouched vs edited `"Open existing skill"`) |
| S3.14 | `test/app/learning_flow_test.dart` | new | `test/app/skills_flow_test.dart`: add → tabs & default sort → stage change + learning notes + browser link → edit → KL-05 prompt & detail action → M1 untouched/edited duplicate → L2 unsaved notes → soft-delete linked skill hides & Undo restores → move back from Learned keeps link → restart persistence (`SC-002`) |

## S4 — delete & Undo, filter & sort, UI matrix, docs (~16 tasks)

| # | Path | Action | Copy pattern from / notes |
|---|---|---|---|
| S4.1 | `lib/features/learning/presentation/bloc/learning_topic_deletion_cubit.dart`, `learning_topic_deletion_state.dart` | new | `skill_deletion_cubit.dart` / `_state.dart` verbatim, renamed |
| S4.2 | `lib/features/learning/presentation/widgets/learning_delete_dialog.dart`; `learning_topic_detail_actions.dart`, `pages/learning_topic_detail_page.dart` (Delete) | new / change | `skill_delete_dialog.dart` |
| S4.3 | `lib/app/app.dart`, `lib/app/app_undo_listener.dart`, `lib/app/widgets/app_gate.dart` | change (R5-5) | interfaces §6 (5th deletion cubit, mutual withdrawal, restore navigation, Reset clear) |
| S4.4 | `lib/app/di/service_locator.dart` | change | `LearningTopicDeletionCubit` |
| S4.5 | `lib/features/learning/presentation/widgets/learning_filter_button.dart`, `learning_filter_sheet.dart`, `learning_filter_chips.dart`; `learning_list_view.dart` | new / change | `skills_filter_button.dart`, `skills_filter_sheet.dart`, `skills_filter_chips.dart` |
| S4.6 | `lib/features/learning/learning.md`, `lib/features/home/home.md` (5th row), `lib/features/skills/skills.md` (`SkillLookup` adapter & additive `SkillPrefill` hook), `README.md` (if it lists features) | change | code docs |
| S4.7 | `test/features/learning/presentation/learning_topic_deletion_cubit_test.dart`, `learning_delete_ui_test.dart`, `learning_filter_test.dart` | new | `skill_deletion_cubit_test.dart`, `skill_delete_ui_test.dart`, `skills_filter_test.dart` |
| S4.8 | `test/app/learning_delete_flow_test.dart` | new | `test/app/skills_delete_flow_test.dart`: delete linked topic → skill untouched → Undo restores topic/links/notes/skill-link and opens detail; replaced by certificate/note/goal/skill delete; across App lock; Reset during Undo |
| S4.9 | `test/app/ui_matrix_test.dart` | change | Learning sweep: list (tabs, rows, active chips), detail (stage control, linked skill, resource links, learning notes), form (new/edit, multiple links, 8 tags), filter sheet, `"Add as a skill?"` dialog, Home with five rows — Light/Dark × EN/AR × 320 px × 2.0× |

Cross-cutting rule for every slice: no file under `lib/features/learning/` imports `lib/features/skills/` (or any other feature), and no file under `lib/features/skills/` imports `lib/features/learning/`. Verified by `grep` in quickstart and the code-review pass.
