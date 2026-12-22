# Contracts: UI surfaces, routes, tokens and strings

Widgets live in `lib/features/skills/presentation/widgets/` unless a path says otherwise. Every widget uses `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes` and `AppAssetsIcons` only; every string comes from `AppLocalizations`. Command strings (`ls skills/`) are not localized, as in the other areas. Look follows the Claude design (`specs/design_refs/skills/project/Main.dc.html`, section `skills`); behaviour follows `spec.md` (`U5`).

## 1. Routes (`lib/navigation/app_routes.dart`, `app_router.dart`)

```dart
static const skills = '/skills';
static const skillNew = '$skills/new';
static String skill(int id) => '$skills/$id';
static String skillEdit(int id) => '${skill(id)}/edit';
```

| Path | Page | Navigator | Holders created in the route builder |
|---|---|---|---|
| `/skills` | `SkillsListPage()` | Home branch (tabs shown) | `SkillsListCubit` `..load()` |
| `/skills/new` (declared before `:id`) | `SkillFormPage(clock:)` | root | `SkillFormBloc(param1: null)`, `LinkableCertificatesCubit` |
| `/skills/:id` | `SkillDetailPage(clock:)` | Home branch | `SkillDetailCubit(param1: id)` `..load()`, `key: ValueKey(id)` |
| `/skills/:id/edit` | `SkillFormPage(clock:)` | root | `SkillFormBloc(param1: id)` `..add(SkillFormStartedEvent())`, `LinkableCertificatesCubit`, `key: ValueKey(id)` |

- Home's route keeps `routes: [certificates, notes, skills, goals]` and adds `BlocProvider(create: (_) => locator<HomeSkillsCubit>()..load())`.
- The `/skills` page and its cubit stay while detail and form come and go, so filters and sort survive inside Skills; opening from Home builds a new list page with defaults (`D17`, `SK-02.E12`, `SK-FS.6`).
- A linked certificate opens with `context.push(AppRoutes.certificate(id))` from the skill detail, so Back returns to the skill (`SK-03.E6`; `go_router` 18.1.5 builds only the pushed leaf, `004` research R-11). A certificate that is gone shows the existing Certificates "This item is gone" screen (`SK-03.E9`).
- `appRedirect` is unchanged.

## 2. Surfaces

### Skills list (`/skills`)

| Part | Contract |
|---|---|
| `SkillsListPage` (thin) | `AppPage(appBar: AppBar(title: skillsTitle))`; `CommandHeader(command: 'ls skills/', title: skillsTitle, subtitle: skillsTagline)`; `SkillsListView`; `BlocListener` on `actionFailureCount` → `couldNotSave` snack bar (`SK-FAV.3`). Pattern `goals_list_page.dart` without tabs and search |
| `AddSkillButton` | full-width `FilledButton(skillsAdd)` → `context.go(AppRoutes.skillNew)`; inside `SkillsListView`, only for `Loaded` (`SK-02.E7`). Pattern `add_goal_button.dart` |
| `SkillsListView` | `Initial/Loading` → `SkillsSkeleton` (no Add button); `Error` → `StoredDataError(onRetry: cubit.load)` (`SK-02.E8`); `Loaded` → `AddSkillButton`, then: `isEmpty` → `AppEmptyState(iconPath: AppAssetsIcons.inbox, command: r'$ ls skills/ → 0', title: skillsEmptyTitle, description: skillsEmptyBody)` and no filter button (`SK-02.E6`); else `SkillsFilterButton`, `SkillsFilterChips` (when `query.activeCount > 0`), then no-matches `AppEmptyState(iconPath: AppAssetsIcons.searchX, title: listNoMatchesTitle, description: skillsNoMatchesBody, action: OutlinedButton(listClearAll → cubit.clearAll))` (`SK-FS.5`) or `SkillGroupList`. `NameOrder` comes from `nameOrderOf(context)` |
| `nameOrderOf(BuildContext)` (`name_order_of.dart`) | `Localizations.localeOf(context).languageCode == 'ar' ? NameOrder.arabicFirst : NameOrder.latinFirst` |
| `SkillGroupList` | `Column` of `SkillGroupSection` with `AppSpacing.s24` gaps |
| `SkillGroupSection` | `SectionCaption('// ${category ?? skillNoCategory}')` heading (1 line, ellipsis, `typedTextDirection`; `Semantics(header: true)`), then `SkillRow`s with `AppSpacing.s12` gaps (`SK-02.1`, `SK-02.E1`) |
| `SkillRow` | `AppCard(onTap: context.go(AppRoutes.skill(id)))` → `Row`: `Expanded(Column)` with name (`typography.title`, 1 line, ellipsis, `typedTextDirection`), meta line `skillYears(n)` when `n > 0` (`typography.caption`, `mutedForeground`), `SkillLevelIndicator(level)`, `Wrap` of up to 2 `TagPill`s + `TagPill('+N')`; trailing `SkillFavoriteButton` (`SK-02.E5`, `D8`). Pattern `goal_summary_row.dart` |
| `SkillLevelIndicator` | `Semantics(label: skillLevelSemantics(levelLabel), excludeSemantics: true)` around a `Row` of 3 `Expanded` bars (`AppSizes.progressHeight`, `AppRadius.full`, `AppSpacing.s4` gaps); the first `level.filledSegments` use `colors.primary`, the rest `colors.muted`. `Row` follows the ambient direction, so Arabic fills from the right (`SK-02.E4`, `D7`). No label parameter: the detail screen places the level name next to it (`SkillLevelSection`) |
| `skillLevelLabel(AppLocalizations, SkillLevel)` (`skill_level_label.dart`) | → `skillLevelBeginner` / `Intermediate` / `Advanced` |
| `SkillFavoriteButton` | `IconButton(tooltip: isFavorite ? skillFavoriteRemove : skillFavoriteAdd, icon: AppIcon(isFavorite ? starFilled : star))`, min `AppSizes.touchTarget`; never opens the row (`SK-FAV.2`). Pattern `goal_favorite_button.dart` |
| `SkillsSkeleton` | three `ShimmerContainer(height: AppSizes.listRowMinHeight)` with `Semantics(label: loading)`. Pattern `goals_skeleton.dart` |
| `SkillsFilterButton` | `OutlinedButton.icon(AppAssetsIcons.listFilter)` with `listFilterSort` or `listFilterSortCount(n)` (`SK-FS.4`); opens `showSkillsFilterSheet`. Pattern `goals_filter_button.dart` |
| `SkillsFilterSheet` (`showSkillsFilterSheet(context, {required List<Skill> skills, required SkillListQuery query, required NameOrder order}) → Future<SkillListQuery?>`) | `showModalBottomSheet(isScrollControlled: true, useSafeArea: true)`; draft query in state; `SectionCaption('// $listSortBy')` + two `ChoiceChip`s `skillsSortName`, `fieldLastUsed`; `SwitchListTile(listFavoritesOnly)`; `SectionCaption('// $fieldLevel')` + three `FilterChip`s in `SkillLevel.values` order; `SectionCaption('// $fieldTags')` + `FilterChip('#${option.label}')` per `tagOptionsOf`, section hidden when there are none; footer `FilledButton(listShowCount(draft.matchCount(skills)))` → pop draft, `TextButton(listClearAll)` → draft `cleared()`. Dismiss → `null` (`SK-FS.1`). Pattern `goals_filter_sheet.dart` |
| `SkillsFilterChips` | `Wrap` of `InputChip`s: `listFavoritesOnly`, one per level label, `'#label'` per tag, `listSortChip(fieldLastUsed)` when sort is Last used; each `onDeleted` with `deleteButtonTooltipMessage: listRemoveFilter`; trailing `TextButton(listClearAll)` → `clearAll` (`SK-FS.4`). Pattern `goals_filter_chips.dart` |

### Skill detail (`/skills/:id`)

| Part | Contract |
|---|---|
| `SkillDetailPage` (thin) | `AppPage(appBar: AppBar(title: skillsTitle, actions: [SkillDetailActions]))`; `BlocConsumer<SkillDetailCubit>`: listener on `actionFailureCount` → `couldNotSave`; builder: `Initial/Loading` → `SkillsSkeleton` (`SK-02.E10`); `NotFound` → `ItemGone(backRoute: AppRoutes.skills)` (`SK-02.E11`); `Error` → `StoredDataError`; `Loaded` → `SkillDetailView`. Delete → `deleteSkillAfterConfirming(context, id)` then `context.go(AppRoutes.skills)` (`SK-05.E2`); Edit → `context.go(AppRoutes.skillEdit(id))`. Pattern `goal_detail_page.dart` |
| `SkillDetailActions` | `SkillFavoriteButton`, Edit `IconButton(tooltip: editAction, pencil)`, Delete `IconButton(tooltip: deleteAction, trash2)`; only for Loaded. Pattern `goal_detail_actions.dart` |
| `SkillDetailView` | `SectionCaption(skillsTitle)`; full name (`typography.h2`, wraps, `typedTextDirection`); `Wrap` of `TagPill`s when any; `SkillFactsCard`; `SkillLevelSection`; `LabelledSection(fieldNotes)` when notes are filled; `SkillLinkedCertificatesSection` when at least one visible link (`SK-02.E9`, `D9`, `D13`) |
| `SkillFactsCard` | `AppCard` with `LabelledSection(fieldCategory)` → category or `skillNoValue`; `LabelledSection(fieldYearsOfExperience)` → `skillYears(n)` or `skillNoValue` when 0; `LabelledSection(fieldLastUsed)` → `formatShortDate` or `skillNoValue`. Pattern `goal_facts_card.dart` |
| `SkillLevelSection` | `LabelledSection(fieldLevel)` with `Row(Expanded(SkillLevelIndicator), Text(skillLevelLabel))` (`D7`) |
| `SkillLinkedCertificatesSection` | `LabelledSection(skillLinkedCertificates)` with one `LinkedCertificateTile` per certificate, ordered by `nameOrderOf(context).compare(title)` |
| `LinkedCertificateTile` | `AppCard(onTap: context.push(AppRoutes.certificate(id)))`: title (`typography.body`, wraps, `typedTextDirection`), issuer caption when not empty, trailing `AppIcon(chevronRight)` (mirrors in RTL) |
| `skill_delete_dialog.dart` | `Future<bool> deleteSkillAfterConfirming(BuildContext, int skillId)` → `showDestructiveConfirm(title: deleteTitle, body: deleteBody, confirmLabel: deleteConfirm)` then `SkillDeletionCubit.delete` (`SK-05.E1`). Pattern `goal_delete_dialog.dart` |

### Skill form (`/skills/new`, `/skills/:id/edit`)

| Part | Contract |
|---|---|
| `SkillFormPage` (thin) | Pattern `goal_form_page.dart`. `BlocConsumer<SkillFormBloc>`: `Editing` → `PopScope(canPop: !isDirty && !isSaving, onPopInvoked → showDiscardChangesDialog → context.pop())` around `SkillFormView`; `Loading` → skeleton; `NotFound` → `ItemGone(backRoute: AppRoutes.skills)` (`SK-04.E8`); `LoadError` → `StoredDataError`. Listener: `duplicateQuestionCount` grew → `SkillDuplicateFlow.ask` (below); `SkillFormSavedState` → `savedSnackBar`, then `isNew ? context.go(AppRoutes.skills) : context.go(AppRoutes.skill(id))` (`SK-01.E7`, `SK-04.E7`); `SkillFormClosedState` → `context.go(AppRoutes.skill(id))` with no snack bar (`SK-04.E2`); `saveFailure == saveFailed` → `couldNotSave` snack bar (storage full has its banner) |
| Duplicate flow (`skill_duplicate_dialog.dart`) | `Future<SkillDuplicateChoice?> askAboutDuplicate(BuildContext, String name)` → `AlertDialog` styled like `confirm_dialog.dart`: title `skillDuplicateTitle`, body `skillDuplicateBody(name)`, `FilledButton(skillSaveAnyway)`, `OutlinedButton(skillOpenExisting)`; `enum SkillDuplicateChoice { saveAnyway, openExisting }`; dismiss → `null` (stay, nothing saved, `SK-01.E3`). `saveAnyway` → `SkillFormSaveConfirmedEvent`. `openExisting` → `showDiscardChangesDialog` → on Discard: `final router = GoRouter.of(context); context.pop(); router.push(AppRoutes.skill(duplicateSkillId))` — the form closes to where it was opened (list for New, the edited skill for Edit) and the existing skill opens on top, so Back returns there (`SK-01.E4`, `D6`); Keep editing → stay. The dialog closes on the first tap, so repeated taps do nothing (`D21`) |
| `SkillFormView` | `AppPage(appBar: AppBar(title: isNew ? skillsNewTitle : skillsEditTitle))`: `StorageFullBanner(onRetry: save)` when `saveFailure == storageFull`; `AppTextInput` Name (`maxLength: 80`, hint `skillsHintName`, error `nameRequired`, `autofocus: isNew`); `AppTextInput` Category (optional, single line, hint `skillsHintCategory`); `SkillLevelPicker`; `SkillYearsStepper`; `AppDateInput(label: fieldLastUsed, isOptional: true, today:, latest: today)` (`D4`); `AppTextInput` Notes (`isMultiline`, optional, hint `skillsHintNotes`); `TagEditor`; `SkillLinkedCertificatesEditor`; `FilledButton(isNew ? save : saveChanges)` disabled while saving (`D21`); `OutlinedButton(cancel)` = Back. `TodayBuilder(clock:)` supplies `today` |
| `SkillLevelPicker` | `FormFieldLabel(fieldLevel)` + `SegmentedButton<SkillLevel>(segments: Beginner/Intermediate/Advanced, showSelectedIcon: false)` → `SkillFormLevelChangedEvent` (`SK-01.E2`). Theme `form_themes.dart` `segmentedButtonTheme`. At 320 px and 2.0× text the labels wrap inside segments (`maxLines: 2`) |
| `SkillYearsStepper` | `FormFieldLabel(fieldYearsOfExperience, isOptional: true)` + `Row`: `OutlinedButton(skillYearsLess)` disabled at 0, `Expanded(Text(skillYears(n), center))`, `OutlinedButton(skillYearsMore)` disabled at 60; both ≥ `AppSizes.touchTarget` (`D3`) |
| `SkillLinkedCertificatesEditor` | `FormFieldLabel(skillLinkedCertificates, isOptional: true)`; one row per draft certificate (title, issuer caption, `IconButton(tooltip: skillRemoveLink, AppAssetsIcons.x)` → `SkillFormCertificateUnlinkedEvent`); `OutlinedButton.icon(AppAssetsIcons.link, skillLinkCertificate)` → `showCertificatePicker(context, linked: draft.linkedCertificateIds)` → on a non-null result `SkillFormCertificatesLinkedEvent` (`SK-03.1`, `SK-03.E2`, `SK-03.E3`) |
| `CertificatePickerSheet` (`showCertificatePicker(BuildContext, {required Set<int> linked}) → Future<List<CertificateReference>?>`) | Calls `context.read<LinkableCertificatesCubit>().load()`, then `showModalBottomSheet(isScrollControlled: true, useSafeArea: true)` with `BlocProvider.value`; title `skillLinkSheetTitle`; `Loading` → shimmer rows (`Semantics(label: loading)`); `Error` → `InlineProblem(message: errTitle)` ("Could not open your memories") and `OutlinedButton(retry)` → `load()`; no Reset inside the sheet (`SK-03.E5` names only "Try again"); `Empty` → `AppEmptyState(iconPath: AppAssetsIcons.award, title: certEmptyTitle, description: skillLinkEmptyBody)` (`SK-03.E4`); `Loaded` → `CheckboxListTile(controlAffinity: leading)` per certificate, ordered by `nameOrderOf(context).compare(title)`, title + issuer subtitle, ticked from a local set seeded with `linked` (`SK-03.E1`); footer `FilledButton(skillLinkDone)` pops the ticked certificates (only for Loaded); dismiss → `null` (nothing changes, `SK-03.E2`) |

### Home (`lib/features/home/presentation/`)

| Part | Contract |
|---|---|
| `HomeAreasSection` (changed) | watches four cubits; error in any → one `StoredDataError` retrying all four (and Goals in progress as today) (`HOME-SK.4`); reading in any → four placeholders; `_NothingYetBanner` only when all four are Empty (`HOME-SK.2`, `D16`); rows in order `HomeCertificatesRow`, `HomeNotesRow`, `HomeSkillsRow`, `HomeGoalsRow` (`HOME-SK.1`, `U13`) |
| `HomeSkillsRow` | copy of `home_goals_row.dart`: icon `AppAssetsIcons.zap` (design's Skills icon), title `skillsTitle`, subtitle `itemCount(count)`, `onTap: context.go(AppRoutes.skills)` |

## 3. Directionality and the UI matrix

- Names, categories, notes, tags and certificate titles use `typedTextDirection(text)`; `ls skills/` stays left to right.
- Level segments, stepper, chips, group headings, the picker's checkboxes and the Undo line follow the ambient direction; `AppIcon` mirrors only directional icons (star, pencil, trash, x, link do not mirror; chevrons do).
- Dates: `formatShortDate` (Arabic month names, Western digits via `useWesternDigits()`); years and counts are `int` placeholders (Western digits).
- Checked at 320 px and 2.0× text in light and dark × EN and AR (`ui_matrix_test.dart`).

## 4. Tokens and assets

No new color, typography, radius, spacing or size token. Reused: `AppSizes.progressHeight` (segment height), `AppSizes.listRowMinHeight`, `AppSizes.touchTarget`, `AppRadius.full`, `AppMotion.undo`. Segmented button, chip, checkbox and bottom-sheet themes already exist. Icons already registered: `zap`, `inbox`, `searchX`, `listFilter`, `star`, `starFilled`, `pencil`, `trash2`, `link`, `x`, `award`, `calendar`, `chevronRight`. No new asset, persistence key, env var or endpoint.

**Shared widget change (additive)**: `lib/shared/widgets/app_date_input.dart` gains an optional `DateTime? latest` (null keeps the current last date, 2200-12-31). The picker uses it as `lastDate` and opens on `value` clamped to `latest`, so a stored later Last used (clock change, `SK-04.E9`) opens the picker on today instead of throwing. Certificates and Goals pass nothing and keep their behaviour.

## 5. Strings

### 5.1 Reused keys (no change)

`fieldTags`, `fieldOptional`, `tagAdd`, `tagHint`, `tagHelp`, `tagRemove`, `datePick`, `dateClear`, `save`, `saveChanges`, `cancel`, `savedTitle`, `savedBody`, `storageFullTitle`, `storageFullBody`, `retry`, `couldNotSave`, `discardTitle`, `discardBody`, `keepEditing`, `discard`, `errTitle`, `errBody`, `resetApp`, `resetTitle`, `resetBody`, `resetConfirm`, `goneTitle`, `goneBody`, `backToList`, `itemCount`, `editAction`, `deleteAction`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`, `loading`, `homeEmptyTitle`, `homeEmptyBody`, `certEmptyTitle`, `listFilterSort`, `listFilterSortCount`, `listSortBy`, `listSortChip`, `listFavoritesOnly`, `listClearAll`, `listShowCount`, `listRemoveFilter`, `listNoMatchesTitle`.

Not reused on purpose: `listSortTitle` ("Title A to Z", `D18`), `listNoMatchesBody` (mentions a search, `D23`), `titleRequired` ("title", `U7`), and the `goal*` / `note*` keys whose text matches (`goalPastDateSave`, `goalFavoriteAdd`, `goalNoValue`): Skills adds its own keys with the same text, as Goals did for Notes (`004` Q1), so no key name lies about where it is used.

### 5.2 New keys (add to `lib/l10n/app_en.arb` with an `@key` description, and to `lib/l10n/app_ar.arb`)

Text comes from `spec.md` *New or Changed Copy* and *Design copy reused as is*. Rows marked **derived** apply approved copy to a placeholder; see plan Q3.

| Key | Placeholders | English | Arabic |
|---|---|---|---|
| `skillsTitle` | | Skills | المهارات |
| `skillsTagline` | | What you can do, and how far along you are. | ما تجيده، وإلى أي مدى وصلت. |
| `skillsAdd` | | Add skill | إضافة مهارة |
| `skillsNewTitle` | | New skill | مهارة جديدة |
| `skillsEditTitle` | | Edit skill | تعديل المهارة |
| `skillsEmptyTitle` | | No skills yet | لا توجد مهارات بعد |
| `skillsEmptyBody` | | Add a skill to follow your progress. | أضف مهارة لتتابع تقدّمك فيها. |
| `skillsHintName` | | Public speaking | مثال: التحدث أمام الجمهور |
| `skillsHintCategory` | | Soft skills | مثال: مهارات شخصية |
| `skillsHintNotes` | | How you practise, what is next | كيف تتدرب وما التالي |
| `fieldName` | | Name | الاسم |
| `fieldCategory` | | Category | التصنيف |
| `fieldLevel` | | Level | المستوى |
| `fieldYearsOfExperience` | | Years of experience | سنوات الخبرة |
| `fieldLastUsed` | | Last used | آخر استخدام |
| `fieldNotes` | | Notes | ملاحظات |
| `nameRequired` | | Add a name to save this. | أضف اسمًا لتتمكن من الحفظ. |
| `skillLevelBeginner` | | Beginner | مبتدئ |
| `skillLevelIntermediate` | | Intermediate | متوسط |
| `skillLevelAdvanced` | | Advanced | متقدم |
| `skillLevelSemantics` | `level` String | Level: {level} | المستوى: {level} |
| `skillYears` | `n` int | `{n, plural, =0{0 years} one{1 year} other{{n} years}}` | `{n, plural, zero{0 سنة} one{سنة واحدة} two{سنتان} few{{n} سنوات} many{{n} سنة} other{{n} سنة}}` (`D22`) |
| `skillYearsLess` | | Less | أقل |
| `skillYearsMore` | | More | أكثر |
| `skillNoCategory` | | No category | بلا تصنيف |
| `skillNoValue` | | — | — |
| `skillDuplicateTitle` | | You already have this skill | لديك هذه المهارة بالفعل |
| `skillDuplicateBody` | `name` String | A skill named “{name}” already exists. Open it, or save this one anyway? | توجد مهارة باسم “{name}” بالفعل. هل تريد فتحها، أم حفظ هذه على أي حال؟ |
| `skillOpenExisting` | | Open existing skill | فتح المهارة الموجودة |
| `skillSaveAnyway` | | Save anyway | حفظ على أي حال |
| `skillLinkCertificate` | | Link certificate | ربط شهادة |
| `skillLinkSheetTitle` | | Link certificates | ربط الشهادات |
| `skillLinkDone` | | Done | تم |
| `skillLinkEmptyBody` | | Add a certificate first, then link it here. | أضف شهادة أولًا، ثم اربطها هنا. |
| `skillLinkedCertificates` | | Linked certificates | الشهادات المرتبطة |
| `skillRemoveLink` | | Remove link | إزالة الرابط |
| `skillsSortName` | | Name A to Z | الاسم من أ إلى ي |
| `skillsNoMatchesBody` | | Nothing in this list matches those filters. Try fewer filters. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل. |
| `skillFavoriteAdd` | | Add to favorites | إضافة إلى المفضلة |
| `skillFavoriteRemove` | | Remove from favorites | إزالة من المفضلة |

40 new keys; 51 reused. The Last used sort option and its chip reuse `fieldLastUsed`. Arabic ICU plural categories: `zero` = 0, `one` = 1, `two` = 2, `few` = 3–10, `many` = 11–99 ("11+ سنة"), `other` = 100+ (not reachable with the 60 limit). Run `flutter gen-l10n`; never edit `lib/l10n/generated/`.
