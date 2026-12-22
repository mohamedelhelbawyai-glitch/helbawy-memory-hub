# goals

## Purpose
The owner records goals with a title, why it matters, area, target date, status (In progress, Planned, Done, Abandoned), progress 0-100%, milestones, tags and a star; stored locally in SQLite (`my_hub.db`, tables `goals` and `goal_milestones`, schema version 3); no network. Spec: `specs/004-goals/`.

## Flows
- Home row "Goals" with the count -> list (`/goals`) opening on In progress; four status tabs with counts; rows with title, area and date, progress bar, status and due badges, up to 2 tags +N, star that never reorders.
- Search, filter and sort (list, above the tabs once there are goals): "Search in this list" matches title or tags ignoring case; "Filter and sort" is the shared sheet of `lib/shared/list_query/` (feature `005`): `// Sort by` with Title, Created, Updated and Target date (a goal without one goes last in both directions) and Ascending / Descending, "Favorites only", `// Area` (the areas in use, any of them), `// Tags` (#tag chips, any of them) and "Show N"; changes apply on "Show N" and dismissing changes nothing; active choices show as chips with "Remove filter" and "Clear all" (keeps the search); "No matches" with "Clear all" also clears the search; an empty tab wins over "No matches" (D10); tabs keep search, filters and sort and their counts ignore them; the detail's Back keeps them. The chosen sort is kept on the device across visits and restarts; opening Goals from Home resets search and filters (D12, `005` D14). With no sort chosen the order is Updated, newest first.
- Add (`/goals/new`, no tabs): title (80 characters), why it matters, area, optional target date, milestones (add, tick, drag or Move up / Move down, remove), tags; a past date asks "Save anyway" or "Change date" (D1); saving at 100% asks "Mark as Done" or "Not now" (D2); after saving the list shows the goal's tab with "Saved" (D9).
- Detail (`/goals/:id`): status badge, full title, tags, area and target date with days left / Due today / Overdue by N days (date alone for Done and Abandoned), progress slider in 5% steps that saves on release and moves Planned to In progress (D4, D7), slider off for Done / Abandoned and when milestones set progress, milestone ticks that recompute progress (also for Done goals), "Goal reached. Nice work." (success colour with a check) / "You set this goal aside.", why it matters, star, Edit and Delete; failed saves revert and say "Could not save. Try again."; missing goal shows "This item is gone".
- Edit (`/goals/:id/edit`): the form filled with the goal, plus status chips (the chip picked last wins over the slider; Done without milestones sets 100%) and, without milestones, a progress slider; Save with no changes leaves without a write or message; the past-date question only when the date changed; saving at 100% not Done asks after the save; a goal deleted meanwhile shows "This item is gone"; back to the detail with "Saved".
- Delete (from detail): "Move to Recently Deleted?" with the 5-second note, then the list; "Moved to Recently Deleted" with Undo for 5 seconds, one offer shared with Certificates and Notes (a new delete in any area withdraws the other offer); Undo restores the goal unchanged and opens its detail when browsing; erase on reset withdraws the offer.
- Home "Goals in progress" (owned by Home, through `shared/goal_overview/`): up to 3 In progress goals, newest updated first, below the area rows, with the same row and star; hidden when there are none.

## State holders
| Holder | Role |
|---|---|
| `GoalsListCubit` | list, tab, search, filters (`ListFilters`) and the saved sort, star |
| `GoalDetailCubit` | one goal: progress, milestones, star, the Done question |
| `GoalFormBloc` | new or edited goal form, status chips and slider, past-date and Done questions, save, closing without changes |
| `GoalDeletionCubit` | app-wide delete and 5-second Undo, owned by `MyHubApp`, shown by `AppUndoListener`, cleared by `AppGate` on erase |

## Decisions
- Point to D1-D20 in `specs/004-goals/spec.md` and the plan `specs/004-goals/plan.md`.
- Key decisions: D1, D2, D5, D7, D8 (milestone order only in the form), D9, D14 (Home empty state only when all three areas are 0), D16.

## Layers
- `domain/`: entities (`Goal`, `GoalMilestone`, `GoalDraft`, `GoalProgress`, `GoalCompletion`, `GoalListQuery`), repository interface, one use case per action.
- `data/`: row models, SQL datasource, `GoalRepositoryImpl`, `GoalCountImpl`, `GoalsInProgressImpl`.
- `presentation/`: `bloc/`, `pages/`, `widgets/`.

## Depends on
`core/`, `handlers/database/`, `shared/goal_overview/` (status, due, summary, count and in-progress interfaces, and the shared row widgets used by Home), `shared/local_data/`, shared widgets, `navigation/app_routes.dart`. Home reads goals only through `shared/goal_overview/`.

## Status
WI-0005 built: Slice A (T001-T109) list by status, add, detail tracking, Home Goals row; Slice B (T111-T162) edit, status chips, delete with Undo, Home "Goals in progress", search, filter and sort, UI matrix and flows. Status: done (code review, verification and registry run by the orchestrator). Device checks in `specs/004-goals/quickstart.md` are pending device QA.

## Recently Deleted (WI-0006)
Out-of-scope item "Recently Deleted screen" of this feature is now built in `lib/features/settings/` (see `settings.md`); the delete dialog says an entry can be restored for 30 days.
