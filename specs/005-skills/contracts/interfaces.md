# Contracts: interfaces, use cases and state holders

All paths are under `lib/`. Imports inside `lib/` are relative (project convention). Every `Result` is `lib/core/result.dart`; no new `FailureKind` values. Entity fields and rules: [`../data-model.md`](../data-model.md).

## 1. Shared contracts (narrow, read-only)

```dart
// shared/certificate_lookup/domain/entities/certificate_reference.dart
/// What another area needs to show or pick a certificate: never its file,
/// dates or tags.
final class CertificateReference {
  const CertificateReference({required this.id, required this.title, required this.issuer});
  final int id;
  final String title;
  final String issuer;
  // value equality (==, hashCode)
}

// shared/certificate_lookup/domain/repositories/certificate_lookup.dart
/// Read-only access to the owner's certificates, for areas outside that feature.
abstract interface class CertificateLookup {
  /// Emits after every change to stored certificates, including delete and Undo.
  Stream<void> get changes;

  /// Every non-deleted certificate, in no promised order.
  /// A failure means certificates cannot be read.
  Future<Result<List<CertificateReference>>> listVisible();
}

// shared/skill_count/domain/skill_count.dart — copy of shared/note_count/domain/note_count.dart
/// How many skills the owner has, for screens outside that feature.
abstract interface class SkillCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means skills cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
```

Implementations:

| File | Contract | Copy pattern from |
|---|---|---|
| `features/certificates/data/repositories/certificate_lookup_impl.dart` (new, additive to Certificates) | `final class CertificateLookupImpl implements CertificateLookup { const CertificateLookupImpl(CertificateRepository); }` — `changes` forwards `CertificateRepository.changes`; `listVisible()` maps `list()` to `CertificateReference(id, title, issuer)` | `features/certificates/data/repositories/certificate_count_impl.dart` |
| `features/skills/data/repositories/skill_count_impl.dart` | `final class SkillCountImpl implements SkillCount { const SkillCountImpl(SkillRepository); }` | `features/goals/data/repositories/goal_count_impl.dart` (verbatim, renamed) |

No Certificates screen, use case or state holder changes (`FR-012`).

## 2. Skills repository (`features/skills/domain/repositories/skill_repository.dart`)

```dart
abstract interface class SkillRepository {
  /// Emits after every change to stored skills and after every change to
  /// stored certificates (links may show or hide).
  Stream<void> get changes;

  /// Visible skills with their tags, newest updatedAt first.
  Future<Result<List<Skill>>> list();

  Future<Result<int>> count();

  /// The skill with its visible linked certificates (display order is set by
  /// presentation). A deleted or absent skill fails with `notFound`.
  Future<Result<SkillDetail>> find(int id);

  /// Stores a new skill with its tags and links; completes with its id.
  Future<Result<int>> create(SkillDraft draft);

  /// Replaces a visible skill's fields and tags, removes the [unlinked]
  /// certificate links, adds the draft's links, and sets updatedAt.
  /// A deleted or absent skill fails with `notFound`.
  Future<Result<void>> update(int id, SkillDraft draft, {required Set<int> unlinked});

  /// Never changes updatedAt.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; tags and links stay with the skill.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value and link stays.
  Future<Result<void>> restore(int id);
}
```

## 3. Use cases (`features/skills/domain/usecases/`, one class per file, `const` constructors)

Pattern: `features/goals/domain/usecases/*.dart`.

| File | Class | Signature |
|---|---|---|
| `load_skills.dart` | `LoadSkills(SkillRepository)` | `Future<Result<List<Skill>>> call()` |
| `watch_skills.dart` | `WatchSkills(SkillRepository)` | `Stream<void> call()` |
| `get_skill.dart` | `GetSkill(SkillRepository)` | `Future<Result<SkillDetail>> call(int id)` |
| `validate_skill.dart` | `ValidateSkill()` + `enum SkillError { nameRequired }` | `Set<SkillError> call(SkillDraft draft)` |
| `find_duplicate_skill.dart` | `FindDuplicateSkill(SkillRepository)` | `Future<Result<DuplicateCheck>> call(String name, {int? excludingId})` → `list()` then `SkillDuplicates.find`; a read failure stays a failure (`SK-01.E12`) |
| `save_new_skill.dart` | `SaveNewSkill(SkillRepository)` | `Future<Result<int>> call(SkillDraft draft)` → `create(draft.resolvedForSave())` |
| `update_skill.dart` | `UpdateSkill(SkillRepository)` | `Future<Result<void>> call(int id, SkillDraft draft, {required SkillDraft opening})` → `update(id, draft.resolvedForSave(), unlinked: draft.unlinkedSince(opening))` |
| `set_skill_favorite.dart` | `SetSkillFavorite(SkillRepository)` | `Future<Result<void>> call(int id, {required bool isFavorite})` |
| `delete_skill.dart` | `DeleteSkill(SkillRepository)` | `static const undoWindow = Duration(seconds: 5);` `Future<Result<void>> call(int id)` |
| `restore_skill.dart` | `RestoreSkill(SkillRepository)` | `Future<Result<void>> call(int id)` |
| `load_linkable_certificates.dart` | `LoadLinkableCertificates(CertificateLookup)` | `Future<Result<List<CertificateReference>>> call()` — the visible certificates; ordering is applied in presentation with `NameOrder` |

## 4. Data (`features/skills/data/`)

| File | Contract | Copy pattern from |
|---|---|---|
| `models/skill_row_model.dart` | `abstract final class SkillRowModel { static const levelNames = {SkillLevel.beginner: 'beginner', SkillLevel.intermediate: 'intermediate', SkillLevel.advanced: 'advanced'}; static Map<String, Object?> newRowOf(SkillDraft draft, int now); static Map<String, Object?> rowOf(SkillDraft draft, int now); static Skill skillOf(Map<String, Object?> row, {required List<String> tags}); }` — empty trimmed text → `null`; date `yyyy-MM-dd` | `goals/data/models/goal_row_model.dart` |
| `datasources/skill_local_datasource.dart` | `final class MissingSkill implements Exception`; `class SkillLocalDatasource { const SkillLocalDatasource(AppDatabase); readVisible({int? id}); readLinkedCertificateIds(int skillId); countVisible(); insert(SkillDraft, {required DateTime now}); update(int, SkillDraft, {required Set<int> unlinked, required DateTime now}); setFavorite(int, {required bool isFavorite}); markDeleted(int, {required DateTime now}); unmarkDeleted(int); }` (SQL in data-model §3.2) | `goals/data/datasources/goal_local_datasource.dart` |
| `repositories/skill_repository_impl.dart` | `final class SkillRepositoryImpl implements SkillRepository { SkillRepositoryImpl(SkillLocalDatasource, CertificateLookup, StartupCleanup, Clock); }` with `_read` / `_write` / `_failureKindOf` / `_isOutOfStorage`. `find` = `readVisible(id:)` + `readLinkedCertificateIds` + `CertificateLookup.listVisible()` filtered by id (data-model §3.1). `changes` = a stream that, while listened, forwards both the own broadcast controller and `CertificateLookup.changes` and cancels both on cancel | `goals/data/repositories/goal_repository_impl.dart`; stream pattern from `certificate_count_impl.dart` |
| `repositories/skill_count_impl.dart` | §1 | `goal_count_impl.dart` |

## 5. State holders

Every async holder has `Initial`, `Loading`, `Loaded` (or `Editing`), a derived or explicit Empty, and an `Error` state with the standard fields `message`, `code`, `exception` (`Object?`, project convention), `stackTrace`, `isRetryable = true`. Failure counters (`…FailureCount`) grow by one per failure so listeners fire once each (sibling pattern).

### 5.1 `SkillsListCubit` (Cubit) — `features/skills/presentation/bloc/skills_list_cubit.dart` + `skills_list_state.dart`

Pattern: `goals/presentation/bloc/goals_list_cubit.dart` without tabs and search.

```dart
SkillsListCubit({required LoadSkills loadSkills, required WatchSkills watchSkills, required SetSkillFavorite setFavorite})

Future<void> load();                          // subscribe once, read; also the retry
void applyQuery(SkillListQuery query);        // "Show N" in the sheet
void removeLevel(SkillLevel level);
void removeTag(String tagKey);
void removeFavoritesOnly();
void resetSort();
void clearAll();                              // chip row and "No matches": filters and sort (SK-FS.4, SK-FS.5)
Future<void> toggleFavorite(int id);          // optimistic, per-id in-flight guard, revert + actionFailureCount (SK-FAV.3)
```

| State | Fields |
|---|---|
| `SkillsListInitialState`, `SkillsListLoadingState` | — |
| `SkillsListLoadedState` | `skills` (`List<Skill>`, all visible), `query` (`SkillListQuery`), `actionFailureCount`; `bool get isEmpty`; `List<SkillGroup> groupsIn(NameOrder order)` = `query.groupsOf(skills, order)`; `List<SkillTagOption> tagOptionsIn(NameOrder order)` |
| `SkillsListErrorState` | standard error fields |

No separate Empty class (Complexity Tracking E2): "no skills" (`SK-02.E6`) and "no matches" (`SK-FS.5`) both need the query, so the view derives them from `Loaded` (`isEmpty`, `groupsIn(order).isEmpty`). Invariants: a background reload keeps `query` and `actionFailureCount`; a read failure never yields an empty view (`SK-02.E8`); a stale read is dropped (`_reads` counter). The cubit lives on the `/skills` route, so its query survives detail and form visits and resets when Skills is opened from Home (`D17`, `SK-02.E12`, `SK-FS.6`).

### 5.2 `SkillDetailCubit` (Cubit) — `skill_detail_cubit.dart` + `skill_detail_state.dart`

Pattern: `goals/presentation/bloc/goal_detail_cubit.dart` (favorite only).

```dart
SkillDetailCubit(int id, {required GetSkill getSkill, required WatchSkills watchSkills, required SetSkillFavorite setFavorite})

Future<void> load();
Future<void> toggleFavorite();
```

| State | Fields |
|---|---|
| `SkillDetailInitialState`, `SkillDetailLoadingState`, `SkillDetailNotFoundState` | — |
| `SkillDetailLoadedState` | `detail` (`SkillDetail`), `actionFailureCount` |
| `SkillDetailErrorState` | standard error fields |

A `WatchSkills` event (also fired by certificate delete or Undo) re-reads; a re-read that finds the skill gone emits `NotFound` (`SK-02.E11`); a re-read keeps `actionFailureCount`.

### 5.3 `SkillFormBloc` (Bloc) — `skill_form_bloc.dart` + `skill_form_event.dart` + `skill_form_state.dart`

Pattern: `goals/presentation/bloc/goal_form_bloc.dart` (no past-date or done questions; a duplicate question instead).

```dart
SkillFormBloc({required GetSkill getSkill, required SaveNewSkill saveNewSkill, required UpdateSkill updateSkill, required ValidateSkill validate, required FindDuplicateSkill findDuplicate, this.skillId})
```

| Event | Effect |
|---|---|
| `SkillFormStartedEvent()` | edit: load (`Loading` → `Editing` / `NotFound` / `LoadError`); new: no-op |
| `SkillFormTextChangedEvent(SkillTextField field, String value)` | `enum SkillTextField { name, category, notes }`; name passes `SkillDraft.limitName` |
| `SkillFormLevelChangedEvent(SkillLevel level)` | |
| `SkillFormYearsIncreasedEvent()`, `SkillFormYearsDecreasedEvent()` | clamped 0–60 (`D3`) |
| `SkillFormLastUsedChangedEvent(DateTime? date)` | set / clear |
| `SkillFormTagAddedEvent(String tag)`, `SkillFormTagRemovedEvent(String tag)` | `D24` |
| `SkillFormCertificatesLinkedEvent(List<CertificateReference> certificates)` | from the sheet's "Done" (`SK-03.E2`) |
| `SkillFormCertificateUnlinkedEvent(int certificateId)` | "Remove link" (`SK-03.E3`) |
| `SkillFormSaveRequestedEvent()` | ignored while `isSaving` (`D21`); validate (errors → `rejectedSaveCount + 1`); edit and not dirty → `SkillFormClosedState` (no write, `SK-04.E2`); new, or edit with `nameChangedSince(opening)` → `isSaving: true`, `FindDuplicateSkill(name, excludingId: skillId)`: `DuplicateOf(id)` → `isSaving: false`, `duplicateSkillId: id`, `duplicateQuestionCount + 1` and stop (`SK-01.3`, `SK-04.E5`); read failure → `saveFailure: saveFailed`, `saveFailureCount + 1` (`SK-01.E12`); `NoDuplicate` → save |
| `SkillFormSaveConfirmedEvent()` | "Save anyway": save without the duplicate check (`SK-01.E3`); ignored while saving |

| State | Fields |
|---|---|
| `SkillFormLoadingState`, `SkillFormNotFoundState` | — |
| `SkillFormLoadErrorState` | standard error fields, `factory .from(Failure)` |
| `SkillFormEditingState` | `draft`, `isNew`, `errors` (`Set<SkillError>`), `isDirty`, `isSaving`, `saveFailure` (`FailureKind?`), `saveFailureCount`, `rejectedSaveCount`, `duplicateQuestionCount`, `duplicateSkillId` (`int?`, set with the question) |
| `SkillFormSavedState` | `skillId`, `isNew` |
| `SkillFormClosedState` | `skillId` — left without writing |

Save outcome: `Success` → `SkillFormSavedState`; `notFound` → `SkillFormNotFoundState` (`SK-04.E8`); `storageFull` / `saveFailed` → `Editing` with `isSaving: false`, `saveFailure`, `saveFailureCount + 1`, entries kept (`SK-01.E9`, `SK-04.E6`). Field events are ignored while saving. The bloc lives on the form route, so entries survive background and lock (`SK-01.E11`, `D20`).

### 5.4 `LinkableCertificatesCubit` (Cubit) — `linkable_certificates_cubit.dart` + `linkable_certificates_state.dart`

```dart
LinkableCertificatesCubit({required LoadLinkableCertificates loadCertificates})
Future<void> load();   // called each time the sheet opens; also the retry
```

| State | Fields |
|---|---|
| `LinkableCertificatesInitialState`, `LinkableCertificatesLoadingState`, `LinkableCertificatesEmptyState` | — (`SK-03.E4`) |
| `LinkableCertificatesLoadedState` | `certificates` (`List<CertificateReference>`) |
| `LinkableCertificatesErrorState` | standard error fields (`SK-03.E5`) |

Provided next to `SkillFormBloc` in the New and Edit route builders; the sheet reads it with `BlocProvider.value`. A failure here never touches the form's entries.

### 5.5 `SkillDeletionCubit` (Cubit, app-wide) — `skill_deletion_cubit.dart` + `skill_deletion_state.dart`

Pattern: `goals/presentation/bloc/goal_deletion_cubit.dart` verbatim, renamed (generation guard, `offerId`, `_isDeleting`, `_isRestoring`).

```dart
SkillDeletionCubit({required DeleteSkill deleteSkill, required RestoreSkill restoreSkill, required Clock clock})
Future<bool> delete(int skillId);
Future<void> undo();
void expire();
void clear();
```

| State | Fields |
|---|---|
| `SkillDeletionIdleState` | `deleteFailureCount` |
| `SkillDeletionPendingState` | `skillId`, `deadline`, `offerId`, `undoFailureCount`, `deleteFailureCount`; `Object get offer` |
| `SkillDeletionRestoredState` | `skillId`, `deleteFailureCount` |

Undo failure re-offers a fresh 5 s window with `undoFailureCount + 1` (`SK-05.E7`).

### 5.6 Home (`features/home/presentation/bloc/`)

| Holder | Pattern | Contract |
|---|---|---|
| `HomeSkillsCubit` + `home_skills_state.dart` | `home_goals_cubit.dart` verbatim, `GoalCount` → `SkillCount` | `Initial`, `Loading`, `Empty`, `Loaded(count)`, `Error`; `void load()` |

## 6. App layer changes

- `app/app.dart`: `late final SkillDeletionCubit _skillDeletion = widget.locator<SkillDeletionCubit>();` provided with `BlocProvider.value`, closed in `dispose`.
- `app/widgets/app_gate.dart`: on erase, also `context.read<SkillDeletionCubit>().clear()` (`SK-05.E8`).
- `app/app_undo_listener.dart`:
  - `_offer` switches over four states; `SkillDeletionPendingState` → `_Offer(key: offer.offer, deadline:, hasUndoFailed: undoFailureCount > 0, message: l10n.deletedMessage)`.
  - `_undo()` calls whichever cubit is pending; `_expire()` expires all four.
  - Mutual withdrawal: a Pending in any area clears the other three (`SK-05.E6`).
  - `SkillDeletionRestoredState(:skillId)` → when unlocked and `_isBrowsingFor(location, list: AppRoutes.skills, detail: AppRoutes.skill)` → `router.go(AppRoutes.skill(skillId))` (`SK-05.E4`, `D15`).
  - Delete-failure listener for `SkillDeletionCubit` (`SK-05.E7`).
  - Certificate, note and goal behaviour is unchanged.

## 7. DI (`app/di/service_locator.dart`)

- New optional parameters `SkillRepository? skills`, `SkillCount? skillCount`, `CertificateLookup? certificateLookup` (test seams, like the existing counts).
- `_registerCertificateData`: also `registerLazySingleton<CertificateLookup>(() => certificateLookup ?? CertificateLookupImpl(locator()))`.
- New private functions, called after the goal ones:

```dart
void _registerSkillData(GetIt locator, {SkillRepository? skills, SkillCount? count})   // SkillLocalDatasource(locator()); SkillRepository (skills ?? SkillRepositoryImpl(locator(), locator(), locator(), locator())); SkillCount → count ?? SkillCountImpl(locator())
void _registerSkillUseCases(GetIt locator)       // registerFactory for every class in §3
void _registerSkillStateHolders(GetIt locator)   // SkillsListCubit (factory); SkillDetailCubit (factoryParam<int>); SkillFormBloc (factoryParam<int?>); LinkableCertificatesCubit (factory); SkillDeletionCubit (factory); HomeSkillsCubit (factory)
```

Order: infrastructure → certificate data (incl. lookup) → skill datasource → repository → shared interfaces → use cases → state holders. `SkillDeletionCubit` is a factory owned by `MyHubApp` (no mutable singleton).
