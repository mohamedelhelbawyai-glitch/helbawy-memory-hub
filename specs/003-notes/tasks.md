# Tasks: Notes

**Input**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [quickstart.md](quickstart.md) · **Work item**: `WI-0004`

**Format**: `- [ ] T### [P?] [US#?] description — exact repo-relative path(s) (needs: IDs)`. `[P]` = may run alongside neighbouring `[P]` tasks (different files, all dependencies in `needs` complete).

**Rules**
- Test tasks come BEFORE the implementation tasks they verify (write failing tests first, then implement).
- Tests use hand-written fakes (`test/support/`) and `sqflite_common_ffi`; test paths mirror `lib/`, and app-wide flows live in `test/app/`.
- Never hand-edit `lib/l10n/generated/`, lockfiles, or generated plugin files. Never commit unless asked.
- User stories: **US1** Write (`NO-01`), **US2** List (`NO-02`), **US3** Read (`NO-03`), **US4** Edit (`NO-04`), **US5** Delete (`NO-05`), **US6** Home (`HOME-NO`). All Must / P1 / MVP, organized into the 2 approved implementation slices (`plan.md`).
- Zero new pub packages; zero Android/iOS platform permission or native config changes.
- `N/` = `lib/features/notes/`, `TN/` = `test/features/notes/`.

---

# SLICE A: Setup, Foundational, Home, Notes List, Add/Drafts & Reading View (Code Review 1)

Slice A is not complete or releasable on its own: Edit mode, Delete/Multi-select, Unified Undo, and Reset clearing live in Slice B.

## A1. Setup (Assets, Tokens, Localization)

- [X] T001 [P] Add `star-filled.svg` (matching Lucide `star.svg` 24x24 1.5-stroke monochrome geometry with `fill="currentColor"`), register `AppAssetsIcons.starFilled` in `AppAssetsIcons.all`, and verify asset coverage test — `assets/icons/star-filled.svg`, `lib/utils/assets/app_assets_icons.dart`, `test/utils/assets/app_assets_test.dart` (needs: none)
- [X] T002 [P] Add `AppSizes.notePreviewMinHeight = 140` dimension token — `lib/utils/style/app_dimensions.dart` (needs: none)
- [X] T003 [P] Add all 36 new EN/AR keys with `@key` descriptions and placeholders (`notesTitle`, `notesTagline`, `notesAdd`, `notesNewTitle`, `notesEditTitle`, `notesEmptyTitle`, `notesEmptyBody`, `notesHintTitle`, `fieldBody`, `notesHintBody`, `notesModeWrite`, `notesModePreview`, `fieldType`, `noteTypeIdea`, `noteTypeWork`, `noteTypePersonal`, `noteContentRequired`, `noteDates`, `noteFormatHeading`, `noteFormatBold`, `noteFormatItalic`, `noteFormatBulletList`, `noteFormatNumberedList`, `noteFormatLink`, `noteLinkDialogTitle`, `noteLinkUrlLabel`, `noteLinkTextLabel`, `noteLinkInsert`, `noteDraftTitle`, `noteDraftContinue`, `noteFavoriteAdd`, `noteFavoriteRemove`, `notesSelectedCount`, `notesExitSelection`, `notesDeleteManyTitle`, `notesDeletedManyMessage` incl. EN/AR plural rules) alongside the 43 reused keys (`retry`, `resetApp`, `cancel`, `couldNotSave`, `errTitle`, `errBody`, `resetTitle`, `resetBody`, `resetConfirm`, `homeEmptyTitle`, `homeEmptyBody`, `loading`, `fieldTitle`, `fieldTags`, `fieldOptional`, `tagAdd`, `tagHint`, `tagHelp`, `tagRemove`, `save`, `saveChanges`, `savedTitle`, `savedBody`, `storageFullTitle`, `storageFullBody`, `discardTitle`, `discardBody`, `keepEditing`, `discard`, `badLink`, `linkFailed`, `goneTitle`, `goneBody`, `backToList`, `itemCount`, `editAction`, `deleteAction`, `swipeDelete`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`), and run `flutter gen-l10n` (FR-009) — `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` (needs: none)

## A2. Foundational (Database Migration 2, Shared Promotions, Notes Domain & Data, Test Support)

**⚠️ CRITICAL**: No user story phase begins until this foundational phase is complete.

- [X] T004 [P] Write SQLite v2 and v1->v2 migration tests on `sqflite_common_ffi`: fresh v2 schema (`notes`, `notes_listing`, `note_tags`, `note_drafts`), v1->v2 upgrade keeping existing `file_cleanup`, `certificates`, `certificate_tags`, and `certificate_files` rows intact, `CHECK` and `ON DELETE CASCADE` enforcement, corrupt/missing DB still `storageUnreadable`, and rename test helper `_createNotes` -> `_createDummyNext` — `test/handlers/database/app_database_test.dart` (needs: none)
- [X] T005 Append migration 2 (`_createNotes`) to `appMigrations` (`notes`, `notes_listing`, `note_tags`, `note_drafts`) — `lib/handlers/database/app_schema.dart` (needs: T004)
- [X] T006 [P] Add shared `NoteCount` interface (`Stream<Result<int>> watch()`) — `lib/shared/note_count/domain/note_count.dart` (needs: none)
- [X] T007 [P] Promote `LinkOpener` & `DeviceLinkOpener` from `features/certificates/` to `lib/shared/link_opener/`, update all Certificates, DI, and test callers (`open_verification_link.dart`, `service_locator.dart`, `test/support/certificate_fakes.dart`, `test/features/certificates/data/share_and_link_test.dart`), remove the old Certificates copies, and verify link tests pass — `lib/shared/link_opener/domain/repositories/link_opener.dart`, `lib/shared/link_opener/data/datasources/link_opener_gateway.dart`, `lib/features/certificates/domain/usecases/open_verification_link.dart`, `lib/app/di/service_locator.dart`, `test/support/certificate_fakes.dart`, `test/features/certificates/data/share_and_link_test.dart` (needs: none)
- [X] T008 [P] Promote `typedTextDirection` and `formatShortDate` (from `certificate_date_format.dart`) to `lib/shared/utils/`, update all current Certificates callers (`certificate_row.dart`, `certificate_facts_card.dart`, `certificate_date_input.dart`, `certificate_text_input.dart`, `certificate_tag_editor.dart`) so `flutter analyze` stays clean before `T010` promotes the widgets, and remove the old Certificates copies — `lib/shared/utils/typed_text_direction.dart`, `lib/shared/utils/date_format.dart`, `lib/features/certificates/presentation/widgets/certificate_row.dart`, `lib/features/certificates/presentation/widgets/certificate_facts_card.dart`, `lib/features/certificates/presentation/widgets/certificate_date_input.dart`, `lib/features/certificates/presentation/widgets/certificate_text_input.dart`, `lib/features/certificates/presentation/widgets/certificate_tag_editor.dart` (needs: none)
- [X] T009 Write widget tests for promoted shared widgets (`AppTextInput` parameterized with `maxLength` & `autofocus` and zero feature imports, `ItemGone` parameterized with `backRoute`, `TagEditor`, `SwipeToDelete`, `DiscardChangesDialog`, `StorageFullBanner`) — `test/shared/widgets/promoted_widgets_test.dart` (needs: T003, T008)
- [X] T010 Promote the 11 generic UI widgets from `features/certificates/presentation/widgets/` to `lib/shared/widgets/` (`SwipeToDelete`, `showDiscardChangesDialog`, `TagPill`, `TagEditor`, `savedSnackBar`, `StorageFullBanner`, `FormFieldLabel`, `AppCard`, `AppTextInput` parameterized with `maxLength` & `autofocus`, `InlineProblem`, `ItemGone` parameterized with `backRoute`), update all Certificates callers so `lib/shared/` never imports `features/certificates/` or hardcodes feature routes, remove the superseded Certificates copies, and verify Certificates tests stay green — `lib/shared/widgets/swipe_to_delete.dart`, `lib/shared/widgets/discard_changes_dialog.dart`, `lib/shared/widgets/tag_pill.dart`, `lib/shared/widgets/tag_editor.dart`, `lib/shared/widgets/saved_snack_bar.dart`, `lib/shared/widgets/storage_full_banner.dart`, `lib/shared/widgets/form_field_label.dart`, `lib/shared/widgets/app_card.dart`, `lib/shared/widgets/app_text_input.dart`, `lib/shared/widgets/inline_problem.dart`, `lib/shared/widgets/item_gone.dart`, `lib/features/certificates/presentation/` (needs: T009)
- [X] T011 [P] Write Notes domain unit tests: `NoteDraft` (`maxTitleLength = 80` rune `limitTitle`, `maxTags = 8`, `#` strip, trim, duplicate/empty ignore, `hasContent`, `draftKey` `'new'` vs `'edit:$noteId'`, `NoteDraft.of`), `NoteMarkdown` (all 6 constructs: `#`/`##`/`###` heading, `**bold**`, `*italic*`, nested bold/italic, `- `/`+ ` bulleted list plus `* ` bullet prefix, `1. ` numbered list, `[label](url)` link, unmatched markers, invalid schemes, `plainTextPreview` stripping + empty `''`, `autoTitleOf` 60-rune cap without `...` across EN/AR/emoji, and all 6 toolbar edit transforms returning updated text & cursor/selection range), `ValidateNote` (`NoteError.contentRequired` when both Title & Body empty/whitespace), and `ValidateNoteLink` (`http://`/`https://`, valid host with `.`, no whitespace) — `TN/domain/note_draft_test.dart`, `TN/domain/note_markdown_test.dart`, `TN/domain/validate_note_test.dart` (needs: none)
- [X] T012 Implement Notes domain entities (`NoteType`, `Note`, `NoteDraft`, pure-Dart `NoteMarkdown` parser/AST supporting `- `, `* `, and `+ ` bullet prefixes, `plainTextPreview`, `autoTitleOf`, and toolbar transforms with cursor range) — `N/domain/entities/note_type.dart`, `N/domain/entities/note.dart`, `N/domain/entities/note_draft.dart`, `N/domain/entities/note_markdown.dart` (needs: T011)
- [X] T013 Implement `NoteRepository`, `NoteDraftRepository`, and all 16 Notes use cases (`LoadNotes`, `GetNote`, `WatchNotes`, `ValidateNote`, `ValidateNoteLink`, `SaveNewNote`, `UpdateNote`, `SetNoteFavorite`, `DeleteNotes` with `undoWindow = Duration(seconds: 5)`, `RestoreNotes`, `OpenNoteLink`, `GetActiveNoteDraft`, `GetNoteDraft`, `SaveNoteDraft`, `DiscardNoteDraft`, `WatchNoteDrafts`) — `N/domain/repositories/note_repository.dart`, `N/domain/repositories/note_draft_repository.dart`, `N/domain/usecases/` (needs: T007, T012)
- [X] T014 Write Notes SQLite data-layer tests on `sqflite_common_ffi`: `create` with tags (persists across reopen, clears `'new'` draft atomically, emits `notes` & `drafts`), `list()` ordering (`updated_at DESC, created_at DESC, id DESC`, tie-break `NO-02.E5`), `find()` (`notFound` for absent/deleted), `count()`, `setFavorite()` (persists `isFavorite` without changing `updated_at`, `NO-02.E6`), `update()` (refreshes `updated_at`, preserves `created_at` & `isFavorite`, replaces tags, clears `'edit:$id'` draft atomically, `notFound` if deleted/absent), `deleteMany()` (1 txn soft-delete without changing `updated_at`, clears `note_drafts` for deleted IDs `NO-05.E9`, `notFound` rollback), `restoreMany()` (1 txn restores all fields/tags/favorite/timestamps unchanged), `note_drafts` (`saveDraft`, `mostRecentDraft` deterministic `'new'` tie-break & skips soft-deleted notes, `findDraft`, `deleteDraft`, FK `notFound`), `ENOSPC`/`SQLITE_FULL` -> `storageFull`, other write errors -> `saveFailed`, corrupt/missing DB -> `storageUnreadable` (kept byte-for-byte), `EraseAppData` removes all notes/soft-deleted/drafts (`FR-005`), and `NoteCountImpl.watch()` emits current + updates — `TN/data/note_repository_test.dart`, `TN/data/note_draft_repository_test.dart` (needs: T005, T006, T013)
- [X] T015 Implement `NoteRowModel`, `NoteDraftRowModel`, `NoteLocalDatasource`, `NoteRepositoryImpl`, `NoteDraftRepositoryImpl`, and `NoteCountImpl` — `N/data/models/note_row_model.dart`, `N/data/models/note_draft_row_model.dart`, `N/data/datasources/note_local_datasource.dart`, `N/data/repositories/note_repository_impl.dart`, `N/data/repositories/note_draft_repository_impl.dart`, `N/data/repositories/note_count_impl.dart` (needs: T014)
- [X] T016 Register `NoteLocalDatasource`, `NoteRepositoryImpl`, `NoteDraftRepositoryImpl`, `NoteCountImpl`, and the 16 Note use cases in `service_locator.dart` (`registerDependencies` gains optional `NoteRepository? notes`, `NoteDraftRepository? noteDrafts`, `NoteCount? noteCount`), and add route constants `notes`, `noteNew`, `note(id)`, `noteEdit(id, {focusBody})` — `lib/app/di/service_locator.dart`, `lib/navigation/app_routes.dart` (needs: T007, T015)
- [X] T017 Create `FakeNoteRepository`, `FakeNoteDraftRepository`, and `FakeNoteCount` with failure injection & change streams, and wire them into `app_harness.dart` so existing tests remain green — `test/support/note_fakes.dart`, `test/support/app_harness.dart` (needs: T016)

**Foundation checkpoint**: `dart format lib test`, `flutter analyze`, and all existing + foundational tests pass.

## A3. US6 — Notes on Home (`HOME-NO.1`–`HOME-NO.4`, `D14`)

**Independent test**: Home shows `Notes` row directly below `Certificates` with live counts (`0`, `1`, `N`), hides `"Nothing here yet"` when either count >= 1, shows loading shimmer, and shows a single `StoredDataError` on read failure.

- [X] T018 [P] [US6] Write `HomeNotesCubit` unit tests (`Initial`, `Loading`, `Empty`, `Loaded(count)`, `Error`, retry via `load()`, subscription cancelled on `close`) — `test/features/home/home_notes_cubit_test.dart` (needs: T017)
- [X] T019 [P] [US6] Update Home widget & acceptance tests: `HomeNotesRow` directly below `HomeCertificatesRow`, EN/AR `itemCount` plurals (`No items yet`, `1 item`, `N items`), mirrored chevron, `"Nothing here yet"` hidden when Certificates >= 1 OR Notes >= 1 and shown only when both == 0, loading shimmer, single `StoredDataError` when either fails, tapping `Notes` opens `/notes`, and existing header / `"Lock now"` unchanged — `test/features/home/home_page_test.dart`, `test/app/acceptance_test.dart` (needs: T003, T017)
- [X] T020 [US6] Implement `HomeNotesCubit`, `HomeNotesState`, `HomeNotesRow`, `HomeAreasSection` (replacing `HomeCertificatesSection`), update `HomePage` & `AppRoutes.home` in `app_router.dart` (Home imports only `NoteCount`), and register `HomeNotesCubit` in DI — `lib/features/home/presentation/bloc/home_notes_cubit.dart`, `lib/features/home/presentation/bloc/home_notes_state.dart`, `lib/features/home/presentation/widgets/home_notes_row.dart`, `lib/features/home/presentation/widgets/home_areas_section.dart`, `lib/features/home/presentation/pages/home_page.dart`, `lib/app/di/service_locator.dart`, `lib/navigation/app_router.dart` (needs: T018, T019)

## A4. US2 — Notes List (`NO-02.1`–`3`, `NO-02.E1`–`E7`, `FR-010`, `D1`, `D2`, `D10`, `D15`)

**Independent test**: Notes list displays newest-first rows (no `"Pinned"` heading) with 1-line ellipsis title, 2-line plain-text preview (or omitted when empty), `D MMM YYYY` updated date, Type + up to 2 tags + `+N`, Favorite star toggle without reordering or opening note, `"Unsaved draft"` banner (`Continue` / `Discard`), loading skeleton, error screen, and empty state.

- [X] T021 [P] [US2] Write `NotesListCubit` unit tests (`Initial`, `Loading`, `Empty(activeDraft?)`, `Loaded(notes, activeDraft?, selectedIds, actionFailureCount)`, `Error`, live reloads on `WatchNotes` & `WatchNoteDrafts` keeping visible rows during background reload, `toggleFavorite` optimistic update + revert + `actionFailureCount` + concurrent-tap guard, `discardDraft` success/failure, subscription cleanup) — `TN/presentation/notes_list_cubit_test.dart` (needs: T017)
- [X] T022 [P] [US2] Write `NotesListPage` widget tests (`<` + `Notes` bar, `$ ls notes/` LTR `CommandHeader` + `notesTagline`, `Add note` button hidden during `Loading` skeleton, empty state `$ ls notes/ → 0` + `No notes yet` + `Add note`, `StoredDataError` never showing empty state, newest-first order without `"Pinned"` heading, 1-line ellipsis title, 2-line plain-text preview stripping Markdown, empty body omitting preview, `d MMM y` with Western digits & Arabic months, Type pill + 2 tags + `+N`, Favorite `★`/`☆` toggle without opening note or changing order, `"Unsaved draft"` banner above list and above empty state with `Continue` & `Discard` confirmation dialog, bottom tabs shown) — `TN/presentation/notes_list_page_test.dart` (needs: T001, T003, T010, T017)
- [X] T023 [US2] Implement `NotesListCubit` & `NotesListState` — `N/presentation/bloc/notes_list_cubit.dart`, `N/presentation/bloc/notes_list_state.dart` (needs: T021)
- [X] T024 [US2] Implement `NotesListPage`, `NotesListView`, `NoteRow`, `UnsavedDraftBanner`, `NotesSkeleton`, and `NoteTypeBadge`, register `/notes` under the Home shell branch in `app_router.dart`, and register `NotesListCubit` in DI — `N/presentation/pages/notes_list_page.dart`, `N/presentation/widgets/notes_list_view.dart`, `N/presentation/widgets/note_row.dart`, `N/presentation/widgets/unsaved_draft_banner.dart`, `N/presentation/widgets/notes_skeleton.dart`, `N/presentation/widgets/note_type_badge.dart`, `lib/app/di/service_locator.dart`, `lib/navigation/app_router.dart` (needs: T001, T010, T020, T022, T023)

## A5. US1 — Write a Note, Formatting, Preview & Drafts (`NO-01.1`–`5`, `NO-01.E1`–`E11`, `FR-001`, `FR-003`, `D3`, `D4`, `D6`, `D9`, `D10`, `D15`, `D16`)

**Independent test**: Open `Add note` (cursor in Title), apply all 6 formatting options (with cursor/selection offset propagation), toggle `Write`/`Preview`, reject invalid links, validate empty-both vs Title-only vs Body-only 60-char auto-title, `Back` auto-save vs `Cancel` discard, `storageFull`/`saveFailed` keeping draft, duplicate-save guard, and draft survival across background/lock/restart.

- [X] T025 [P] [US1] Write `NoteFormBloc` New-mode unit tests (`Started` blank or resuming `'new'` draft, `TitleChanged` / `BodyChanged` / `TypeChanged` / `TagAdded` / `TagRemoved` / `ModeChanged` / `FormatApplied` updating `draft.body` and cursor/selection offsets `selectionStart`/`selectionEnd`, coalescing single-flight draft persist only when `hasContent` and deleting `'new'` when cleared, `FlushDraftRequested` flush, `close()` never starting DB writes, `SaveRequested` both-empty `showEmptyError`, Title-only valid, Body-only auto-title, `storageFull`/`saveFailed` keeping draft & `isSaving: false`, concurrent `SaveRequested` ignored, `DiscardRequested` deleting `'new'` draft) — `TN/presentation/note_form_bloc_test.dart` (needs: T017)
- [X] T026 [P] [US1] Write `NoteFormPage` New-mode widget tests (`<` + `New note`, Title `autofocus: true`, `n / 80` counter, `Write`/`Preview` segmented toggle hiding toolbar in `Preview`, 6 toolbar buttons each >= 44x44 touch target synchronizing `TextEditingController` selection/cursor on `FormatApplied`, `NoteLinkDialog` valid & invalid `badLink` error, `Type` `Idea`/`Work`/`Personal` selector, `TagEditor` up to 8 + `×`, `StorageFullBanner`, `InlineProblem` for `noteContentRequired`, `Save` disabled while `isSaving`, `PopScope` `Back` auto-saves non-empty & closes clean when empty, `Cancel` prompts `"Discard your changes?"` when `hasContent` and closes clean when empty, no bottom tabs) — `TN/presentation/note_form_page_test.dart` (needs: T002, T003, T010, T017)
- [X] T027 [P] [US1] Write `NoteMarkdownView` widget tests (renders `#`/`##`/`###` headings, paragraphs, **bold**, *italic*, nested bold/italic, `- `/`+ `/`* ` bulleted lists, `1. ` numbered lists, `[label](url)` links in LTR with tap callback, unmatched markers as plain text, empty body omitted cleanly, `TapGestureRecognizer` disposal, Light/Dark x EN/AR theme tokens) — `TN/presentation/widgets/note_markdown_view_test.dart` (needs: T003, T012)
- [X] T028 [US1] Implement `NoteMarkdownView` (shared by Editor Preview & Reading view, disposing `TapGestureRecognizer`s cleanly, using `AppTypography`/`AppPalette` tokens and LTR URLs) — `N/presentation/widgets/note_markdown_view.dart` (needs: T027)
- [X] T029 [US1] Implement `NoteFormBloc`, `NoteFormEvent` (incl. `selectionStart`/`selectionEnd` on `FormatApplied`), and `NoteFormState` (incl. `selectionStart`/`selectionEnd` cursor/selection offset propagation for `NoteFormPage`) — `N/presentation/bloc/note_form_bloc.dart`, `N/presentation/bloc/note_form_event.dart`, `N/presentation/bloc/note_form_state.dart` (needs: T025)
- [X] T030 [US1] Implement `NoteFormPage`, `NoteFormView`, `NoteFormatToolbar`, `NoteLinkDialog`, and `NoteTypeSelector` (with `TextEditingController` cursor/selection sync on `FormatApplied`, `PopScope` Back-save vs Cancel-discard, `AppLifecycleListener` flush, responsive `320px` layout), register `/notes/new` (root navigator, declared before `:id`), and register `NoteFormBloc` in DI — `N/presentation/pages/note_form_page.dart`, `N/presentation/widgets/note_form_view.dart`, `N/presentation/widgets/note_format_toolbar.dart`, `N/presentation/widgets/note_link_dialog.dart`, `N/presentation/widgets/note_type_selector.dart`, `lib/app/di/service_locator.dart`, `lib/navigation/app_router.dart` (needs: T002, T010, T024, T026, T028, T029)

## A6. US3 — Reading View (`NO-03.1`–`3`, `NO-03.E1`–`E6`, `FR-008`, `D7`, `D8`, `D15`)

**Independent test**: Open a formatted note from Notes list, verify Type pill, `Notes` caption, full unwrapped title, tags (omitted if empty), `Created ... · Updated ...` dates, formatted body (omitted if empty), external link opening & error, Favorite toggle persistence/revert, `ItemGone`, `NotesSkeleton`, and `StoredDataError`.

- [X] T031 [P] [US3] Write `NoteDetailCubit` unit tests (`Initial`, `Loading`, `Loaded`, `NotFound` on initial miss or live delete, `Error` + retry, `toggleFavorite` optimistic + revert + `actionFailureCount` + concurrent-tap guard, `openLink` success & `Failed` -> `NoteDetailAction.openLink` + `actionFailureCount`, subscription cancelled) — `TN/presentation/note_detail_cubit_test.dart` (needs: T017)
- [X] T032 [P] [US3] Write `NoteDetailPage` widget tests (`<` + `Notes` + Favorite Star + Edit + Delete actions, Type `AppBadge` + `SectionCaption`, unwrapped `h2` title, wrapping `TagPill`s omitted when empty, `Created D MMM YYYY · Updated D MMM YYYY` with Western digits & Arabic months, `NoteMarkdownView` omitted when body empty, link tap opens `LinkOpener` & shows `linkFailed` on failure without opening Edit, Favorite star toggle & revert snackbar, `NotesSkeleton`, `ItemGone(backRoute: AppRoutes.notes)`, `StoredDataError`, unparsable ID -> `ItemGone`, bottom tabs visible) — `TN/presentation/note_detail_page_test.dart` (needs: T001, T003, T010, T017)
- [X] T033 [US3] Implement `NoteDetailCubit` & `NoteDetailState` — `N/presentation/bloc/note_detail_cubit.dart`, `N/presentation/bloc/note_detail_state.dart` (needs: T031)
- [X] T034 [US3] Implement `NoteDetailPage` & `NoteDetailView`, wire `NoteRow` tap to `context.go(AppRoutes.note(note.id))` and `UnsavedDraftBanner` `Continue` for `'new'` drafts, register `/notes/:id` (Home branch), and register `NoteDetailCubit` in DI — `N/presentation/pages/note_detail_page.dart`, `N/presentation/widgets/note_detail_view.dart`, `N/presentation/pages/notes_list_page.dart`, `lib/app/di/service_locator.dart`, `lib/navigation/app_router.dart` (needs: T024, T028, T030, T032, T033)

## A7. Slice A App-Flow Tests & Checkpoint

- [X] T035 Write Slice A end-to-end app flow tests: Home -> Add note -> Back auto-save & `"Saved"` -> List & Home count sync; draft survives background, App lock unlock back into open editor (`NO-01.E9`), and simulated restart showing `"Unsaved draft"` banner (`NO-01.E10`); Reading view formatted body, link open & App lock return (`NO-03.E3`), Favorite toggle synced across Reading view & List without reordering (`FR-007`, `SC-001`, `SC-002`, `SC-003`) — `test/app/notes_flow_test.dart` (needs: T034)
- [X] T036 Run Slice A checks: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), and `flutter test` (report exact pass/fail counts) — whole project (needs: T035)
- [X] T037 Run `code-reviewer` on the Slice A diff; fix CRITICAL/HIGH findings (R14, max 2 rounds) and re-run T036 after fixes — Slice A diff (needs: T036)

**Checkpoint A**: `dart format`, `flutter analyze`, and all Slice A + existing tests green; `code-reviewer` has no open CRITICAL/HIGH. Slice B begins only after Checkpoint A passes.

---

# SLICE B: Edit, Delete, Multi-Select, Unified Undo, Reset & Polish (Code Review 2 -> Verify -> Handoff)

## B1. US4 — Edit Note (`NO-04.1`–`3`, `NO-04.E1`–`E7`, `D5`, `D8`, `D9`, `D10`)

**Independent test**: Open Edit via top-bar Edit button and via tapping non-link body text (`?focus=body`, verifying link taps open browser only); verify `Back` auto-save refreshes `Updated at` and clears edit draft, clean `Back`/`Cancel` no-op, clearing Title only auto-generates Title, clearing both Title & Body is blocked without deleting the note, `Cancel` prompts Discard when dirty, failed saves keep draft & saved note, and edit draft survives background/lock/restart.

- [X] T038 [P] [US4] Write `NoteFormBloc` Edit-mode unit tests (`Started` loading saved note + `'edit:<id>'` draft if present, `NotFound` on absent/deleted note cleaning orphaned draft, `LoadError` on read error, `hasChanges` comparison against `_opening`, coalescing `'edit:<id>'` draft persist only while `hasChanges` and delete when reverted to clean, `SaveRequested` when clean exits cleanly without updating `updatedAt`, `SaveRequested` when dirty updates note & clears draft, clearing Title only applies `autoTitleOf`, clearing both Title & Body sets `showEmptyError` without deleting note, `notFound` & `storageFull`/`saveFailed` handling, `DiscardRequested` clears `'edit:<id>'`) — `TN/presentation/note_form_bloc_edit_test.dart` (needs: T037)
- [X] T039 [P] [US4] Write Edit-mode widget tests (Edit icon opens `/notes/:id/edit`, non-link body tap opens `/notes/:id/edit?focus=body` focusing Body while link tap opens `LinkOpener` and never opens Edit, `<` + `Edit note` + `Save changes` + `Cancel`, `PopScope` `Back` auto-saves dirty edits or closes clean without updating `updatedAt`, `Cancel` prompts `"Discard your changes?"` when dirty and closes immediately when clean, clearing both Title & Body shows `noteContentRequired` and stays on editor, `"Saved"` snackbar on return to Reading view, `ItemGone` when note deleted while editing, `UnsavedDraftBanner` `Continue` opens `/notes/:id/edit` for edit draft) — `TN/presentation/note_edit_page_test.dart`, `TN/presentation/note_detail_page_test.dart` (needs: T037)
- [X] T040 [US4] Implement Edit mode in `NoteFormBloc`, `NoteFormPage`, and `NoteFormView` (`?focus=body` Body autofocus, `PopScope` clean-vs-dirty `Back` auto-save, `Cancel` discard dialog, `ItemGone`/`StoredDataError` load states), wire Reading view Edit button + non-link body `GestureDetector` tap, wire `UnsavedDraftBanner` `Continue` to `/notes/:id/edit` when `draft.noteId != null`, and register `/notes/:id/edit` (root navigator) in `app_router.dart` — `N/presentation/bloc/note_form_bloc.dart`, `N/presentation/pages/note_form_page.dart`, `N/presentation/widgets/note_form_view.dart`, `N/presentation/pages/note_detail_page.dart`, `N/presentation/widgets/note_detail_view.dart`, `N/presentation/pages/notes_list_page.dart`, `lib/navigation/app_router.dart` (needs: T038, T039)

## B2. US5 — Delete, Multi-Select, Unified Undo & Reset (`NO-05.1`–`2`, `NO-05.E1`–`E9`, `HOME-NO.3`, `FR-004`, `FR-005`, `D11`, `D12`, `D13`, `D16`)

**Independent test**: Delete from Reading view, swipe-to-delete on list (LTR & RTL), and long-press multi-select batch delete (`N >= 2`); verify single confirmation, keeping selection on Cancel, 5-second Undo restoring single/batch notes unchanged while staying on current screen (list or Home), consecutive deletes replacing earlier Undo across Notes & Certificates, timer running across navigation & App lock, failed Undo re-offering Undo, edit draft cleared on delete, and Reset erasing all notes & drafts.

- [X] T041 [P] [US5] Write `NoteDeletionCubit` unit tests with injected `Clock` (`Idle`, `delete` single/batch -> `Pending` with 5 s deadline & monotonic `offerId`, `expire` at 5 s, newer `delete` replaces offer, `undo` within window -> `Restored` + `Idle`, `undo` after deadline expires, failed `delete` preserves prior Undo offer & increments `deleteFailureCount`, failed `undo` re-offers fresh 5 s window with `undoFailureCount + 1`, concurrent `delete`/`undo` guards, `clear()`, timer cancelled on `close`) — `TN/presentation/note_deletion_cubit_test.dart` (needs: T037)
- [X] T042 [P] [US5] Write `NotesListCubit` multi-select unit tests (`enterSelection`, `toggleSelection`, auto-exit when last item deselected, `exitSelection`, `toggleFavorite` ignored while `isSelecting`, background reload pruning deleted/missing IDs from `selectedIds`) — `TN/presentation/notes_list_selection_test.dart` (needs: T037)
- [X] T043 [P] [US5] Write delete UI & multi-select widget tests: single delete confirmation copy omitting Settings/30-day promise, batch delete dialog `notesDeleteManyTitle(n)` EN/AR pluralization, Cancel/dismiss keeping note & multi-select `selectedIds` intact (`NO-05.E1`), LTR & RTL `SwipeToDelete` revealing single `Delete` action without deleting on swipe, single open swipe row at a time, screen-reader `Delete` action, long-press enters multi-select bar (`×`, `{count} selected`, `Delete`), `Add note` / star toggle / swipe / row tap disabled while selecting, `PopScope` Back exits selection before popping list, deleting last note shows empty state (`NO-05.E2`) — `TN/presentation/note_delete_ui_test.dart` (needs: T040)
- [X] T044 [US5] Implement `NoteDeletionCubit` & `NoteDeletionState` and register `NoteDeletionCubit` in `service_locator.dart` — `N/presentation/bloc/note_deletion_cubit.dart`, `N/presentation/bloc/note_deletion_state.dart`, `lib/app/di/service_locator.dart` (needs: T041)
- [X] T045 [US5] Implement `showNoteDeleteDialog`, wire `SwipeToDelete` & multi-select top bar / `Checkbox` / `PopScope` / `NotesListCubit` selection methods into `NotesListPage`, `NotesListView`, and `NoteRow`, and wire Reading view top-bar Delete action on `NoteDetailPage` — `N/presentation/widgets/note_delete_dialog.dart`, `N/presentation/bloc/notes_list_cubit.dart`, `N/presentation/pages/notes_list_page.dart`, `N/presentation/widgets/notes_list_view.dart`, `N/presentation/widgets/note_row.dart`, `N/presentation/pages/note_detail_page.dart` (needs: T042, T043, T044)
- [X] T046 [US5] Write app-flow tests for Notes Delete, Multi-Select, Unified Cross-Feature Undo, and Reset: single/batch 5 s Undo snackbar & mirrored countdown bar, Undo restores notes unchanged & updates Home count while staying on Notes list or Home (`HOME-NO.3`, `NO-05.E3`, `NO-05.E5`), consecutive deletes replace earlier Undo across Notes & Certificates, timer runs behind App lock & restores on unlock if remaining time > 0 (`AL-04.5`), failed delete/Undo re-offers Undo, edit draft cleared cleanly on delete (`NO-05.E9`), and Reset from Forgot PIN & load-error screens (`StoredDataError` on Home/Notes — NOT Settings) erases all notes (including soft-deleted), all drafts, and clears pending Undo (`FR-005`) — `test/app/notes_delete_flow_test.dart`, `test/app/notes_reset_flow_test.dart` (needs: T045)
- [X] T047 [US5] Refactor `CertificateUndoListener` + `CertificateUndoMessage` into unified `AppUndoListener` + `UndoMessage` (coordinating `CertificateDeletionCubit` & `NoteDeletionCubit` without `ScaffoldMessenger` ping-pong, staying on current screen for Notes Undo, navigating to detail for Certificates Undo when browsing), provide `NoteDeletionCubit` in `MyHubApp`, update `AppGate` to clear both `CertificateDeletionCubit` & `NoteDeletionCubit` on lock/Reset, remove old `certificate_undo_listener.dart` & `certificate_undo_message.dart`, and verify `test/app/certificate_delete_flow_test.dart` & `test/app/certificate_reset_flow_test.dart` stay green — `lib/app/app.dart`, `lib/app/app_undo_listener.dart`, `lib/app/widgets/undo_message.dart`, `lib/app/widgets/app_gate.dart`, `lib/app/certificate_undo_listener.dart`, `lib/app/widgets/certificate_undo_message.dart` (needs: T046)

## B3. Polish, Matrix, Docs, Slice B Review, Verification & Handoff

- [X] T048 [P] Extend `ui_matrix_test.dart` with Notes screens & dialogs (Notes list with rows & draft banner, empty state, Reading view with formatted body & dates, New/Edit Editor with toolbar & `Type` selector, `NoteLinkDialog`, multi-select bar, open `SwipeToDelete` row, batch delete dialog, Undo snackbar) across Light/Dark x EN/AR x `320px` narrow width x `2.0x` text scale with zero clipping/overflow/unthemed surfaces and Western digits (`0-9`) + Arabic months (`SC-006`) — `test/app/ui_matrix_test.dart` (needs: T047)
- [X] T049 [P] Extend `notes_flow_test.dart` with full Edit + Restart + Draft-cleanup + Offline flow verification (`NO-04`, `SC-002`, `SC-003`, `SC-004`, `SC-005`, `SC-007`) — `test/app/notes_flow_test.dart` (needs: T047)
- [X] T050 [P] Author `notes.md` and update `home.md`, `certificates.md` (noting promoted `lib/shared/` dependencies), and `README.md` (feature list / structure) — `lib/features/notes/notes.md`, `lib/features/home/home.md`, `lib/features/certificates/certificates.md`, `README.md` (needs: T047)
- [X] T051 Run Phase 05 final checks & staging builds: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (report exact pass/fail counts across unit, widget, DB, matrix, and app-flow suites), and staging builds (`flutter build apk --debug --flavor staging` and `flutter build ios --debug --no-codesign --flavor staging` where toolchain allows) — whole project / `build/` output (needs: T048, T049, T050)
- [X] T052 Run `code-reviewer` on the Slice B diff (Phase 05 exit gate); fix CRITICAL/HIGH findings (R14, max 2 rounds) and re-run `T051` after fixes — Slice B diff (needs: T051)
- [X] T053 Phase 06 verification (`qa-verifier`): run DoD project-rule sweep (layer direction, zero cross-feature imports between `notes` and `certificates`, `lib/shared/` imports zero features, zero inline tokens/strings, zero network calls or secrets, resources/controllers/recognizers disposed, zero `print`/`debugPrint`/temp files), verify `quickstart.md` checks, and write `verification.md` logging device-only items (live OS force-kill mid-edit, physical device browser launch, OS backup/restore, physical device run) as **pending device QA** — `specs/003-notes/verification.md` (needs: T052)
- [X] T054 Phase 07 handoff (`context-registrar`): update `feature_context.md`, mark `FEAT-003` `done` in `feature_catalog.json`, finalize `WI-0004-notes.md` (§4, §5, §6, §8 coverage matrix & verification summary), and update `summary.md` — `specs/003-notes/feature_context.md`, `specs/feature_catalog.json`, `specs/work_ledger/work_items/WI-0004-notes.md`, `specs/work_ledger/summary.md` (needs: T053)

**Checkpoint B**: Phase 05 format, analyzer, full test suite, staging builds, and `code-reviewer` (zero open CRITICAL/HIGH) complete before Phase 06 `verification.md` DoD sweep (`T053`) and Phase 07 registry handoff (`T054`).

---

## Dependencies & Execution Order

- **Slice A**: `A1` (`T001`–`T003`, parallel) + `A2` DB/Domain start (`T004`, `T006`–`T008`, `T011`, parallel) -> `T005`, `T009`->`T010`, `T012`->`T013` -> `T014`->`T015`->`T016`->`T017` -> `A3` US6 (`T018`/`T019`->`T020`) -> `A4` US2 (`T021`/`T022`->`T023`->`T024`) -> `A5` US1 (`T025`/`T026`->`T029`; `T027`->`T028` -> `T030`) -> `A6` US3 (`T031`/`T032`->`T033`->`T034`) -> `A7` (`T035`->`T036`->`T037`).
- **Slice B** (blocked on `T037`): `B1` US4 (`T038`/`T039`->`T040`) + `B2` US5 (`T041`/`T042` parallel -> `T043`/`T044` -> `T045` -> `T046` -> `T047`) -> `B3` Polish/Verify/Handoff (`T048`/`T049`/`T050`, parallel -> `T051` -> `T052` -> `T053` -> `T054`).
- Tasks sharing `.arb` files, `service_locator.dart`, `app_routes.dart`, `app_router.dart`, `test/support/app_harness.dart`, `note_detail_page_test.dart`, or `notes_flow_test.dart` are strictly serialized via `needs:`. No dependency cycles.

---

## Coverage Matrix

| Requirement / Decision ID | Task IDs |
|---|---|
| `NO-01.1` | T025, T026, T029, T030, T035 |
| `NO-01.2` | T011, T012, T025, T026, T029, T030, T035 |
| `NO-01.3` | T011, T013, T025, T026, T029, T030 |
| `NO-01.4` | T011, T012, T014, T015, T025, T026, T035 |
| `NO-01.5` | T014, T015, T025, T030, T035, T049, T053 |
| `NO-01.E1` | T011, T012, T025, T026, T027, T028, T030 |
| `NO-01.E2` | T010, T011, T012, T025, T026, T030 |
| `NO-01.E3` | T011, T013, T026, T030 |
| `NO-01.E4` | T011, T013, T025, T026, T029, T030 |
| `NO-01.E5` | T011, T014, T025, T029 |
| `NO-01.E6` | T025, T026, T029, T030 |
| `NO-01.E7` | T014, T025, T026, T029, T030, T035 |
| `NO-01.E8` | T010, T014, T015, T025, T026, T029, T030 |
| `NO-01.E9` | T025, T030, T035, T053 |
| `NO-01.E10` | T014, T015, T021, T022, T024, T025, T034, T035 |
| `NO-01.E11` | T025, T026, T029, T030 |
| `NO-02.1` | T011, T012, T014, T015, T021, T022, T024, T035 |
| `NO-02.2` | T001, T014, T015, T021, T022, T023, T024, T035 |
| `NO-02.3` | T021, T022, T024 |
| `NO-02.E1` | T021, T022, T024 |
| `NO-02.E2` | T004, T014, T015, T021, T022, T024 |
| `NO-02.E3` | T011, T012, T022, T024 |
| `NO-02.E4` | T011, T012, T022, T024 |
| `NO-02.E5` | T014, T015, T022 |
| `NO-02.E6` | T014, T015, T021, T022, T023, T024, T035 |
| `NO-02.E7` | T014, T021, T022, T024, T035 |
| `NO-03.1` | T011, T012, T027, T028, T031, T032, T034, T035 |
| `NO-03.2` | T007, T013, T027, T028, T031, T032, T034, T035, T053 |
| `NO-03.3` | T001, T014, T015, T031, T032, T033, T034, T035 |
| `NO-03.E1` | T027, T028, T032, T034 |
| `NO-03.E2` | T007, T031, T032, T033, T034 |
| `NO-03.E3` | T035, T053 |
| `NO-03.E4` | T010, T014, T031, T032, T033, T034 |
| `NO-03.E5` | T031, T032, T034 |
| `NO-03.E6` | T031, T032, T033, T034 |
| `NO-04.1` | T038, T039, T040, T049 |
| `NO-04.2` | T014, T015, T038, T039, T040, T049 |
| `NO-04.3` | T038, T039, T040, T049 |
| `NO-04.E1` | T027, T028, T039, T040 |
| `NO-04.E2` | T038, T039, T040 |
| `NO-04.E3` | T038, T039, T040 |
| `NO-04.E4` | T011, T038, T040 |
| `NO-04.E5` | T038, T039, T040 |
| `NO-04.E6` | T014, T038, T039, T040, T049, T053 |
| `NO-04.E7` | T014, T038, T040 |
| `NO-05.1` | T014, T015, T041, T043, T044, T045, T046, T047 |
| `NO-05.2` | T014, T015, T041, T042, T043, T044, T045, T046, T047 |
| `NO-05.E1` | T043, T045 |
| `NO-05.E2` | T043, T045, T046 |
| `NO-05.E3` | T014, T015, T041, T044, T046, T047, T049 |
| `NO-05.E4` | T014, T041, T044, T046, T047 |
| `NO-05.E5` | T041, T044, T046, T047 |
| `NO-05.E6` | T041, T044, T046, T047 |
| `NO-05.E7` | T042, T043, T045 |
| `NO-05.E8` | T010, T043, T045 |
| `NO-05.E9` | T014, T015, T046 |
| `HOME-NO.1` | T006, T015, T018, T019, T020, T035 |
| `HOME-NO.2` | T019, T020, T035 |
| `HOME-NO.3` | T018, T019, T020, T046 |
| `HOME-NO.4` | T018, T019, T020 |
| `FR-001` | T010, T011, T012, T013, T025, T026, T029, T030 |
| `FR-002` | T004, T005, T014, T015, T049, T053 |
| `FR-003` | T014, T015, T025, T029, T030, T035, T038, T040, T049, T053 |
| `FR-004` | T014, T015, T041, T044, T046, T047 |
| `FR-005` | T014, T025, T046, T047 |
| `FR-006` | T005, T053 |
| `FR-007` | T035, T046, T047, T053 |
| `FR-008` | T007, T013, T032, T053 |
| `FR-009` | T003, T008, T022, T032, T043, T048 |
| `FR-010` | T014, T015, T019, T020, T022, T024, T043, T045, T046, T047 |
| `SC-001` | T035, T053 |
| `SC-002` | T004, T014, T035, T049, T053 |
| `SC-003` | T014, T035, T049, T053 |
| `SC-004` | T041, T046, T049 |
| `SC-005` | T011, T014, T025, T038, T049 |
| `SC-006` | T002, T003, T030, T048, T053 |
| `SC-007` | T049, T053 |
| `D1` | T014, T015, T022, T024, T031, T034 |
| `D2` | T011, T012, T022, T024 |
| `D3` | T011, T012, T014, T025, T038 |
| `D4` | T011, T013, T025, T026, T029, T030 |
| `D5` | T011, T038, T039, T040 |
| `D6` | T011, T012, T013, T025, T026, T029, T030 |
| `D7` | T003, T008, T032, T034 |
| `D8` | T027, T028, T032, T034, T039, T040 |
| `D9` | T025, T026, T029, T030, T038, T039, T040 |
| `D10` | T014, T015, T022, T024, T025, T029, T030, T035, T038, T040, T049 |
| `D11` | T009, T010, T043, T045 |
| `D12` | T003, T042, T043, T045 |
| `D13` | T003, T041, T043, T044, T045, T046, T047 |
| `D14` | T018, T019, T020, T035, T046 |
| `D15` | T003, T008, T011, T012, T014, T022, T025, T032, T038, T046 |
| `D16` | T021, T023, T025, T029, T031, T033, T041, T044 |
| `U5` | T001, T014, T022, T024, T032, T034 |
| `U6` | T011, T022, T024, T032, T034 |
| `U7` | T011, T014, T025, T030, T038, T040, T049 |
| `U8` | T010, T042, T043, T045, T046, T047 |
| `U9` | T019, T020, T043, T045 |
| `UI matrix (Light/Dark x EN/AR, 320px, 2.0x text, Western digits)` | T003, T008, T022, T030, T032, T048, T053 |
| `Feature & Project Docs (notes.md, home.md, certificates.md, README.md)` | T050 |
| `Registry (feature_context.md, feature_catalog.json, WI-0004, summary.md)` | T054 |
| `DoD checks (format, analyze, test, staging builds, code-reviewer, quickstart.md / verification.md)` | T036, T037, T051, T052, T053 |
