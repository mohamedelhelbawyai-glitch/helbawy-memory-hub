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
