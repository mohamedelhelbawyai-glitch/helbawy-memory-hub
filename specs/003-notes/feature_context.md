# Feature: Notes (FEAT-003)

> Short form of the feature context. Behaviour is defined in `spec.md`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | Completed 2026-12-09 (`WI-0004`); automated checks pass, device QA not run |
| Version | 1.0.0 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `quickstart.md`, `checklists/requirements.md`, `tasks.md`, `verification.md` |

Code context: `lib/features/notes/notes.md`.

## Overview and scope
The owner writes, formats (heading, bold, italic, bulleted list, numbered list, and `http://`/`https://` links with `Write`/`Preview` modes), browses, favorites (`★`/`☆`), reads (with tappable external links and Created/Updated dates), edits (Back auto-saves, Cancel prompts Discard), and deletes (swipe or long-press multi-select, single 5-second Undo) local notes (`NO-01` to `NO-05`), with auto-saved drafts surviving app backgrounding, locking, and close (`U7`), and reaches Notes from a `Notes` row on Home (`HOME-NO.1`–`HOME-NO.4`).

No account, backend, or API (`U2`). Out of scope: search, filter & sort, Home Quick Add / `+` tab / Favorites / Recently updated sections, `Settings > Recently Deleted` screen, Pin / `"Pinned"` heading (replaced by Favorite star per `U5`), file/image attachments, `LO-03`, `LO-04`; full list in `spec.md`.

## Screens and navigation
- **Home (`HomePage`)**: `HomeNotesRow` directly below `HomeCertificatesRow` with live non-deleted count; coordinates `"Nothing here yet"` across both counts (`D14`).
- **Notes list (`NotesListPage`)**: `UnsavedDraftBanner`, `NoteRow` (title, 2-line plain-text preview, `Updated at`, Type + up to 2 tags + `+N`, Favorite star `★`/`☆`), `SwipeToDelete`, long-press multi-select bar + batch delete (`NO-05.2`).
- **Reading view (`NoteDetailPage`)**: Type pill, `Notes` label, full title, wrapping tags, `Created` / `Updated` dates (`D7`), formatted body (`NoteMarkdownView`, link tap opens browser without entering edit mode `D8`), Favorite star, Edit, Delete, `ItemGone`.
- **Editor (`NoteFormPage`)**: `New note` / `Edit note`, Title (`n / 80`), Body (`Write` / `Preview` + 6-button toolbar + `LinkDialog`), Type (`Idea` / `Work` / `Personal`), Tags (0–8), `Save` / `Save changes`, `Cancel`, `DiscardChangesDialog`, `StorageFullBanner`.
- **Routes (`plan.md` *Routing*)**: `/notes`, `/notes/new`, `/notes/:id`, `/notes/:id/edit` (`?focus=body`) nested under `AppRoutes.home`.

## States and rules
Fields, validations, states, copy, and own decisions `D1`–`D16`: `spec.md`.
- Blank Title auto-generates from body's first non-empty line up to 60 characters (`NO-01.4`, `D3`); both Title and Body empty is rejected (`D4`, `D5`).
- Notes list is sorted by `updated_at DESC, created_at DESC, id DESC` (`D1`, `NO-02.E5`); `setFavorite` updates only `is_favorite` and never `updated_at`.
- New (`'new'`) and per-note Edit (`'edit:<id>'`) drafts auto-save continuously via coalescing single-flight writer + `AppLifecycleListener` flush; `close()` never writes drafts (protects Reset).
- Undo lasts 5 seconds across navigation and App lock; batch delete clears affected edit drafts atomically (`NO-05.E9`).
- Arabic screens use Western digits (`0-9`) and Arabic month names (`D15`).

## Data
Local and permanent in shared SQLite `my_hub.db` (`AppDatabase`, `sqflite_common_ffi`), adding forward-only migration 2 (`notes`, `notes_listing`, `note_tags`, `note_drafts`); zero new preference or secure keys. A damaged database is kept byte-for-byte (`storageUnreadable`), never shown as empty. `EraseAppData` deletes `my_hub.db` atomically on Reset (`FR-005`). Device backup includes notes; App lock remains excluded (`FR-006`). See `data-model.md`.

## Code structure
- Self-contained in `lib/features/notes/` (`domain`, `data`, `presentation`); Home uses only `lib/shared/note_count/` (`NoteCount`). No cross-feature imports between `notes` and `certificates`.
- Zero-dependency pure-Dart `NoteMarkdown` parser/extractor + `NoteMarkdownView` for the 6 formatting constructs (`A1`).
- State holders (`A5`): `HomeNotesCubit`, `NotesListCubit`, `NoteDetailCubit`, `NoteDeletionCubit` as Cubits; `NoteFormBloc` as Bloc.

## Dependencies, platform, and approved R5 items
- **Feature dependencies**: `FEAT-001`, `FEAT-002`.
- **New pub packages**: None (zero added).
- **Platform / permissions**: None (zero Android/iOS permission, manifest, `Info.plist`, backup rule, or native changes).
- **Approved R5 items (`U11`, 2026-12-09)**:
  1. Append migration 2 (`_createNotes`) in `lib/handlers/database/app_schema.dart`.
  2. Promote `LinkOpener` + `DeviceLinkOpener` from `features/certificates/` to `lib/shared/link_opener/`.
  3. Promote 13 generic UI widgets/utils from `features/certificates/presentation/widgets/` to `lib/shared/widgets/` & `lib/shared/utils/`.
  4. Refactor `certificate_undo_listener.dart` + `certificate_undo_message.dart` into `lib/app/app_undo_listener.dart` + `undo_message.dart`; update `AppGate` to clear `NoteDeletionCubit` on Reset.
  5. Update `HomePage` & `AppRoutes.home` to add `HomeNotesRow` below `HomeCertificatesRow`, coordinate `"Nothing here yet"`, and render single `StoredDataError`.
  6. Update shared test infrastructure (`test/handlers/database/app_database_test.dart`, `test/features/home/home_page_test.dart`, `test/support/`).

## Implementation decisions (Phase 05)
- Unified `AppUndoListener`: one Undo offer at a time; a new delete in one area clears the other's.
- Edits are ignored while a save runs; no draft write after save starts.
- An unreadable stored draft is never overwritten in-session.
- Back saves when there are changes and leaves cleanly otherwise; Cancel asks only when there are changes.
- Home areas section shows one `StoredDataError` and retries both cubits.

## Verification and known limits
- `flutter analyze` no issues; `flutter test` 625 passed, 0 failed; staging debug APK and iOS debug (no codesign) builds OK. See `verification.md`.
- Device QA not run: force-kill mid-edit, device browser launch, OS backup/restore, physical device run, Undo timing across a real suspend, toolbar keyboard behaviour.
- Accepted behaviours: an edit draft on a note is dropped when the note is deleted and is not restored by Undo; batch delete/restore is all-or-nothing; `IN()` chunking and constraint-code to `notFound` mapping left as is.

## Open items
- None in the workflow. Optional: run the device QA list above.

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 1.0.0 | 2026-12-09 | context-registrar | Phase 07 handoff: feature completed, verification and decisions recorded (`WI-0004`) |
| 0.1.0 | 2026-12-09 | context-registrar | Created after Phase 03 plan and R5 approval (`WI-0004`) |
