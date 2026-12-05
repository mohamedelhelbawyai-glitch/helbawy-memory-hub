# Contracts: UI, tokens, strings

## Surfaces

| Surface | Widgets (feature `presentation/widgets/` unless noted) |
|---|---|
| Home | `HomeCertificatesRow` (icon, label, count, mirrored chevron), shimmer, `StoredDataError`; empty state only when count is 0, above the row |
| List | `CommandHeader('ls certificates/')`, add button, rows (`SwipeToDelete` in slice B), file-type tile, status badge, two tags and "+N", skeleton, empty, error |
| Detail | back, Edit and Delete (slice B), badge, tags, facts card, preview (image, PDF page 1, "No file attached", unavailable), Share, link, description, gone, error |
| Form | banner, fields with inline errors, counter "n / 80", date fields with clear, tag editor, attachment panel (Attach / Replace / Remove file), attach sheet, discard dialog (`PopScope`), Save / Save changes, Cancel; scrolls to the first error |
| Viewer | Close, file name, image in `InteractiveViewer` or `PdfViewPinch` with "Page n of N", loading, unreadable |

Directionality: links, file names, credential ID forced left to right; typed text follows its own direction; swipe and Undo line mirrored. Previews get no color filter; PDF pages render on white in both themes. Large images are decoded at display size for rows and preview.

## New tokens and keys

- `AppSizes`: file tile, preview height, swipe action width, undo line height. `AppMotion`: undo duration 5 s (the domain constant drives the timer; the line animates the remaining time). Colors and text styles: existing only.
- Routes: `AppRoutes.certificates`, `certificateNew`, `certificate(id)`, `certificateEdit(id)`, `certificateFile(id)`.
- Persistence: database tables (data-model.md); no new preference or secure keys; install-marker file.
- Env vars, endpoints: none.

## Strings (add to `app_en.arb` and `app_ar.arb`)

Reuse existing: `retry`, `resetApp`, `cancel`, `couldNotSave`, `errTitle`, `errBody`, reset dialog keys, `homeEmptyTitle`, `homeEmptyBody`. Dates format as `d MMM y`.

| Key | English | Arabic |
|---|---|---|
| certTitle | Certificates | الشهادات |
| certTagline | Proof of what you have learned and earned. | دليل على ما تعلمته وحققته. |
| certAdd | Add certificate | إضافة شهادة |
| certNewTitle / certEditTitle | New certificate / Edit certificate | شهادة جديدة / تعديل الشهادة |
| certEmptyTitle | No certificates yet | لا توجد شهادات بعد |
| certEmptyBody | Add your first one to keep it safe. | أضف أول شهادة لتحتفظ بها في مكان آمن. |
| fieldTitle / fieldIssuer | Title / Issuer | العنوان / الجهة المانحة |
| fieldIssueDate / fieldExpiryDate | Issue date / Expiry date | تاريخ الإصدار / تاريخ الانتهاء |
| fieldCredentialId / fieldLink | Credential ID / Verification link | رقم الاعتماد / رابط التحقق |
| fieldDescription / fieldTags / fieldFile | Description / Tags / Attach file | الوصف / الوسوم / إرفاق ملف |
| hintTitle / hintIssuer | Cloud practitioner / Example Academy | مثال: مبادئ الحوسبة السحابية / مثال: أكاديمية المثال |
| hintDescription | What it covers, when to renew | ماذا تغطي، ومتى تُجدَّد |
| datePick / dateClear | Select a date / Clear date | اختر تاريخًا / مسح التاريخ |
| tagAdd / tagHint / tagHelp / tagRemove | Add / Add a tag / Up to 8 tags. / Remove tag | إضافة / أضف وسمًا / حتى 8 وسوم. / إزالة الوسم |
| attachFrom / attachHelp | Attach a file from / PDF, JPG or PNG, up to 20 MB. | أرفق ملفًا من / PDF أو JPG أو PNG، حتى 20 ميغابايت. |
| sourceFiles / sourceGallery / sourceCamera | Files / Gallery / Camera | الملفات / المعرض / الكاميرا |
| fileReplace / fileRemove | Replace / Remove file | استبدال / إزالة الملف |
| fileTooLarge | This file is larger than 20 MB. Choose a smaller one. | حجم هذا الملف أكبر من 20 ميغابايت. اختر ملفًا أصغر. |
| fileBadType | Only PDF, JPG and PNG files can be attached. | يمكن إرفاق ملفات PDF وJPG وPNG فقط. |
| fileNone / filePreview / fileShare | No file attached / File preview / Share file | لا يوجد ملف مرفق / معاينة الملف / مشاركة الملف |
| linkOpen | Open link | فتح الرابط |
| save / saveChanges | Save / Save changes | حفظ / حفظ التغييرات |
| titleRequired | Add a title to save this. | أضف عنوانًا لتتمكن من الحفظ. |
| issuerRequired, issueDateRequired, expiryOrder, badLink, cameraOff, attachFailed, fileUnreadable, linkFailed, shareFailed, viewerClose, viewerPage | spec table *New or changed copy* | same table |
| savedTitle | Saved | تم الحفظ |
| savedBody | Your changes are on this device. | تغييراتك محفوظة على هذا الجهاز. |
| storageFullTitle / storageFullBody | Could not save / This device is out of storage. Free some space, then try again. | تعذّر الحفظ / مساحة التخزين على هذا الجهاز ممتلئة. أفرغ بعض المساحة ثم حاول مرة أخرى. |
| discardTitle / discardBody | Discard your changes? / What you typed here has not been saved. | تجاهل تغييراتك؟ / ما كتبته هنا لم يُحفظ بعد. |
| keepEditing / discard | Keep editing / Discard | متابعة التعديل / تجاهل |
| statusActive / statusExpiring / statusExpired | Active / Expiring soon / Expired | ساري / ينتهي قريبًا / منتهي |
| expiryNone / expiryToday | No expiry / Expires today | بلا انتهاء / تنتهي اليوم |
| expiresInDays(n) (n >= 1) | one: Expires in 1 day; other: Expires in {n} days | one: تنتهي بعد يوم واحد; two: تنتهي بعد يومين; few: تنتهي بعد {n} أيام; many: تنتهي بعد {n} يومًا; other: تنتهي بعد {n} يوم |
| expiredDaysAgo(n) (n >= 1) | one: Expired 1 day ago; other: Expired {n} days ago | one: انتهت منذ يوم واحد; two: انتهت منذ يومين; few: انتهت منذ {n} أيام; many: انتهت منذ {n} يومًا; other: انتهت منذ {n} يوم |
| goneTitle / goneBody / backToList | This item is gone / It may have been deleted. Go back to the list. / Back to list | هذا العنصر لم يعد موجودًا / ربما حُذف. ارجع إلى القائمة. / العودة إلى القائمة |
| itemCount(n) | =0: No items yet; one: 1 item; other: {n} items | =0: لا عناصر; one: عنصر واحد; two: عنصران; few: {n} عناصر; many: {n} عنصرًا; other: {n} عنصر |
| editAction / deleteAction | Edit this item / Delete this item | تعديل هذا العنصر / حذف هذا العنصر |
| swipeDelete | Delete | حذف |
| deleteTitle / deleteConfirm | Move to Recently Deleted? / Move to Recently Deleted | نقل إلى المحذوفات الأخيرة؟ / نقل إلى المحذوفات |
| deleteBody | spec table [D19] | same table |
| deletedMessage / undo | Moved to Recently Deleted / Undo | نُقل إلى المحذوفات الأخيرة / تراجع |

