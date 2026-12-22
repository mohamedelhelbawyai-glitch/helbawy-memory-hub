# Contracts: Interfaces (domain, data, state holders)

Dart-like signatures. `Result<T>` and `Failure` are the existing `lib/core/result.dart`. Paths are under `lib/`.

## 1. Shared infrastructure

```dart
// shared/local_data/domain/data_changes.dart
final class DataChanges {
  Stream<void> get changes;      // broadcast
  void notify();                 // call after every committed write
}
```
The three datasources receive `DataChanges` and use it as their `changes` stream and for `notify()` (E1/E2). `FailureKind` gains: `backupWrongPasswordOrDamaged`, `backupNotABackup`, `backupFromNewerVersion`, `backupFailed`, `backupStorageFull`, `purgeFailed`, `restoreFailed`.

`FileStore` (additive, R5-11): `Future<List<String>> listAttachmentPaths()`, `Future<Stream<List<int>>> openRead(String relativePath)`, `Future<IOSink> openWrite(String relativePath)`, `Future<String> newAttachmentFolder()`.

## 2. entry_catalog

```dart
// domain/entities
enum EntryType { certificate, note, goal }
final class EntryRef { EntryType type; int id; }
final class IndexedEntry { EntryRef ref; String title; String preview; List<String> tags;
  bool isFavorite; DateTime createdAt; DateTime updatedAt; String? statusKey; }
final class SearchHit { IndexedEntry entry; List<TextRange> titleMatches; String previewText; List<TextRange> previewMatches; }
final class EntryGroup { EntryType type; List<SearchHit> hits; int get count; }

// domain/repositories
abstract interface class EntryCatalog {
  Stream<Result<List<IndexedEntry>>> watchIndex();            // non-deleted entries, re-emits on DataChanges
  Future<Result<List<String>>> tags();                        // distinct tags, most used spelling
}

// domain/usecases (pure unless noted)
class SearchText { String normalize(String text); }           // D2
class SearchEntries { List<EntryGroup> call(List<IndexedEntry> index, String query); } // >= 2 chars, groups in EntryType order, empty groups omitted
class FindEntriesByTag { List<EntryGroup> call(List<IndexedEntry> index, String tag); } // ignore case
class WatchEntryIndex { Stream<Result<List<IndexedEntry>>> call(); }
class WatchFavorites { Stream<Result<List<IndexedEntry>>> call({int limit = 4}); }   // updated desc
class SuggestTags { List<String> call(List<String> allTags, String typed, List<String> alreadyOnEntry); } // 5 max, D15
class ResolveTag { String call(List<String> allTags, String typed); }                 // existing spelling wins
```

## 3. list_query

```dart
enum SortField { title, created, updated, date }
enum SortDirection { ascending, descending }
final class ListSort { SortField field; SortDirection direction; }
enum ListId { certificates, notes, goals }

abstract interface class ListSortRepository {
  Future<ListSort?> load(ListId list);
  Future<Result<void>> save(ListId list, ListSort sort);
}
class LoadListSort { Future<ListSort?> call(ListId list); }
class SaveListSort { Future<Result<void>> call(ListId list, ListSort sort); }
```
Type queries (each in its feature's domain, same shape as the existing `GoalListQuery`):
`CertificateListQuery { String search; bool favoritesOnly; Set<String> tags; Set<CertificateStatus> statuses; ListSort? sort; select(List<Certificate>, DateTime today) }`,
`NoteListQuery { search; favoritesOnly; tags; Set<NoteType> types; ListSort? sort }`,
`GoalListQuery` (existing, changed): `status` tab, `search`, `favoritesOnly`, `tags`, `Set<String> areas`, `ListSort? sort` (replaces `GoalSort`).
Null sort = the list's current default order (Certificates and Notes as today; Goals recently updated). Null `date`/target date sorts last in both directions; ties by title then id.

## 4. recycle_bin

```dart
final class DeletedEntry { EntryRef ref; String title; DateTime deletedAt; int daysLeft; }

abstract interface class RecycleBin {
  Stream<Result<List<DeletedEntry>>> watch(DateTime now);   // newest deleted first
  Future<Result<void>> restore(EntryRef ref);
  Future<Result<void>> deletePermanently(EntryRef ref);     // rows + lists files for removal
  Future<Result<int>> purgeExpired(DateTime now);           // entries deleted >= 30 days ago
}
class WatchDeletedEntries { Stream<Result<List<DeletedEntry>>> call(); }
class RestoreDeletedEntry { Future<Result<void>> call(EntryRef ref); }
class DeleteEntryPermanently { Future<Result<void>> call(EntryRef ref); }
class PurgeExpiredEntries { Future<Result<int>> call(); }   // used by StartupCleanup
```
`daysLeft` is computed from `deletedAt` and the injected `Clock` by a pure `DaysLeft` helper (calendar days, local date, minimum 1).

## 5. backup

```dart
sealed class RestoreMode {} final class ReplaceAll extends RestoreMode {} final class MergeEntries extends RestoreMode {}

final class BackupSummary { Map<EntryType, int> restored; Map<EntryType, int> skipped; int attachments; }

abstract interface class BackupRepository {
  Future<Result<String>> export(String password);                       // returns the path of the encrypted file in transient storage
  Future<Result<BackupSession>> open(String pickedPath, String password); // decrypts to staging, validates; nothing on the device changes
  Future<Result<BackupSummary>> apply(BackupSession session, RestoreMode mode); // one transaction; failure changes nothing
  Future<void> discard(BackupSession session);                          // deletes staging
}
abstract interface class BackupSharing { Future<Result<void>> share(String path); }
abstract interface class BackupFilePicker { Future<String?> pick(); }

class ValidateBackupPassword { BackupPasswordProblem? call(String password, String confirmation); } // tooShort, mismatch
class ExportBackup { Future<Result<String>> call(String password); }
class ShareBackup { Future<Result<void>> call(String path); }
class PickBackupFile { Future<String?> call(); }
class OpenBackup { Future<Result<BackupSession>> call(String path, String password); }
class RestoreBackup { Future<Result<BackupSummary>> call(BackupSession s, RestoreMode m); }
class DiscardBackupSession { Future<void> call(BackupSession s); }
```
Data-layer classes (not public contract): `BackupCipher` (PBKDF2 + chunked AES-GCM), `BackupContainer` (header and plaintext stream read/write), `BackupSnapshotReader` (SQL → manifest), `BackupRestoreEngine` (id map, merge key, transaction, file moves).

## 6. State holders

| Holder | Constructor | States / events |
|---|---|---|
| `SearchCubit` | `watchIndex`, `searchEntries` | `SearchInitialState` (idle hint), `SearchLoadingState`, `SearchLoadedState{query, groups}`, `SearchEmptyState{query}` (no matches), `SearchErrorState`; methods `changed(String)`, `cleared()`, `retry()` |
| `TagResultsCubit` | `tag`, `watchIndex`, `findByTag` | Loading, Loaded{groups}, Empty, Error; `retry()` |
| `HomeFavoritesCubit` | `watchFavorites`, `setFavorite` (per type through `ToggleEntryFavorite`) | Loading, Loaded{entries}, Empty, Error; `unstar(EntryRef)` not needed (stars live on detail) |
| `RecentlyDeletedCubit` | `watchDeleted`, `restore`, `deletePermanently` | Loading, Loaded{entries, banner?}, Empty, Error; `restore(ref)`, `deletePermanently(ref)`, `dismissBanner()`; outcomes `restored`, `purged`, `failed` |
| `ExportBackupBloc` | `validatePassword`, `exportBackup`, `shareBackup` | events `PasswordChanged`, `ConfirmationChanged`, `CreateTapped`, `ShareClosed`; states Editing{password, confirmation, problem?}, Creating, Shared, Failed{kind} |
| `RestoreBackupBloc` | `pickFile`, `openBackup`, `restoreBackup`, `discard` | events `PickTapped`, `PasswordSubmitted`, `ModeChosen`, `ReplaceConfirmed`, `RetryTapped`; states Idle, AskingPassword{path, error?}, Opening, ChoosingMode, ConfirmingReplace, Restoring (blocks back), Done{summary}, Failed{kind} |
| `CertificatesListCubit` (changed) | + `loadSort`, `saveSort` | `setQuery(CertificateListQuery)`; state carries the query |
| `NotesListCubit` (changed) | + `loadSort`, `saveSort` | `setQuery(NoteListQuery)` |
| `GoalsListCubit` (changed) | `GoalSort` → `ListSort`, + `saveSort` | `setQuery` with `areas` |
| `CertificateDetailCubit` (changed) | + `setFavorite` | `toggleFavorite()` |
| Delete holders (three) | unchanged | only copy changes |

Error state fields on each Loaded-type holder: `message`, `code`, `exception` (`Object?`), `stackTrace`, `isRetryable` (default true) — as siblings.

## 7. Registration (`service_locator.dart`)

Singletons: `DataChanges`, `EntryCatalog`, `ListSortRepository`, `RecycleBin`, `BackupRepository`, `BackupSharing`, `BackupFilePicker`. Factories: all use cases and cubits above; `TagResultsCubit` with a `String` parameter. `StartupCleanup` receives `PurgeExpiredEntries` and `Clock`. Optional constructor arguments for fakes in tests, as the existing `registerDependencies`.
