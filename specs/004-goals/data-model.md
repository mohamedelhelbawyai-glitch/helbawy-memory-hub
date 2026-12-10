# Data Model: Goals

There is no backend and no API contract (`U5`). Every entity, field and rule below comes from `spec.md` (`FR-001`–`FR-010`, `D1`–`D20`, `U6`–`U10`, `A6`, `A7`) and the Claude design. Nothing here adds a field the spec does not name; storage-only columns (`deleted_at`, `position`, ids) carry the spec's "deleted marker", "order" and "identity".

## 1. Shared domain (`lib/shared/goal_overview/domain/entities/`)

Home must show goal rows that look like the list rows (`HOME-GP.4`) without importing the Goals feature, so the row-level types live in a shared module (R5-6).

| Type | Fields / values | Notes |
|---|---|---|
| `GoalStatus` (`goal_status.dart`) | `enum GoalStatus { inProgress, planned, done, abandoned }` | Declaration order = tab order (`GO-03.1`, `U6`). `bool get isOpen => this == planned \|\| this == inProgress` (badge rule `U9`). |
| `GoalSummary` (`goal_summary.dart`) | `id` (`int`), `title` (`String`), `area` (`String?`), `targetDate` (`DateTime?`, date only), `status` (`GoalStatus`), `progress` (`int` 0–100), `tags` (`List<String>`), `isFavorite` (`bool`) | What a row shows (`GO-03.2`, `GO-03.E1`). Value equality like `Note`. `copyWith(isFavorite:)` for the optimistic star. |
| `GoalDue` (`goal_due.dart`) | `sealed class GoalDue`; `GoalDueToday`, `GoalDaysLeft(int days)` with `bool get isSoon => days <= soonDays`, `GoalOverdue(int days)` | `static const soonDays = 14` (`GO-03.E2`). `static GoalDue? of({required GoalStatus status, required DateTime? targetDate, required DateTime today})` returns `null` when `!status.isOpen` or `targetDate == null` (`U9`). Days come from `daysBetween(today, targetDate)` (`lib/core/calendar_date.dart`, `D20`). `0` → `GoalDueToday`; `> 0` → `GoalDaysLeft`; `< 0` → `GoalOverdue(-days)`. |

`lib/core/calendar_date.dart` (R5-5): `DateTime dateOnly(DateTime moment)` and `int daysBetween(DateTime from, DateTime to)` (whole calendar days via `DateTime.utc`, unmoved by daylight saving; same body as `CertificateStatus.daysBetween`, which then delegates to it).

## 2. Goals domain (`lib/features/goals/domain/entities/`)

| Type | Fields / values |
|---|---|
| `GoalMilestone` (`goal_milestone.dart`) | `id` (`int`), `title` (`String`, non-empty), `isDone` (`bool`) |
| `Goal` (`goal.dart`) | `id` (`int`), `title` (`String`), `whyItMatters` (`String?`), `area` (`String?`), `targetDate` (`DateTime?`), `status` (`GoalStatus`), `progress` (`int`), `completedAt` (`DateTime?`), `isFavorite` (`bool`), `milestones` (`List<GoalMilestone>`, in order), `tags` (`List<String>`), `createdAt` (`DateTime`), `updatedAt` (`DateTime`) |
| `GoalMilestoneDraft` (`goal_milestone_draft.dart`) | `key` (`int`, local identity for reorder and text fields; unique within one form), `title` (`String`), `isDone` (`bool`) |
| `GoalDraft` (`goal_draft.dart`) | `title` (`String`), `whyItMatters` (`String`), `area` (`String`), `targetDate` (`DateTime?`), `status` (`GoalStatus`, default `planned`), `progress` (`int`, default `0`), `milestones` (`List<GoalMilestoneDraft>`), `tags` (`List<String>`) |
| `GoalSort` (`goal_list_query.dart`) | `enum GoalSort { recentlyUpdated, titleAToZ, targetDate }` (default `recentlyUpdated`) |
| `GoalListQuery` (`goal_list_query.dart`) | `status` (`GoalStatus`, default `inProgress`), `search` (`String`, default `''`), `favoritesOnly` (`bool`), `tags` (`Set<String>`), `sort` (`GoalSort`) |

### 2.1 Rules (pure Dart, unit-tested)

**Progress (`GoalProgress`, `goal_progress.dart`; `FR-002`, `D4`, `D5`, `GO-02.E6`, `SC-003`)**

- `static const step = 5`, `static const full = 100`.
- `static int ofMilestones({required int done, required int total})` = `(done * 200 + total) ~/ (2 * total)` (nearest whole percent, halves up): 1/8 → 13, 1/3 → 33, 2/3 → 67, 0/n → 0, n/n → 100. `total > 0` is a precondition (asserted).
- `static int snapToStep(double value)` = `((value / step).round() * step).clamp(0, full)`.
- `static GoalStatus statusAfterRise(GoalStatus status, int progress)` = `planned` with `progress > 0` → `inProgress`; anything else unchanged (`D4`, `A6`: no other automatic change, never downward).

**Goal (`goal.dart`)**

- `GoalSummary get summary` maps the row fields.
- `Goal withSliderProgress(double value)`: `progress = snapToStep(value)`, `status = statusAfterRise(status, progress)`. Only valid with no milestones and status open (the UI disables it otherwise, `GO-04.E3`, `GO-02.E2`).
- `Goal withMilestoneDone(int milestoneId, {required bool isDone})`: updates that milestone, `progress = ofMilestones(...)`, `status = statusAfterRise(...)` (`GO-02.E3`). Works for Done and Abandoned goals too (`GO-04.E3`); status never drops (`A6`).
- `bool get asksToMarkDone => progress == GoalProgress.full && status != GoalStatus.done` (`D2`, `GO-04.E1`).

**Draft (`goal_draft.dart`; `FR-001`, `GO-01.E4`, `D4`, `D5`, `D6`)**

- `static const maxTitleLength = 80`, `static const maxTags = 8`; `static String limitTitle(String)` (runes, same as `NoteDraft.limitTitle`).
- `factory GoalDraft.of(Goal goal)` (edit opening; milestone `key` = milestone `id`).
- `withTag(String raw)` / `withoutTag(String tag)`: trim, drop one leading `#`, ignore empty, duplicate (exact match) or 9th (same as `NoteDraft.withTag`).
- `withSliderProgress(double value)`: only when `countedMilestones` is empty; `progress = snapToStep`, `status = statusAfterRise` (`D4`).
- `withStatus(GoalStatus status)`: sets the chosen status (`D4`: a chip picked later wins); choosing `done` with no counted milestones sets `progress = 100` (`D6`); with milestones progress stays the milestone share.
- `withMilestoneAdded(int key)`, `withMilestoneTitle(int key, String title)`, `withMilestoneDone(int key, {required bool isDone})`, `withMilestoneRemoved(int key)`, `withMilestoneMoved({required int from, required int to})` where `to` is the **final index** (remove at `from`, insert at `to`). Move up = `(i, i - 1)`, Move down = `(i, i + 1)`; the drag handler converts Flutter's `onReorder(oldIndex, newIndex)` with `newIndex > oldIndex ? newIndex - 1 : newIndex` before dispatching (`GO-02.3`, `GO-02.E1`). After any milestone change, when `countedMilestones` is non-empty: `progress = ofMilestones(done, total)`, `status = statusAfterRise(status, progress)` (`GO-01.E6`, `U10`). When the last counted milestone goes, progress keeps its last value (`D5`, `GO-02.E5`).
- `List<GoalMilestoneDraft> get countedMilestones` = milestones whose `title.trim()` is non-empty (`GO-02.E4`).
- `bool get hasMilestones => countedMilestones.isNotEmpty` (slider hidden/locked, `GO-02.E2`).
- `GoalDraft resolvedForSave()`: trims title (limit 80), trims `whyItMatters` and `area`, drops milestones with empty titles and trims the rest, recomputes progress from counted milestones when any.
- Value equality over every field (dirty check, `GO-05.E2`). `isDirty` = `draft != opening` in the bloc.

**Completion date (`GoalCompletion`, `goal_completion.dart`; `D3`, `GO-04.3`, `GO-04.E5`)**

`static DateTime? dateFor({required GoalStatus newStatus, required GoalStatus? previousStatus, required DateTime? previousDate, required DateTime now})`:
`newStatus != done` → `null`; `previousStatus == done` → `previousDate`; otherwise → `now`.

**Validation (`ValidateGoal`, use case)**: `enum GoalError { titleRequired }`; `Set<GoalError> call(GoalDraft draft)` → `titleRequired` when `draft.title.trim().isEmpty` (`GO-01.2`, `GO-05.E4`).

**Past-date warning (`CheckPastTargetDate`, use case; `D1`, `GO-01.3`, `GO-05.E5`)**: `bool call(GoalDraft draft, {required GoalDraft? opening, required DateTime today})` → true when `draft.targetDate != null`, `daysBetween(today, draft.targetDate!) < 0`, and (new goal, or `draft.targetDate != opening.targetDate`).

**List query (`GoalListQuery`; `GO-03.E8`, `GO-SF.1`–`GO-SF.8`, `D10`, `D11`)**

- `bool matches(Goal goal)`: `goal.status == status`; search (trimmed, lower-cased) is empty or contained in `goal.title.toLowerCase()` or in any lower-cased tag; `favoritesOnly` → `goal.isFavorite`; non-empty `tags` → goal has any of them.
- `List<Goal> select(List<Goal> goals)`: `goals.where(matches)` sorted by `sort`:
  - `recentlyUpdated`: `updatedAt` desc, then `createdAt` desc, then `id` desc (`D11`).
  - `titleAToZ`: `title.toLowerCase()` ascending (code-point order; see research R-7), ties by `updatedAt` desc, `id` desc.
  - `targetDate`: earliest first, `null` last, ties by `updatedAt` desc, then `id` desc (`GO-SF.4`, `D11`).
- `static Map<GoalStatus, int> countByStatus(List<Goal> goals)` — every status present (0 when none); ignores search and filters (`GO-SF.7`, `SC-004`).
- `static List<String> tagsOf(List<Goal> goals)` — distinct tags of all visible goals, sorted by lower-cased text (`GO-SF.2`).
- `int get activeFilterCount` = `(favoritesOnly ? 1 : 0) + tags.length + (sort != recentlyUpdated ? 1 : 0)` (`GO-SF.5`).
- `GoalListQuery withoutFilters()` (keeps `status` and `search`), `GoalListQuery cleared()` (also empties `search`, `D10`), `copyWith(...)`.

## 3. Database (`lib/handlers/database/app_schema.dart`, migration 3, R5-1)

`appMigrations` becomes `[_createCertificates, _createNotes, _createGoals]` (schema version 3). Migrations 1 and 2 are untouched.

```sql
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  why_it_matters TEXT,                -- null = not filled
  area TEXT,                          -- null = not filled
  target_date TEXT,                   -- 'yyyy-MM-dd', null = no date (same encoding as certificates.issue_date)
  status TEXT NOT NULL CHECK (status IN ('planned', 'in_progress', 'done', 'abandoned')),
  progress INTEGER NOT NULL CHECK (progress BETWEEN 0 AND 100),
  completed_at INTEGER,               -- epoch ms; set only while status = 'done'
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,        -- epoch ms
  updated_at INTEGER NOT NULL,        -- epoch ms
  deleted_at INTEGER,                 -- null = visible
  CHECK ((status = 'done') = (completed_at IS NOT NULL))
);
CREATE INDEX goals_listing
ON goals (deleted_at, status, updated_at, created_at, id);

CREATE TABLE goal_milestones (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  title TEXT NOT NULL CHECK (length(trim(title)) > 0),
  is_done INTEGER NOT NULL DEFAULT 0 CHECK (is_done IN (0, 1)),
  UNIQUE (goal_id, position)
);

CREATE TABLE goal_tags (
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (goal_id, position)
);
```

Status names in storage (`GoalRowModel.statusNames`): `planned`, `in_progress`, `done`, `abandoned` ↔ `GoalStatus.planned`, `.inProgress`, `.done`, `.abandoned`.

### 3.1 Queries and writes (`GoalLocalDatasource`)

| Operation | SQL behaviour | Spec |
|---|---|---|
| `readVisible({int? id})` | `goals WHERE deleted_at IS NULL [AND id = ?] ORDER BY updated_at DESC, created_at DESC, id DESC`, plus milestones `ORDER BY goal_id, position` and tags `ORDER BY goal_id, position`, in one read transaction | `GO-03.E8`, `FR-004` |
| `readInProgress({required int limit})` | same, `AND status = 'in_progress'`, `LIMIT ?` | `HOME-GP.1`, `D13` |
| `countVisible()` | `SELECT COUNT(*) FROM goals WHERE deleted_at IS NULL` | `HOME-GO.1`, `HOME-GO.3` |
| `insert(GoalDraft draft, {required DateTime now})` | one transaction: insert goal (`created_at = updated_at = now`, `is_favorite = 0`, `completed_at = null`), milestones with `position` 0.., tags with `position` 0..; returns id | `GO-01.4`, `GO-01.E6` |
| `update(int id, GoalDraft draft, {required DateTime now})` | one transaction: read `status, completed_at` of the visible row (none → `MissingGoal`); `completed_at = GoalCompletion.dateFor(...)`; update fields, `updated_at = now`; delete and re-insert milestones and tags (keeps `created_at`, `is_favorite`) | `GO-05.1`, `D3`, `GO-05.E8` |
| `saveTracking(Goal goal, {required DateTime now})` | one transaction: update `progress`, `status`, `updated_at = now` where visible (0 rows → `MissingGoal`); update `is_done` of each milestone by `id` and `goal_id` | `GO-04.1`, `GO-02.E3`, `D19` |
| `markDone(int id, {required DateTime now})` | `UPDATE goals SET status = 'done', completed_at = now, updated_at = now WHERE deleted_at IS NULL AND id = ? AND status != 'done'`; 0 rows → re-check visibility: missing → `MissingGoal`, already done → no-op | `GO-04.E1`, `D3`, `D19` |
| `setFavorite(int id, {required bool isFavorite})` | update `is_favorite` only, where visible (0 rows → `MissingGoal`); **never** `updated_at` | `GO-FAV.2`, `A7` |
| `markDeleted(int id, {required DateTime now})` | `deleted_at = now` where visible (0 rows → `MissingGoal`); milestones and tags stay; `updated_at` untouched | `GO-06.1`, `FR-004` |
| `unmarkDeleted(int id)` | `deleted_at = NULL WHERE deleted_at IS NOT NULL AND id = ?` (0 rows → `MissingGoal`); nothing else changes | `GO-06.E3`, `D19` |

Error mapping (`GoalRepositoryImpl`, copied from `NoteRepositoryImpl`): reads → `storageUnreadable`; writes → `notFound` for `MissingGoal`, `storageFull` for `ENOSPC` (28) / `SQLITE_FULL` (13), else `saveFailed`. `StartupCleanup.run()` is awaited before each read and write, as in Notes.

## 4. Migrations, damaged storage, reset, backup

- **v2 → v3**: `onUpgrade` runs `_createGoals` in sqflite's version transaction; certificates and notes rows stay (test in `app_database_test.dart`).
- **Damaged database**: `AppDatabase` behaviour is unchanged; a read failure is `storageUnreadable` and shows the read error, never the empty state (`GO-03.E6`, `GO-03.E9`, `HOME-GO.4`).
- **Reset** (`FR-007`, `GO-06.E7`): `EraseAppData` → `LocalData.eraseAll()` → `AppDatabase.delete()` removes `my_hub.db`, so all goals, deleted goals, milestones and tags go with it. No change to `lib/shared/local_data/`.
- **Backup** (`FR-008`): `<support>/hub/db/my_hub.db` is already in device backup; App lock data stays excluded. No platform change.

## 5. State transitions (status)

```
            slider/tick >0 (auto, D4)         Edit chip
 Planned ───────────────────────────▶ In progress ◀──────────▶ Abandoned
    ▲  ▲                                   │                     ▲
    │  └──────────── Edit chip ────────────┼─────────────────────┘
    │                                      │ "Mark as Done" (D2) or Edit chip Done
    └──────────── Edit chip ─────────── Done (completed_at = now; leaving clears it, D3)
```

Only two automatic moves exist: Planned → In progress when progress rises above 0 (`D4`), and Done after the owner accepts the 100% question (`D2`). Nothing moves a status down by itself (`A6`, `GO-04.E2`).
