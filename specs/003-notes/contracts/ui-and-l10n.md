# Contracts: UI, tokens, routes, and l10n

## Surfaces & Widget Reuse

All feature widgets live in `lib/features/notes/presentation/widgets/` unless promoted to `lib/shared/`.

| Surface | Layout & Components |
|---|---|
| Home | `HomeAreasSection` coordinates `HomeCertificatesCubit` + `HomeNotesCubit`: `HomeCertificatesRow` followed directly by `HomeNotesRow` (`AppAssetsIcons.fileText`, `l10n.notesTitle`, `l10n.itemCount(count)`, `AppAssetsIcons.chevronRight`). `AppEmptyState` (`homeEmptyTitle`/`homeEmptyBody`) renders above the rows ONLY when both counts equal `0`. Shimmer placeholders show while loading; a single `StoredDataError` shows if either fails (`HOME-NO.1`–`HOME-NO.4`). |
| Notes List (`/notes`) | Standard `AppPage` with `AppBar`: normally `<` + `l10n.notesTitle`; in multi-select mode (`isSelecting`): `×` (`notesExitSelection`), `notesSelectedCount(selectedIds.length)`, `TextButton`/`IconButton` `swipeDelete` (`Delete`). Body: `CommandHeader('ls notes/', title: l10n.notesTitle, subtitle: l10n.notesTagline)`, `FilledButton` `notesAdd` (disabled when `isSelecting`), optional `UnsavedDraftBanner` (`noteDraftTitle`, optional draft title/auto-title in `caption` with zero extra copy, `noteDraftContinue`, `discard` -> `showDiscardChangesDialog`), then either `AppEmptyState(iconPath: AppAssetsIcons.inbox, command: r'$ ls notes/ → 0', title: l10n.notesEmptyTitle, description: l10n.notesEmptyBody)` or `NoteRow` list (`SwipeToDelete` active only when `!isSelecting`). `PopScope` exits selection mode on back before popping `/notes`. |
| `NoteRow` | Inside promoted `AppCard`: left `Expanded` `Column` with 1-line ellipsis title (`typography.title`, bidi), optional 2-line plain-text preview (`typography.bodySmall`, `mutedForeground`, bidi; omitted when body empty), `formatShortDate(context, note.updatedAt)` (`typography.caption`), `Wrap` of Type `AppBadge` (`neutral`) + up to 2 `TagPill`s + `TagPill('+$hidden')`; trailing Favorite star `IconButton` (`AppAssetsIcons.starFilled` / `AppAssetsIcons.star`) when normal, or monochrome selection `Checkbox` when `isSelecting`. Long-press enters selection mode; tap opens `/notes/:id` (or toggles selection when `isSelecting`). |
| Note Reading View (`/notes/:id`) | `AppBar`: `<` + `l10n.notesTitle`, trailing Favorite star `IconButton`, Edit `IconButton` (`editAction`), Delete `IconButton` (`deleteAction`). Body: Type `AppBadge` + `SectionCaption(l10n.notesTitle)`, unwrapped Title (`typography.h2`, bidi), wrapping `TagPill`s (omitted if empty), `noteDates(created, updated)` (`typography.caption`), formatted `NoteMarkdownView` wrapped in `GestureDetector` (`onTap` -> `/notes/:id/edit?focus=body`; link taps open `LinkOpener` only and never open Edit). Empty body shows nothing (`NO-03.E1`). States: `NotesSkeleton`, `ItemGone(backRoute: AppRoutes.notes)`, `StoredDataError`. |
| Note Editor (`/notes/new`, `/notes/:id/edit`) | `AppBar`: `<` + `notesNewTitle` / `notesEditTitle`. `PopScope`: `canPop` true only when `(isNew && !hasContent) || (!isNew && !hasChanges)`; otherwise `<`/system back dispatches `SaveRequested` (`D9`). Body: `StorageFullBanner` (on `storageFull`), `InlineProblem` (if `showEmptyError`), `AppTextInput` for Title (`maxLength: 80`, counter `n / 80`, hint `notesHintTitle`, `autofocus: isNew`), `Body` label + `Write`/`Preview` toggle, 6-button `Wrap` toolbar (`heading`, `bold`, `italic`, `list`, `listOrdered`, `link2`, each ≥ 44×44 touch target) in `Write` mode + multiline `TextField` (`autofocus: focusBody`, hint `notesHintBody`, bidi per line/text), or bordered `NoteMarkdownView` box in `Preview` mode, `Type` responsive 3-choice selector (`Idea`, `Work`, `Personal`), `TagEditor` (promoted), full-width `FilledButton` (`save` / `saveChanges`) and `OutlinedButton` (`cancel` -> `showDiscardChangesDialog` when dirty/non-empty, or immediate discard when clean/empty). |
| Insert Link Dialog (`NoteLinkDialog`) | `AlertDialog(scrollable: true)` with `noteLinkDialogTitle`, `AppTextInput` `noteLinkUrlLabel` (LTR, `TextInputType.url`, inline `badLink` error on invalid URL), optional `AppTextInput` `noteLinkTextLabel` (pre-filled from selection), `FilledButton` `noteLinkInsert`, `OutlinedButton` `cancel`. |

### Directionality, Typography & Matrix Safeguards

- `Title`, `Body`, previews, and tags follow `typedTextDirection(text)` (mixed AR/EN renders cleanly); URLs and `$ ls notes/` command stay `TextDirection.ltr`.
- Arabic dates (`formatShortDate` via `d MMM y`) render Arabic month names and Western digits (`0-9`) via `useWesternDigits()` (`lib/app/app_locale.dart`).
- Formatting toolbar uses `Wrap` (not overflowing `Row`), and `Type` segmented bar uses `Row`/`Wrap` fallback or `LayoutBuilder` so `320px` width × `2.0x` text scale fits with zero `RenderFlex` overflow in Light & Dark × EN & AR (`ui_matrix_test.dart`).
- `NoteMarkdownView` uses existing tokens only: `typography.h3` (`# `), `typography.h4` (`FontWeight.w600` for `## ` / `### `), `typography.reading` (paragraphs & list items), `FontWeight.w600` for bold, `FontStyle.italic` for italic, `TextDecoration.underline` + `palette.foreground` for links.

## New Tokens, Assets & Routes

- **Tokens (`lib/utils/style/app_dimensions.dart`)**:
  - `AppSizes`: `notePreviewMinHeight = 140` (minimum comfortable height for editor Write box & Preview box; toolbar buttons reuse `AppSizes.touchTarget = 44`).
  - `AppMotion`: reuses `AppMotion.undo` (5 s) and `AppMotion.base` (200 ms).
  - Colors & typography: existing `AppPalette` and `AppTypography` tokens only.
- **Icons (`lib/utils/assets/app_assets_icons.dart` + `assets/icons/`)**:
  - Add `assets/icons/star-filled.svg` and constant `AppAssetsIcons.starFilled` (included in `AppAssetsIcons.all`).
  - All other icons already exist (`fileText`, `inbox`, `star`, `pencil`, `trash2`, `x`, `heading`, `bold`, `italic`, `list`, `listOrdered`, `link2`, `chevronRight`, `circleAlert`, `triangleAlert`).
- **Routes (`lib/navigation/app_routes.dart` & `app_router.dart`)**:
  - `AppRoutes.notes = '/notes'`
  - `AppRoutes.noteNew = '$notes/new'` (registered before `:id`)
  - `AppRoutes.note(int id) = '$notes/$id'`
  - `AppRoutes.noteEdit(int id, {bool focusBody = false}) = '${note(id)}/edit${focusBody ? '?focus=body' : ''}'`
  - `/notes` and `/notes/:id` remain inside the Home shell branch (bottom tabs visible); `/notes/new` and `/notes/:id/edit` use `parentNavigatorKey: rootNavigator` (no bottom tabs).
- **Persistence / env / endpoints**: SQLite migration 2 tables (`notes`, `note_tags`, `note_drafts`); no preferences keys, no secure keys, no env vars, no endpoints.

## Strings (add to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`)

Reuse existing keys: `retry`, `resetApp`, `cancel`, `couldNotSave`, `errTitle`, `errBody`, `resetTitle`, `resetBody`, `resetConfirm`, `homeEmptyTitle`, `homeEmptyBody`, `loading`, `fieldTitle`, `fieldTags`, `fieldOptional`, `tagAdd`, `tagHint`, `tagHelp`, `tagRemove`, `save`, `saveChanges`, `savedTitle`, `savedBody`, `storageFullTitle`, `storageFullBody`, `discardTitle`, `discardBody`, `keepEditing`, `discard`, `badLink`, `linkFailed`, `goneTitle`, `goneBody`, `backToList`, `itemCount`, `editAction`, `deleteAction`, `swipeDelete`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`.

| Key | English | Arabic |
|---|---|---|
| `notesTitle` | Notes | الملاحظات |
| `notesTagline` | Thoughts worth keeping and coming back to. | أفكار تستحق الحفظ والعودة إليها. |
| `notesAdd` | Add note | إضافة ملاحظة |
| `notesNewTitle` | New note | ملاحظة جديدة |
| `notesEditTitle` | Edit note | تعديل الملاحظة |
| `notesEmptyTitle` | No notes yet | لا توجد ملاحظات بعد |
| `notesEmptyBody` | Write your first note. | اكتب أول ملاحظة. |
| `notesHintTitle` | Ideas for the weekend | مثال: أفكار لعطلة نهاية الأسبوع |
| `fieldBody` | Body | النص |
| `notesHintBody` | Write your note | اكتب ملاحظتك |
| `notesModeWrite` | Write | كتابة |
| `notesModePreview` | Preview | معاينة |
| `fieldType` | Type | النوع |
| `noteTypeIdea` | Idea | فكرة |
| `noteTypeWork` | Work | عمل |
| `noteTypePersonal` | Personal | شخصي |
| `noteContentRequired` | Add a title or write something to save this. | أضف عنوانًا أو اكتب شيئًا لتتمكن من الحفظ. |
| `noteDates` (`created`, `updated`) | Created {created} · Updated {updated} | أُنشئت {created} · حُدّثت {updated} |
| `noteFormatHeading` | Heading | عنوان |
| `noteFormatBold` | Bold | عريض |
| `noteFormatItalic` | Italic | مائل |
| `noteFormatBulletList` | Bulleted list | قائمة نقطية |
| `noteFormatNumberedList` | Numbered list | قائمة مرقمة |
| `noteFormatLink` | Link | رابط |
| `noteLinkDialogTitle` | Add link | إضافة رابط |
| `noteLinkUrlLabel` | Link URL | عنوان الرابط |
| `noteLinkTextLabel` | Link text | نص الرابط |
| `noteLinkInsert` | Insert | إدراج |
| `noteDraftTitle` | Unsaved draft | مسودة غير محفوظة |
| `noteDraftContinue` | Continue | متابعة |
| `noteFavoriteAdd` | Add to favorites | إضافة إلى المفضلة |
| `noteFavoriteRemove` | Remove from favorites | إزالة من المفضلة |
| `notesSelectedCount` (`count`) | {count} selected | تم تحديد {count} |
| `notesExitSelection` | Clear selection | إلغاء التحديد |
| `notesDeleteManyTitle` (`n`) | `{n, plural, one{Move to Recently Deleted?} other{Move {n} notes to Recently Deleted?}}` | `{n, plural, one{نقل إلى المحذوفات الأخيرة؟} two{نقل ملاحظتين إلى المحذوفات الأخيرة؟} few{نقل {n} ملاحظات إلى المحذوفات الأخيرة؟} many{نقل {n} ملاحظة إلى المحذوفات الأخيرة؟} other{نقل {n} ملاحظة إلى المحذوفات الأخيرة؟}}` |
| `notesDeletedManyMessage` (`n`) | `{n, plural, one{Moved to Recently Deleted} other{Moved {n} notes to Recently Deleted}}` | `{n, plural, one{نُقل إلى المحذوفات الأخيرة} two{نُقلت ملاحظتان إلى المحذوفات الأخيرة} few{نُقلت {n} ملاحظات إلى المحذوفات الأخيرة} many{نُقلت {n} ملاحظة إلى المحذوفات الأخيرة} other{نُقلت {n} ملاحظة إلى المحذوفات الأخيرة}}` |
