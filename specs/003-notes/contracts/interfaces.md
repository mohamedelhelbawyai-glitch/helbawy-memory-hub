# Contracts: interfaces and state

In `lib/features/notes/domain/` unless noted.

## Shared Interfaces

```dart
// lib/shared/note_count/domain/note_count.dart
abstract interface class NoteCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means notes cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}

// lib/shared/link_opener/domain/repositories/link_opener.dart (promoted from features/certificates)
abstract interface class LinkOpener {
  Future<Result<void>> open(Uri link);
}
```

## Notes Repositories & Use Cases

```dart
abstract interface class NoteRepository {
  Stream<void> get changes;
  Future<Result<List<Note>>> list();              // visible, ordered by updatedAt DESC, createdAt DESC, id DESC
  Future<Result<int>> count();                    // visible count
  Future<Result<Note>> find(int id);              // deleted or absent: FailureKind.notFound
  Future<Result<int>> create(NoteDraft draft);    // resolves auto-title, clears 'new' draft atomically
  Future<Result<void>> update(int id, NoteDraft draft); // updates updatedAt, clears 'edit:$id' draft atomically
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}); // does NOT alter updatedAt
  Future<Result<void>> deleteMany(List<int> ids); // soft-deletes in 1 txn + clears edit drafts for ids
  Future<Result<void>> restoreMany(List<int> ids); // clears deleted_at in 1 txn; keeps timestamps/tags/favorite
}

abstract interface class NoteDraftRepository {
  Stream<void> get changes;
  Future<Result<NoteDraft?>> mostRecentDraft();   // active drafts only (note_id IS NULL or note visible)
  Future<Result<NoteDraft?>> findDraft(String draftKey);
  Future<Result<void>> saveDraft(NoteDraft draft);
  Future<Result<void>> deleteDraft(String draftKey);
}
```

Use cases (`lib/features/notes/domain/usecases/`):
- `LoadNotes(NoteRepository)`
- `GetNote(NoteRepository)`
- `WatchNotes(NoteRepository)`
- `ValidateNote()` -> returns `Set<NoteError>` (`NoteError.contentRequired`)
- `ValidateNoteLink()` -> returns `bool` (`http://` / `https://`, no whitespace, host contains `.`)
- `SaveNewNote(NoteRepository)`
- `UpdateNote(NoteRepository)`
- `SetNoteFavorite(NoteRepository)`
- `DeleteNotes(NoteRepository)` — defines `static const undoWindow = Duration(seconds: 5);`
- `RestoreNotes(NoteRepository)`
- `OpenNoteLink(LinkOpener)`
- `GetActiveNoteDraft(NoteDraftRepository)`
- `GetNoteDraft(NoteDraftRepository)`
- `SaveNoteDraft(NoteDraftRepository)`
- `DiscardNoteDraft(NoteDraftRepository)`
- `WatchNoteDrafts(NoteDraftRepository)`

`FailureKind` (existing enum in `lib/core/result.dart`): reuses `storageUnreadable`, `saveFailed`, `storageFull`, `notFound`, `actionFailed`, `resetFailed`.

## State Holders

| Holder | Pattern | States | Events / Methods |
|---|---|---|---|
| `HomeNotesCubit` (`features/home/`) | `Cubit` | `Initial`, `Loading`, `Empty`, `Loaded(count)`, `Error` | `load()` (subscribes to `NoteCount.watch()`, retry reloads) |
| `NotesListCubit` (`features/notes/`) | `Cubit` | `Initial`, `Loading`, `Empty(activeDraft?)`, `Loaded(notes, activeDraft?, selectedIds, actionFailureCount)`, `Error` | `load()`, `toggleFavorite(id)`, `enterSelection(id)`, `toggleSelection(id)`, `exitSelection()`, `discardDraft(draftKey)` |
| `NoteDetailCubit` (`features/notes/`) | `Cubit` | `Initial`, `Loading`, `Loaded(note, failedAction?, actionFailureCount)`, `NotFound`, `Error` | `load()`, `toggleFavorite()`, `openLink(Uri link)` |
| `NoteFormBloc` (`features/notes/`) | `Bloc` | `Loading`, `Editing(draft, mode, isNew, hasContent, hasChanges, showEmptyError, isSaving, saveFailure?, saveFailureCount, rejectedSaveCount)`, `Saved(noteId)`, `Discarded(returnNoteId?)`, `NotFound`, `LoadError` | `Started`, `TitleChanged`, `BodyChanged`, `ModeChanged`, `FormatApplied`, `TypeChanged`, `TagAdded`, `TagRemoved`, `FlushDraftRequested`, `SaveRequested`, `DiscardRequested` |
| `NoteDeletionCubit` (`features/notes/`, app-wide) | `Cubit` | `Idle(deleteFailureCount)`, `Pending(noteIds, deadline, offerId, undoFailureCount, deleteFailureCount)`, `Restored(noteIds, deleteFailureCount)` | `delete(List<int> noteIds)`, `undo()`, `expire()`, `clear()` |

### State & Behavior Invariants

1. **List & Multi-select (`NotesListCubit`)**:
   - Subscribes to both `WatchNotes()` and `WatchNoteDrafts()` so list items and the `"Unsaved draft"` banner stay live without stale state; background reloads keep visible rows until the new read completes.
   - `toggleFavorite(id)` is ignored while `isSelecting` (`NO-05.E7`) or while `id` already has an in-flight toggle (`D16`). Optimistically flips `isFavorite` on the row without changing list order; on `Failed`, reverts and increments `actionFailureCount` (`"Could not save. Try again."`, `NO-02.E6`).
   - `enterSelection(id)` sets `selectedIds = {id}`; `toggleSelection(id)` toggles `id` and exits selection mode automatically when `selectedIds` becomes empty (`NO-05.E7`).
   - Background reloads filter `selectedIds` to still-visible note IDs.
   - Multi-select delete confirmation (`NO-05.E1`): dismissing or tapping `Cancel` returns `false`, deletes nothing, and leaves `selectedIds` intact; only after a confirmed `delete(selectedIds)` returns `true` does the UI call `exitSelection()` (and if all notes were deleted, the repository reload transitions the list to `Empty`, `NO-05.E2`).
   - `discardDraft(draftKey)` calls `DiscardNoteDraft(draftKey)` after the user confirms `showDiscardChangesDialog` (`D10`); if it fails, increments `actionFailureCount`.

2. **Detail (`NoteDetailCubit`)**:
   - Subscribes to `WatchNotes()`. If a background change deletes the note, transitions to `NotFound` (`NO-03.E4`).
   - `toggleFavorite()` guards concurrent taps (`_isTogglingFavorite`); optimistically flips `isFavorite`; on `Failed`, reverts and emits `failedAction: NoteDetailAction.favorite`, incrementing `actionFailureCount` (`"Could not save. Try again."`, `NO-03.E6`).
   - `openLink(uri)` invokes `OpenNoteLink(uri)`; on `Failed`, emits `failedAction: NoteDetailAction.openLink` and increments `actionFailureCount` (`"Could not open the link."`, `NO-03.E2`).

3. **Editor (`NoteFormBloc`)**:
   - `NoteFormStartedEvent`:
     - If `noteId == null` (New): checks `GetNoteDraft('new')`. If present, pre-fills editor with that draft (setting `hasContent: draft.hasContent`); otherwise starts blank (`NoteType.idea`).
     - If `noteId != null` (Edit): loads `GetNote(noteId)` (`_opening = NoteDraft.of(note)`) and `GetNoteDraft('edit:$noteId')`. If note missing -> `NotFound` (best-effort deletes orphaned edit draft); if read fails -> `LoadError`; if draft present -> pre-fills with draft (`hasChanges = draft != _opening`, `hasContent = draft.hasContent`).
   - **Auto-save coalescing writer**:
     - Every field edit (`Title`, `Body`, `FormatApplied`, `Type`, `TagAdded`, `TagRemoved`) schedules a single-flight async persist operation (`_pendingPersist`): persists `'new'` only if `draft.hasContent` (otherwise deletes `'new'`), persists `'edit:$id'` only if `hasChanges` (otherwise deletes `'edit:$id'`).
     - `FlushDraftRequested` (triggered by `AppLifecycleListener` `onInactive` / `onHide`) ensures any pending draft write executes immediately (`NO-01.5`, `NO-04.6`).
     - `close()` sets `_isClosing = true` and **does not start new DB writes**, preventing `EraseAppData` Reset route disposal from recreating `my_hub.db`.
   - **Back vs Save vs Cancel (`D9`)**:
     - `SaveRequested` (used by `Save` / `Save changes` buttons AND `Back` / system back when dirty/non-empty):
       - Ignored while `isSaving` (`D16`).
       - Awaits any in-flight draft flush, cancels queued draft writes, validates `ValidateNote(draft)`.
       - If invalid (both Title and Body whitespace-empty): sets `showEmptyError: true` and increments `rejectedSaveCount` (no save, no deletion of existing note `D5`).
       - On Edit when `!hasChanges` and `SaveRequested` came from `Back` (already `canPop: true` in `PopScope`), exits immediately without touching `updatedAt` (`NO-04.E3`). If `Save changes` is tapped while `!hasChanges`, exits cleanly to Reading view (`NO-04.E3`, keeps `updatedAt` unchanged) — or saves if dirty (`NO-04.2`).
       - Otherwise emits `isSaving: true`, calls `SaveNewNote(draft.resolvedForSave())` or `UpdateNote(id, draft.resolvedForSave())` (which clears the DB draft atomically in the same transaction!).
       - On `Success`: sets `_isSettled = true`, emits `NoteFormSavedState(noteId)`.
       - On `notFound` (note deleted while editing): emits `NoteFormNotFoundState()`.
       - On `storageFull` / `saveFailed`: sets `isSaving: false`, keeps editor & draft intact, emits `saveFailure` & `saveFailureCount + 1` (`NO-01.E8`, `NO-04.E7`).
     - `DiscardRequested` (used by `Cancel -> Discard` confirmation or leaving empty New / clean Edit):
       - Awaits in-flight draft flush, deletes draft key (`'new'` or `'edit:$id'`), sets `_isSettled = true`, emits `NoteFormDiscardedState(noteId)`.

4. **Deletion & App-level Undo (`NoteDeletionCubit` + `AppUndoListener` + `AppGate`)**:
   - `delete(List<int> noteIds)`: guarded by `_isDeleting` (`D16`). Calls `DeleteNotes(noteIds)`. On `Failed`, increments `deleteFailureCount` and preserves any active Undo offer. On `Success`, starts 5 s `Timer(DeleteNotes.undoWindow, expire)` and emits `Pending` with monotonic `offerId`.
   - `undo()`: guarded by `_isRestoring` (`D16`). Checks `_clock().isBefore(offer.deadline)` (else `expire()`). Calls `RestoreNotes(offer.noteIds)`. On `Failed`, re-offers fresh 5 s window with `undoFailureCount + 1` (`NO-05.E6`). On `Success`, emits `Restored(offer.noteIds)`.
   - `AppUndoListener` (in `lib/app/app_undo_listener.dart`, replacing `CertificateUndoListener`):
     - Coordinates `CertificateDeletionCubit` and `NoteDeletionCubit` so only one Undo snackbar is active at a time (`_announced` tracking + clearing the older cubit when the other enters a new `Pending` state — zero `ScaffoldMessenger` ping-pong).
     - Hides snackbar while locked; resumes remaining countdown on unlock (`NO-05.E5`); restores behind `"Saved"` or transient error snackbars if remaining time > 0.
     - On Certificate Undo success while browsing: navigates to `AppRoutes.certificate(id)`.
     - On Note Undo success: **stays on current screen** (Notes list, Home, Settings, etc.) (`NO-05.E3`, `NO-05.E5`, `D13`).
   - `AppGate`: clears both `CertificateDeletionCubit` and `NoteDeletionCubit` on `AppLockEraseEvent` Reset.

## DI Order (`lib/app/di/service_locator.dart`)

Handlers (`AppDatabase`, `StartupCleanup`) -> `NoteLocalDatasource` -> `NoteRepositoryImpl`, `NoteDraftRepositoryImpl`, `NoteCountImpl`, `DeviceLinkOpener` -> Note use cases -> Note state holders (`HomeNotesCubit`, `NotesListCubit`, `NoteDetailCubit`, `NoteFormBloc`, `NoteDeletionCubit`).

`registerDependencies` adds optional test fakes:
`NoteRepository? notes`, `NoteDraftRepository? noteDrafts`, `NoteCount? noteCount`. (`LinkOpener? linkOpener` is already present.)
