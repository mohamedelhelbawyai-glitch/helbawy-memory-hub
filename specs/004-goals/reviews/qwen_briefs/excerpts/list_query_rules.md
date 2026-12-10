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

