# Contracts: interfaces, use cases and state holders

All paths are under `lib/`. Imports inside `lib/` are relative (project convention). Every `Result` is `lib/core/result.dart`; no new `FailureKind` values. Entity fields and rules: [`../data-model.md`](../data-model.md).

## 1. Shared interfaces (`shared/goal_overview/domain/repositories/`)

```dart
// goal_count.dart — copy of shared/note_count/domain/note_count.dart
/// How many goals the owner has, for screens outside that feature.
abstract interface class GoalCount {
  /// The current non-deleted count, then a new one after each change.
  /// A failure means goals cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}

// goals_in_progress.dart
/// The newest-updated goals in progress, for screens outside that feature.
abstract interface class GoalsInProgress {
  /// Up to [limit] In progress goals, most recently updated first, then a
  /// fresh list after each change. A failure means goals cannot be read.
  Stream<Result<List<GoalSummary>>> watch({required int limit});

  /// Stars or unstars a goal without changing when it was updated.
  Future<Result<void>> setFavorite(int goalId, {required bool isFavorite});
}
```

## 2. Goals repository (`features/goals/domain/repositories/goal_repository.dart`)

```dart
abstract interface class GoalRepository {
  /// Emits after every change to stored goals.
  Stream<void> get changes;

  /// Visible goals, newest updatedAt first (then createdAt, id).
  Future<Result<List<Goal>>> list();

  /// Visible In progress goals in the same order, at most [limit].
  Future<Result<List<Goal>>> listInProgress({required int limit});

  Future<Result<int>> count();

  /// A deleted or absent goal fails with `notFound`.
  Future<Result<Goal>> find(int id);

  /// Stores a new goal; completes with its id.
  Future<Result<int>> create(GoalDraft draft);

  /// Replaces a visible goal's fields, milestones and tags; sets updatedAt and
  /// the completion date (D3). A deleted or absent goal fails with `notFound`.
  Future<Result<void>> update(int id, GoalDraft draft);

  /// Stores progress, status and milestone ticks of [goal]; sets updatedAt.
  Future<Result<void>> saveTracking(Goal goal);

  /// Status Done, completion date and updatedAt now. No-op when already Done.
  Future<Result<void>> markDone(int id);

  /// Never changes updatedAt (A7).
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; milestones and tags stay with the goal.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value stays as it was.
  Future<Result<void>> restore(int id);
}
```

## 3. Use cases (`features/goals/domain/usecases/`, one class per file, `const` constructors)

Pattern: `features/notes/domain/usecases/*.dart` (thin wrappers over the repository; pure ones take no repository).

| File | Class | Signature |
|---|---|---|
| `load_goals.dart` | `LoadGoals(GoalRepository)` | `Future<Result<List<Goal>>> call()` |
| `watch_goals.dart` | `WatchGoals(GoalRepository)` | `Stream<void> call()` |
| `get_goal.dart` | `GetGoal(GoalRepository)` | `Future<Result<Goal>> call(int id)` |
| `validate_goal.dart` | `ValidateGoal()` + `enum GoalError { titleRequired }` | `Set<GoalError> call(GoalDraft draft)` |
| `check_past_target_date.dart` | `CheckPastTargetDate()` | `bool call(GoalDraft draft, {required GoalDraft? opening, required DateTime today})` |
| `save_new_goal.dart` | `SaveNewGoal(GoalRepository)` | `Future<Result<int>> call(GoalDraft draft)` → `create(draft.resolvedForSave())` |
| `update_goal.dart` | `UpdateGoal(GoalRepository)` | `Future<Result<void>> call(int id, GoalDraft draft)` → `update(id, draft.resolvedForSave())` |
| `set_goal_progress.dart` | `SetGoalProgress(GoalRepository)` | `Future<Result<Goal>> call(Goal goal, double sliderValue)` → `updated = goal.withSliderProgress(sliderValue)`; `saveTracking(updated)`; success carries `updated` |
| `set_goal_milestone_done.dart` | `SetGoalMilestoneDone(GoalRepository)` | `Future<Result<Goal>> call(Goal goal, int milestoneId, {required bool isDone})` |
| `mark_goal_done.dart` | `MarkGoalDone(GoalRepository)` | `Future<Result<void>> call(int id)` |
| `set_goal_favorite.dart` | `SetGoalFavorite(GoalRepository)` | `Future<Result<void>> call(int id, {required bool isFavorite})` |
| `delete_goal.dart` | `DeleteGoal(GoalRepository)` | `static const undoWindow = Duration(seconds: 5);` `Future<Result<void>> call(int id)` |
| `restore_goal.dart` | `RestoreGoal(GoalRepository)` | `Future<Result<void>> call(int id)` |

## 4. Data (`features/goals/data/`)

| File | Contract | Copy pattern from |
|---|---|---|
| `models/goal_row_model.dart` | `abstract final class GoalRowModel { static const statusNames = {GoalStatus.planned: 'planned', GoalStatus.inProgress: 'in_progress', GoalStatus.done: 'done', GoalStatus.abandoned: 'abandoned'}; static Map<String, Object?> newRowOf(GoalDraft draft, int now); static Map<String, Object?> rowOf(GoalDraft draft, int now, {required int? completedAt}); static Goal goalOf(Map<String, Object?> row, {required List<GoalMilestone> milestones, required List<String> tags}); }` — empty trimmed text → `null`; date `yyyy-MM-dd` | `notes/data/models/note_row_model.dart`; date and optional text helpers from `certificates/data/models/certificate_row_model.dart` |
| `models/goal_milestone_row_model.dart` | `abstract final class GoalMilestoneRowModel { static Map<String, Object?> rowOf(int goalId, int position, GoalMilestoneDraft milestone); static GoalMilestone milestoneOf(Map<String, Object?> row); }` | `note_row_model.dart` |
| `datasources/goal_local_datasource.dart` | `final class MissingGoal implements Exception`; `class GoalLocalDatasource { const GoalLocalDatasource(AppDatabase); readVisible({int? id}); readInProgress({required int limit}); countVisible(); insert(GoalDraft, {required DateTime now}); update(int, GoalDraft, {required DateTime now}); saveTracking(Goal, {required DateTime now}); markDone(int, {required DateTime now}); setFavorite(int, {required bool isFavorite}); markDeleted(int, {required DateTime now}); unmarkDeleted(int); }` (SQL in data-model §3.1) | `notes/data/datasources/note_local_datasource.dart` (drop drafts) |
| `repositories/goal_repository_impl.dart` | `final class GoalRepositoryImpl implements GoalRepository { GoalRepositoryImpl(GoalLocalDatasource, StartupCleanup, Clock); }` with `_read` / `_write` / `_failureKindOf` / `_isOutOfStorage` | `notes/data/repositories/note_repository_impl.dart` (no `onDraftsChanged`) |
| `repositories/goal_count_impl.dart` | `final class GoalCountImpl implements GoalCount { const GoalCountImpl(GoalRepository); }` | `notes/data/repositories/note_count_impl.dart` (verbatim, renamed) |
| `repositories/goals_in_progress_impl.dart` | `final class GoalsInProgressImpl implements GoalsInProgress { const GoalsInProgressImpl(GoalRepository); }` — `watch` re-reads `listInProgress(limit:)` on every `changes` event (latest-read-wins counter like `NoteCountImpl`), mapping `Goal.summary`; `setFavorite` delegates | `note_count_impl.dart` |

## 5. State holders

Every async holder has `Initial`, `Loading`, `Loaded` (or `Editing`), `Empty` where a list can be empty, and an `Error` state with the standard fields `message`, `code`, `exception` (`Object?`, project convention), `stackTrace`, `isRetryable = true`. Failure counters (`…FailureCount`) grow by one per failure so listeners fire once each (sibling pattern).

### 5.1 `GoalsListCubit` (Cubit) — `features/goals/presentation/bloc/goals_list_cubit.dart` + `goals_list_state.dart`

Pattern: `notes/presentation/bloc/notes_list_cubit.dart` without drafts and selection.

```dart
GoalsListCubit({required LoadGoals loadGoals, required WatchGoals watchGoals, required SetGoalFavorite setFavorite})

Future<void> load();                         // subscribe once, read; also the retry
void selectStatus(GoalStatus status);        // tab
void search(String text);
void applyQuery(GoalListQuery query);        // from the filter sheet ("Show N"); keeps status and search of the current query
void removeFavoritesOnly();
void removeTag(String tag);
void resetSort();
void clearFilters();                         // chip-row "Clear all": filters + sort, keeps search
void clearAll();                             // "No matches" "Clear all": also search (D10)
Future<void> toggleFavorite(int id);         // optimistic, per-id in-flight guard, revert + actionFailureCount on failure
```

`selectStatus` is also how the list shows a new goal's tab after saving (`D9`): see `ui-and-l10n.md` §2 (`GoalStatusRequest`).

| State | Fields |
|---|---|
| `GoalsListInitialState`, `GoalsListLoadingState` | — |
| `GoalsListLoadedState` | `goals` (`List<Goal>`, all visible), `query` (`GoalListQuery`), `actionFailureCount` (`int`); getters `counts` (`GoalListQuery.countByStatus(goals)`), `shown` (`query.select(goals)`), `allTags` (`GoalListQuery.tagsOf(goals)`), `isEmpty` (`goals.isEmpty`), `isTabEmpty` (`counts[query.status] == 0`) |
| `GoalsListErrorState` | standard error fields |

There is no separate Empty state class: "no goals at all" (`GO-03.E3`), "empty tab" (`GO-03.E4`) and "no matches" (`GO-SF.6`) all need the query and the tab counts, so they are derived from `GoalsListLoadedState` (`isEmpty`, `isTabEmpty`, `shown.isEmpty`). The widget picks: `isEmpty` → no-goals state; `isTabEmpty` → tab-empty state (even with filters, `D10`); `shown.isEmpty` → no-matches; else rows.

Invariants: the cubit keeps the current `GoalListQuery` in a field, so a `selectStatus` that arrives before the first read completes still applies; a background reload keeps `query` and `actionFailureCount`; read failure never yields an empty state (`GO-03.E6`); a stale read is dropped (`_reads` counter).

### 5.2 `GoalDetailCubit` (Cubit) — `goal_detail_cubit.dart` + `goal_detail_state.dart`

Pattern: `notes/presentation/bloc/note_detail_cubit.dart`.

```dart
GoalDetailCubit(int id, {required GetGoal getGoal, required WatchGoals watchGoals, required SetGoalFavorite setFavorite, required SetGoalProgress setProgress, required SetGoalMilestoneDone setMilestoneDone, required MarkGoalDone markDone})

Future<void> load();
Future<void> toggleFavorite();
Future<void> setProgress(double sliderValue);       // on Slider.onChangeEnd (D7); ignored while a tracking save runs or when the goal has milestones or is not open
Future<void> setMilestoneDone(int milestoneId, {required bool isDone});
Future<void> markDone();                              // answer "Mark as Done"; guarded against repeat taps (D17)
```

| State | Fields |
|---|---|
| `GoalDetailInitialState`, `GoalDetailLoadingState`, `GoalDetailNotFoundState` | — |
| `GoalDetailLoadedState` | `goal` (`Goal`), `failedAction` (`GoalDetailAction?`: `favorite`, `tracking`, `markDone`), `actionFailureCount`, `doneQuestionCount` (grows when a successful tracking save leaves `goal.asksToMarkDone`) |
| `GoalDetailErrorState` | standard error fields |

Rules: `setProgress` / `setMilestoneDone` emit the updated goal at once (optimistic), call the use case, and on failure put the saved goal back and grow `actionFailureCount` with `failedAction: tracking` (`GO-04.E7`). On success with `asksToMarkDone` they grow `doneQuestionCount` (`D2`). `markDone` failure grows `actionFailureCount` (`failedAction: markDone`); success arrives through `WatchGoals`. A change stream read that finds the goal gone emits `NotFound` (`GO-03.E10`). `_read()` keeps `failedAction`, `actionFailureCount` and `doneQuestionCount` from the current Loaded state, so the `WatchGoals` reload after `saveTracking` never resets them (same rule as `GoalsListCubit` keeping `query` and `actionFailureCount`).

### 5.3 `GoalFormBloc` (Bloc) — `goal_form_bloc.dart` + `goal_form_event.dart` + `goal_form_state.dart`

Pattern: `certificates/presentation/bloc/certificate_form_bloc.dart` (no attachments, no drafts table).

```dart
GoalFormBloc({required GetGoal getGoal, required SaveNewGoal saveNewGoal, required UpdateGoal updateGoal, required MarkGoalDone markDone, required ValidateGoal validate, required CheckPastTargetDate checkPastTargetDate, required Clock clock, this.goalId})
```

| Event | Effect |
|---|---|
| `GoalFormStartedEvent()` | edit: load (`Loading` → `Editing` / `NotFound` / `LoadError`); new: no-op |
| `GoalFormTextChangedEvent(GoalTextField field, String value)` | `enum GoalTextField { title, whyItMatters, area }`; title passes `GoalDraft.limitTitle` |
| `GoalFormTargetDateChangedEvent(DateTime? date)` | set / clear |
| `GoalFormStatusChangedEvent(GoalStatus status)` | `draft.withStatus` (edit only in UI) |
| `GoalFormProgressChangedEvent(double value)` | `draft.withSliderProgress` (edit, no milestones) |
| `GoalFormMilestoneAddedEvent()` | new key = `++_lastMilestoneKey` (starts above the largest loaded id) |
| `GoalFormMilestoneTitleChangedEvent(int key, String title)` | |
| `GoalFormMilestoneDoneChangedEvent(int key, {required bool isDone})` | |
| `GoalFormMilestoneRemovedEvent(int key)` | |
| `GoalFormMilestoneMovedEvent({required int from, required int to})` | final-index semantics |
| `GoalFormTagAddedEvent(String tag)`, `GoalFormTagRemovedEvent(String tag)` | |
| `GoalFormSaveRequestedEvent()` | ignored while `isSaving`; validate (errors → `rejectedSaveCount + 1`); edit and not dirty → `GoalFormClosedState` (no write, `GO-05.E2`); past date (`CheckPastTargetDate`) → `pastDateQuestionCount + 1` and stop (`D1`, `D18`); else save |
| `GoalFormSaveConfirmedEvent()` | "Save anyway": same as above without the past-date check |
| `GoalFormMarkDoneAcceptedEvent()` | from `GoalFormDoneQuestionState`: `MarkGoalDone(id)`; success or failure → `GoalFormSavedState` (failure also sets `markDoneFailed: true` so the page shows "Could not save. Try again."; the goal itself is saved) |
| `GoalFormMarkDoneDeclinedEvent()` | from `GoalFormDoneQuestionState` → `GoalFormSavedState` with the saved status |

| State | Fields |
|---|---|
| `GoalFormLoadingState`, `GoalFormNotFoundState` | — |
| `GoalFormLoadErrorState` | standard error fields, `factory .from(Failure)` |
| `GoalFormEditingState` | `draft`, `isNew` (`bool`), `errors` (`Set<GoalError>`), `isDirty`, `isSaving`, `saveFailure` (`FailureKind?`), `saveFailureCount`, `rejectedSaveCount`, `pastDateQuestionCount` |
| `GoalFormDoneQuestionState` | `goalId`, `status` (saved status) — the save has happened (`D2`, `D18`) |
| `GoalFormSavedState` | `goalId`, `status` (final), `isNew`, `markDoneFailed` (`bool`, default `false`) |
| `GoalFormClosedState` | `goalId?` — left without writing (edit, nothing changed) |

Save outcome: `Success` → if the saved draft `asksToMarkDone` (progress 100, status not Done) → `GoalFormDoneQuestionState`, else `GoalFormSavedState`. `notFound` → `GoalFormNotFoundState` (`GO-05.E8`). `storageFull` / `saveFailed` → back to `Editing` with `isSaving: false`, `saveFailure`, `saveFailureCount + 1`, entries kept (`GO-01.E5`, `GO-05.E6`). Field events are ignored while saving (sibling rule). `GoalDraft.asksToMarkDone` mirrors `Goal.asksToMarkDone`.

### 5.4 `GoalDeletionCubit` (Cubit, app-wide) — `goal_deletion_cubit.dart` + `goal_deletion_state.dart`

Pattern: `notes/presentation/bloc/note_deletion_cubit.dart` (generation guard, `offerId`), single id like `CertificateDeletionCubit`, plus an `_isDeleting` guard (`GO-06.E9`).

```dart
GoalDeletionCubit({required DeleteGoal deleteGoal, required RestoreGoal restoreGoal, required Clock clock})

Future<bool> delete(int goalId);   // false when a delete is running, failed, or was withdrawn meanwhile
Future<void> undo();               // guarded by _isRestoring; past the deadline → expire()
void expire();                     // = clear()
void clear();                      // withdraws any offer; grows the generation
```

| State | Fields |
|---|---|
| `GoalDeletionIdleState` | `deleteFailureCount` |
| `GoalDeletionPendingState` | `goalId`, `deadline`, `offerId`, `undoFailureCount`, `deleteFailureCount`; `Object get offer => (goalId, deadline, undoFailureCount, offerId)` |
| `GoalDeletionRestoredState` | `goalId`, `deleteFailureCount` |

Undo failure re-offers a fresh 5 s window with `undoFailureCount + 1` (`GO-06.E6`).

### 5.5 Home (`features/home/presentation/bloc/`)

| Holder | Pattern | Contract |
|---|---|---|
| `HomeGoalsCubit` + `home_goals_state.dart` | `home_notes_cubit.dart` verbatim, `NoteCount` → `GoalCount` | `Initial`, `Loading`, `Empty`, `Loaded(count)`, `Error`; `void load()` |
| `HomeGoalsInProgressCubit` + `home_goals_in_progress_state.dart` | `home_notes_cubit.dart` + optimistic favorite from `NotesListCubit.toggleFavorite` | `static const shown = 3`; `void load()` subscribes to `GoalsInProgress.watch(limit: shown)`; `Future<void> toggleFavorite(int goalId)`; states `Initial`, `Loading`, `Empty`, `Loaded(goals: List<GoalSummary>, actionFailureCount)`, `Error` |

## 6. App layer changes (R5-8)

- `app/app.dart`: `late final GoalDeletionCubit _goalDeletion = widget.locator<GoalDeletionCubit>();` provided with `BlocProvider.value`, closed in `dispose`.
- `app/widgets/app_gate.dart`: on erase, also `context.read<GoalDeletionCubit>().clear()` (`GO-06.E7`).
- `app/app_undo_listener.dart`:
  - `_offer` gains `(_, _, final GoalDeletionPendingState offer) => _Offer(key: offer.offer, deadline: offer.deadline, hasUndoFailed: offer.undoFailureCount > 0, message: l10n.deletedMessage)` (switch over three states).
  - `_undo()` calls whichever cubit is pending; `_expire()` expires all three.
  - Mutual withdrawal: certificate Pending → `_notes.clear(); _goals.clear()`; note Pending → `_certificates.clear(); _goals.clear()`; goal Pending → `_certificates.clear(); _notes.clear()` (`GO-06.E5`).
  - `GoalDeletionRestoredState(:goalId)` → when unlocked and browsing → `router.go(AppRoutes.goal(goalId))` (`GO-06.E3`, `D15`).
  - `_isBrowsing(String location)` becomes `_isBrowsingFor(String location, {required String list, required String Function(int id) detail})`: `[home, settings, list]` or `detail(id)`. Certificates keep exactly `list: AppRoutes.certificates, detail: AppRoutes.certificate`; goals use `AppRoutes.goals` / `AppRoutes.goal`. Notes behaviour is unchanged.
  - Delete-failure listener added for `GoalDeletionCubit` (`GO-06.E6`).

## 7. DI (`app/di/service_locator.dart`)

New optional parameter `GoalRepository? goals`. New private functions, called after the note ones:

```dart
void _registerGoalData(GoalRepository? goals)      // GoalLocalDatasource(locator()); GoalRepository (goals ?? GoalRepositoryImpl(locator(), locator(), locator())); GoalCount → GoalCountImpl(locator()); GoalsInProgress → GoalsInProgressImpl(locator())
void _registerGoalUseCases(GetIt locator)          // registerFactory for every class in §3 (const ones as `() => const X()`)
void _registerGoalStateHolders(GetIt locator)      // GoalsListCubit (factory); GoalDetailCubit (factoryParam<int>); GoalFormBloc (factoryParam<int?>); GoalDeletionCubit (factory); HomeGoalsCubit; HomeGoalsInProgressCubit
```

Order: infrastructure → datasource → repository → shared interfaces → use cases → state holders (rule §7). `GoalDeletionCubit` is a factory, owned by `MyHubApp` (no mutable singleton).
