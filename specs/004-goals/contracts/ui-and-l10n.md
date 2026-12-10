# Contracts: UI surfaces, routes, tokens and strings

Widgets live in `lib/features/goals/presentation/widgets/` unless a path says otherwise. Every widget uses `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes` and `AppAssetsIcons` only; every string comes from `AppLocalizations`. Command strings (`ls goals/`) are not localized, as in Notes and Certificates.

## 1. Routes (`lib/navigation/app_routes.dart`, `app_router.dart`)

```dart
static const goals = '/goals';
static const goalNew = '$goals/new';
static String goal(int id) => '$goals/$id';
static String goalEdit(int id) => '${goal(id)}/edit';

/// The list after a new goal is saved, on that goal's tab (D9).
static String goalsShowing(GoalStatus status, {required int goalId}) =>
    '$goals?$_status=${status.name}&$_goal=$goalId';
static ({GoalStatus status, int goalId})? goalsShowingOf(Map<String, String> query);
```

`AppRoutes` imports only `lib/shared/goal_overview/domain/entities/goal_status.dart` (never a feature, since shared widgets import `AppRoutes`).

| Path | Page | Navigator | Bloc created in the route builder |
|---|---|---|---|
| `/goals` (+ optional `?status=&goal=`) | `GoalsListPage(clock:, statusRequest:)` | Home branch (tabs shown) | `GoalsListCubit` `..load()` |
| `/goals/new` (declared before `:id`) | `GoalFormPage(clock:)` | root | `GoalFormBloc(param1: null)` |
| `/goals/:id` | `GoalDetailPage(clock:)` | Home branch | `GoalDetailCubit(param1: id)` `..load()`, `key: ValueKey(id)` |
| `/goals/:id/edit` | `GoalFormPage(clock:)` | root | `GoalFormBloc(param1: id)` `..add(GoalFormStartedEvent())`, `key: ValueKey(id)` |

`go_router` keeps the `/goals` page (and its cubit) while `/goals/:id`, `/goals/new` and `/goals/:id/edit` come and go, so tab, search, filters and sort survive inside Goals (`D9`, `D12`, `GO-03.E7`); opening from Home creates a new list page with defaults (`GO-SF.8`, `HOME-GO.1`). A query-only change keeps the same page key (verified in `go_router` 18.1.5 `match.dart`: the key is the matched path).

Home route builder adds `BlocProvider(create: (_) => locator<HomeGoalsCubit>()..load())` and `BlocProvider(create: (_) => locator<HomeGoalsInProgressCubit>()..load())`, passes `clock` to `HomePage(clock:)`, and adds `goals` to the Home route's `routes: [certificates, notes, goals]`.

## 2. Surfaces

### Goals list (`/goals`)

| Part | Contract |
|---|---|
| `GoalsListPage` (page, thin) | `AppPage(appBar: AppBar(title: goalsTitle), sectionSpacing: AppSpacing.s16)`; `CommandHeader(command: 'ls goals/', title: goalsTitle, subtitle: goalsTagline)`; `GoalStatusRequestListener(request: statusRequest)`; `TodayBuilder(clock:, builder: GoalsListView(...))`; `BlocListener` on `actionFailureCount` → `couldNotSave` snack bar (`GO-FAV.3`). |
| `GoalStatusRequestListener` | `StatefulWidget`; in `initState` and in `didUpdateWidget` when the record changes, calls `context.read<GoalsListCubit>().selectStatus(request.status)`. The `goalId` part makes two saves into the same tab distinct. |
| `AddGoalButton` | full-width `FilledButton` `goalsAdd` → `context.go(AppRoutes.goalNew)`; placed inside `GoalsListView` (as `NotesListView` / `CertificatesListView` do), shown only for `Loaded` states and omitted on Loading and Error (`GO-03.E5`, `GO-03.E6`). Pattern `certificates/.../add_certificate_button.dart`. |
| `GoalsListView` | switch on state: `Initial/Loading` → `GoalsSkeleton`; `Error` → `StoredDataError(onRetry: cubit.load)` (`GO-03.E6`); `Loaded` → `AddGoalButton` first, then: `isEmpty` → tabs with 0 counts + `AppEmptyState(iconPath: AppAssetsIcons.inbox, command: r'$ ls goals/ → 0', title: goalsEmptyTitle, description: goalsEmptyBody)` and no search/filter (`GO-03.E3`); otherwise `GoalsSearchField`, `GoalsFilterButton`, `GoalsFilterChips` (when `activeFilterCount > 0`), `GoalStatusTabs`, then tab-empty (`AppEmptyState(title: goalsTabSummary(statusLabel, 0), description: goalsEmptyBody)`, `D10`) or no-matches (`AppEmptyState(iconPath: AppAssetsIcons.searchX, title: listNoMatchesTitle, description: listNoMatchesBody, action: OutlinedButton(listClearAll → cubit.clearAll))`, `GO-SF.6`) or the rows. |
| `GoalStatusTabs` | `StatefulWidget` with a `TabController(length: 4)` synced to `query.status` (`didUpdateWidget` → `animateTo`); `TabBar(isScrollable: true, tabAlignment: TabAlignment.start)`; each tab `'${goalStatusLabel(l10n, status)}'` + count text (`counts[status]`, Western digits); `onTap` → `selectStatus` (`GO-03.1`, `GO-SF.7`). Disposes the controller. |
| `GoalsSearchField` | `StatefulWidget` owning a `TextEditingController`; `TextField` with `hintText: listSearchHint`, prefix `AppIcon(AppAssetsIcons.search)` (no clear button: the spec has none); `onChanged` → `cubit.search`; follows the cubit when `clearAll` empties the search (`D10`). |
| `GoalsFilterButton` | `OutlinedButton.icon(AppAssetsIcons.listFilter)` labelled `listFilterSort` or `listFilterSortCount(n)` when `activeFilterCount > 0` (`GO-SF.5`); opens `showGoalsFilterSheet`. |
| `GoalsFilterSheet` (`showGoalsFilterSheet(context, {required List<Goal> goals, required GoalListQuery query}) → Future<GoalListQuery?>`) | `showModalBottomSheet(isScrollControlled: true)`; `StatefulWidget` holding a draft query; `SectionCaption('// ${listSortBy}')` with three `RadioListTile`/`ChoiceChip` options (`listSortUpdated`, `listSortTitle`, `fieldTargetDate`); `SwitchListTile` `listFavoritesOnly`; `SectionCaption('// ${fieldTags}')` + `Wrap` of `FilterChip('#$tag')` over `GoalListQuery.tagsOf(goals)`; footer `FilledButton(listShowCount(draft.select(goals).length))` → pop draft; `TextButton(listClearAll)` → draft `withoutFilters()`. Dismiss → `null` (nothing changes). No status filter (`GO-SF.2`). |
| `GoalsFilterChips` | `Wrap` of `InputChip`s: `listFavoritesOnly`, `'#$tag'` per tag, `listSortChip(sortLabel)` when sort ≠ default; each `onDeleted` with `deleteButtonTooltipMessage: listRemoveFilter` → `removeFavoritesOnly` / `removeTag` / `resetSort`; trailing `TextButton(listClearAll)` → `clearFilters` (`GO-SF.5`). |
| Rows | `Column` of `GoalSummaryRow(summary: goal.summary, today:, onTap: () => context.go(AppRoutes.goal(goal.id)), onToggleFavorite: () => cubit.toggleFavorite(goal.id))` with `AppSpacing.s12` gaps (`GO-03.2`, `GO-03.E1`, `GO-03.E7`, `GO-FAV.1`). |
| `GoalsSkeleton` | three `ShimmerContainer(height: AppSizes.listRowMinHeight)` with `Semantics(label: loading)`. Pattern `notes/.../notes_skeleton.dart`. |

### Shared row (`lib/shared/goal_overview/presentation/widgets/`, R5-6)

| Widget | Contract |
|---|---|
| `GoalSummaryRow` | `AppCard(onTap:)` → `Row`: `Expanded(Column)` with title (`typography.title`, 1 line, ellipsis, `typedTextDirection`), meta line (`goalAreaAndDate(area, date)` / area only / date only / `goalNoValue`, `typography.caption`, `mutedForeground`, 1 line), `GoalProgressBar(progress)`, `Wrap` of `GoalStatusBadge`, `GoalDueBadge` (when `GoalDue.of(...)` is non-null), up to 2 `TagPill`s + `TagPill('+N')`; trailing `GoalFavoriteButton`. Pattern `notes/.../note_row.dart`. |
| `GoalProgressBar` | `Row`: `Expanded(LinearProgressIndicator(value: progress / 100, minHeight: AppSizes.progressHeight))` + `Text(goalPercent(progress))` (`typography.caption`, Western digits). Mirrors in RTL by default. |
| `GoalStatusBadge` | `AppBadge(goalStatusLabel(l10n, status), variant: …)`: Planned `neutral`, In progress `outline`, Done `success`, Abandoned `neutral` (design variant table). |
| `GoalDueBadge` | `GoalDueToday` → `AppBadge(goalDueToday, warning)`; `GoalDaysLeft` → `AppBadge(goalDaysLeft(days), isSoon ? warning : outline)`; `GoalOverdue` → `AppBadge(goalOverdue, destructive)` (`GO-03.E2`, `GO-03.3`). |
| `GoalFavoriteButton` | `IconButton(tooltip: isFavorite ? goalFavoriteRemove : goalFavoriteAdd, icon: AppIcon(isFavorite ? starFilled : star))`; minimum `AppSizes.touchTarget`. Does not open the row (`GO-FAV.2`). |
| `goalStatusLabel(AppLocalizations l10n, GoalStatus status)` (`goal_status_label.dart`) | maps to `goalStatusInProgress`, `goalStatusPlanned`, `goalStatusDone`, `goalStatusAbandoned`. |

### Goal detail (`/goals/:id`)

| Part | Contract |
|---|---|
| `GoalDetailPage` (thin) | `AppPage(appBar: AppBar(title: goalsTitle, actions: [GoalDetailActions]))`; `BlocConsumer<GoalDetailCubit>`: listener for `actionFailureCount` (→ `couldNotSave`) and `doneQuestionCount` (→ `askToMarkDone(context)` → `cubit.markDone()` on accept); builder: `Initial/Loading` → `GoalsSkeleton`; `NotFound` → `ItemGone(backRoute: AppRoutes.goals)`; `Error` → `StoredDataError`; `Loaded` → `TodayBuilder(clock:, builder: GoalDetailView(...))`. Delete: `deleteGoalAfterConfirming(context, id)` then `context.go(AppRoutes.goals)` (`GO-06.E2`). Edit → `context.go(AppRoutes.goalEdit(id))`. |
| `GoalDetailActions` | star (`GoalFavoriteButton`), Edit `IconButton(tooltip: editAction, AppAssetsIcons.pencil)`, Delete `IconButton(tooltip: deleteAction, AppAssetsIcons.trash2)`; reads the loaded goal; hidden otherwise. Pattern `notes/.../note_detail_actions.dart`. |
| `GoalDetailView` | `Row(GoalStatusBadge, SectionCaption(goalsTitle))`; full title (`typography.h2`, wraps, `typedTextDirection`); `Wrap` of `TagPill`s when any; `GoalFactsCard`; `GoalProgressSection`; outcome line (`goalReached` for Done, `goalSetAside` for Abandoned, `typography.body`, `mutedForeground`); `GoalMilestoneChecklist` when milestones exist; `LabelledSection(label: fieldWhyItMatters)` with text when filled. |
| `GoalFactsCard` | `AppCard` with `LabelledSection(fieldArea)` → area or `goalNoValue`; `LabelledSection(fieldTargetDate)` → `goalNoValue`, or `formatShortDate` alone for Done/Abandoned, or `goalTargetDateLine(date, dueText)` where `dueText` = `goalDaysLeft(n)` / `goalDueToday` / `goalOverdueBy(n)`. Pattern `certificates/.../certificate_facts_card.dart`. |
| `GoalProgressSection` | caption `// ${fieldProgress}` + `goalPercent(progress)`; `StatefulWidget` holding the dragged value; `Slider(min: 0, max: 100, divisions: 20, value:, onChanged: local, onChangeEnd: cubit.setProgress)`; disabled (`onChanged: null`) when `hasMilestones` or status Done/Abandoned (`GO-04.E3`, `GO-02.E2`); resets its local value when the goal's saved progress changes (revert on failure, `GO-04.E7`); help text `goalProgressByMilestones` when milestones exist, else `goalProgressHelp`. |
| `GoalMilestoneChecklist` | caption `// ${fieldMilestones}` + `goalMilestonesDone(done, total)`; one `CheckboxListTile(controlAffinity: leading)` per milestone (title wraps, `typedTextDirection`) → `cubit.setMilestoneDone(id, isDone:)` (`GO-02.E3`). Enabled for every status (`GO-04.E3`). |
| `goal_delete_dialog.dart` | `Future<bool> deleteGoalAfterConfirming(BuildContext context, int goalId)` → `showDestructiveConfirm(title: deleteTitle, body: deleteBody, confirmLabel: deleteConfirm)` then `GoalDeletionCubit.delete` (`GO-06.E1`). Pattern `notes/.../note_delete_dialog.dart`. |
| `goal_questions.dart` | `Future<bool> askToMarkDone(BuildContext)` → `showConfirm(title: goalDoneQuestionTitle, body: goalDoneQuestionBody, confirmLabel: goalMarkDone, cancelLabel: goalNotNow)`; `Future<bool> askToSavePastDate(BuildContext)` → `showConfirm(title: goalPastDateTitle, body: goalPastDateBody, confirmLabel: goalPastDateSave, cancelLabel: goalPastDateChange)`. Dismiss = false. |

### Goal form (`/goals/new`, `/goals/:id/edit`)

| Part | Contract |
|---|---|
| `GoalFormPage` (thin) | Pattern `certificates/.../certificate_form_page.dart`. `BlocConsumer<GoalFormBloc>`: `Editing` → `PopScope(canPop: !isDirty && !isSaving, onPopInvoked → showDiscardChangesDialog → context.pop())` around `GoalFormView`; `Loading` → `_EditProblem(GoalsSkeleton)`; `NotFound` → `_EditProblem(ItemGone(backRoute: AppRoutes.goals))`; `LoadError` → `_EditProblem(StoredDataError)`. Listener: `pastDateQuestionCount` grew → `askToSavePastDate` → `GoalFormSaveConfirmedEvent` on yes (`D1`); `GoalFormDoneQuestionState` → `askToMarkDone` → accepted/declined event (`D2`, `D18`); `GoalFormSavedState` → `savedSnackBar`, (+ `couldNotSave` when `markDoneFailed`), then `isNew ? context.go(AppRoutes.goalsShowing(status, goalId: goalId)) : context.go(AppRoutes.goal(goalId))` (`GO-01.E2`, `GO-05.E7`); `GoalFormClosedState` → `context.go(AppRoutes.goal(id))` without a snack bar (`GO-05.E2`); `saveFailure == saveFailed` → `couldNotSave` snack bar (storage full has its banner). |
| `GoalFormView` | `AppPage(appBar: AppBar(title: isNew ? goalsNewTitle : goalsEditTitle))`: `StorageFullBanner(onRetry: save)` when `saveFailure == storageFull`; `AppTextInput` Title (`maxLength: 80`, hint `goalsHintTitle`, error `titleRequired`, `autofocus: isNew`); `AppTextInput` Why it matters (`isMultiline`, optional, hint `goalsHintWhy`); `AppTextInput` Area (optional, hint `goalsHintArea`); `AppDateInput(label: fieldTargetDate, isOptional: true, today:)`; `GoalStatusChips` (edit only, `U7`); `GoalMilestonesEditor`; `GoalFormProgressSlider` (edit only and only without counted milestones, `U7`); `TagEditor`; `FilledButton(isNew ? save : saveChanges)` (disabled while saving, `D17`); `OutlinedButton(cancel)` → same as Back. |
| `GoalStatusChips` | `FormFieldLabel(fieldStatus)` + `Wrap` of 4 `ChoiceChip`s in `GoalStatus.values` order → `GoalFormStatusChangedEvent`. Pattern `settings/.../choice_setting.dart`. |
| `GoalMilestonesEditor` | `FormFieldLabel(fieldMilestones, isOptional: true)`; empty → `Text(goalMilestonesEmpty)`; else `ReorderableListView.builder(shrinkWrap: true, physics: NeverScrollableScrollPhysics(), buildDefaultDragHandles: false, onReorder: (o, n) => add(GoalFormMilestoneMovedEvent(from: o, to: n > o ? n - 1 : n)))` of `GoalMilestoneRow(key: ValueKey(m.key))`; `OutlinedButton.icon(AppAssetsIcons.plus, goalMilestoneAdd)`; summary `goalMilestonesSummary(done, total, progress)` when counted milestones exist (`GO-02.E2`). |
| `GoalMilestoneRow` | `StatefulWidget` owning its `TextEditingController` (initial title); `ReorderableDragStartListener(AppIcon(gripVertical))`, `Checkbox` → done event, `Expanded(TextField(hintText: goalMilestoneHint))` → title event, `IconButton(tooltip: goalMilestoneMoveUp, chevronUp)` disabled on first, `IconButton(tooltip: goalMilestoneMoveDown, chevronDown)` disabled on last, `IconButton(tooltip: goalMilestoneRemove, x)`. All buttons ≥ `AppSizes.touchTarget`. At 320 px and 2.0× text the title field takes a full line under the controls (`Wrap`/`LayoutBuilder`), never overflowing (`GO-02.E1`). |
| `GoalFormProgressSlider` | caption `// ${fieldProgress}` + `goalPercent`; `Slider(divisions: 20)` → `GoalFormProgressChangedEvent` on change (form saves on Save); help `goalProgressHelp`. |

### Home (`lib/features/home/presentation/`)

| Part | Contract |
|---|---|
| `HomeAreasSection` (changed) | watches three cubits; error in any → one `StoredDataError` retrying all three, and also `HomeGoalsInProgressCubit.load()` when that cubit is in its Error state (slice B; same read error) (`HOME-GO.4`); reading in any → three placeholders; `_NothingYetBanner` only when all three are Empty (`HOME-GO.2`, `D14`); rows `HomeCertificatesRow`, `HomeNotesRow`, `HomeGoalsRow` (`HOME-GO.1`). |
| `HomeGoalsRow` | copy of `home_notes_row.dart`: icon `AppAssetsIcons.target`, title `goalsTitle`, subtitle `itemCount(count)`, `onTap: context.go(AppRoutes.goals)`. |
| `HomeGoalsInProgressSection` | `BlocBuilder<HomeGoalsInProgressCubit>`: `Loaded` → `LabelledSection(label: goalsInProgressTitle)` with up to 3 `GoalSummaryRow(onTap: () => context.push(AppRoutes.goal(id)), onToggleFavorite: cubit.toggleFavorite(id))` inside `TodayBuilder(clock:)` (`HOME-GP.1`, `HOME-GP.3`, `HOME-GP.4`); `Initial`, `Loading`, `Empty`, `Error` → `SizedBox.shrink()` (`HOME-GP.2`; the areas section already shows loading and error). Listener on `actionFailureCount` → `couldNotSave`. |
| `HomePage` (changed) | `HomePage({required this.clock})`; children: `CommandHeader`, `HomeAreasSection`, `HomeGoalsInProgressSection(clock:)` (`D13`). |

## 3. Directionality and the UI matrix

- Titles, areas, milestone titles, tags and why-it-matters use `typedTextDirection(text)`; `ls goals/` stays left to right.
- `TabBar`, chips, `Slider`, `LinearProgressIndicator`, the milestone row and the Undo line follow the ambient direction; `AppIcon` already mirrors directional icons only (star, pencil, trash, check, grip, chevrons up/down do not mirror).
- Dates: `formatShortDate` (`d MMM y`) gives Arabic month names with Western digits (`useWesternDigits()`); counts, percents and days use `int` placeholders (Western digits).
- Every row, tab bar and sheet is checked at 320 px width and 2.0× text in light and dark × EN and AR (`ui_matrix_test.dart`).

## 4. Tokens and assets

No new color, typography, radius or spacing token. Reused: `AppSizes.progressHeight` (4, bar and slider track), `AppSizes.listRowMinHeight`, `AppSizes.touchTarget`, `AppSizes.badgeHeight`, `AppMotion.undo`. Slider, checkbox, chip, tab bar, progress indicator and bottom sheet themes already exist in `utils/style/theme/`. Icons already registered: `target`, `inbox`, `searchX`, `search`, `listFilter`, `star`, `starFilled`, `pencil`, `trash2`, `plus`, `x`, `chevronUp`, `chevronDown`, `gripVertical`, `calendar`, `chevronRight`. No new asset, no persistence key, no env var, no endpoint.

## 5. Strings

### 5.1 Reused keys (no change)

`fieldTitle`, `titleRequired`, `fieldTags`, `fieldOptional`, `tagAdd`, `tagHint`, `tagHelp`, `tagRemove`, `datePick`, `dateClear`, `save`, `saveChanges`, `cancel`, `savedTitle`, `savedBody`, `storageFullTitle`, `storageFullBody`, `retry`, `couldNotSave`, `discardTitle`, `discardBody`, `keepEditing`, `discard`, `errTitle`, `errBody`, `resetApp`, `resetTitle`, `resetBody`, `resetConfirm`, `goneTitle`, `goneBody`, `backToList`, `itemCount`, `editAction`, `deleteAction`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`, `loading`, `homeEmptyTitle`, `homeEmptyBody`.

### 5.2 New keys (add to `lib/l10n/app_en.arb` with an `@key` description, and to `lib/l10n/app_ar.arb`)

Text is taken from the spec's copy tables (`spec.md` *New or Changed Copy* and *Design copy reused as is*). Rows marked **derived** apply the approved copy to a plural form or a placeholder the spec did not spell out; they were approved at the plan checkpoint (Q2 default accepted, U13).

| Key | Placeholders | English | Arabic |
|---|---|---|---|
| `goalsTitle` | | Goals | الأهداف |
| `goalsTagline` | | Where you are heading, with a date to aim for. | وجهتك القادمة، مع تاريخ تسعى إليه. |
| `goalsAdd` | | Add goal | إضافة هدف |
| `goalsNewTitle` | | New goal | هدف جديد |
| `goalsEditTitle` | | Edit goal | تعديل الهدف |
| `goalsEmptyTitle` | | No goals yet | لا توجد أهداف بعد |
| `goalsEmptyBody` | | Write your first goal and give it a date. | اكتب هدفك الأول وحدّد له تاريخًا. |
| `goalsTabSummary` | `status` String, `count` int | {status} · {count} | {status} · {count} |
| `goalsHintTitle` | | Read 24 books this year | مثال: قراءة 24 كتابًا هذا العام |
| `fieldWhyItMatters` | | Why it matters | لماذا يهمني |
| `goalsHintWhy` | | Why this goal matters to you | لماذا يهمك هذا الهدف |
| `fieldArea` | | Area | المجال |
| `goalsHintArea` | | Personal | مثال: شخصي |
| `fieldTargetDate` | | Target date | التاريخ المستهدف |
| `fieldStatus` | | Status | الحالة |
| `fieldMilestones` | | Milestones | المراحل |
| `fieldProgress` | | Progress | التقدّم |
| `goalStatusInProgress` | | In progress | قيد التنفيذ |
| `goalStatusPlanned` | | Planned | مخطط |
| `goalStatusDone` | | Done | منجز |
| `goalStatusAbandoned` | | Abandoned | متروك |
| `goalOverdue` | | Overdue | متأخر |
| `goalDueToday` | | Due today | يستحق اليوم |
| `goalDaysLeft` | `n` int | `{n, plural, one{1 day left} other{{n} days left}}` | `{n, plural, one{باقي يوم واحد} two{باقي يومان} few{باقي {n} أيام} many{باقي {n} يومًا} other{باقي {n} يوم}}` (derived forms) |
| `goalOverdueBy` | `n` int | `{n, plural, one{Overdue by 1 day} other{Overdue by {n} days}}` | `{n, plural, one{متأخر يومًا واحدًا} two{متأخر يومين} few{متأخر {n} أيام} many{متأخر {n} يومًا} other{متأخر {n} يوم}}` (derived forms) |
| `goalTargetDateLine` | `date` String, `due` String | {date} · {due} | {date} · {due} |
| `goalAreaAndDate` | `area` String, `date` String | {area} · {date} | {area} · {date} |
| `goalNoValue` | | — | — |
| `goalPercent` | `progress` int | {progress}% | {progress}% |
| `goalProgressHelp` | | Drag to set progress in steps of 5%. | اسحب لضبط التقدّم بخطوات 5٪. |
| `goalProgressByMilestones` | | Set by your milestones | يُحدَّد من مراحلك |
| `goalMilestonesDone` | `done` int, `total` int | {done} / {total} done | {done} / {total} منجزة |
| `goalMilestonesSummary` | `done` int, `total` int, `progress` int | {done} / {total} done · Progress {progress}% | {done} / {total} منجزة · التقدّم {progress}% (derived order) |
| `goalReached` | | Goal reached. Nice work. | تحقق الهدف. أحسنت. |
| `goalSetAside` | | You set this goal aside. | وضعت هذا الهدف جانبًا. |
| `goalMilestonesEmpty` | | No milestones yet. Add steps to track this goal. | لا توجد مراحل بعد. أضف خطوات لتتابع هذا الهدف. |
| `goalMilestoneAdd` | | Add milestone | إضافة مرحلة |
| `goalMilestoneHint` | | Milestone | مرحلة |
| `goalMilestoneMoveUp` | | Move up | تحريك لأعلى |
| `goalMilestoneMoveDown` | | Move down | تحريك لأسفل |
| `goalMilestoneRemove` | | Remove milestone | إزالة المرحلة |
| `goalPastDateTitle` | | This date has passed | هذا التاريخ مضى |
| `goalPastDateBody` | | The target date is before today. Save the goal anyway? | التاريخ المستهدف قبل اليوم. هل تريد حفظ الهدف على أي حال؟ |
| `goalPastDateSave` | | Save anyway | حفظ على أي حال |
| `goalPastDateChange` | | Change date | تغيير التاريخ |
| `goalDoneQuestionTitle` | | Mark this goal as done? | هل تريد تعليم هذا الهدف كمنجز؟ |
| `goalDoneQuestionBody` | | Progress is at 100%. | وصل التقدّم إلى 100%. |
| `goalMarkDone` | | Mark as Done | تعليمه كمنجز |
| `goalNotNow` | | Not now | ليس الآن |
| `goalFavoriteAdd` | | Add to favorites | إضافة إلى المفضلة |
| `goalFavoriteRemove` | | Remove from favorites | إزالة من المفضلة |
| `goalsInProgressTitle` | | Goals in progress | أهداف قيد التنفيذ |
| `listSearchHint` | | Search in this list | ابحث في هذه القائمة |
| `listFilterSort` | | Filter and sort | تصفية وترتيب |
| `listFilterSortCount` | `n` int | Filter and sort ({n}) | تصفية وترتيب ({n}) |
| `listSortBy` | | Sort by | ترتيب حسب |
| `listSortUpdated` | | Recently updated | الأحدث تحديثًا |
| `listSortTitle` | | Title A to Z | العنوان من أ إلى ي |
| `listSortChip` | `sort` String | Sort by: {sort} | ترتيب حسب: {sort} (derived) |
| `listFavoritesOnly` | | Favorites only | المفضلة فقط |
| `listClearAll` | | Clear all | مسح الكل |
| `listShowCount` | `n` int | Show {n} | عرض {n} (derived) |
| `listRemoveFilter` | | Remove filter | إزالة عامل التصفية |
| `listNoMatchesTitle` | | No matches | لا نتائج مطابقة |
| `listNoMatchesBody` | | Nothing in this list matches those filters. Try fewer filters or a shorter word. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل أو كلمة أقصر. |

The "Target date" sort option reuses `fieldTargetDate`. 65 new keys; 43 reused. Run `flutter gen-l10n` after editing; never edit `lib/l10n/generated/`.
