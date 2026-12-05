# Feature Specification: Certificates

**Feature Branch**: `002-certificates` (from `main`, baseline `d06eb46`) · **Created**: 2026-12-05 · **Status**: Approved by the user (2026-12-05)
**Work item**: `WI-0003`
**Input**: user stories CE-01 to CE-05 (all Must, MVP) and "Build Certificates Feature"
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk>, page *Mobile App Design v1* (certificate list, detail, form, form edge cases, delete, home). The link's page id `d6d518ab63ed` does not exist in the canvas; use of this page was approved for `WI-0002`.

## Intake record

| Input | Answer |
|---|---|
| Stories and use cases | CE-01 to CE-05, quoted below |
| Backend | No. "cause the app depend on online first, so you will use the local storage and build your tables to handle storing the data, don't deal with the data as a cash, it a data that should be stored on a local DB/storeage". Read as offline-first, with certificates as permanent records on the device, not a cache (this reading was told to the user) |
| Extra notes, business rules, design guide | None |
| Recommendations 1-5 (user: "all recommended") | (1) list always sorted by issue date, newest first; (2) required fields are Title, Issuer, Issue date, not the design's title only; (3) include loading, load-error, save-error and not-found states, attach sheet, discard dialog, invalid-link error; leave out search, filter and sort, favorites; (4) deleted certificates and their files stay stored; the Recently Deleted screen comes later; until then only the 5-second Undo restores; drop "restore for 30 days"; (5) on Home add only the designed "Certificates" row with its count |
| Later answer: "none, all recommended" | No extra notes, rules or design guide; phone backup includes certificates and their files, lock data stays excluded (user told that Android automatic cloud backup has a 25 MB per-app quota); the missing full-screen viewer and swipe-to-delete row are designed from the existing design system and shown for approval; app lock unchanged, and the form and chosen file survive the app locking after the picker, camera, share sheet or browser |
| Defaults shown to the user and left unchanged | Recorded as decisions D1, D2, D4-D8, D11-D13 and D28 below |
| Spec approval: "approve spec, all recommended, continue B" | Confirmed: the D17 and D18 screens, the D9 file-type tile, the new copy, the detail screen opening after Undo, D30, certificates restored to a phone opening without App lock until a PIN is set, CE-03.E9 (TH-02.2) included, LO-03 still deferred |

Markers used: **[Design]** behaviour or copy taken from the design; **[Dn]** own decision, listed in *Own decisions*.

## User Scenarios & Testing

Scenarios numbered `CE-xx.n` quote the user's stories. Scenarios numbered `CE-xx.En` add states and error paths from the design, the intake decisions or own decisions, as marked.

### US1 - Add a certificate (P1) · CE-01 (Must, MVP)
As the owner, I want to add a certificate with its details and file, so that I keep proof of my achievements in one place.

**Why this priority**: nothing else in the feature has content without it.
**Independent test**: add a certificate with all required fields and one file; it appears in the list and is still there after a restart.

- **CE-01.1** Given I am on the Certificates list, when I tap "Add certificate", then a form opens with fields Title, Issuer, Issue date, Expiry date, Credential ID, Verification link, Description, Tags and Attach file.
- **CE-01.2** Given the certificate form is open, when I tap "Attach file", then I can pick a PDF or image from files, pick from the gallery, or take a photo with the camera; the chosen file is copied into the app's private storage.
- **CE-01.3** Given the certificate form is open, when I pick a file larger than 20 MB or not PDF/JPG/PNG, then I see an error naming the limit; the file is not attached.
- **CE-01.4** Given Title, Issuer or Issue date is empty, when I tap Save, then nothing is saved; each empty required field shows an inline error.
- **CE-01.5** Given the Expiry date is earlier than the Issue date, when I tap Save, then I see "Expiry date must be after issue date"; nothing is saved. Equal dates are accepted [D2].
- **CE-01.6** Given all required fields are valid, when I tap Save, then the certificate is stored on the device; I return to the list and the new certificate is at the top; a "Saved" confirmation shows. The list order is always issue date, newest first, so "at the top" holds when the new certificate has the newest issue date, as with the pre-filled today [D1, D3].

Added scenarios:

- **CE-01.E1** Given the Verification link is filled and is not a valid http or https link, when I tap Save, then the link field shows an inline error and nothing is saved. [Design, D8]
- **CE-01.E2** Given the attach sheet is open [Design: "Attach a file from"; Files, Gallery, Camera; "PDF, JPG or PNG, up to 20 MB."], when I tap Cancel, or leave the picker or camera without choosing, then the form is unchanged.
- **CE-01.E3** Given a file is attached, when I look at the form, then I see its type thumbnail, name, type and size with "Replace" and "Remove file"; if a replacement is refused, the earlier file stays attached. [Design; D15]
- **CE-01.E4** Given camera access is refused, when I choose Camera, then I see a message saying camera access is off; the form keeps its content, and Files and Gallery stay usable. [D20]
- **CE-01.E5** Given the chosen file cannot be read or copied (for example no space left), when I pick it, then I am told it could not be attached; the rest of the form is kept. [D21]
- **CE-01.E6** Given saving fails because the device is out of storage, then a banner shows "Could not save", "This device is out of storage. Free some space, then try again." and "Try again"; everything I entered stays. [Design] Any other save failure shows "Could not save. Try again." and keeps the form [D22].
- **CE-01.E7** Given a new form with changes, when I go back (back arrow, Cancel or the system back gesture), then I am asked to discard or keep editing, as in CE-04.4; with no changes the form closes at once. [Design; D16]
- **CE-01.E8** Given App lock is on and the app locks while I am in the file picker, gallery or camera, when I unlock, then I am back on the form with everything I had entered and the file I chose. [User decision]

### US2 - View the certificate list (P1) · CE-02 (Must, MVP)
As the owner, I want to see all my certificates at a glance, so that I can find one quickly.

**Why this priority**: it is the way into every certificate.
**Independent test**: with certificates of different issue and expiry dates, check order, row content and badges; with none, check the empty state.

- **CE-02.1** Given I have saved certificates, when I open Certificates, then each row shows title, issuer, issue date and a thumbnail of the attached file; rows are sorted by issue date, newest first. [D1, D3, D9]
- **CE-02.2** Given a certificate's expiry date is within 30 days or in the past, when the list is shown, then that row shows an "Expiring soon" or "Expired" badge, worked out from the expiry date. [D5]
- **CE-02.3** Given I have no certificates, when I open Certificates, then I see an empty state with a short message and an "Add certificate" button. [Design: "$ ls certificates/ → 0", "No certificates yet", "Add your first one to keep it safe."]

Added scenarios:

- **CE-02.E1** Given certificates are being read, when I open Certificates, then placeholder rows show and the add button is not yet offered. [Design]
- **CE-02.E2** Given certificates cannot be read, when I open Certificates, then I see "Could not open your memories", "Something went wrong while reading this device. Try again, or reset the app if it keeps happening.", "Try again" and "Reset app"; reset asks for confirmation first. The empty state is never shown for a read failure. [Design]
- **CE-02.E3** Given a certificate has no file, when the list is shown, then its row has no thumbnail. [Design]
- **CE-02.E4** Given a certificate is not expired and not expiring soon, including one with no expiry date, then its row shows the "Active" badge. [Design, D4]
- **CE-02.E5** Given a long title or many tags, then the title is cut with an ellipsis and the row shows the first two tags and "+N" for the rest; the detail screen shows all of them. [Design]

Screen layout [Design]: back to Home, title "Certificates", the `ls certificates/` heading (Arabic shows "Certificates" in Arabic under it), "Proof of what you have learned and earned.", the "Add certificate" button, then rows. Bottom tabs stay Home and Settings.

### US3 - View certificate details and file (P1) · CE-03 (Must, MVP)
As the owner, I want to open a certificate and its file, so that I can read or show it when needed.

**Why this priority**: showing the proof is the point of keeping it.
**Independent test**: open a certificate with a PDF and a link; read every field, open the file full screen, share it, open the link.

- **CE-03.1** Given I am on the Certificates list, when I tap a certificate, then the detail screen shows every filled field and a preview of the attached file.
- **CE-03.2** Given the detail screen is open, when I tap the file preview, then the file opens full screen with pinch-to-zoom; a PDF shows all its pages. [D17, own screen design]
- **CE-03.3** Given the certificate has a verification link, when I tap the link, then it opens in the device browser.
- **CE-03.4** Given the detail screen is open, when I tap "Share file", then the OS share sheet opens with the attached file only.

Added scenarios:

- **CE-03.E1** Given a certificate has no file, then the preview area says "No file attached" and there is no "Share file" button. [Design]
- **CE-03.E2** Given a certificate has no credential ID, link, description or tags, then that part is not shown; with no expiry date the expiry line says "No expiry". [Design]
- **CE-03.E3** Given a certificate's expiry date is past, today or ahead, then the expiry line says "Expired N days ago", "Expires today" or "Expires in N days". [Design]
- **CE-03.E4** Given the certificate I am opening no longer exists, then I see "This item is gone", "It may have been deleted. Go back to the list." and "Back to list". [Design]
- **CE-03.E5** Given the details are still being read, then a loading placeholder shows; given they cannot be read, then the error of CE-02.E2 shows. [D23]
- **CE-03.E6** Given a certificate has a file that is now missing or damaged, when I open the detail screen or the viewer, then I am told the file cannot be opened; the other details stay readable, "Share file" is not offered, and Edit lets me replace or remove the file. Its list row keeps the type thumbnail. [D24]
- **CE-03.E7** Given the browser cannot be opened or the share sheet fails, then I am told and stay on the detail screen. [D25]
- **CE-03.E8** Given App lock is on and the app locks while I am in the share sheet or the browser, when I unlock, then I am back on the screen I left. [User decision, AL-04.4]
- **CE-03.E9 (TH-02.2)** Given the dark theme, when a certificate image or PDF is previewed or opened full screen, then it keeps its original colors. [Story TH-02.2, deferred in `001-welcome-home-lock` until certificates existed; D26]

Screen layout [Design]: title "Certificates" with Back, Edit and Delete; status badge; title; tags; a card with Issuer, Issue date, Expiry date and, if filled, Credential ID; "File preview" with file name, type and size; "Share file"; "Verification link" shown without the http or https prefix; Description.

### US4 - Edit a certificate (P1) · CE-04 (Must, MVP)
As the owner, I want to update a certificate, so that its details stay correct.

**Why this priority**: Must in the same release.
**Independent test**: change fields and the file, save, reopen after a restart; change again and leave without saving.

- **CE-04.1** Given I am on a certificate's detail screen, when I tap Edit, then the form opens pre-filled with the current values and file. [Design: title "Edit certificate", button "Save changes"]
- **CE-04.2** Given I changed fields and validation passes, when I tap "Save changes", then the changes are stored; Updated at is set to now; I return to the detail screen. A "Saved" confirmation shows [Design]. Updated at is not displayed [D7].
- **CE-04.3** Given I replaced or removed the attached file, when the save completes, then the old file is deleted from app storage.
- **CE-04.4** Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing. [Design: "Discard your changes?", "What you typed here has not been saved."]

Added scenarios:

- **CE-04.E1** Validation, attaching, save errors and locking behave as in CE-01.3-5 and CE-01.E1-E6, E8.
- **CE-04.E2** Given I replaced or removed the file, when I discard, or the save fails, then the certificate keeps its old file. [D16]
- **CE-04.E3** Given I tap "Keep editing", then the form stays as it was; given I tap "Discard", then I return to the detail screen with nothing changed. [Design]

### US5 - Delete a certificate (P1) · CE-05 (Must, MVP)
As the owner, I want to delete a certificate I no longer need, so that my list stays relevant.

**Why this priority**: Must in the same release.
**Independent test**: delete from detail and by swipe; undo one; let another pass 5 seconds; restart.

- **CE-05.1** Given I am on a certificate's detail screen or swiped its row, when I tap Delete, then a confirmation dialog opens. [D18, own swipe design; D19 dialog copy]
- **CE-05.2** Given the confirmation dialog is open, when I confirm, then the certificate leaves the list and moves to Recently Deleted; an Undo option shows for 5 seconds.
- **CE-05.3** Given I just deleted a certificate, when I tap Undo within 5 seconds, then the certificate is back in the list unchanged. Its detail screen then opens. [Design]

Added scenarios:

- **CE-05.E1** Given the dialog is open, when I tap Cancel or dismiss it, then nothing changes.
- **CE-05.E2** Given I confirmed, then I am on the list; if it was the last certificate, the empty state shows. [Design]
- **CE-05.E3** Given 5 seconds passed without Undo, then the Undo option disappears; the certificate and its file stay stored but are not shown anywhere in this release. [Design snackbar with a running-out line; user decision]
- **CE-05.E4** Given I delete another certificate while Undo is showing, then Undo applies to the latest one only. [D27]
- **CE-05.E5** Given the delete or the Undo cannot be saved, then I am told "Could not save. Try again." and the certificate stays where it was. After a failed Undo, the message offers Undo again for 5 seconds. [D22, D31]

### US6 - Certificates on Home (P1) · "Build Certificates Feature", recommendation 5
As the owner, I reach Certificates from Home.

**Why this priority**: it is the only entry point.
**Independent test**: check the row and count with none, one and several certificates, and after delete and Undo.

- **HOME-CE.1** Given I am on Home, then a "Certificates" row shows with its count ("No items yet", "1 item", "N items"); when I tap it, the Certificates list opens. [Design]
- **HOME-CE.2** Given at least one certificate exists, then "Nothing here yet" and its text are hidden; given none exists, they show above the row. [D28]
- **HOME-CE.3** Given a certificate was deleted, then neither the count nor the list includes it; after Undo both include it again. [D28]
- **HOME-CE.4** Given the count is being read, then Home shows loading placeholders; given it cannot be read, then Home shows the error of CE-02.E2. [Design, home flow]

The existing Home header, heading, tagline, "Lock now" and tabs do not change.

### Edge cases
- **Offline**: every part works without a network. Only the page behind a verification link needs one, and that is the browser's job.
- **Empty**: CE-02.3, CE-05.E2, HOME-CE.2.
- **Errors**: CE-01.E5, E6, CE-02.E2, CE-03.E4-E7, CE-05.E5.
- **Permission refused**: CE-01.E4.
- **Guest or signed-in**: not applicable; there are no accounts.
- **Dates**: status and day counts use the phone's current local date and are correct each time a screen is shown. Expiry today is "Expiring soon"; in 30 days is "Expiring soon"; in 31 days is "Active"; yesterday is "Expired".
- **Text limits**: Title stops at 80 characters and shows "n / 80"; a title or issuer of spaces only counts as empty; a ninth tag, a repeated tag or an empty tag is not added.
- **File limits**: a file of exactly 20 MB is accepted [D14]. A camera photo or gallery image is held to the same type and size rules.
- **Repeated taps**: while a file is being attached or a save is running, Save cannot start a second save [D29].
- **App closed**: closing the app, or the phone ending it, while a form is open loses the unsaved entries; the guarantee of CE-01.E8 covers locking, not closing [D30]. A certificate deleted just before closing stays deleted.
- **UI matrix**: light and dark, English (left to right) and Arabic (right to left), small screens and large text; content scrolls and nothing is clipped. Back arrows, chevrons, swipe direction and the Undo line are mirrored in Arabic. Typed text follows its own direction; links, file names and credential IDs stay left to right. [Mirroring: LO-02.1; text direction: Design]

## Requirements

### Functional requirements
The scenario IDs above are functional requirements, plus:

- **FR-001** (CE-01.1) Fields and rules:

| Field | Required | Rules |
|---|---|---|
| Title | Yes | up to 80 characters [D6] |
| Issuer | Yes | |
| Issue date | Yes | pre-filled with today on a new certificate; can be cleared and picked again [D6; Design] |
| Expiry date | No | not earlier than Issue date; can be cleared [D2; Design] |
| Credential ID | No | |
| Verification link | No | http or https [D8] |
| Description | No | |
| Tags | No | up to 8, no repeats; added one at a time, removable; a leading "#" is dropped [D6; Design] |
| Attached file | No | one per certificate; PDF, JPG or PNG; up to 20 MB [D14] |

- **FR-002** (user, backend answer) Certificates and their files are permanent records stored on the device. The system never clears them as temporary data; they survive restarts and app updates.
- **FR-003** (CE-01.2, CE-04.3) Attached files are copies in the app's private storage; changing or removing the original on the phone does not affect them. Copies that end up attached to no certificate (discarded or replaced before saving) are removed.
- **FR-004** (CE-05.2, user decision) A deleted certificate and its file are kept, marked as deleted, for a later Recently Deleted screen. Nothing removes them automatically in this release.
- **FR-005** (AL-06.3, existing reset) "Reset the app" and "Reset app" also erase all certificates and files, including deleted ones. [D11]
- **FR-006** (user decision) The phone's backup includes certificates and their files. Lock data stays excluded.
- **FR-007** (AL-04.1, AL-04.5, existing app lock, unchanged) Certificate screens, dialogs and the full-screen viewer are hidden when the app locks and in the app switcher, like any other screen.
- **FR-008** (CE-03.4, CE-03.3) Apart from the phone's own backup (FR-006), a certificate file leaves the app only when the owner shares it. No account, backend or network call is added.
- **FR-009** (001 FR-003) Every user-facing string exists in English and Arabic, with the design's wording unless a story or a decision below changes it. Arabic dates use Arabic month names and Western digits [D26].
- **FR-010** (user decision U7) Any new permission text is shown to the user for approval before it is used.

### Key entities
- **Certificate**: title, issuer, issue date, expiry date (optional), credential ID, verification link, description, tags (0-8), attached file (0 or 1), created order, updated at, deleted mark and time.
- **Certificate file**: the app's own copy, its name, type (PDF, JPG, PNG) and size; belongs to one certificate.
- **Status** (worked out, never entered): Active, Expiring soon, Expired.

### Out of scope
Search; filter and sort; favorites (star, favorites list); the Recently Deleted screen, restoring after 5 seconds, permanent deletion and the 30-day rule; a backend or sync; the other designed Home sections (search entry, the other four area rows, favorites, goals in progress, certificates expiring soon, recently updated, "Add your first item"); the Add tab and quick-add sheet; the Settings "your data" section and about line; expiry reminders; LO-03 (mixed-language text fields, display and search), still deferred; LO-04 (localized digits and settings).

## Success Criteria

- **SC-001** The owner can add a certificate with the required fields and a file in under 1 minute.
- **SC-002** 100% of saved certificates and their files are present and unchanged after closing and reopening the app.
- **SC-003** Every saved certificate shows the status that matches its expiry date, including the boundary days.
- **SC-004** From Home, a certificate's file can be on screen full size in 3 taps.
- **SC-005** No refused file, invalid form or failed save changes stored data.
- **SC-006** All certificate screens show no clipping or unthemed areas in the four language and theme combinations.
- **SC-007** With no network, every scenario except loading the web page behind a link passes.

## Own decisions (approved 2026-12-05)

D1, D2, D4-D8, D11-D13 and D28 are the intake defaults, shown to the user and left unchanged; D3 includes the user's accepted sort rule.

| ID | Decision | Why |
|---|---|---|
| D1 | Rows show the issue date, and the list is always sorted by issue date, newest first. The design shows the expiry date and a changeable sort. | Story wins (CE-02.1); user accepted for sort |
| D2 | Expiry error text is "Expiry date must be after issue date"; equal dates are accepted. The design says "The expiry date cannot be before the issue date." | Story wording |
| D3 | Resolves CE-01.6 against CE-02.1: order is by issue date. Equal issue dates: most recently added first. | User accepted; tie rule is own |
| D4 | The designed "Active" badge is kept. | Design |
| D5 | Expired = expiry date before today. Expiring soon = today up to 30 days ahead. | Intake default |
| D6 | Title up to 80; up to 8 unique tags; Issue date pre-filled with today. | Intake default |
| D7 | Updated at is stored, not displayed. | Intake default |
| D8 | Links must start with http:// or https:// and name an address containing a dot, with no spaces. The error reads "Enter a link that starts with http:// or https://" instead of the design's "starts with https://". | User accepted http or https; the copy must match the rule |
| D9 | The row thumbnail is the design's file-type tile (icon plus PDF, JPG or PNG), not a picture of the content. The detail screen preview shows the content (the image, or the PDF's first page). | Design |
| D10 | New messages for required fields: Issuer and Issue date (the design has one only for Title: "Add a title to save this."). | CE-01.4 |
| D11 | Reset also erases certificates and files, including deleted ones. | Intake default |
| D12 | "Recently Deleted" appears only in the delete dialog and snackbar; nothing links to the unbuilt screen; no "30 days" wording. | Intake default |
| D13 | The file is optional, one per certificate. | Intake default |
| D14 | 20 MB means 20 x 1024 x 1024 bytes, inclusive. Errors use the design's "This file is larger than 20 MB. Choose a smaller one." and "Only PDF, JPG and PNG files can be attached." Camera photos are attached as JPG. | Needed to test CE-01.3 |
| D15 | A file keeps its original name; a camera photo is named "scan-YYYY-MM-DD.jpg"; a gallery image with no usable original name is named "photo-YYYY-MM-DD.jpg". A ".jpeg" file counts as JPG. | Design sample |
| D16 | Discard asks for new and edited forms, on any way of leaving, when any field, tag or file changed. A tag typed but not added does not count. Nothing changes on disk until a save succeeds. | Design; safety |
| D17 | **Full-screen viewer (not in the design)**: covers the whole screen including tabs; top bar with Close and the file name; the file fitted to the screen on the theme background; pinch to zoom and drag to move; PDF pages stacked and scrolled vertically with a "Page n of N" indicator; loading placeholder; "cannot be opened" message. System back closes it. Built from existing design-system parts. | CE-03.2; user asked to design and approve |
| D18 | **Swipe to delete (not in the design)**: swiping a row toward the start side (left in English, right in Arabic) reveals one destructive "Delete" button with a bin icon. Swiping alone deletes nothing; swiping back or touching elsewhere closes it; only one row is open. Screen-reader users get the same delete action on the row. | CE-05.1; user asked to design and approve |
| D19 | Delete dialog: title "Move to Recently Deleted?", body "You can undo this for 5 seconds right after deleting.", destructive button "Move to Recently Deleted", "Cancel". Snackbar: "Moved to Recently Deleted", "Undo". Only the body differs from the design. | Design body promises 30 days and Settings |
| D20 | Camera refused message (new copy). | Not in design |
| D21 | Attach failure message (new copy). | Not in design |
| D22 | The design's out-of-storage banner is used only for that cause; other save, delete and Undo failures use the app's existing "Could not save. Try again." | Avoid a false reason |
| D23 | Detail loading and load error reuse the list's patterns. | Design shows them only for list and home |
| D24 | Missing or damaged stored file: message "This file cannot be opened." | Design shows only "no file attached" |
| D25 | Link and share failure messages (new copy). | Not in design |
| D26 | Arabic screens use Western digits (001 D8), although the design uses Arabic digits; previews keep original colors (TH-02.2, now applicable). Arabic month names: يناير، فبراير، مارس، أبريل، مايو، يونيو، يوليو، أغسطس، سبتمبر، أكتوبر، نوفمبر، ديسمبر. | Earlier user-approved decision and story |
| D27 | A new delete replaces the earlier Undo. The 5 seconds keep running if the app is left or locks. | Not specified |
| D28 | Home: only the "Certificates" row is added; "Nothing here yet" hides once a certificate exists; count and list exclude deleted ones. | Intake default |
| D29 | Save cannot be triggered twice or while a file is still being attached. | Avoid duplicates |
| D30 | Unsaved form entries are not kept if the app is closed or ended by the phone. | Only locking was asked for |
| D31 | After a failed Undo, the failure message is shown with Undo offered again for 5 seconds. | So a failed Undo can be retried; no other way to restore exists yet |

### New or changed copy (own wording, both languages approved)

| Use | English | Arabic |
|---|---|---|
| Issuer empty [D10] | Add an issuer to save this. | أضف الجهة المانحة لتتمكن من الحفظ. |
| Issue date empty [D10] | Choose an issue date to save this. | اختر تاريخ الإصدار لتتمكن من الحفظ. |
| Expiry order [D2] | Expiry date must be after issue date | يجب أن يكون تاريخ الانتهاء بعد تاريخ الإصدار |
| Bad link [D8] | Enter a link that starts with http:// or https:// | أدخل رابطًا يبدأ بـ http:// أو https:// |
| Delete dialog body [D19] | You can undo this for 5 seconds right after deleting. | يمكنك التراجع خلال 5 ثوانٍ بعد الحذف مباشرة. |
| Camera refused [D20] | Camera access is off. Allow it in your phone settings, or attach from Files or Gallery. | الوصول إلى الكاميرا متوقف. اسمح به من إعدادات الهاتف، أو أرفق من الملفات أو المعرض. |
| Attach failed [D21] | Could not attach this file. Try again. | تعذّر إرفاق هذا الملف. حاول مرة أخرى. |
| File unreadable [D17, D24] | This file cannot be opened. | تعذّر فتح هذا الملف. |
| Link failed [D25] | Could not open the link. | تعذّر فتح الرابط. |
| Share failed [D25] | Could not share the file. | تعذّرت مشاركة الملف. |
| Swipe button and screen-reader action [D18] | Delete | حذف |
| Viewer [D17] | Close · Page n of N | إغلاق · صفحة n من N |
| Saved confirmation [CE-01.6] | Saved · Your changes are on this device. | تم الحفظ · تغييراتك محفوظة على هذا الجهاز. |

## Conflicts found and how they are resolved

| Between | Conflict | Resolution |
|---|---|---|
| CE-01.6 and CE-02.1 | new one at the top, against sort by issue date | D3 (user) |
| CE-01.4 and design | design requires only Title | Story (user) |
| CE-02.1 and design | design row shows expiry date, sorted by last update | D1 |
| CE-01.5 and design | different error text | D2 |
| Intake link rule and design | design copy says https only, its check accepts http | D8 |
| User decisions and design | design promises restore for 30 days from Settings | D12, D19 |
| CE-03.2, CE-05.1 and design | no viewer and no swipe row designed | D17, D18 |

There is no backend, so there is no contract source to conflict with.

## Assumptions
- One owner per device.
- Issue and expiry dates may be any date, past or future; no rule was given.
- Issuer, Credential ID, Description and tag text have no stated length limit.
- Backup follows the phone's own backup service and its limits. Android automatic cloud backup allows 25 MB per app; when the app's data is larger, the system does not back it up that way. The app shows no backup status and offers no restore of its own (HB-03 was not provided).
- Because lock data is excluded, certificates restored to a phone open without App lock until the owner sets a PIN again (confirmed by the user, 2026-12-05).

## Open questions
None. No `NEEDS CLARIFICATION` markers; the points raised for confirmation were approved on 2026-12-05.
