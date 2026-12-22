# Contracts: UI surfaces, routes and translation keys

## 1. Routes (`AppRoutes`)

| Constant | Path | Navigator / tabs | Page |
|---|---|---|---|
| `search` | `/search` | Home branch, tabs shown | `SearchPage` |
| `tag(label)` | `/tags/:label` (label URL-encoded) | Home branch, tabs shown | `TagResultsPage` |
| `recentlyDeleted` | `/settings/recently-deleted` | Settings branch, tabs shown (Settings current) | `RecentlyDeletedPage` |
| `backup` | `/settings/backup` | Settings branch, tabs shown | `BackupPage` |
| `exportBackup` | `/settings/backup/export` | root navigator, no tabs | `ExportBackupPage` |
| `restoreBackup` | `/settings/backup/restore` | root navigator, no tabs | `RestoreBackupPage` |
| `entry(type, id)` | maps to `certificate(id)`, `note(id)`, `goal(id)` | — | helper only |

Search results, favorites and tag results open the detail with `push` (Back returns). The tag page opened from a detail also uses `push`.

## 2. Widgets (each its own file; pages only wire)

**Shared** `lib/shared/entry_catalog/presentation/widgets/`: `EntryRow` (type label, title with highlight, preview, tags, star), `GroupedEntryList` (group header "Name · count" + rows), `HighlightedText` (text + ranges → themed emphasis), `EntrySearchField` (field with clear button).
**Shared** `lib/shared/list_query/presentation/widgets/`: `ListSearchField` (from `GoalsSearchField`), `FilterSortButton` (from `GoalsFilterButton`), `FilterSortSheet` (modal bottom sheet: Sort by + direction, Favorites only, own-field group, Tags, Clear all, Show), `ActiveFilterChips` (chips with "Remove filter", "Clear all"), `SortFieldLabel` (from `goal_sort_label.dart`).
**Search feature** `lib/features/search/presentation/`: `pages/search_page.dart`, `pages/tag_results_page.dart`, `widgets/search_hint.dart`, `widgets/search_no_matches.dart`, `widgets/search_results_view.dart`.
**Settings** `lib/features/settings/presentation/`: `pages/recently_deleted_page.dart`, `pages/backup_page.dart`, `pages/export_backup_page.dart`, `pages/restore_backup_page.dart`; `widgets/recently_deleted_row.dart`, `deleted_entry_tile.dart`, `purge_dialog.dart`, `backup_action_card.dart`, `backup_password_fields.dart`, `restore_password_step.dart`, `restore_mode_step.dart`, `replace_confirm_dialog.dart`, `restore_progress.dart`, `restore_summary.dart`, `backup_error_view.dart`, `data_section_rows.dart` (the two new rows).
**Home**: `widgets/home_search_row.dart`, `widgets/home_favorites_section.dart`.
**Changed**: `TagEditor` (`suggestions`), `TagPill` (`onTap`), Certificates detail (star), list pages of the three types (search field, sheet button, chips), detail pages (tags tappable), delete dialogs (copy), `app_router.dart`, `settings_page.dart`, `home_page.dart`.

Backup design decisions (`D17`–`D23`, own design; no design exists): the Backup page shows two `AppCard`-based action cards (Export, Restore) under the `CommandHeader` "$ backup" in the pattern of the Settings sections; steps inside Export and Restore are plain forms on `AppPage` using existing `AppTextInput`, `AppBadge`, `showConfirm`, `InlineProblem` and `StorageFullBanner`; a progress step uses `ShimmerContainer` rows and a short sentence, not a custom animation.

## 3. States each surface covers

| Surface | Initial | Loading | Loaded | Empty | Error / retry | Other |
|---|---|---|---|---|---|---|
| Search | hint | placeholders | grouped hits | "No matches" | read error + Try again + Reset app | clear, relock keeps text |
| Tag results | — | placeholders | groups | "No matches" | read error | — |
| Home favorites | — | placeholder row | up to 4 rows | favEmpty text | hidden section replaced by read error row (as sibling Home rows) | — |
| Recently Deleted | — | placeholders | rows | "Nothing deleted" | read error | banner "Could not do that. Try again."; toasts restored / purged |
| Export | form | "Creating…" | share sheet opened | — | failed view (storage full variant) | validation errors under fields |
| Restore | pick | "Opening…" / "Restoring…" (back blocked) | summary | — | wrong password (retry), not a backup, newer version, failed | replace confirm dialog |
| Filter sheet | — | — | options | — | — | "Clear all" disabled when nothing set |

## 4. Tokens and icons

Colors, text styles, spacing, radii from `context.colors`, `context.typography`, `AppSpacing`, `AppRadius`, `AppSizes`. Icons from `AppAssetsIcons` (Lucide): needed `search`, `star`, `starFilled`, `listFilter`, `x`, `trash2`, `rotateCcw`, `download`, `upload`, `lock`, `inbox`, `shieldCheck`, `check`. Phase 05 greps the registry first; a missing icon is added to the registry and its asset folder, never inlined. The highlight color is the theme's existing accent/muted surface token (decision in Phase 05 against `AppV1` styles `mh-hl` if present, else `context.colors.accent`).

## 5. Translation keys (`app_en.arb` + `app_ar.arb`)

Convention: keys are camelCase with the existing prefixes. **R** = key exists already (reused, not added). English shown; Arabic in the last column. ICU plurals are used where a count appears; Western digits are forced in Arabic as elsewhere (`useWesternDigits()`).

### 5.1 Search, filter, tags, favorites (from the design: Arabic copied)
| Key | English | Arabic |
|---|---|---|
| `searchTitle` | Search | البحث |
| `searchEntryRow` | Search everything | ابحث في كل شيء |
| `searchPlaceholder` | Search titles, tags and notes | ابحث في العناوين والوسوم والملاحظات |
| `searchHintTitle` | Search across everything | ابحث في كل الأقسام |
| `searchHintBody` | Find a certificate, note or goal by its title, tag or text. | اعثر على شهادة أو ملاحظة أو هدف بعنوانه أو وسمه أو نصه. |
| `searchNoMatchesTitle` | No matches | لا نتائج مطابقة |
| `searchNoMatchesBody` | Try a different word. | جرّب كلمة مختلفة. |
| `searchClear` | Clear search | مسح البحث |
| `groupHeader` | {name} · {count} | {name} · {count} |
| `typeCertificates` / `typeNotes` / `typeGoals` | Certificates / Notes / Goals | R (section labels) |
| `favoritesTitle` | Favorites | المفضلة |
| `favoritesEmpty` | Tap the star on any entry to keep it here. | اضغط على النجمة في أي عنصر ليظهر هنا. |
| `favoriteAdd` / `favoriteRemove` | Add to favorites / Remove from favorites | R for Notes and Goals (check wording), added for Certificates |
| `listSearchPlaceholder` | Search in this list | ابحث في هذه القائمة |
| `filterSortTitle` | Filter and sort | تصفية وترتيب |
| `sortBy` | Sort by | ترتيب حسب |
| `favoritesOnly` | Favorites only | المفضلة فقط |
| `filterTags` | Tags | الوسوم |
| `filterClearAll` | Clear all | مسح الكل |
| `filterShow` | Show | عرض |
| `filterRemove` | Remove filter | إزالة عامل التصفية |
| `filterNoMatchesBody` | Nothing in this list matches those filters. Try fewer filters or a shorter word. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل أو كلمة أقصر. |
| `sortTitleField` | Title | العنوان |
| `sortCreatedField` | Created | تاريخ الإنشاء |
| `sortUpdatedField` | Updated | تاريخ التحديث |
| `sortExpiryField` | Expiry date | تاريخ الانتهاء |
| `sortTargetField` | Target date | تاريخ الهدف |
| `sortAscending` / `sortDescending` | Ascending / Descending | تصاعدي / تنازلي |
| `filterGroupStatus` / `filterGroupType` / `filterGroupArea` | Status / Type / Area | الحالة / النوع / المجال |
| `tagResultsTitle` | #{label} | #{label} |
| `tagSuggestionsLabel` | Suggested tags | وسوم مقترحة |

### 5.2 Delete wording (all three features; from the design)
`deleteDialogTitle` Move to Recently Deleted? / نقل إلى المحذوفات الأخيرة؟ · `deleteDialogBody` You can restore it from Settings, Recently Deleted, for 30 days. After that it is deleted for good. / يمكنك استعادته من الإعدادات، ثم المحذوفات الأخيرة، خلال 30 يومًا. بعد ذلك يُحذف نهائيًا. · `deleteDialogConfirm` Move to Recently Deleted / نقل إلى المحذوفات · `deleteSnack` Moved to Recently Deleted / نُقل إلى المحذوفات الأخيرة · `undo` R. The old per-feature title, body and snackbar keys are replaced; widget tests updated.

### 5.3 Recently Deleted
| Key | English | Arabic |
|---|---|---|
| `settingsRecentlyDeletedRow` | Recently Deleted | المحذوفات الأخيرة |
| `settingsRecentlyDeletedHelp` | Restore items for 30 days. | استعد العناصر خلال 30 يومًا. |
| `recentlyDeletedDescription` | Items stay here for 30 days, then are deleted for good. | تبقى العناصر هنا 30 يومًا ثم تُحذف نهائيًا. |
| `recentlyDeletedEmptyTitle` | Nothing deleted | لا شيء محذوف |
| `recentlyDeletedEmptyBody` | Items you delete wait here for 30 days before they are gone for good. | العناصر التي تحذفها تنتظر هنا 30 يومًا قبل أن تُحذف نهائيًا. |
| `restoreAction` | Restore | استعادة |
| `purgeAction` | Delete permanently | حذف نهائي |
| `purgeTitle` | Delete this for good? | حذف هذا نهائيًا؟ |
| `purgeBody` | This item will be erased from this device. It cannot be restored. | سيُمحى هذا العنصر من هذا الجهاز ولا يمكن استعادته. |
| `daysLeft` | {count, plural, one{1 day left} other{{count} days left}} | {count, plural, one{يوم واحد متبقٍ} other{{count} متبقٍ}} (exact Arabic plural forms checked with `gen-l10n` in Phase 05; reuse the Goals due key if its text is identical) |
| `restoredToastTitle` / `Body` | restored / The item is back in your list. | تمت الاستعادة / عاد العنصر إلى قائمتك. |
| `purgedToastTitle` / `Body` | deleted_for_good / The item was erased from this device. | حُذف نهائيًا / مُحي العنصر من هذا الجهاز. |
| `recentlyDeletedFailed` | Could not do that. Try again. | تعذّر إتمام ذلك. حاول مرة أخرى. |
| `entryTypeCertificate` / `Note` / `Goal` | Certificate / Note / Goal | شهادة / ملاحظة / هدف |

### 5.4 Backup (own design; Arabic new, for approval with this plan)
| Key | English | Arabic |
|---|---|---|
| `settingsBackupRow` | Backup | النسخ الاحتياطي |
| `settingsBackupHelp` | Export or restore everything in one file. | صدّر كل شيء أو استعده في ملف واحد. |
| `backupTitle` | Backup | النسخ الاحتياطي |
| `backupIntro` | One encrypted file keeps all your entries and attachments. Keep it somewhere safe. | يحفظ ملف واحد مشفّر كل بياناتك ومرفقاتها. احتفظ به في مكان آمن. |
| `backupExport` | Export | تصدير |
| `backupExportHelp` | Create an encrypted file and save or share it. | أنشئ ملفًا مشفّرًا واحفظه أو شاركه. |
| `backupRestore` | Restore | استعادة |
| `backupRestoreHelp` | Pick a backup file and bring your data back. | اختر ملف نسخة احتياطية وأعد بياناتك. |
| `exportTitle` | Export a backup | تصدير نسخة احتياطية |
| `fieldBackupPassword` | Backup password | كلمة مرور النسخة |
| `fieldBackupPasswordConfirm` | Repeat the password | أعد كتابة كلمة المرور |
| `passwordNoRecovery` | There is no way to recover this password. | لا توجد طريقة لاستعادة كلمة المرور هذه. |
| `passwordTooShort` | Use at least 8 characters. | استخدم 8 أحرف على الأقل. |
| `passwordsDiffer` | The passwords do not match. | كلمتا المرور غير متطابقتين. |
| `exportCreate` | Create backup | إنشاء النسخة |
| `exportCreating` | Creating your backup… | جارٍ إنشاء النسخة… |
| `exportFailed` | Could not create the backup. Try again. | تعذّر إنشاء النسخة. حاول مرة أخرى. |
| `restoreTitle` | Restore a backup | استعادة نسخة احتياطية |
| `restorePick` | Choose a backup file | اختيار ملف النسخة |
| `restorePasswordPrompt` | Enter the password of this backup. | أدخل كلمة مرور هذه النسخة. |
| `restoreOpen` | Open | فتح |
| `restoreWrongPassword` | That password does not open this backup, or the file is damaged. | كلمة المرور هذه لا تفتح النسخة، أو أن الملف تالف. |
| `restoreNotBackup` | This is not a backup file from this app. | هذا ليس ملف نسخة احتياطية من هذا التطبيق. |
| `restoreNewerVersion` | This backup was made by a newer version of the app. Update the app to restore it. | أُنشئت هذه النسخة بإصدار أحدث من التطبيق. حدّث التطبيق لاستعادتها. |
| `restoreChoose` | How should it be restored? | كيف تريد الاستعادة؟ |
| `restoreReplace` | Replace all data | استبدال كل البيانات |
| `restoreReplaceHelp` | Erases what is on this device and uses the backup. | يمسح ما على الجهاز ويستخدم النسخة. |
| `restoreMerge` | Merge | دمج |
| `restoreMergeHelp` | Keeps what is on this device and adds the backup's entries. | يُبقي ما على الجهاز ويضيف عناصر النسخة. |
| `replaceTitle` | Replace all data? | استبدال كل البيانات؟ |
| `replaceBody` | Everything on this device is erased and replaced by the backup. This cannot be undone. | سيُمحى كل شيء على هذا الجهاز ويُستبدل بالنسخة. لا يمكن التراجع. |
| `replaceConfirm` | Replace | استبدال |
| `restoreWorking` | Restoring… Please keep the app open. | جارٍ الاستعادة… أبقِ التطبيق مفتوحًا. |
| `restoreFailed` | Restore failed. Your data is unchanged. | فشلت الاستعادة. بياناتك لم تتغير. |
| `storageFullBody` | This device is out of storage. Free some space, then try again. | R (existing storage-full copy) |
| `restoreDoneTitle` | Restore complete | اكتملت الاستعادة |
| `restoreSummaryLine` | {count, plural, one{1 {type} restored} other{{count} {type} restored}} | ICU in Arabic: `تمت استعادة {count} {type}` |
| `restoreSkippedLine` | {count} already on this device, not added again | {count} موجودة مسبقًا على هذا الجهاز ولم تُضَف |
| `restoreAttachmentsLine` | {count, plural, one{1 attachment} other{{count} attachments}} | {count} مرفقات |
| `forgotBody` (changed) | There is no account and no recovery. The only way back in is to reset the app. This erases everything on this device, unless you restore a backup afterwards. | لا يوجد حساب ولا استرداد. الطريقة الوحيدة للعودة هي إعادة ضبط التطبيق. هذا يمسح كل شيء على هذا الجهاز، إلا إذا استعدت نسخة احتياطية بعد ذلك. |

**Count**: 72 new keys, 4 changed (`forgotBody` and the three delete groups count as replaced keys), the rest reused (`undo`, `cancel`, `done`, `tryAgain`, section labels, storage-full copy). The exact total is fixed by `flutter gen-l10n` in Phase 05; the plan's "about 95" counts plural variants.
