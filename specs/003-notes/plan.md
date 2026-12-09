# Implementation Plan: Notes

**Branch**: `003-notes` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md) | **Work item**: `WI-0004`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [quickstart.md](quickstart.md)

## Summary

Notes are permanent on-device records stored in the shared SQLite database (`my_hub.db`, forward-only migration 2) alongside auto-saved drafts (`new` and per-note `edit:<id>`). The feature is self-contained in `lib/features/notes/` (`domain`, `data`, `presentation`), exposing only `NoteCount` (`lib/shared/note_count/`) for Home. Existing patterns are preserved (`get_it`, `go_router`, `flutter_bloc`, `Result`/`Failure`, `data -> domain <- presentation`), with **zero new pub packages** and **zero platform permission or native config changes**.

## Technical Context

- **Language/Version**: Dart 3.13.2, Flutter (`pubspec.yaml` `sdk: ^3.13.2`).
- **Dependencies**: Existing only (zero new packages; custom pure-Dart Markdown parser/formatter/renderer for the 6 constructs).
- **Storage**: Shared SQLite file `<support>/hub/db/my_hub.db` via `AppDatabase` (`sqflite_common_ffi`) adding migration 2 (`notes`, `note_tags`, `note_drafts`).
- **Testing**: `flutter_test`, hand-written fakes (`test/support/`), real SQLite via `sqflite_common_ffi` including v1 → v2 migration tests.
- **Platforms**: Android and iOS (`INTERNET` & `USE_BIOMETRIC` unchanged; `url_launcher` external links require no new queries or plist keys).
- **Scale**: One owner, tens to hundreds of notes; full list loaded synchronously from local SQLite without pagination.
- **Constraints**: Offline-first (`U2`); EN/AR × Light/Dark × narrow width × 2.0x text scale; Western digits (`0-9`) in Arabic (`useWesternDigits()`).

## Constitution Check

**No active constitution**: `.specify/memory/constitution.md` is still the unfilled template; no project mistakes log exists. Checked against all project rules (`CLAUDE.md`, `specs/project_profile.md`, `002-certificates` architecture) and workflow §6:

| Rule | Result |
|---|---|
| Layer direction (`presentation -> domain <- data`, domain pure Dart) | Pass |
| No cross-feature imports (`notes` and `certificates` never import each other; `shared` never imports a feature; `lib/app` & `lib/navigation` compose) | Pass |
| Existing state (`flutter_bloc`), DI (`get_it`), routing (`go_router`) | Pass |
| R5 gates: new dependency, DB migration, platform permission, non-additive shared changes | Pass with user approvals listed under **R5 Items for User Approval** |
| Strings in both `app_en.arb` and `app_ar.arb`; design tokens only; EN/AR × Light/Dark | Pass by design |
| No secrets; no network calls; network logging untouched | Pass |

No exceptions; **Complexity Tracking** is empty.

## Structure Decision

```text
lib/
├── app/
│   ├── app.dart                                (+ NoteDeletionCubit, AppUndoListener)
│   ├── app_undo_listener.dart                  (replaces certificate_undo_listener.dart; coordinates Certs + Notes Undo)
│   ├── widgets/
│   │   ├── app_gate.dart                       (+ NoteDeletionCubit.clear() on Reset)
│   │   └── undo_message.dart                   (replaces certificate_undo_message.dart; parameterized message)
│   └── di/service_locator.dart                 (+ Notes data, use cases, holders, optional test overrides)
├── handlers/database/app_schema.dart           (+ migration 2: _createNotes)
├── navigation/
│   ├── app_routes.dart                         (+ notes, noteNew, note(id), noteEdit(id, {focusBody}))
│   └── app_router.dart                         (+ HomeNotesCubit on Home, nested /notes routes)
├── shared/
│   ├── link_opener/                            (promoted from features/certificates/)
│   ├── note_count/domain/note_count.dart       (new minimal count interface for Home)
│   ├── utils/                                  (promoted typed_text_direction.dart, date_format.dart)
│   └── widgets/                                (promoted generic UI: swipe_to_delete, discard_changes_dialog, tag_pill, tag_editor, saved_snack_bar, storage_full_banner, form_field_label, app_card, app_text_input, inline_problem, item_gone)
├── features/
│   ├── home/presentation/
│   │   ├── bloc/home_notes_{cubit,state}.dart
│   │   └── widgets/{home_notes_row,home_areas_section}.dart
│   └── notes/
│       ├── notes.md
│       ├── domain/{entities,repositories,usecases}/
│       ├── data/{models,datasources,repositories}/
│       └── presentation/{bloc,pages,widgets}/
└── utils/{assets/app_assets_icons.dart,style/app_dimensions.dart}
assets/icons/star-filled.svg
```

### Reuse Evidence (all files opened and inspected)

| Existing file / component | How reused |
|---|---|
| `lib/core/result.dart`, `lib/core/clock.dart` | `Result`/`Failure`/`FailureKind` (no new enum values needed) and `Clock` for timestamps & 5 s Undo timer |
| `lib/handlers/database/app_database.dart` | Shared `my_hub.db`, `AppDatabase.open()`/`delete()`, sidecar & corrupt-DB protection |
| `lib/shared/local_data/data/repositories/local_data_repository_impl.dart`, `startup_cleanup.dart`, `erase_app_data.dart` | `EraseAppData` already deletes `my_hub.db`, wiping all notes, deleted notes, and drafts atomically |
| `lib/features/certificates/domain/repositories/link_opener.dart`, `link_opener_gateway.dart` | Promoted to `lib/shared/link_opener/` and shared by `OpenVerificationLink` and `OpenNoteLink` |
| `lib/features/certificates/presentation/widgets/` (`SwipeToDelete`, `showDiscardChangesDialog`, `TagPill`, `CertificateTagEditor`, `savedSnackBar`, `StorageFullBanner`, `FormFieldLabel`, `CertificateCard`, `CertificateTextInput`, `CertificateProblem`, `CertificateGone`, `typedTextDirection`, `formatCertificateDate`) | Promoted to `lib/shared/widgets/` & `lib/shared/utils/` (zero certificate domain dependencies) and reused across Notes list, Reading view, Editor, and Draft banner |
| `lib/shared/widgets/` (`AppPage`, `CommandHeader`, `AppEmptyState`, `AppBadge`, `AppIcon`, `ShimmerContainer`, `StoredDataError`, `SectionCaption`, `showDestructiveConfirm`) | Reused directly across Home, Notes list, Reading view, Editor, and batch delete confirmation |
| `lib/utils/assets/app_assets_icons.dart` | Already contains `fileText`, `inbox`, `star`, `pencil`, `trash2`, `x`, `heading`, `bold`, `italic`, `list`, `listOrdered`, `link2`, `chevronRight`, `circleAlert`, `triangleAlert` (only `starFilled` added) |
| `lib/app/app_locale.dart` | `useWesternDigits()` already enforces `0-9` on Arabic dates |

## State Decision

Using `flutter_bloc` + `equatable`, matching `flutter-state-management-selector` and `002-certificates` ([contracts/interfaces.md](contracts/interfaces.md)):

| Holder | Choice & Reason |
|---|---|
| `HomeNotesCubit` | **Cubit** — subscribes to `NoteCount.watch()` and maps counts to Home display states (`load()` retry); mirrors `HomeCertificatesCubit`. |
| `NotesListCubit` | **Cubit** — displays list + active draft banner (`WatchNotes` + `WatchNoteDrafts`), plus simple commands (`toggleFavorite`, selection set toggles, `discardDraft`). Search and filter/sort are deferred out of MVP (`U9`). |
| `NoteDetailCubit` | **Cubit** — read-only display reacting to `WatchNotes()` + single-step actions (`toggleFavorite`, `openLink`); mirrors `CertificateDetailCubit`. |
| `NoteFormBloc` | **Bloc** — rich interactive form with `Write`/`Preview` mode switching, 6 formatting toolbar transforms, `Type`/`Tags` events, coalescing draft auto-save, `Save`/`Back` auto-save vs `Cancel` discard flows, and `AppLifecycleListener` background flush; mirrors `CertificateFormBloc`. |
| `NoteDeletionCubit` | **Cubit** (app-wide in `MyHubApp`) — single/batch soft-delete command, 5 s Undo timer surviving navigation and App lock, failed-Undo retry; mirrors `CertificateDeletionCubit`. |

## Routing

Nested under `AppRoutes.home` in `lib/navigation/app_router.dart` ([contracts/ui-and-l10n.md](contracts/ui-and-l10n.md)). `appRedirect` needs no changes.

| Route | Screen | Navigator |
|---|---|---|
| `/notes` | `NotesListPage` | Home branch (bottom tabs shown) |
| `/notes/new` (declared before `:id`) | `NoteFormPage` (new + `'new'` draft) | Root (no bottom tabs) |
| `/notes/:id` | `NoteDetailPage` | Home branch (bottom tabs shown) |
| `/notes/:id/edit` (`?focus=body`) | `NoteFormPage` (edit + `'edit:<id>'` draft) | Root (no bottom tabs) |

## New Tokens, Routes, Keys & Localization

- **Tokens**: `AppSizes.notePreviewMinHeight = 140` (`lib/utils/style/app_dimensions.dart`). Existing `AppPalette`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppMotion` tokens reused unchanged.
- **Asset**: `assets/icons/star-filled.svg` + `AppAssetsIcons.starFilled` in `AppAssetsIcons.all`.
- **Routes**: `AppRoutes.notes`, `noteNew`, `note(id)`, `noteEdit(id, {focusBody})`.
- **Persistence**: Migration 2 tables `notes`, `note_tags`, `note_drafts` in `my_hub.db`; no new preference/secure keys, endpoints, or env vars.
- **L10n**: All 34 new EN + AR keys listed in [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), reusing 36 existing keys from `app_en.arb` / `app_ar.arb`.

## New Dependencies

**None.** Zero pub packages added.

## Platform Impact

**None.** No Android/iOS permissions, manifest `<queries>`, `Info.plist` entries, Gradle/Xcode settings, backup rules, or native code changes required. `<support>/hub/db/my_hub.db` is already covered by existing device backup rules (`FR-006`).

## Shared-Module & Sibling Changes (R5 Items for User Approval)

| Change | Kind | Reason |
|---|---|---|
| Append migration 2 (`_createNotes`) to `lib/handlers/database/app_schema.dart` | **R5 (DB schema)** | Adds `notes`, `notes_listing`, `note_tags`, `note_drafts` to `my_hub.db` (forward-only) |
| Promote `LinkOpener` + `DeviceLinkOpener` from `features/certificates/` to `lib/shared/link_opener/` | **R5 (shared promotion)** | Reused by both Certificates and Notes without cross-feature imports |
| Promote 13 generic UI widgets/utils from `features/certificates/presentation/widgets/` to `lib/shared/widgets/` & `lib/shared/utils/` (`SwipeToDelete`, `DiscardChangesDialog`, `TagPill`, `TagEditor`, `SavedSnackBar`, `StorageFullBanner`, `FormFieldLabel`, `AppCard`, `AppTextInput`, `InlineProblem`, `ItemGone`, `typedTextDirection`, `formatShortDate`) | **R5 (shared promotion / sibling imports)** | Eliminates duplication across Certificates and Notes; Certificates behavior unchanged |
| Refactor `lib/app/certificate_undo_listener.dart` + `certificate_undo_message.dart` into `lib/app/app_undo_listener.dart` + `undo_message.dart`; update `AppGate` (`app_gate.dart`) to also clear `NoteDeletionCubit` on Reset | **R5 (non-additive app layer)** | Coordinates Certificates and Notes Undo offers on the single `ScaffoldMessenger` without ping-pong; clears Note Undo on Reset |
| Update `HomePage` (`lib/features/home/`) & `AppRoutes.home` (`app_router.dart`) to add `HomeNotesRow` below `HomeCertificatesRow`, coordinate `"Nothing here yet"` across both counts, and render single `StoredDataError` | **R5 (non-additive home)** | Delivers `HOME-NO.1`–`HOME-NO.4` and `D14` |
| Update `test/handlers/database/app_database_test.dart` (version 2 + rename test helper `_createNotes` -> `_createDummyNext`), `test/features/home/home_page_test.dart`, and `test/support/` (`app_harness.dart`, `certificate_fakes.dart`) | **R5 (shared test infra)** | Aligns DB version test with migration 2, tests Home with both areas, and registers `FakeNotes`/`FakeLocalData` |
| Add `lib/shared/note_count/`, `AppSizes.notePreviewMinHeight`, `assets/icons/star-filled.svg`, `AppRoutes.notes*`, DI optional params, `.arb` keys | Additive | Standard feature wiring |

## Implementation Slices

1. **Slice A — Storage, Domain, List, Add, Drafts, Read & Home**:
   Database migration 2 + v1→v2 migration test; `NoteCount`, promoted `LinkOpener` & shared widgets/utils, `star-filled.svg`; Notes domain entities (`Note`, `NoteDraft`, `NoteType`, `NoteMarkdown` parser/extractor/transforms), repositories & use cases; `NoteLocalDatasource`, `NoteRowModel`, `NoteRepositoryImpl`, `NoteDraftRepositoryImpl`, `NoteCountImpl`; `HomeNotesCubit` + `HomeNotesRow` + `HomeAreasSection`; `NotesListCubit` + `NotesListPage` (`UnsavedDraftBanner`, `NoteRow` with 2-line preview & favorite star toggle); `NoteDetailCubit` + `NoteDetailPage` (formatted body, link taps, favorite star, dates); `NoteFormBloc` + `NoteFormPage` (Add mode, 6-button toolbar, `Write`/`Preview`, `LinkDialog`, Type, Tags, auto-title, draft auto-save + background flush, storage-full banner); DI, routes, l10n, tests.
2. **Slice B — Edit, Back-Save/Cancel-Discard, Delete, Multi-Select, Undo, Reset & Polish**:
   `NoteFormPage` & `NoteFormBloc` Edit mode (body tap-to-edit focus, `Back` auto-save, `Cancel` discard confirmation, both-empty guard, unchanged no-op, edit draft resume/clear); `NoteDeletionCubit` + `AppUndoListener` + `AppGate` Reset clearing; swipe-to-delete + long-press multi-select batch delete (`NO-05.E1`, `NO-05.E7`) + 5 s Undo across navigation/lock/Home + draft cleanup on delete; `ui_matrix_test.dart` Notes sweep (Light/Dark × EN/AR × 320px × 2.0x text), app flow tests, `notes.md` / `home.md` / `README.md` doc updates.

## Requirement Map

| Spec IDs | Plan / Contract Coverage |
|---|---|
| `NO-01.1`–`5`, `E1`–`E11`, `FR-001`, `FR-003` | `NoteFormBloc`, `NoteFormPage`, `NoteMarkdown`, `NoteLinkDialog`, `NoteDraftRepository`, `StorageFullBanner` |
| `NO-02.1`–`3`, `E1`–`E7`, `FR-010` | `NotesListCubit`, `NotesListPage`, `NoteRow`, `UnsavedDraftBanner`, `NoteLocalDatasource.readVisible`, `StoredDataError` |
| `NO-03.1`–`3`, `E1`–`E6`, `FR-008` | `NoteDetailCubit`, `NoteDetailPage`, `NoteMarkdownView`, `OpenNoteLink`, `ItemGone` |
| `NO-04.1`–`3`, `E1`–`E7` | `NoteFormBloc` edit mode, `PopScope` Back-save vs Cancel-discard, link-vs-body gesture handling |
| `NO-05.1`–`2`, `E1`–`E9`, `FR-004` | `NoteDeletionCubit`, `AppUndoListener`, `SwipeToDelete`, multi-select in `NotesListCubit`, transactional draft cleanup |
| `HOME-NO.1`–`4` | `HomeNotesCubit`, `HomeNotesRow`, `HomeAreasSection`, `NoteCountImpl` |
| `FR-002`, `FR-005`, `FR-006`, `FR-007`, `FR-009` | SQLite durability, `EraseAppData`, backup scope, `AppGate` lock preservation, EN/AR `.arb` + Western digits |
| `SC-001`–`007`, UI matrix | Test plan & `quickstart.md` |

## Test Plan

| Layer | Planned Tests |
|---|---|
| Domain | `NoteDraft` limits (80-char title, 8 tags, `#` stripping, duplicates), `NoteMarkdown` parsing (all 6 constructs + nested bold/italic + unmatched markers + invalid link schemes), `autoTitleOf` (60 chars, strips markers, emoji/Arabic), `plainTextPreview`, toolbar transforms, `ValidateNote`, `ValidateNoteLink`. |
| Data (`sqflite_common_ffi`) | Schema v2 creation + v1→v2 upgrade keeping existing Certificates data; CRUD, `updated_at DESC, created_at DESC, id DESC` tie-break (`NO-02.E5`), `setFavorite` preserves `updated_at`, soft-delete & restore (`NO-05.E3`), batch delete clears edit drafts (`NO-05.E9`), `note_drafts` tie-break (`NO-01.E10`, `D10`), `storageFull` & `storageUnreadable` mapping, corrupt DB kept byte-for-byte, `EraseAppData` removes all notes & drafts. |
| State | `HomeNotesCubit`, `NotesListCubit` (load, favorite optimistic + revert, multi-select, draft discard, delete prune), `NoteDetailCubit` (load, favorite, link fail, gone), `NoteFormBloc` (new + edit drafts, coalescing auto-save, `Save`/`Back`/`Cancel`, storageFull, concurrent save guard), `NoteDeletionCubit` (single/batch Undo, expiry, replacement, failed Undo retry). |
| Widget | `NotesListPage` (rows, 2-line preview, empty body omission, `+N` tags, star toggle without opening/reordering, swipe LTR/RTL, multi-select bar & Back exit, draft banner `Continue`/`Discard` dialog), `NoteDetailPage` (link vs body tap, dates, empty body, gone), `NoteFormPage` (Write/Preview, toolbar, Link dialog, Back save vs Cancel discard, autofocus), `HomePage` (both rows, coordinated empty state, error), `ui_matrix_test.dart` Notes sweep (Light/Dark × EN/AR × 320px × 2.0x text + Western digits). |
| App flow | End-to-end write/draft-survives-relaunch/edit/favorite/link/multi-delete/5 s Undo across navigation, Home & App lock; Reset erases notes & drafts; existing Certificates & database tests remain green. |

**Profile DoD checks**: `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test`, staging builds for Android & iOS where toolchain allows, and `ui_matrix_test.dart`. Device-only behaviors (live OS kill during edit, physical system browser launch, backup/restore) are logged in `quickstart.md` as **pending device QA**.

## Risks & Open Questions

- **Risks**: Sibling Certificates widget imports shift during `shared/` promotion (mitigated by preserving identical signatures/behavior and running the full Certificates test suite); `PopScope` Back-save vs `Cancel` discard interaction with `NoteFormBloc` draft auto-save (mitigated by coalescing single-flight writer + awaiting flush before save/discard).
- **Open questions for user**: None blocking — only explicit **R5 approvals** listed in *Shared-Module & Sibling Changes* above before Phase 05 implementation begins.

## Documentation & Registry Deliverables

- Plan artifacts (Phase 03): `specs/003-notes/{plan,research,data-model,quickstart}.md`, `specs/003-notes/contracts/{interfaces,ui-and-l10n}.md`.
- Proposed for `context-registrar`: `specs/003-notes/feature_context.md`, `specs/feature_catalog.json` (`FEAT-003` status `in_progress`), `WI-0004-notes.md` §4/§5/§6.1.
- Code/doc updates in Phase 05: `lib/features/notes/notes.md`, `lib/features/home/home.md`, `lib/features/certificates/certificates.md` (updated shared dependency note), `README.md` (if structure/feature list updated).

## Complexity Tracking

None.
