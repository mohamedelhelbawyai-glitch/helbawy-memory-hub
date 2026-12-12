# Contracts: interfaces, use cases and state holders

All paths are under `lib/`. Imports inside `lib/` are relative (project convention). Every `Result` is `lib/core/result.dart`; no new `FailureKind` values. Entity fields and rules: [`../data-model.md`](../data-model.md).

## 1. Shared contracts (narrow, read-only / value handoff)

```dart
// shared/skill_lookup/domain/entities/skill_reference.dart
/// Narrow mirror of a skill's level for areas outside Skills.
enum SkillReferenceLevel { beginner, intermediate, advanced }

/// What another area needs to show a linked skill: never its notes,
/// years, last-used date, tags, or linked certificates.
final class SkillReference {
  const SkillReference({
    required this.id,
    required this.name,
    required this.level,
  });

  final int id;
  final String name;
  final SkillReferenceLevel level;
  // value equality (==, hashCode)
}

// shared/skill_lookup/domain/entities/skill_prefill.dart
/// Initial values passed into Skills' New Skill form when creating a skill
/// from another area (KL-05.2). Level always defaults to Beginner.
final class SkillPrefill {
  const SkillPrefill({required this.name, this.notes = ''});

  final String name;
  final String notes;
  // value equality (==, hashCode)
}

// shared/skill_lookup/domain/repositories/skill_lookup.dart
/// Read-only access to the owner's skills, for areas outside that feature.
abstract interface class SkillLookup {
  /// Emits after every change to stored skills, including delete and Undo.
  Stream<void> get changes;

  /// The non-deleted skill with [id], or null if deleted or absent.
  /// A failure means skills cannot be read.
  Future<Result<SkillReference?>> findVisible(int id);
}

// shared/learning_count/domain/learning_count.dart — copy of shared/skill_count/domain/skill_count.dart
/// How many learning topics the owner has, for screens outside that feature.
abstract interface class LearningCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means learning topics cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
```

Implementations:

| File | Contract | Copy pattern from |
|---|---|---|
| `features/skills/data/repositories/skill_lookup_impl.dart` (new, additive to Skills) | `final class SkillLookupImpl implements SkillLookup { const SkillLookupImpl(SkillRepository); }` — `changes` forwards `SkillRepository.changes`; `findVisible(id)` calls `list()`, finds matching `id`, maps `Skill` → `SkillReference(id, name, _levelOf(level))`, or `Success(null)` if absent/deleted | `features/certificates/data/repositories/certificate_lookup_impl.dart` |
| `features/learning/data/repositories/learning_count_impl.dart` | `final class LearningCountImpl implements LearningCount { const LearningCountImpl(LearningTopicRepository); }` | `features/skills/data/repositories/skill_count_impl.dart` (verbatim, renamed) |

### 1.1 Additive hook on Skills' New Skill flow (R5-3, `KL-05.2`–`KL-05.3`, M1)

No Skills detail, list, or delete behaviour changes (`FR-012`, `D13`). Only the New Skill flow gains two strictly-additive, backward-compatible options:

1. `features/skills/presentation/bloc/skill_form_bloc.dart`:
   - Constructor gains optional `SkillPrefill? prefill` (only applied when `skillId == null`):
     ```dart
     SkillFormBloc({
       required this._getSkill,
       required this._saveNewSkill,
       required this._updateSkill,
       required this._validate,
       required this._findDuplicate,
       this.skillId,
       SkillPrefill? prefill,
     })
     ```
   - When `skillId == null && prefill != null`: `_opening` is initialized to `SkillDraft(name: SkillDraft.limitName(prefill.name), notes: prefill.notes)` (with `level: SkillLevel.beginner` default) and the initial state is `SkillFormEditingState(draft: _opening, isNew: true)`. Because `draft == _opening`, `isDirty` starts `false` until the owner edits a field (`KL-05.E3`).
   - When `prefill == null`, behaviour is byte-identical to today.
2. `features/skills/presentation/pages/skill_form_page.dart`:
   - Enum `enum SkillFormCompletion { navigate, returnId }` (no boolean flag parameter).
   - Constructor gains optional `this.onSaved = SkillFormCompletion.navigate`.
   - `_leave`: after showing `savedSnackBar(context)`, `SkillFormCompletion.returnId` calls `context.pop(saved.skillId)`; `SkillFormCompletion.navigate` keeps `context.go(saved.isNew ? AppRoutes.skills : AppRoutes.skill(saved.skillId))`.
   - `_openExisting(BuildContext context, int existingId, {required bool isDirty})` (resolves **M1**):
     - If `isDirty` is `true` (all normal New/Edit skill forms AND edited pre-filled forms): asks `showDiscardChangesDialog(context)`; returns if cancelled.
     - If `isDirty` is `false` (untouched pre-filled New skill form): skips the redundant Discard dialog.
     - Pops `/skills/new` (`context.pop()`, resolving `push<int>` with `null` so nothing is linked) and pushes `AppRoutes.skill(existingId)` (`router.push(...)`), so Back from the opened existing skill returns directly to the topic detail screen.
3. `navigation/app_router.dart` (`/skills/new` builder):
   - Reads `final prefill = state.extra is SkillPrefill ? state.extra! as SkillPrefill : null;`
   - Passes `param2: prefill` to `locator<SkillFormBloc>(param1: null, param2: prefill)` and `onSaved: prefill != null ? SkillFormCompletion.returnId : SkillFormCompletion.navigate` to `SkillFormPage`.

## 2. Learning repository (`features/learning/domain/repositories/learning_topic_repository.dart`)

```dart
abstract interface class LearningTopicRepository {
  /// Emits after every change to stored learning topics and after every change
  /// to stored skills (a linked skill may show, update, or hide).
  Stream<void> get changes;

  /// Visible topics with their resource links and tags, newest updatedAt first (then id).
  Future<Result<List<LearningTopic>>> list();

  Future<Result<int>> count();

  /// The topic with its visible linked skill (null when unlinked or soft-deleted).
  /// A deleted or absent topic fails with `notFound`.
  Future<Result<LearningTopicDetail>> find(int id);

  /// Stores a new topic under `To learn` with its links and tags; completes with its id.
  Future<Result<int>> create(LearningTopicDraft draft);

  /// Replaces a visible topic's editable form fields, links, and tags; updates
  /// `stageChangedAt` only when stage changed; preserves `learningNotes`,
  /// `linkedSkillId`, `isFavorite`, and `createdAt`; sets `updatedAt`.
  Future<Result<void>> update(int id, LearningTopicDraft draft);

  /// Changes a visible topic's stage immediately; no-op if already in [stage];
  /// otherwise sets `stageChangedAt` and `updatedAt` to now.
  Future<Result<void>> updateStage(int id, LearningStage stage);

  /// Stores trimmed [notes] (null when empty) and sets `updatedAt` to now.
  Future<Result<void>> updateLearningNotes(int id, String? notes);

  /// Links a newly created skill to a visible topic and sets `updatedAt` to now.
  Future<Result<void>> setLinkedSkill(int id, {required int skillId});

  /// Never changes `updatedAt`.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; links, tags, notes, and skill reference stay with the topic.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value stays intact.
  Future<Result<void>> restore(int id);
}
```

## 3. Use cases (`features/learning/domain/usecases/`, one class per file, `const` constructors)

Pattern: `features/skills/domain/usecases/*.dart`.

| File | Class | Signature |
|---|---|---|
| `load_learning_topics.dart` | `LoadLearningTopics(LearningTopicRepository)` | `Future<Result<List<LearningTopic>>> call()` |
| `watch_learning_topics.dart` | `WatchLearningTopics(LearningTopicRepository)` | `Stream<void> call()` |
| `get_learning_topic.dart` | `GetLearningTopic(LearningTopicRepository)` | `Future<Result<LearningTopicDetail>> call(int id)` |
| `validate_learning_topic.dart` | `ValidateLearningTopic()` + `LearningValidation` | `LearningValidation call(LearningTopicDraft draft)` + `static bool isValidWebUrl(String raw)` (`L1`) |
| `save_new_learning_topic.dart` | `SaveNewLearningTopic(LearningTopicRepository)` | `Future<Result<int>> call(LearningTopicDraft draft)` → `create(draft.resolvedForSave())` |
| `update_learning_topic.dart` | `UpdateLearningTopic(LearningTopicRepository)` | `Future<Result<void>> call(int id, LearningTopicDraft draft)` → `update(id, draft.resolvedForSave())` |
| `change_learning_stage.dart` | `ChangeLearningStage(LearningTopicRepository)` | `Future<Result<void>> call(int id, LearningStage stage)` |
| `save_learning_notes.dart` | `SaveLearningNotes(LearningTopicRepository)` | `Future<Result<void>> call(int id, String notes)` → trims; empty → `null` |
| `link_skill_to_topic.dart` | `LinkSkillToTopic(LearningTopicRepository)` | `Future<Result<void>> call(int id, {required int skillId})` |
| `set_learning_topic_favorite.dart` | `SetLearningTopicFavorite(LearningTopicRepository)` | `Future<Result<void>> call(int id, {required bool isFavorite})` |
| `delete_learning_topic.dart` | `DeleteLearningTopic(LearningTopicRepository)` | `static const undoWindow = Duration(seconds: 5);` `Future<Result<void>> call(int id)` |
| `restore_learning_topic.dart` | `RestoreLearningTopic(LearningTopicRepository)` | `Future<Result<void>> call(int id)` |
| `open_learning_link.dart` | `OpenLearningLink(LinkOpener)` | `Future<Result<void>> call(String link)` → `_opener.open(Uri.parse(link))` |

(13 use cases; zero business logic in state holders or widgets.)

## 4. Data (`features/learning/data/`)

| File | Contract | Copy pattern from |
|---|---|---|
| `models/learning_topic_row_model.dart` | `abstract final class LearningTopicRowModel` with `priorityNames`, `stageNames`, `newRowOf(LearningTopicDraft, int now)`, `updateRowOf(LearningTopicDraft, {required int? stageChangedAt, required int now})`, `topicOf(Map<String, Object?> row, {required List<String> links, required List<String> tags})` — empty trimmed text → `null`; `review_on` `'yyyy-MM-dd'` | `skills/data/models/skill_row_model.dart` |
| `datasources/learning_topic_local_datasource.dart` | `final class MissingLearningTopic implements Exception`; `class LearningTopicLocalDatasource { const LearningTopicLocalDatasource(AppDatabase); readVisible({int? id}); countVisible(); insert(...); update(...); updateStage(...); updateLearningNotes(...); setLinkedSkill(...); setFavorite(...); markDeleted(...); unmarkDeleted(...); }` (SQL in data-model §3.2) | `skills/data/datasources/skill_local_datasource.dart` |
| `repositories/learning_topic_repository_impl.dart` | `final class LearningTopicRepositoryImpl implements LearningTopicRepository { LearningTopicRepositoryImpl(LearningTopicLocalDatasource, SkillLookup, StartupCleanup, Clock); }` with `_read` / `_write` / `_failureKindOf` / `_isOutOfStorage`. `find(id)` reads topic; if `linkedSkillId != null`, resolves `_skills.findVisible(linkedSkillId)` (failure → `storageUnreadable`). `changes` merges own broadcast controller and `_skills.changes` only while listened | `skills/data/repositories/skill_repository_impl.dart` |
| `repositories/learning_count_impl.dart` | §1 | `skill_count_impl.dart` |

## 5. State holders

Every async holder has `Initial`, `Loading`, `Loaded` (or `Editing`), a derived or explicit Empty, and an `Error` state with standard fields `message`, `code`, `exception` (`Object?`, Complexity Tracking E6), `stackTrace`, `isRetryable = true`. Monotonic failure/event counters (`…Count`) increment by one per event so UI listeners fire once each.

### 5.1 `LearningListCubit` (Cubit) — `features/learning/presentation/bloc/learning_list_cubit.dart` + `learning_list_state.dart`

Pattern: `goals/presentation/bloc/goals_list_cubit.dart` (without search) + `skills/presentation/bloc/skills_list_cubit.dart` (case-insensitive tag options).

```dart
LearningListCubit({
  required LoadLearningTopics loadTopics,
  required WatchLearningTopics watchTopics,
  required SetLearningTopicFavorite setFavorite,
})

Future<void> load();                            // subscribe once, read; also retry
void selectStage(LearningStage stage);          // switches tab, keeps filters & sort (KL-FS.6)
void applyQuery(LearningListQuery query);       // "Show N" in Filter & sort sheet
void removePriority(LearningPriority priority);
void removeTag(String tagKey);
void removeFavoritesOnly();
void resetSort();
void clearAll();                                // keeps selected stage; clears filters & sort (KL-FS.4, KL-FS.5)
Future<void> toggleFavorite(int id);            // optimistic, per-id in-flight guard, revert + actionFailureCount (KL-FAV.3)
```

| State | Fields |
|---|---|
| `LearningListInitialState`, `LearningListLoadingState` | — |
| `LearningListLoadedState` | `topics` (`List<LearningTopic>`, all visible), `query` (`LearningListQuery`), `actionFailureCount`; `bool get isEmpty`; `Map<LearningStage, int> get counts`; `bool get isTabEmpty` (`(counts[query.stage] ?? 0) == 0`); `List<LearningTopic> shownIn(LearningTitleOrder order)` = `query.select(topics, order)`; `List<LearningTagOption> tagOptionsIn(LearningTitleOrder order)` |
| `LearningListErrorState` | standard error fields |

No separate Empty state class (Complexity Tracking E2): "no topics" (`KL-02.E3`), "empty tab" (`KL-02.E4`, `D2`) and "no matches" (`KL-FS.5`) all derive from `Loaded` (`isEmpty` → `isTabEmpty` → `shownIn(order).isEmpty`). A background reload preserves `query` and `actionFailureCount`; stale reads drop via `_reads` counter; `selectStage` before initial load stores `_pendingStage` (like `GoalsListCubit`). Lives on `/learning` route so state survives detail/form visits and resets when opened from Home (`D5`, `KL-02.E10`, `KL-FS.7`).

### 5.2 `LearningTopicDetailCubit` (Cubit) — `learning_topic_detail_cubit.dart` + `learning_topic_detail_state.dart`

Pattern: `goals/presentation/bloc/goal_detail_cubit.dart` + `certificates/presentation/bloc/certificate_detail_cubit.dart`.

```dart
LearningTopicDetailCubit(
  int id, {
  required GetLearningTopic getTopic,
  required WatchLearningTopics watchTopics,
  required SetLearningTopicFavorite setFavorite,
  required ChangeLearningStage changeStage,
  required SaveLearningNotes saveNotes,
  required LinkSkillToTopic linkSkill,
  required OpenLearningLink openLink,
  required Clock clock,
})

Future<void> load();
Future<void> toggleFavorite();                     // optimistic, in-flight guard, revert + actionFailureCount
Future<void> changeStage(LearningStage stage);     // no-op if already selected (KL-03.E2); in-flight guard (D17); optimistic stage + revert on error (KL-03.E3); preserves unsaved notesDraft (KL-03.E4); when changed to Learned & linkedSkill == null → addSkillPromptCount + 1 (KL-05.1)
void updateNotesDraft(String text);                // updates notesDraft; clears storageFull banner on edit
void discardNotesDraft();                          // resets notesDraft to saved notes & bumps notesSyncVersion (KL-03.E6, L2)
Future<void> saveNotes();                          // ignored if !hasUnsavedNotes or isSavingNotes (D17); saves trimmed notes; Success → notesSavedCount + 1, updates notesDraft to trimmed (bumps notesSyncVersion if changed); notFound → NotFoundState; storageFull → notesSaveFailure = storageFull; saveFailed → actionFailureCount + 1 (KL-03.E5, KL-03.E7)
Future<void> linkSkill(int skillId);               // links created skill (KL-05.3); notFound → NotFoundState; other failure → actionFailureCount + 1 (KL-05.E10)
Future<void> openLink(String url);                 // calls OpenLearningLink; failure → linkFailureCount + 1 (KL-03.E8)
```

| State | Fields |
|---|---|
| `LearningTopicDetailInitialState`, `LearningTopicDetailLoadingState`, `LearningTopicDetailNotFoundState` | — |
| `LearningTopicDetailLoadedState` | `detail` (`LearningTopicDetail`), `notesDraft` (`String`), `notesSyncVersion` (`int`), `isSavingStage` (`bool`), `isSavingNotes` (`bool`), `notesSaveFailure` (`FailureKind?`), `notesSavedCount` (`int`), `addSkillPromptCount` (`int`), `actionFailureCount` (`int`), `linkFailureCount` (`int`); `bool get hasUnsavedNotes => notesDraft != (detail.topic.learningNotes ?? '')` |
| `LearningTopicDetailErrorState` | standard error fields |

Reload invariant: on `WatchLearningTopics` reload, if the previous state was `Loaded` and `hasUnsavedNotes == true`, the cubit preserves `notesDraft` and `notesSyncVersion` (`KL-03.E4`); if `!hasUnsavedNotes`, `notesDraft` updates to the freshly read `detail.topic.learningNotes ?? ''` (bumping `notesSyncVersion` if it changed). A reload returning `notFound` emits `LearningTopicDetailNotFoundState` (`KL-02.E9`).

### 5.3 `LearningTopicFormBloc` (Bloc) — `learning_topic_form_bloc.dart` + `learning_topic_form_event.dart` + `learning_topic_form_state.dart`

Pattern: `skills/presentation/bloc/skill_form_bloc.dart` + `goals/presentation/bloc/goal_form_bloc.dart`.

```dart
LearningTopicFormBloc({
  required GetLearningTopic getTopic,
  required SaveNewLearningTopic saveNewTopic,
  required UpdateLearningTopic updateTopic,
  required ValidateLearningTopic validate,
  required Clock clock,
  this.topicId,
})
```

| Event | Effect |
|---|---|
| `LearningTopicFormStartedEvent()` | Edit: loads `GetLearningTopic(topicId)` → stores `_opening = LearningTopicDraft.of(detail.topic)` and `_openingHasVisibleLinkedSkill = detail.hasVisibleLinkedSkill`, emits `Editing` / `NotFound` / `LoadError`. New: no-op |
| `LearningTopicFormTextChangedEvent(LearningTextField field, String value)` | `enum LearningTextField { title, source, whatToCover }`; title passes `LearningTopicDraft.limitTitle` (80 runes) |
| `LearningTopicFormPriorityChangedEvent(LearningPriority priority)` | |
| `LearningTopicFormReviewOnChangedEvent(DateTime? date)` | set / clear |
| `LearningTopicFormStageChangedEvent(LearningStage stage)` | Edit only (`U7`) |
| `LearningTopicFormLinkAddedEvent()` | appends `LearningLinkDraft(key: _nextLinkKey++)` (`KL-01.E3`) |
| `LearningTopicFormLinkChangedEvent(int key, String url)` | updates row `key` |
| `LearningTopicFormLinkRemovedEvent(int key)` | removes row `key` or clears sole row using `_nextLinkKey++` (`KL-01.E3`) |
| `LearningTopicFormTagAddedEvent(String tag)`, `LearningTopicFormTagRemovedEvent(String tag)` | `U8` (trim, `#`, case-insensitive dedupe, max 8) |
| `LearningTopicFormSaveRequestedEvent()` | ignored while `isSaving` (`D17`); validates via `ValidateLearningTopic` (invalid → emits `validation`, `rejectedSaveCount + 1`, nothing saved); Edit and `!isDirty` → `LearningTopicFormClosedState(topicId: id)` (no write, `KL-04.E2`); else saves (`isSaving: true`): `Success` → `LearningTopicFormSavedState(topicId:, isNew:, offerSkillToken: shouldOfferSkill ? _clock().millisecondsSinceEpoch : null)` where `shouldOfferSkill = !_isNew && _opening.stage != LearningStage.learned && draft.stage == LearningStage.learned && !_openingHasVisibleLinkedSkill`; `notFound` → `LearningTopicFormNotFoundState` (`KL-04.E8`); `storageFull` / `saveFailed` → `Editing` with `isSaving: false`, `saveFailure`, `saveFailureCount + 1`, entries kept (`KL-01.E7`, `KL-04.E6`) |

| State | Fields |
|---|---|
| `LearningTopicFormLoadingState`, `LearningTopicFormNotFoundState` | — |
| `LearningTopicFormLoadErrorState` | standard error fields, `factory .from(Failure)` |
| `LearningTopicFormEditingState` | `draft` (`LearningTopicDraft`), `isNew` (`bool`), `validation` (`LearningValidation`), `isDirty` (`bool`), `isSaving` (`bool`), `saveFailure` (`FailureKind?`), `saveFailureCount` (`int`), `rejectedSaveCount` (`int`) |
| `LearningTopicFormSavedState` | `topicId` (`int`), `isNew` (`bool`), `offerSkillToken` (`int?`, non-null when Edit changed stage to `Learned` while unlinked) |
| `LearningTopicFormClosedState` | `topicId` (`int`) — left without writing |

Field events are ignored while `isSaving == true`. Lives on the form route so entries survive backgrounding and App lock (`KL-01.E9`, `D18`).

### 5.4 `LearningTopicDeletionCubit` (Cubit, app-wide) — `learning_topic_deletion_cubit.dart` + `learning_topic_deletion_state.dart`

Pattern: `skills/presentation/bloc/skill_deletion_cubit.dart` verbatim, renamed (generation guard, `offerId`, `_isDeleting`, `_isRestoring`).

```dart
LearningTopicDeletionCubit({
  required DeleteLearningTopic deleteTopic,
  required RestoreLearningTopic restoreTopic,
  required Clock clock,
})
Future<bool> delete(int topicId);
Future<void> undo();
void expire();
void clear();
```

| State | Fields |
|---|---|
| `LearningTopicDeletionIdleState` | `deleteFailureCount` |
| `LearningTopicDeletionPendingState` | `topicId`, `deadline`, `offerId`, `undoFailureCount`, `deleteFailureCount`; `Object get offer` |
| `LearningTopicDeletionRestoredState` | `topicId`, `deleteFailureCount` |

Undo failure re-offers a fresh 5 s window with `undoFailureCount + 1` (`KL-04.E14`).

### 5.5 Home (`features/home/presentation/bloc/`)

| Holder | Pattern | Contract |
|---|---|---|
| `HomeLearningCubit` + `home_learning_state.dart` | `home_skills_cubit.dart` verbatim, `SkillCount` → `LearningCount` | `Initial`, `Loading`, `Empty`, `Loaded(count)`, `Error`; `void load()` |

## 6. App layer changes (R5-5)

- `app/app.dart`: `late final LearningTopicDeletionCubit _learningDeletion = widget.locator<LearningTopicDeletionCubit>();` provided with `BlocProvider.value`, closed in `dispose`.
- `app/widgets/app_gate.dart`: on erase, also `context.read<LearningTopicDeletionCubit>().clear()` (`KL-04.E15`).
- `app/app_undo_listener.dart`:
  - `_offer` switches over five states; `LearningTopicDeletionPendingState` → `_Offer(key: offer.offer, deadline:, hasUndoFailed: undoFailureCount > 0, message: l10n.deletedMessage)`.
  - `_undo()` calls whichever cubit is pending; `_expire()` expires all five.
  - Mutual withdrawal: a `Pending` state in any of the five areas clears the other four (`KL-04.E13`).
  - `LearningTopicDeletionRestoredState(:topicId)` → when unlocked and `_isBrowsingFor(_location, list: AppRoutes.learning, detail: AppRoutes.learningTopic)` → `router.go(AppRoutes.learningTopic(topicId))` (`KL-04.E11`, `D14`).
  - Delete-failure listener for `LearningTopicDeletionCubit` (`KL-04.E14`).
  - Certificate, note, goal and skill behaviour is unchanged.

## 7. DI (`app/di/service_locator.dart`)

- New optional parameters (test seams): `SkillLookup? skillLookup`, `LearningTopicRepository? learningTopics`, `LearningCount? learningCount`.
- `_registerSkillData`: also `registerLazySingleton<SkillLookup>(() => skillLookup ?? SkillLookupImpl(locator()))`.
- `_registerSkillStateHolders`: update `SkillFormBloc` from `registerFactoryParam<SkillFormBloc, int?, void>` to `registerFactoryParam<SkillFormBloc, int?, SkillPrefill?>` passing `prefill: prefill` (passing only `param1` keeps `param2 == null`, so all existing callers stay valid).
- New private functions called after the skill ones:

```dart
void _registerLearningData(
  GetIt locator, {
  LearningTopicRepository? learningTopics,
  LearningCount? count,
}) // LearningTopicLocalDatasource(locator()); LearningTopicRepository (learningTopics ?? LearningTopicRepositoryImpl(locator(), locator(), locator(), locator())); LearningCount (count ?? LearningCountImpl(locator()))

void _registerLearningUseCases(GetIt locator)       // registerFactory for every class in §3
void _registerLearningStateHolders(GetIt locator)   // HomeLearningCubit (factory); LearningListCubit (factory); LearningTopicDetailCubit (factoryParam<int>); LearningTopicFormBloc (factoryParam<int?>); LearningTopicDeletionCubit (factory)
```

Order: infrastructure → certificate/note/goal/skill data (incl. `SkillLookup`) → learning datasource → repository → `LearningCount` → use cases → state holders. `LearningTopicDeletionCubit` is a factory owned by `MyHubApp` (no mutable singleton).
