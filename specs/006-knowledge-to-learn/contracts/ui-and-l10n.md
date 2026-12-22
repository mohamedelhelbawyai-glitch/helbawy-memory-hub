# Contracts: UI surfaces, routes, tokens and strings

Widgets live in `lib/features/learning/presentation/widgets/` unless a path says otherwise. Every widget uses `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes` and `AppAssetsIcons` only; every user-facing string comes from `AppLocalizations`. Command strings (`ls learning/`) are not localized, matching all sibling areas. Look follows the Claude design (`specs/design_refs/skills/project/Main.dc.html`, section `learning`); behaviour follows `spec.md` (`U5`).

## 1. Routes (`lib/navigation/app_routes.dart`, `app_router.dart`)

```dart
static const learning = '/learning';
static const learningNew = '$learning/new';
static String learningTopic(int id, {int? offerSkillToken}) =>
    offerSkillToken == null
        ? '$learning/$id'
        : '$learning/$id?$_offerSkill=$offerSkillToken';
static String learningTopicEdit(int id) => '${learningTopic(id)}/edit';

static const _created = 'created';
static const _offerSkill = 'offerSkill';

/// The list after a new topic is saved, selecting the `To learn` tab (D1).
static String learningCreated(int topicId) => '$learning?$_created=$topicId';

static int? learningCreatedOf(Map<String, String> query) =>
    int.tryParse(query[_created] ?? '');

static int? learningOfferSkillOf(Map<String, String> query) =>
    int.tryParse(query[_offerSkill] ?? '');
```

| Path | Page | Navigator | Holders created in the route builder |
|---|---|---|---|
| `/learning` | `LearningListPage(createdTopicId:)` | Home branch (tabs shown) | `LearningListCubit` `..load()` |
| `/learning/new` (declared before `:id`) | `LearningTopicFormPage(clock:)` | root | `LearningTopicFormBloc(param1: null)` |
| `/learning/:id` | `LearningTopicDetailPage(offerSkillToken:)` | Home branch | `LearningTopicDetailCubit(param1: id)` `..load()`, `key: ValueKey(id)` |
| `/learning/:id/edit` | `LearningTopicFormPage(clock:)` | root | `LearningTopicFormBloc(param1: id)` `..add(LearningTopicFormStartedEvent())`, `key: ValueKey(id)` |

- Home's route updates `routes: [certificates, notes, skills, goals, learning]` and adds `BlocProvider(create: (_) => locator<HomeLearningCubit>()..load())`.
- `/learning` and its cubit stay mounted while detail and form come and go, so selected tab, filters and sort survive inside `To learn`; opening from Home builds a fresh list page with defaults (`To learn` tab, no filters, `"Priority, then review date"`, `D1`, `D5`, `KL-02.E10`, `KL-FS.7`).
- KL-05 handoff:
  - Opening pre-filled New Skill from topic detail: `final createdSkillId = await context.push<int>(AppRoutes.skillNew, extra: SkillPrefill(name: topic.title, notes: topic.savedNotesForSkill));`. Saving returns `createdSkillId` via `context.pop(saved.skillId)`; cancelling or `"Open existing skill"` resolves to `null`.
  - Opening a linked skill from topic detail (`// Linked skill`): `context.push(AppRoutes.skill(linkedSkill.id))`, so Back returns to the topic detail (`KL-05.E5`). A skill gone at tap shows Skills' existing `ItemGone` screen (`KL-05.E8`).
- `appRedirect` is unchanged.

## 2. Surfaces

### Learning list (`/learning`)

| Part | Contract |
|---|---|
| `LearningListPage` (thin) | `AppPage(appBar: AppBar(title: learningTitle), sectionSpacing: AppSpacing.s16)`; `CommandHeader(command: 'ls learning/', title: learningTitle, subtitle: learningTagline)`; `LearningTabRequestListener(createdTopicId:)` wrapping `LearningListView`; `BlocListener` on `actionFailureCount` → `couldNotSave` snack bar (`KL-FAV.3`). Pattern `goals_list_page.dart` |
| `LearningTabRequestListener` | `StatefulWidget` tracking last handled `createdTopicId`; when non-null and changed, calls `context.read<LearningListCubit>().selectStage(LearningStage.toLearn)` (`KL-01.E5`, `D1`). Pattern `goal_status_request_listener.dart` |
| `AddTopicButton` | full-width `FilledButton(learningAdd)` → `context.go(AppRoutes.learningNew)`; inside `LearningListView`, only for `Loaded` (`KL-02.E5`). Pattern `add_goal_button.dart` |
| `LearningListView` | `Initial/Loading` → `LearningSkeleton` (no Add button); `Error` → `StoredDataError(onRetry: cubit.load)` (`KL-02.E6`); `Loaded` → `AddTopicButton`, then when `!isEmpty`: `LearningFilterButton`, `LearningFilterChips` (when `query.activeCount > 0`), then `LearningStageTabs(selected:, counts:, onSelected:)`, then body: `isEmpty` → `AppEmptyState(iconPath: AppAssetsIcons.inbox, command: r'$ ls learning/ → 0', title: learningEmptyTitle, description: learningEmptyBody)` (`KL-02.E3`); else `isTabEmpty` → `AppEmptyState(iconPath: AppAssetsIcons.inbox, title: learningTabSummary(stageLabel, 0), description: learningEmptyBody)` (`KL-02.E4`, `D2`); else `shownIn(order).isEmpty` → `AppEmptyState(iconPath: AppAssetsIcons.searchX, title: listNoMatchesTitle, description: learningNoMatchesBody, action: OutlinedButton(listClearAll → cubit.clearAll))` (`KL-FS.5`); else `Column` of `LearningTopicRow` (`AppSpacing.s12` gaps). Pattern `goals_list_view.dart` |
| `LearningStageTabs` | `TabBar(isScrollable: true, tabAlignment: TabAlignment.start)` with 3 tabs in `LearningStage.values` order (`To learn`, `Learning`, `Learned`), each showing label + total count ignoring filters (`KL-02.1`, `KL-FS.6`). Pattern `goal_status_tabs.dart` verbatim |
| `learningTitleOrderOf(BuildContext)` (`learning_title_order_of.dart`) | `Localizations.localeOf(context).languageCode == 'ar' ? LearningTitleOrder.arabicFirst : LearningTitleOrder.latinFirst` |
| `learningLabels` (`learning_labels.dart`) | `learningStageLabel(l10n, stage)`, `learningPriorityLabel(l10n, priority)`, `learningSortLabel(l10n, sort)`, `linkedSkillLevelLabel(l10n, SkillReferenceLevel)` |
| `LearningPriorityBadge` | `AppBadge(learningPriorityLabel(l10n, priority), variant:)` — `high` → `AppBadgeVariant.warning`, `medium` → `AppBadgeVariant.outline`, `low` → `AppBadgeVariant.neutral` (`KL-02.E2`) |
| `LearningTopicRow` | `AppCard(onTap: context.go(AppRoutes.learningTopic(topic.id)))` → `Row`: `Expanded(Column)` with title (`typography.title`, 1 line, ellipsis, `typedTextDirection`), metadata line `learningRowMeta(learningLinkCount(links.length), reviewOn != null ? formatShortDate(reviewOn, locale) : learningNoReviewDate)` (`typography.caption`, `mutedForeground`), `Wrap` of `LearningPriorityBadge(priority)` + up to 2 `TagPill`s + `TagPill('+N')` when `tags.length > 2`; trailing `LearningFavoriteButton` (`KL-02.2`, `KL-02.E2`, `D3`). Source is never repeated on the row. Pattern `skill_row.dart` / `goal_summary_row.dart` |
| `LearningFavoriteButton` | `IconButton(tooltip: isFavorite ? learningFavoriteRemove : learningFavoriteAdd, icon: AppIcon(isFavorite ? starFilled : star))`, min `AppSizes.touchTarget`; never opens the row (`KL-FAV.2`). Pattern `skill_favorite_button.dart` |
| `LearningSkeleton` | three `ShimmerContainer(height: AppSizes.listRowMinHeight)` with `Semantics(label: loading)`. Pattern `skills_skeleton.dart` |
| `LearningFilterButton` | `OutlinedButton.icon(AppAssetsIcons.listFilter)` with `listFilterSort` or `listFilterSortCount(n)` (`KL-FS.4`); opens `showLearningFilterSheet`. Pattern `skills_filter_button.dart` |
| `LearningFilterSheet` (`showLearningFilterSheet(context, {required List<LearningTopic> topics, required LearningListQuery query, required LearningTitleOrder order}) → Future<LearningListQuery?>`) | `showModalBottomSheet(isScrollControlled: true, useSafeArea: true)`; local draft query; `SectionCaption('// $listSortBy')` + 4 `ChoiceChip`s (`learningSortDefault`, `learningSortReviewDate`, `listSortTitle`, `listSortUpdated`); `SwitchListTile(listFavoritesOnly)`; `SectionCaption('// $fieldPriority')` + 3 `FilterChip`s in `LearningPriority.values` order (`Low`, `Medium`, `High`); `SectionCaption('// $fieldTags')` + `FilterChip('#${option.label}')` per `tagOptionsOf`, hidden when empty; footer `FilledButton(listShowCount(draft.matchCount(topics)))` (matching count in selected tab) → pop draft, `TextButton(listClearAll)` → draft `cleared()`. Dismiss → `null` (`KL-FS.1`–`3`). Pattern `skills_filter_sheet.dart` |
| `LearningFilterChips` | `Wrap` of `InputChip`s: `listFavoritesOnly`, one per selected priority label, `'#label'` per selected tag, `listSortChip(learningSortLabel(l10n, sort))` when sort != default; each `onDeleted` with `deleteButtonTooltipMessage: listRemoveFilter`; trailing `TextButton(listClearAll)` → `clearAll` (`KL-FS.4`). Pattern `skills_filter_chips.dart` |

### Topic detail (`/learning/:id`)

| Part | Contract |
|---|---|
| `LearningTopicDetailPage` (thin) | Wraps `AppPage(appBar: AppBar(title: learningTitle, actions: [LearningTopicDetailActions]))` in `PopScope` when `Loaded` (`canPop: !hasUnsavedNotes && !isSavingNotes`, confirming Discard on back when `hasUnsavedNotes`, `KL-03.E6`). Listeners: `actionFailureCount` → `couldNotSave` snackbar; `linkFailureCount` → `linkFailed` snackbar (`KL-03.E8`); `notesSavedCount` → `savedSnackBar` (`KL-03.E5`); `addSkillPromptCount` → `_offerAddAsSkill(context)`; `SkillPromptRequestListener(offerSkillToken:)` → `_offerAddAsSkill(context)` once after Edit changes stage to `Learned`. Edit checks `hasUnsavedNotes` → Discard dialog before `context.go(AppRoutes.learningTopicEdit(id))` (`KL-03.E6`). Both `"Add as skill"` entry points call `_startAddAsSkill(context)` which checks `hasUnsavedNotes` → Discard dialog (`L2`), then pushes `/skills/new` with `SkillPrefill` and calls `cubit.linkSkill(createdId)` on return (`KL-05.2`, `KL-05.3`). Delete → `deleteLearningTopicAfterConfirming(context, id)` then `context.go(AppRoutes.learning)` (`KL-04.E10`). Builder: `Initial/Loading` → `LearningSkeleton`; `NotFound` → `ItemGone(backRoute: AppRoutes.learning)` (`KL-02.E9`); `Error` → `StoredDataError`; `Loaded` → `LearningTopicDetailView` |
| `SkillPromptRequestListener` | `StatefulWidget` tracking last handled `offerSkillToken`; once the detail is `Loaded` with `detail.canAddAsSkill`, invokes `onPrompt()` once so rebuilds and App lock/unlock never re-open the dialog |
| `LearningTopicDetailActions` | `LearningFavoriteButton`, Edit `IconButton(tooltip: editAction, pencil)`, Delete `IconButton(tooltip: deleteAction, trash2)`; shown only for `Loaded`. Pattern `skill_detail_actions.dart` |
| `LearningTopicDetailView` | Header: `Row` of `LearningPriorityBadge(topic.priority)` + `SectionCaption(learningTitle)`; full wrapping title (`typography.h2`, `typedTextDirection`); `Wrap` of `TagPill`s when non-empty; `LearningTopicFactsCard`; `LearningStageSection`; `LearningLinkedSkillSection` (when `detail.linkedSkill != null` OR `detail.canAddAsSkill`); `LearningResourceLinksSection` (when `topic.resourceLinks.isNotEmpty`); `LabelledSection(fieldWhatToCover)` (when `topic.whatToCover != null`, wrapping body text, `typedTextDirection`); `LearningNotesSection` (`KL-02.E7`, `U4`, `U7`) |
| `LearningTopicFactsCard` | `AppCard` with `LabelledSection(fieldSource)` → `topic.source ?? learningNoValue`, `LabelledSection(fieldPriority)` → `learningPriorityLabel`, `LabelledSection(fieldReviewOn)` → `formatShortDate(reviewOn, locale)` or `learningNoValue`. Pattern `skill_facts_card.dart` |
| `LearningStageSection` | `LabelledSection(fieldStage)` with `SegmentedButton<LearningStage>(segments: To learn / Learning / Learned, showSelectedIcon: false, onSelectionChanged: isSavingStage ? null : ...)` (labels wrap up to 2 lines at 320 px × 2.0×) + optional caption `learningStageUpdated(formatShortDate(stageChangedAt, locale))` shown only when `stageChangedAt != null` (`KL-03.1`, `KL-03.E1`, `D7`) |
| `LearningLinkedSkillSection` | When `detail.linkedSkill != null`: `LabelledSection(learningLinkedSkill)` containing `AppCard(onTap: context.push(AppRoutes.skill(skill.id)))` with skill `name` (`typography.body`, wraps, `typedTextDirection`), `linkedSkillLevelLabel(l10n, skill.level)` caption (`mutedForeground`), trailing `AppIcon(chevronRight)` (mirrors in RTL). Pattern `linked_certificate_tile.dart`. When `detail.canAddAsSkill`: `OutlinedButton.icon(AppAssetsIcons.zap, learningAddAsSkillAction, onPressed: onAddAsSkill)` (`KL-05.E1`, `KL-05.E5`, `D10`, `D11`) |
| `LearningResourceLinksSection` + `LearningResourceLinkRow` | `LabelledSection(fieldResourceLinks)` with `Column(spacing: AppSpacing.s8)` of `LearningResourceLinkRow`; each row uses `Semantics(button: true, hint: l10n.linkOpen)`, `AppCard(onTap: onOpen)`, `AppIcon(link)`, stripped URL (`^https?://` removed, 1 line, ellipsis, `TextDirection.ltr`), trailing `AppIcon(externalLink)` (`KL-03.3`, `KL-03.E8`). Pattern `certificate_link_row.dart` |
| `LearningNotesSection` | `StatefulWidget` holding `TextEditingController(text: notesDraft)`, syncing text ONLY when `syncVersion` changes; renders `LabelledSection(fieldLearningNotes)` with optional `StorageFullBanner(onRetry: onSave)` when `saveFailure == FailureKind.storageFull` (`KL-03.E7`), multi-line `TextField(minLines: 3, maxLines: null, hintText: learningHintNotes, textDirection: typedTextDirection)`, and full-width `FilledButton(learningSaveNotes)` enabled iff `hasUnsavedNotes && !isSaving` (`KL-03.2`, `KL-03.E5`, `D8`, `D17`) |
| `learning_add_as_skill_dialog.dart` | `Future<bool> askToAddAsSkill(BuildContext, String title)` → `showConfirm(title: learningAddAsSkillTitle, body: learningAddAsSkillBody(title), confirmLabel: learningAddAsSkillAction, cancelLabel: learningNotNow)` (`KL-05.1`, `D10`) |
| `learning_delete_dialog.dart` | `Future<bool> deleteLearningTopicAfterConfirming(BuildContext, int topicId)` → `showDestructiveConfirm(title: deleteTitle, body: deleteBody, confirmLabel: deleteConfirm)` then `LearningTopicDeletionCubit.delete` (`KL-04.E9`). Pattern `skill_delete_dialog.dart` |

### Topic form (`/learning/new`, `/learning/:id/edit`)

| Part | Contract |
|---|---|
| `LearningTopicFormPage` (thin) | Pattern `skill_form_page.dart`. `BlocConsumer<LearningTopicFormBloc>`: `Editing` → `PopScope(canPop: !isDirty && !isSaving, onPopInvoked → showDiscardChangesDialog → context.pop())` wrapping `TodayBuilder(clock:, builder: (_, today) => LearningTopicFormView(state:, today:))`; `Loading` → `LearningSkeleton`; `NotFound` → `ItemGone(backRoute: AppRoutes.learning)` (`KL-04.E8`); `LoadError` → `StoredDataError`. Listener: `LearningTopicFormSavedState` → `savedSnackBar`, then `isNew ? context.go(AppRoutes.learningCreated(topicId)) : context.go(AppRoutes.learningTopic(topicId, offerSkillToken: offerSkillToken))` (`KL-01.E5`, `KL-04.E7`); `LearningTopicFormClosedState` → `context.go(AppRoutes.learningTopic(topicId))` with no snackbar (`KL-04.E2`); `saveFailure == saveFailed` → `couldNotSave` snackbar |
| `LearningTopicFormView` | `AppPage(appBar: AppBar(title: isNew ? learningNewTitle : learningEditTitle))`: `StorageFullBanner(onRetry: save)` when `saveFailure == storageFull` (`KL-01.E7`); `AppTextInput` Title (`maxLength: 80`, hint `learningHintTitle`, error `titleRequired`, `autofocus: isNew`); `AppTextInput` Source (optional, single line, hint `learningHintSource`); `AppTextInput` What to cover (optional, `isMultiline`, hint `learningHintWhatToCover`); `LearningResourceLinksEditor`; `LearningPriorityPicker`; `AppDateInput(label: fieldReviewOn, value: draft.reviewOn, today: today, isOptional: true)` (no `latest` cap — any date allowed, `U8`); `LearningStagePicker` (shown **only when `!state.isNew`**, `KL-01.1`, `U7`); `TagEditor`; `FilledButton(isNew ? save : saveChanges)` disabled while `isSaving` (`D17`); `OutlinedButton(cancel)` = `maybePop()`. Learning notes is NOT on the form (`D6`) |
| `LearningResourceLinksEditor` | `FormFieldLabel(fieldResourceLinks, isOptional: true)`: one `_ResourceLinkRow(key: ValueKey(link.key))` per `draft.links` entry with `Expanded(TextField(textDirection: TextDirection.ltr, keyboardType: TextInputType.url, hintText: learningHintLink, errorText: invalidLinkKeys.contains(link.key) ? badLink : null))` + `IconButton(tooltip: learningRemoveLink, icon: AppIcon(AppAssetsIcons.x))`; trailing `OutlinedButton.icon(AppAssetsIcons.plus, learningAddLink)` (`KL-01.2`, `KL-01.E3`, `KL-01.E4`) |
| `LearningPriorityPicker` | `FormFieldLabel(fieldPriority)` + `SegmentedButton<LearningPriority>(segments: Low / Medium / High, showSelectedIcon: false)` (`KL-01.E2`, `U8`). Labels wrap up to 2 lines |
| `LearningStagePicker` | `FormFieldLabel(fieldStage)` + `SegmentedButton<LearningStage>(segments: To learn / Learning / Learned, showSelectedIcon: false)` (Edit form only, `U7`). Labels wrap up to 2 lines |

### Home (`lib/features/home/presentation/`)

| Part | Contract |
|---|---|
| `HomeAreasSection` (changed, R5-6) | watches five cubits (`HomeCertificatesCubit`, `HomeNotesCubit`, `HomeSkillsCubit`, `HomeGoalsCubit`, `HomeLearningCubit`); error in any → one `StoredDataError` retrying all five + Goals in progress (`HOME-KL.4`); reading in any → five shimmer placeholders; `_NothingYetBanner` only when all five are Empty (`HOME-KL.2`, `D15`); rows in order `HomeCertificatesRow`, `HomeNotesRow`, `HomeSkillsRow`, `HomeGoalsRow`, `HomeLearningRow` (`HOME-KL.1`, `U6`) |
| `HomeLearningRow` | copy of `home_skills_row.dart`: icon `AppAssetsIcons.bookOpen`, title `learningTitle`, subtitle `itemCount(count)`, `onTap: context.go(AppRoutes.learning)` |

## 3. Directionality and the UI matrix

- Titles, sources, `What to cover`, `Learning notes`, tags and linked skill names use `typedTextDirection(text)`; `ls learning/` and all resource link URLs stay `TextDirection.ltr`.
- Stage tabs, Priority & Stage segmented controls, back arrows, chevrons, filter chips and Undo timer bar follow ambient LTR/RTL; `AppIcon` mirrors only directional icons (`chevronRight`, `arrowLeft`, etc. mirror; `bookOpen`, `star`, `starFilled`, `pencil`, `trash2`, `link`, `externalLink`, `plus`, `x`, `zap` do not mirror).
- Dates: `formatShortDate` (Arabic month names, Western digits via `useWesternDigits()`); counts, link counts, and `n / 80` counters use Western digits.
- Checked at 320 px narrow width and 2.0× text scale in Light and Dark × EN and AR (`ui_matrix_test.dart`).

## 4. Tokens and assets

No new color, typography, radius, spacing, size token or icon asset. Reused icons already in `AppAssetsIcons`: `bookOpen`, `inbox`, `searchX`, `listFilter`, `star`, `starFilled`, `pencil`, `trash2`, `link`, `externalLink`, `plus`, `x`, `calendar`, `chevronRight`, `zap`. Reused shared widgets with **zero modifications**: `AppPage`, `CommandHeader`, `AppCard`, `AppBadge`, `AppEmptyState`, `AppIcon`, `AppTextInput`, `AppDateInput`, `FormFieldLabel`, `TagEditor`, `TagPill`, `SectionCaption`, `LabelledSection`, `ShimmerContainer`, `StoredDataError`, `ItemGone`, `StorageFullBanner`, `TodayBuilder`, `savedSnackBar`, `showDiscardChangesDialog`, `showConfirm`, `showDestructiveConfirm`.

## 5. Strings

### 5.1 Reused keys (60 keys, no change)

`fieldTitle`, `fieldTags`, `fieldOptional`, `tagAdd`, `tagHint`, `tagHelp`, `tagRemove`, `datePick`, `dateClear`, `save`, `saveChanges`, `cancel`, `titleRequired`, `badLink`, `linkOpen`, `linkFailed`, `savedTitle`, `savedBody`, `storageFullTitle`, `storageFullBody`, `retry`, `couldNotSave`, `discardTitle`, `discardBody`, `keepEditing`, `discard`, `errTitle`, `errBody`, `resetApp`, `resetTitle`, `resetBody`, `resetConfirm`, `goneTitle`, `goneBody`, `backToList`, `itemCount`, `editAction`, `deleteAction`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`, `loading`, `homeEmptyTitle`, `homeEmptyBody`, `listFilterSort`, `listFilterSortCount`, `listSortBy`, `listSortUpdated`, `listSortTitle`, `listSortChip`, `listFavoritesOnly`, `listClearAll`, `listShowCount`, `listRemoveFilter`, `listNoMatchesTitle`, `skillLevelBeginner`, `skillLevelIntermediate`, `skillLevelAdvanced`.

Not reused on purpose (`004` Q1 / `005` A8 precedent — no key name points at another feature for a Learning concept): `goalNotNow` → `learningNotNow`, `goalTabSummary` → `learningTabSummary`, `goalNoValue`/`skillNoValue` → `learningNoValue`, `goalFavoriteAdd/Remove` → `learningFavoriteAdd/Remove`, `skillsNoMatchesBody` → `learningNoMatchesBody`, `skillRemoveLink` → `learningRemoveLink`, `listNoMatchesBody` (mentions search, `U6`).

### 5.2 New keys (44 keys; add to `lib/l10n/app_en.arb` with `@key` descriptions, and to `lib/l10n/app_ar.arb`)

Every string matches `spec.md` *New or Changed Copy* and *Design copy reused as is*.

| Key | Placeholders | English | Arabic |
|---|---|---|---|
| `learningTitle` | | To learn | للتعلّم |
| `learningTagline` | | Knowledge you want to learn, one topic at a time. | معرفة تريد تعلّمها، موضوعًا بعد موضوع. |
| `learningAdd` | | Add topic | إضافة موضوع |
| `learningNewTitle` | | New topic | موضوع جديد |
| `learningEditTitle` | | Edit topic | تعديل الموضوع |
| `learningEmptyTitle` | | No topics yet | لا توجد مواضيع بعد |
| `learningEmptyBody` | | Add the first thing you want to learn. | أضف أول موضوع تريد تعلّمه. |
| `learningTabSummary` | `stage` String, `count` int | `{stage} · {count}` | `{stage} · {count}` |
| `learningHintTitle` | | Dart isolates | مثال: التزامن في دارت |
| `learningHintSource` | | Official docs | مثال: التوثيق الرسمي |
| `learningHintWhatToCover` | | What to cover | ما الذي ستغطيه |
| `learningHintLink` | | https:// | https:// |
| `learningHintNotes` | | Write what you learned | اكتب ما تعلّمته |
| `fieldSource` | | Source | المصدر |
| `fieldWhatToCover` | | What to cover | ما الذي سأغطيه |
| `fieldResourceLinks` | | Resource links | روابط المصادر |
| `fieldPriority` | | Priority | الأولوية |
| `fieldReviewOn` | | Review on | موعد المراجعة |
| `fieldStage` | | Stage | المرحلة |
| `fieldLearningNotes` | | Learning notes | ملاحظات التعلّم |
| `learningPriorityLow` | | Low | منخفضة |
| `learningPriorityMedium` | | Medium | متوسطة |
| `learningPriorityHigh` | | High | عالية |
| `learningStageToLearn` | | To learn | للتعلّم |
| `learningStageLearning` | | Learning | قيد التعلّم |
| `learningStageLearned` | | Learned | تم تعلّمه |
| `learningStageUpdated` | `date` String | Stage updated {date} | تحديث المرحلة {date} |
| `learningSaveNotes` | | Save notes | حفظ الملاحظات |
| `learningAddLink` | | Add another link | أضف رابطًا آخر |
| `learningRemoveLink` | | Remove link | إزالة الرابط |
| `learningLinkCount` | `n` int | `{n, plural, =0{0 links} one{1 link} other{{n} links}}` | `{n, plural, =0{0 روابط} one{رابط واحد} two{رابطان} few{{n} روابط} many{{n} رابطًا} other{{n} رابط}}` |
| `learningNoReviewDate` | | No review date | بلا موعد مراجعة |
| `learningRowMeta` | `links` String, `review` String | `{links} · {review}` | `{links} · {review}` |
| `learningNoValue` | | — | — |
| `learningSortDefault` | | Priority, then review date | الأولوية ثم موعد المراجعة |
| `learningSortReviewDate` | | Review date | موعد المراجعة |
| `learningNoMatchesBody` | | Nothing in this list matches those filters. Try fewer filters. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل. |
| `learningFavoriteAdd` | | Add to favorites | إضافة إلى المفضلة |
| `learningFavoriteRemove` | | Remove from favorites | إزالة من المفضلة |
| `learningAddAsSkillTitle` | | Add as a skill? | إضافة كمهارة؟ |
| `learningAddAsSkillBody` | `title` String | Turn “{title}” into a skill in your Skills list. You can edit the details before saving. | حوّل “{title}” إلى مهارة في قائمة مهاراتك. يمكنك تعديل التفاصيل قبل الحفظ. |
| `learningAddAsSkillAction` | | Add as skill | إضافة كمهارة |
| `learningNotNow` | | Not now | ليس الآن |
| `learningLinkedSkill` | | Linked skill | المهارة المرتبطة |

**Arabic CLDR plural note (L3)**: `learningLinkCount` uses standard CLDR Arabic plural rules matching `itemCount` in `app_ar.arb`: `=0` → `0 روابط`, `one` (1) → `رابط واحد`, `two` (2) → `رابطان`, `few` (`n % 100` in `3..10`, e.g. 3–10, 103–110) → `{n} روابط`, `many` (`n % 100` in `11..99`, e.g. 11–99, 111–199) → `{n} رابطًا`, `other` (`n >= 100` with `n % 100` in `0..2`, e.g. 100, 101, 102, 200) → `{n} رابط` — all with Western digits. Run `flutter gen-l10n`; never edit `lib/l10n/generated/`.
