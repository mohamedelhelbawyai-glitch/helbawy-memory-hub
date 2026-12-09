# Feature Specification: Notes

**Feature Branch**: `003-notes` (from `002-certificates`, baseline `8567884`) · **Created**: 2026-12-09 · **Status**: Draft
**Work item**: `WI-0004`
**Input**: user stories `NO-01` to `NO-05` (all Must, MVP) and "Build Notes Feature"
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed> (`Mobile App Design v1`: Home Notes row, Browse `ls notes/`, View an item `note_rich`, Forms `note_new` / `note_preview` / `unsaved_changes`, Delete and restore `confirm` / `undo_snackbar` / `last_item`)

## Intake record

| Input | Answer |
|---|---|
| Profile (`I0`, `U1`) | Existing `specs/project_profile.md` read without running a refresh. |
| Stories and use cases (`I1`, `I2`) | `NO-01` to `NO-05`, quoted verbatim below. |
| Backend (`I3`, `I4`, `U2`) | No backend ("yes it's Local data source"). Notes are stored permanently on the device alongside existing local data, with no sync or remote API (`I4`: N/A). |
| Extra notes, logic guide, design guide (`I6`, `I8`, `I9`, `U4`) | `none` |
| Design reference (`I7`, `U5`) | Claude design artifact above. **User decision (`U5`)**: use the design's Favorite star (`★`/`☆`) toggle on list rows and reading view instead of Pin / a "Pinned" heading (explicitly overriding `NO-02.2` and `NO-03.3`). |
| Preview & reading dates (`U6`) | Keep `NO-02.1`'s 2-line body preview on list rows and `NO-03.1`'s created + updated dates on the reading view, styled with the existing design system. |
| Title, Back, Cancel & Drafts (`U7`) | Blank title auto-generates from the body's first line up to 60 characters (80-character typed title limit); Back on edit saves changes while Cancel prompts Discard / Keep editing; draft auto-save preserves new notes and unsaved edits across app background and close. |
| Delete & Multi-select (`U8`) | Row swipe-to-delete reuses the existing Certificates swipe pattern; long-press multi-select delete and a single 5-second Undo are built in the existing monochrome design system. |
| Home scope & Deferrals (`U9`) | Add the Home `Notes` row with item count directly below `Certificates`. Defer Search, Filter & sort, Home Quick Add / Add tab / Favorites / Recently updated sections, and the Settings > Recently Deleted screen out of MVP, keeping soft-deleted notes stored locally with 5-second Undo only. |

Markers used: **[Design]** behaviour or copy taken from the Claude design; **[Dn]** own decision, listed in *Own decisions*.

## User Scenarios & Testing *(mandatory)*

Scenarios numbered `NO-xx.n` trace directly to the user's stories. Scenarios numbered `NO-xx.En` add states, edge cases, and error paths derived from the design, intake resolutions (`U4`–`U9`), existing app lock/localization rules, or marked own decisions.

### User Story 1 - Write a note (Priority: P1) · NO-01 (Must, MVP)

As the owner, I want to write a note quickly, so that I capture a thought before I forget it.

**Why this priority**: Notes has no content without creating notes, and quick capture with formatting and draft protection is the core promise of the feature.
**Independent Test**: Open Add note, confirm cursor starts in Title, apply all six body formatting options, switch between Write and Preview, save a body-only note (verifying 60-character auto-title), start another note, force-close/background the app, and confirm the draft survives and can be resumed or saved.

**Acceptance Scenarios**:

- **NO-01.1** Given I am on Notes, when I tap "Add note", then an editor opens (`New note`) with the cursor focused in Title, and fields Body, Type, and Tags.
- **NO-01.2** Given I typed in Body, when I select text, then I can apply heading, bold, italic, bulleted list, numbered list, and link from the formatting toolbar. [Design, D6]
- **NO-01.3** Given Title and Body are both empty, when I leave the editor, then nothing is saved and no empty note is created.
- **NO-01.4** Given I typed a body but no title, when I save, then the note is saved with the body's first line, up to 60 characters, as its title. [D3]
- **NO-01.5** Given I am typing a note, when the app is closed or sent to the background, then the draft is kept; it is shown again when I return. [U7, D10]

Added scenarios:

- **NO-01.E1** Given the editor is in `Write` mode, when I tap `Preview`, then the formatting toolbar hides and the body renders with its heading, bold, italic, bulleted list, numbered list, and links as it will appear in the reading view; tapping `Write` returns to editing. [Design]
- **NO-01.E2** Given the `New note` editor is open, when I look at Type and Tags, then Type defaults to `Idea` (with choices `Idea`, `Work`, `Personal`) and Tags allows adding up to 8 unique tags one at a time and removing any tag with `×`. [Design, D15]
- **NO-01.E3** Given I am inserting a link via the Link toolbar action, when I enter a link that does not start with `http://` or `https://` or lacks a valid address, then an inline link error shows and the invalid link is not inserted. [D6]
- **NO-01.E4** Given Title and Body are both empty (or whitespace-only), when I tap `Save`, then nothing is saved and an inline error shows ("Add a title or write something to save this."). [D4]
- **NO-01.E5** Given Title is non-empty and Body is empty, when I tap `Save`, then the note is saved with an empty body. [D4]
- **NO-01.E6** Given I typed content into a new note (Title or Body non-empty), when I tap `Cancel`, then I am asked "Discard your changes?" (`Discard` / `Keep editing`); tapping `Discard` discards the draft and returns to the list without saving; tapping `Keep editing` stays on the editor. [Design, D9]
- **NO-01.E7** Given I typed content into a new note (Title or Body non-empty), when I tap `Back` (`<`) or use the system back gesture, then the note is saved (applying NO-01.4 auto-title if Title is blank), the draft is cleared, and I return to the list with a "Saved" confirmation. [D9]
- **NO-01.E8** Given I am adding a note and saving fails because the device is out of storage, then the error banner shows "Could not save", "This device is out of storage. Free some space, then try again." and "Try again"; all entered fields and the draft remain intact. Any other save failure shows "Could not save. Try again." and keeps the editor content and draft. [Design, D15]
- **NO-01.E9** Given I am typing a note and App lock triggers when the app goes to background or locks, when I unlock, then I return directly to the editor with all unsaved entries intact. [D10]
- **NO-01.E10** Given I was typing a new note and closed the app, when I reopen the app and open Notes, then an unsaved draft banner appears at the top of Notes (`Continue` / `Discard`), and tapping either `Continue` or `Add note` opens the editor with the preserved draft. [U7, D10]
- **NO-01.E11** Given a save is already in progress, when I tap `Save` again, then a second save is not started. [D16]

Editor layout [Design]: top bar `<` + `New note` (or `Edit note`), `Title` field with counter `n / 80` and placeholder `Ideas for the weekend`, `Body` section with `Write` | `Preview` segmented toggle, 6-button formatting toolbar in `Write` mode (`H`, `B`, `I`, bulleted list, numbered list, link) and placeholder `Write your note`, `Type` segmented bar (`Idea`, `Work`, `Personal`), `Tags (optional)` input (`Add a tag` + `Add`, helper `Up to 8 tags.`), full-width primary `Save` (or `Save changes`) and secondary outlined `Cancel` button.

---

### User Story 2 - View the notes list (Priority: P1) · NO-02 (Must, MVP)

As the owner, I want to browse my notes, so that I can reread them.

**Why this priority**: The Notes list is the hub to inspect, favorite, enter, or delete any note.
**Independent Test**: Populate Notes with multiple items of varied updated dates, types, body formatting, long titles, and >2 tags; verify ordering, row anatomy, 2-line preview, favorite star toggle persistence, and empty state when all notes are removed.

**Acceptance Scenarios**:

- **NO-02.1** Given I have notes, when I open Notes, then each row shows title, a 2-line body preview, and the last updated date (`D MMM YYYY`); rows are sorted by updated date, newest first. [U6, D1, D2]
- **NO-02.2** **[Overridden by U5 — Claude design Favorite star]** Given some notes are marked favorite, when the list is shown, then each row displays its Favorite star state (`★` filled when favorited, `☆` outlined when not) without a "Pinned" section heading; tapping the star toggles its favorite state immediately and persists across restarts. [Design, U5, D1]
- **NO-02.3** Given I have no notes, when I open Notes, then I see an empty state (`$ ls notes/ → 0`, "No notes yet", "Write your first note.") with the "Add note" button. [Design]

Added scenarios:

- **NO-02.E1** Given Notes are still being read from device storage, when I open Notes, then loading placeholders show and "Add note" is not yet offered. [Design]
- **NO-02.E2** Given Notes cannot be read (read failure or damaged storage), when I open Notes, then I see "Could not open your memories", "Something went wrong while reading this device. Try again, or reset the app if it keeps happening.", "Try again", and "Reset app" (which asks for confirmation first); the empty state is never shown for a read failure. [Design, D15]
- **NO-02.E3** Given a note has a long title or more than 2 tags, when the list is shown, then the title truncates on one line with an ellipsis (`...`), the body preview shows up to 2 lines of plain text (without raw formatting markers), and the pill row shows the Type pill first followed by up to 2 tags and a `+N` overflow pill. [Design, D2]
- **NO-02.E4** Given a note has an empty body, when the list is shown, then its row omits the body preview area cleanly. [D2]
- **NO-02.E5** Given two notes have the exact same updated date/timestamp, when the list is shown, then the more recently created note appears first. [D1]
- **NO-02.E6** Given I tap the Favorite star (`★`/`☆`) on a list row, when the toggle completes, then the star updates immediately, the row stays open in the list (without opening the reading view or reordering the list), and if saving the star change fails, the star reverts and shows "Could not save. Try again.". [D1, D15]
- **NO-02.E7** Given an unsaved draft exists from a closed session, when I open Notes, then an "Unsaved draft" banner appears above the list (or above the empty state card) allowing me to `Continue` editing or `Discard` the draft. [D10]

Screen layout [Design, U9]: top bar `<` + `Notes`, `$ ls notes/` command heading (localized title in Arabic), subtitle `Thoughts worth keeping and coming back to.`, full-width primary `Add note` button, then note rows (or empty state card when count is 0). Bottom navigation stays Home and Settings (Search, Filter & sort, and Add tab are deferred per U9).

---

### User Story 3 - Read a note (Priority: P1) · NO-03 (Must, MVP)

As the owner, I want to open a note in a clean reading view, so that it is easy to read.

**Why this priority**: Reading and revisiting formatted notes, following links, and favoriting notes is the primary consumption journey.
**Independent Test**: Open a rich-formatted note with headings, bold, italic, bulleted and numbered lists, links, type, and >2 tags; verify all fields, created/updated dates, external link opening, favorite toggle sync, and missing-note handling.

**Acceptance Scenarios**:

- **NO-03.1** Given I am on the Notes list, when I tap a note, then the reading view opens showing the Type pill, `Notes` category label, full unwrapped title, all tags, created and updated dates (`Created D MMM YYYY · Updated D MMM YYYY`), and the formatted body (headings, paragraphs, bold, italic, bulleted lists, numbered lists, and links). [Design, U6, D7]
- **NO-03.2** Given the note body contains a link, when I tap the link, then it opens in the device browser. [D8]
- **NO-03.3** **[Overridden by U5 — Claude design Favorite star]** Given I am reading a note, when I tap the Favorite star (`☆`/`★`) in the top bar, then the note is marked/unmarked as favorite immediately, persists on device, and reflects the updated `★`/`☆` state on the Notes list when I return. [Design, U5, D1]

Added scenarios:

- **NO-03.E1** Given a note has no tags, when I open its reading view, then the tags row is omitted; given a note has an empty body, then no placeholder text or error appears in the body area. [Design]
- **NO-03.E2** Given the note body contains a link whose address is unsupported or cannot be opened by the device browser, when I tap the link, then I see "Could not open the link." and stay on the reading view. [D15]
- **NO-03.E3** Given App lock is on and the app locks while I am viewing the reading view or after following a link into the device browser, when I unlock, then I return to the reading view of that note. [AL-04.4]
- **NO-03.E4** Given the note I am opening no longer exists (for example, deleted), when the reading view tries to open it, then I see "This item is gone", "It may have been deleted. Go back to the list.", and "Back to list". [Design, D15]
- **NO-03.E5** Given the note details are still loading, then a loading placeholder shows; given they cannot be read, then the read-error screen of NO-02.E2 shows. [D15]
- **NO-03.E6** Given saving the Favorite star toggle fails from the reading view, then the star reverts and "Could not save. Try again." shows. [D15]

Screen layout [Design, U6]: top bar `<` + `Notes` and 3 trailing icon buttons (Favorite Star, Edit pencil, Delete trash can); Type pill + `Notes` label; full unwrapped bold monospace title; wrapping tag pills (if any); muted `Created` & `Updated` date line (`D7`); rendered formatted body (`h2`, paragraphs, bold, italic, bulleted list, numbered list, tappable links).

---

### User Story 4 - Edit a note (Priority: P1) · NO-04 (Must, MVP)

As the owner, I want to edit a note, so that I can add to it or fix it.

**Why this priority**: Notes evolve over time; quick editing directly from reading view with safe Back-save and Cancel-discard semantics prevents friction and accidental loss.
**Independent Test**: Open a formatted note, enter edit via Edit button and via tapping body text (while verifying tapping a link still opens the browser), make edits, test Cancel -> Keep editing / Discard, test Back auto-saving changes with Updated at refreshed, and verify edit draft survives app close.

**Acceptance Scenarios**:

- **NO-04.1** Given I am reading a note, when I tap Edit or tap into the non-link body area, then the note opens in the editor (`Edit note`) pre-filled with its current title, formatted body, type, and tags. [Design, D8]
- **NO-04.2** Given I changed the note, when I tap `Save changes` or `Back` (`<` or system back), then the changes are stored, `Updated at` is set to now, any edit draft is cleared, and I return to the reading view with a "Saved" confirmation. [U7, D9]
- **NO-04.3** Given I changed the note, when I tap `Cancel`, then I am asked "Discard your changes?" (`Discard` / `Keep editing`). [Design, U7, D9]

Added scenarios:

- **NO-04.E1** Given I tap a link inside the reading view body, when the tap lands on the link, then the device browser opens (NO-03.2) and edit mode does NOT open. [D8]
- **NO-04.E2** Given the discard dialog is open, when I tap `Keep editing`, then the editor stays as it was; when I tap `Discard`, then the edit draft is cleared and I return to the reading view with the saved note unchanged. [Design, D9]
- **NO-04.E3** Given I opened `Edit note` and made no changes, when I tap `Cancel` or `Back` (`<` / system back), then the editor closes back to the reading view without showing the discard dialog and without changing `Updated at`. [D9]
- **NO-04.E4** Given I cleared Title on an existing note while Body still has text, when I tap `Save changes` or `Back`, then Title is automatically populated from the body's first line up to 60 characters (`NO-01.4`) and the note is saved. [D3, D5]
- **NO-04.E5** Given I cleared both Title and Body to empty on an existing note, when I tap `Save changes` or `Back`, then nothing is saved and the note is not deleted; an inline error shows ("Add a title or write something to save this.") and I remain on the editor until I enter content or tap `Cancel` -> `Discard`. [D5]
- **NO-04.E6** Given I am editing a note and close or background the app (or the app locks), when I return/unlock (or reopen the app and open Notes or Edit on that note), then my unsaved edit draft is preserved and shown again (`NO-01.5`). [U7, D10]
- **NO-04.E7** Given saving changes fails (out of storage or other error), then the appropriate error banner/message shows (NO-01.E8), the editor and edit draft remain intact, and the previously saved note on disk is untouched. [D15]

---

### User Story 5 - Delete notes (Priority: P1) · NO-05 (Must, MVP)

As the owner, I want to delete notes I no longer need, so that my notes stay tidy.

**Why this priority**: Keeps the owner's list clean while protecting against accidental single or batch deletions via confirmation and a 5-second Undo.
**Independent Test**: Delete a note from Reading view, delete via swipe-to-delete, and multi-select delete >=2 notes; verify single confirmation per delete action, 5-second Undo restores single and batch deletions unchanged, and expired Undo leaves notes hidden and excluded from counts.

**Acceptance Scenarios**:

- **NO-05.1** Given I am reading a note or swiped its row, when I tap Delete and confirm ("Move to Recently Deleted"), then the note moves to Recently Deleted (marked deleted and hidden from the list and count); an Undo option shows for 5 seconds. [Design, U8, U9, D11, D13]
- **NO-05.2** Given I long-pressed a note in the list, when I select several notes, tap Delete, and confirm once, then all selected notes move to Recently Deleted together; one Undo restores all of them. [U8, D12, D13]

Added scenarios:

- **NO-05.E1** Given the delete confirmation dialog is open (for 1 or N notes), when I tap `Cancel` or dismiss it, then nothing is deleted; if in multi-select mode, selection mode stays intact (or exits cleanly if dismissed only after confirming). [Design]
- **NO-05.E2** Given I confirm deleting the last visible note (single or multi-select), then I return to the Notes list showing the empty state (`NO-02.3`) with the 5-second Undo snackbar visible. [Design]
- **NO-05.E3** Given I tap `Undo` within 5 seconds after deleting 1 note or N notes, then all notes from that delete action are immediately restored to the list unchanged (preserving title, body, type, tags, favorite star, created/updated timestamps) and Home's count updates; I stay on the Notes list. [D13]
- **NO-05.E4** Given 5 seconds pass without tapping `Undo`, then the Undo snackbar disappears; the deleted note(s) stay stored locally marked as deleted and are not visible anywhere in this release. [Design, U9]
- **NO-05.E5** Given I delete another note while an Undo snackbar is still active, then the new Undo replaces the earlier one and applies only to the latest delete action. The 5-second timer keeps running across screen navigation and while locked (hidden on the lock screen per `AL-04.5`): if unlocked before 5 seconds pass, Undo remains available for the remaining time; tapping Undo from Home restores the note(s), updates Home's count, and stays on Home. [D13]
- **NO-05.E6** Given deleting or tapping `Undo` fails to save, then "Could not save. Try again." shows and the notes remain as they were; after a failed Undo, the failure message offers `Undo` again for 5 seconds. [D13, D15]
- **NO-05.E7** Given I long-press a note row to enter multi-select mode, then that note is selected (`1 selected`), tapping other rows toggles their selection, tapping `×` or system Back or deselecting the last selected row exits selection mode without deleting, and swipe-to-delete / star toggles / `Add note` are disabled while selecting. [D12]
- **NO-05.E8** Given I swipe a note row toward the start side (left in English, right in Arabic), then one destructive `Delete` action button is revealed without deleting anything yet; swiping back, tapping elsewhere, or swiping another row closes the revealed button. [D11]
- **NO-05.E9** Given a note had an active unsaved edit draft and that note is deleted, then if the delete is not undone (or immediately on delete/reset) the draft is cleared cleanly without leaving an orphaned draft banner. [D10]

---

### User Story 6 - Notes on Home (Priority: P1) · U9

As the owner, I want to reach Notes and see how many notes I have directly from Home.

**Why this priority**: Home is the app's entry point; without the `Notes` row, Notes cannot be reached.
**Independent Test**: Verify `Notes` row position directly below `Certificates`, live count across 0 / 1 / N notes, Home empty-banner visibility when Certificates=0 and Notes>=1, and sync after delete and Undo.

**Acceptance Scenarios**:

- **HOME-NO.1** Given I am on Home, then a `Notes` row shows directly below `Certificates` with its count ("No items yet", "1 item", "N items"); tapping it opens the Notes list. [Design, U9]
- **HOME-NO.2** Given at least one certificate OR at least one non-deleted note exists, then Home's "Nothing here yet" empty state is hidden; when both have zero non-deleted items, "Nothing here yet" remains shown above the rows. [D14]
- **HOME-NO.3** Given a note (or batch of notes) is deleted, then neither Home's `Notes` count nor the Notes list includes it; after Undo, both include it again. [D14]
- **HOME-NO.4** Given Home counts are still loading, then Home shows loading placeholders; given stored data cannot be read, then Home shows the read-error state (`NO-02.E2`). [Design, D15]

Existing Home header, `ls ~/memory` heading, tagline, "Lock now" (when App lock is on), `Certificates` row, and bottom tabs (`Home`, `Settings`) remain unchanged (`U9`).

---

### Edge Cases

- **Offline**: Every part of Notes works offline with no network. Only opening an external link in the device browser requires network connectivity, handled by the browser.
- **Empty**: `NO-02.3`, `NO-05.E2`, `NO-03.E1`, `NO-02.E4`, `HOME-NO.2`.
- **Errors**: Read/damaged storage (`NO-02.E2`, `NO-03.E5`, `HOME-NO.4`), out-of-storage & generic save error (`NO-01.E8`, `NO-04.E7`), invalid/unopenable link (`NO-01.E3`, `NO-03.E2`), deleted/missing note (`NO-03.E4`), delete/Undo save failure (`NO-05.E6`).
- **Permission denied / Guest vs signed-in**: Not applicable — Notes requires no device permissions and the app has no accounts or sign-in.
- **Text, formatting, and tag boundaries**:
  - Typed Title stops at 80 characters (`n / 80`); auto-generated Title is capped at 60 characters (`NO-01.4`, `D3`).
  - Title or Body containing only whitespace counts as empty (`D4`).
  - Tags allow up to 8 unique tags; empty/whitespace-only tags, duplicate tags, or a 9th tag are not added; a leading `#` is stripped (`D15`).
  - Extremely long note bodies, headings, nested/long lists, or long URLs wrap and scroll cleanly in Editor, Preview, and Reading view without overflow or clipping.
- **Repeated taps**: Duplicate taps on `Save`, `Save changes`, `Delete`, or `Undo` while an operation is running do not trigger duplicate saves or deletes (`D16`).
- **App closed / backgrounded / locked**:
  - App lock hides all Notes screens, editor, and dialogs in the app switcher and when locked (`AL-04.5`).
  - Unsaved New/Edit note drafts survive app backgrounding, locking, and closing (`NO-01.5`, `U7`, `D10`).
  - A note deleted right before closing the app stays deleted after restart; the 5-second Undo window does not reopen after app termination (`D13`).
- **UI matrix**:
  - Tested across Light and Dark themes × English (LTR) and Arabic (RTL), narrow/small screen widths, and large accessibility text scaling with zero clipping, overflow, or unthemed surfaces (`TH-02.1`, `TH-03.1`).
  - Directional icons (back arrow, Home chevron, swipe-to-delete direction, Undo countdown bar) mirror in Arabic (`LO-02.1`); non-directional icons (star, edit pencil, trash can, formatting toolbar icons) do not mirror (`LO-02.2`).
  - Arabic screens use Western digits (`0-9`) and Arabic month names (`يناير، فبراير، مارس، أبريل، مايو، يونيو، يوليو، أغسطس، سبتمبر، أكتوبر، نوفمبر، ديسمبر`) (`001` D8, `002` D26).
  - Mixed Arabic and English bidirectional text in titles, formatted bodies, previews, and tags renders cleanly according to natural paragraph/line direction, while URLs display left-to-right.

## Requirements *(mandatory)*

### Functional Requirements

The scenario IDs above (`NO-01`–`NO-05`, `HOME-NO.1`–`HOME-NO.4`) are functional requirements, plus:

- **FR-001** (`NO-01.1`, `NO-01.2`, `NO-01.4`, `U7`) Note fields and rules:

| Field | Required | Rules |
|---|---|---|
| Title | Conditional (`NO-01.3`, `NO-01.4`) | Typed limit: 80 characters (`n / 80`); if blank while Body has non-whitespace text, auto-generated from Body's first non-empty line up to 60 characters (`D3`). Both Title and Body empty is rejected (`D4`, `D5`). |
| Body | Conditional (`NO-01.3`) | Multi-line formatted text supporting heading (`h2`), **bold**, *italic*, bulleted list, numbered list, and `http://`/`https://` links (`D6`), with `Write` and `Preview` modes. Optional if Title is non-empty (`D4`). |
| Type | Yes | One of `Idea` (default), `Work`, `Personal` (`Design`). |
| Tags | No | 0 to 8 unique tags; added one at a time, removable with `×`; leading `#` dropped (`D15`). |
| Favorite | No | Boolean flag (`★` / `☆`), defaults to off; toggleable on list rows and reading view (`U5`). |

- **FR-002** (`U2`) Notes and drafts are permanent records stored locally on the device (never treated as a disposable cache) and survive app restarts and updates.
- **FR-003** (`NO-01.5`, `U7`) An active note draft (new note or unsaved edits to an existing note) auto-saves continuously while typing and persists across app backgrounding, locking, and closing until saved, discarded, or reset (`D10`).
- **FR-004** (`NO-05.1`, `NO-05.2`, `U9`) Deleted notes are marked as soft-deleted and retained locally (invisible from Home count, Notes list, and reading view after the 5-second Undo expires) to support a future Recently Deleted screen; nothing permanently erases them automatically in this release.
- **FR-005** (`AL-06.3`, existing Reset) `"Reset the app"` and `"Reset app"` erase all notes (including soft-deleted notes) and any saved note draft.
- **FR-006** (existing backup scope) Device backup includes notes alongside certificates; App lock data remains excluded.
- **FR-007** (`AL-04.1`, `AL-04.4`, `AL-04.5`) All Notes screens, dialogs, and editors are hidden when App lock engages and in the OS app switcher; unlocking restores the exact screen left (including an open editor or reading view after opening a link).
- **FR-008** (`NO-03.2`, `U2`) No account, sign-in, backend, or network call is introduced; external access occurs only when the owner taps a link in a note body to open it in the device browser.
- **FR-009** (`001` FR-003, `002` D26) Every user-facing string exists in English and Arabic following the Claude design copy unless overridden by `U5`–`U9` or listed in *New or changed copy* below; Arabic dates use Arabic month names and Western digits (`0-9`).
- **FR-010** (`NO-02.1`, `NO-05.2`, `U5`, `U6`, `U8`, `U9`) Home shows the `Notes` row directly below `Certificates` with its live non-deleted count; Notes list always orders non-deleted notes by `Updated at` newest first (tie-broken by most recently created) without a "Pinned" grouping heading, supports Favorite star toggling, swipe-to-delete, and long-press multi-select batch delete with a single 5-second Undo.

### Key Entities *(include if feature involves data)*

- **Note**: unique identity, title (1–80 chars), formatted body text, type (`Idea`, `Work`, `Personal`), tags (0–8), favorite state (on/off), created timestamp, updated timestamp, deleted flag and deleted timestamp (if soft-deleted).
- **Note Draft**: transient local draft holding unsaved editor values (either a new-note draft or an edit draft linked to an existing note identity; title, body, type, tags, last modified timestamp) until saved, discarded, deleted, or reset.

### Out of Scope

Per `U9` and existing project deferrals (`001`, `002`):
- Search (`$ Search in this list` and Home `$ Search everything`)
- `Filter and sort` button and filter/sort sheet (including "favorites only" filtering and changing sort order)
- Home Quick Add (`+` Add bottom tab and `Add something new` sheet), Home `// Favorites`, and Home `// Recently updated` sections
- `Settings > Recently Deleted` screen, restoring after the 5-second Undo expires, 30-day auto-expiry, and permanent deletion UI
- Pin / `"Pinned"` heading (`NO-02.2`, `NO-03.3` — explicitly replaced by Favorite star per `U5`)
- File/image attachments on notes
- Backend, cloud sync, sharing/exporting notes, accounts, reminders
- `LO-03` (cross-feature search) and `LO-04` (user-selectable Arabic/Western digits setting)

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The owner can open Notes from Home, write a note with formatting, and save it (including auto-generating a title from a body-only note) in under 30 seconds.
- **SC-002**: 100% of saved notes, formatting, tags, favorite states, and timestamps survive closing and reopening the app unchanged.
- **SC-003**: 100% of active drafts (both new notes and unsaved edits) survive app backgrounding, locking, and force-closing and can be resumed upon return.
- **SC-004**: 100% of single and multi-select deletions can be undone within 5 seconds to restore all deleted notes intact, and after 5 seconds remain hidden from the list and Home count.
- **SC-005**: No invalid action (empty Title + Body, 9th/duplicate tag, invalid link, or failed save) corrupts or overwrites stored notes.
- **SC-006**: All Notes screens and dialogs render with zero clipping, overflow, or unthemed surfaces across all four theme × language combinations (`Light`/`Dark` × `English LTR`/`Arabic RTL`), narrow screens, and large text settings.
- **SC-007**: All scenarios pass completely offline, except loading external web pages after tapping a link in the device browser.

## Own Decisions *(for user review at Phase 02 checkpoint)*

Every item below marks an author decision where `NO-01`–`NO-05`, `U4`–`U9`, or the Claude design left a gap or conflict:

| ID | Decision | Why / Alternatives considered |
|---|---|---|
| D1 | **List ordering with Favorite star**: Notes list remains strictly sorted by `Updated at`, newest first (`NO-02.1`), tie-broken by most recently created. Toggling `★`/`☆` (`U5`) persists favorite state on list rows and reading view without creating a "Pinned" section or moving older favorited rows above newer notes. | Matches `NO-02.1` and Claude design `Browse` artboard (which shows no grouped section and orders by date). Alternative (floating `★` notes above non-favorites without a heading) is reversible if user prefers. |
| D2 | **2-line body preview**: Row preview extracts up to 2 lines of plain text from Body (stripping formatting markers such as heading `#`, list prefixes `- `/`1. `, `**`/`*`, and link URL wrappers `[label](url)` -> `label`), truncated with ellipsis if longer. Notes with an empty body omit the preview area. | Keeps raw syntax out of list rows while delivering `NO-02.1` & `U6`. |
| D3 | **Auto-title extraction**: When Title is empty/whitespace and Body is non-empty (`NO-01.4`), Title is generated from the first non-whitespace line of Body after stripping leading heading/list/inline formatting markers and trimming whitespace, truncated cleanly to at most 60 characters on character boundaries (no split characters or broken emoji, no `...` appended beyond 60 chars). | Satisfies `NO-01.4` and `U7` cleanly across English, Arabic, and emoji. |
| D4 | **Title-only vs empty note validation**: A note with non-empty Title and empty Body is valid and saved. A note with BOTH Title and Body empty (whitespace-only) is invalid (`NO-01.3`): tapping `Save` displays `"Add a title or write something to save this."`; leaving an empty New note via `Back`, `Cancel`, or system back closes immediately without saving or creating a draft. | Design's `"Add a title to save this."` conflicts with `NO-01.4` (body-only notes must save). |
| D5 | **Clearing Title/Body on Edit**: Clearing Title only (while Body is non-empty) generates a new Title via D3 on save/Back. Clearing BOTH Title and Body on Edit is blocked on `Save changes`/`Back` with `"Add a title or write something to save this."` — it never saves an empty note and never silently deletes the existing note. | Prevents accidental data loss while honoring `NO-01.3`/`NO-01.4`. |
| D6 | **Formatting toolbar & Link input**: Toolbar buttons (`H`, `B`, `I`, Bulleted list, Numbered list, Link) operate on selected text (`NO-01.2`) or toggle/insert at the cursor/current line if nothing is selected. Link opens an inline/modal prompt for URL (`http://` or `https://` with valid host containing a dot and no spaces, matching `002` D8) and optional display text (pre-filled from selection). | Design shows the 6 buttons and formatted Preview (`note_preview`) without specifying the link input modal or no-selection fallback. |
| D7 | **Reading view dates placement**: Reading view displays `Created D MMM YYYY · Updated D MMM YYYY` on a subtle muted metadata line below tags (or below title if no tags) before the body (`U6`, `NO-03.1`), using Arabic month names and Western digits (`0-9`) in Arabic (`002` D26). | Claude design omits dates on Reading view; matches `U6` ("styled with the existing design system"). |
| D8 | **Link tap vs tap-into-body precedence**: Tapping a link inside Reading view body opens it in the device browser (`NO-03.2`) and never enters edit mode. Tapping non-link body text/area enters Edit mode (`NO-04.1`) with focus placed in Body; tapping the top-bar Edit icon opens Edit mode ready to edit Title/Body. | Prevents `NO-03.2` and `NO-04.1` from colliding on the same tap. |
| D9 | **Back vs Save vs Cancel across New & Edit**: On Edit note, `Back` (`<` / system back) and `Save changes` save changes (`NO-04.2`), update `Updated at`, clear draft, and return to Reading view with `"Saved"` confirmation (`Cancel` prompts `"Discard your changes?"` if dirty, or closes immediately if clean). On New note, `Cancel` is shown below `Save` (matching Certificates & `design_summary.md` §5) and prompts `"Discard your changes?"` when Title or Body is non-empty; `Back` (`<` / system back) saves when Title or Body is non-empty (applying D3 if Title is blank), clears draft, and returns to list with `"Saved"`; when both Title and Body are empty, `Back`/`Cancel`/system back close without saving (`NO-01.3`). | Keeps `Back` consistent across New and Edit while preserving `Cancel` as the explicit discard action (`U7`). |
| D10 | **Draft auto-save & resume UX**: New-note drafts and per-note Edit drafts are tracked independently by context so writing a new note does not overwrite an existing note's edit draft. While typing, the active draft persists automatically. Returning from background/App lock stays directly in the open editor. After app close & restart, app opens at Home (`001` US5); entering Notes displays an `"Unsaved draft"` banner at the top for the most recent draft (`Continue` reopens it in the editor; `Discard` prompts `"Discard your changes?"` and clears it). Tapping `Add note` (when a new-note draft exists) or `Edit` on a note (when its edit draft exists) also reopens that draft. | Design has no draft UI; banner + reopen ensures `NO-01.5` & `U7` work seamlessly without overriding `001`'s Home-first launch rule and avoids collisions between new and edit drafts. |
| D11 | **Swipe-to-delete**: Reuses Certificates' swipe-to-delete pattern (`002` D18): swiping toward start (left in EN, right in AR) reveals one destructive `Delete` button; swiping alone deletes nothing; only one row open at a time; screen-reader action exposes `Delete`; disabled during multi-select. | Design has no swipe row; mandated by `U8`. |
| D12 | **Multi-select UX**: Long-pressing a row enters selection mode (`1 selected`). Top bar becomes selection bar (`×` exit, `N selected`, `Delete` button). Tapping rows toggles selection; deselecting the last row, tapping `×`, or system back exits selection mode. While selecting, `Add note`, favorite star toggles, swipe-to-delete, and note opening are disabled. | Design has no multi-select screen; mandated by `NO-05.2` & `U8`. |
| D13 | **Delete dialog & Undo snackbar rules**: Single and batch delete confirmation dialogs use `"You can undo this for 5 seconds right after deleting."` (dropping Settings/30-day promise per `U9`, matching `002` D19). Batch (`N > 1`) shows count in dialog and snackbar (`NO-05.2`). Tapping `Undo` restores all deleted note(s) from that action unchanged and keeps the owner on the current screen (Notes list or Home). Consecutive deletes replace the earlier Undo; timer runs across navigation and while locked (hidden behind lock screen per `AL-04.5`, still valid on unlock if remaining time > 0); failed delete/Undo shows `"Could not save. Try again."` and failed Undo re-offers Undo for 5 seconds (`002` D31). | Unifies single, swipe, and batch delete UX consistently across Notes list and Home while matching `002` safety guarantees. |
| D14 | **Home row & empty-banner coordination**: `Notes` row appears directly below `Certificates` (`U9`). Home's `"Nothing here yet"` empty state hides when either Certificates or Notes has >= 1 non-deleted item, and shows only when both equal 0. | Prevents showing "Nothing here yet" on Home once Notes has items while Certificates is empty (or vice versa). |
| D15 | **Tags, errors, Reset, and Arabic digits**: Tags allow up to 8 unique trimmed tags (case-sensitive match, leading `#` dropped, blank/9th/duplicate ignored). Link failure reuses `"Could not open the link."`; read/damaged-storage error reuses `"Could not open your memories"`; gone note reuses `"This item is gone"`; save errors reuse out-of-storage banner and `"Could not save. Try again."`. Arabic screens use Western digits (`0-9`) and Arabic month names (`001` D8, `002` D26). Reset erases all notes (including soft-deleted) and any draft. | Aligns Notes cleanly with `001` & `002` conventions. |
| D16 | **Concurrency guard**: Duplicate taps on `Save`, `Save changes`, `Delete`, or `Undo` while an operation is running are ignored (`002` D29). | Prevents duplicate creations/deletions. |

### New or Changed Copy *(both languages, for approval)*

| Use | English | Arabic | Source / Decision |
|---|---|---|---|
| Empty Title & Body error | Add a title or write something to save this. | أضف عنوانًا أو اكتب شيئًا لتتمكن من الحفظ. | D4, D5 (replaces design's Title-only error) |
| Reading view dates | Created {date} · Updated {date} | أُنشئت {date} · حُدّثت {date} | U6, D7 (Western digits + Arabic months) |
| Link insert dialog title & action | Add link · Link URL · Link text (optional) · Insert | إضافة رابط · عنوان الرابط · نص الرابط (اختياري) · إدراج | D6 (link error reuses `002` `Enter a link that starts with http:// or https://`) |
| Unsaved draft banner | Unsaved draft · Continue · Discard | مسودة غير محفوظة · متابعة · تجاهل | D10 |
| Multi-select top bar | {count} selected · Delete | تم تحديد {count} · حذف | D12 |
| Batch delete dialog title (`N > 1`) | Move {count} notes to Recently Deleted? | نقل {count} ملاحظات إلى المحذوفات الأخيرة؟ | D13 (Arabic singular/few/many plural rules apply) |
| Delete dialog body | You can undo this for 5 seconds right after deleting. | يمكنك التراجع خلال 5 ثوانٍ بعد الحذف مباشرة. | D13 (reuses `002` D19) |
| Batch Undo snackbar (`N > 1`) | Moved {count} notes to Recently Deleted · Undo | تم نقل {count} ملاحظات إلى المحذوفات الأخيرة · تراجع | D13 (Arabic plural rules apply) |
| Link open failed | Could not open the link. | تعذّر فتح الرابط. | D15 (reuses `002` D25) |
| Body placeholder (Arabic) | Write your note | اكتب ملاحظتك | Design EN + new AR translation |

*(Existing design copy such as `Notes` / `الملاحظات`, `New note` / `ملاحظة جديدة`, `Edit note` / `تعديل الملاحظة`, `Save` / `حفظ`, `Save changes` / `حفظ التغييرات`, `Cancel` / `إلغاء`, `Write` / `كتابة`, `Preview` / `معاينة`, `Idea` / `فكرة`, `Work` / `عمل`, `Personal` / `شخصي`, `Add a tag`, `Add` / `إضافة`, `Up to 8 tags.` / `حتى 8 وسوم.`, `Discard your changes?` / `تجاهل تغييراتك؟`, `Move to Recently Deleted?` / `نقل إلى المحذوفات الأخيرة؟`, `Moved to Recently Deleted` / `نُقل إلى المحذوفات الأخيرة`, `Undo` / `تراجع`, and shared `002` error/saved strings reuse existing copy with Western digits enforced in Arabic per D15.)*

## Conflicts Found and How They Are Resolved

| Between | Conflict | Resolution |
|---|---|---|
| `NO-02.2`, `NO-03.3` and Claude Design | Stories specify Pin and a `"Pinned"` heading; design uses a Favorite star (`★`/`☆`) toggle without a `"Pinned"` heading. | Resolved by **`U5`**: use Favorite star toggle on list rows and reading view instead of Pin / `"Pinned"` heading; list keeps `NO-02.1` updated-date order (`D1`). |
| `NO-02.1`, `NO-03.1` and Claude Design | Design row omits the 2-line body preview and Reading view omits created/updated dates. | Resolved by **`U6`**: include 2-line body preview on list rows (`D2`) and created + updated dates on reading view (`D7`), styled with the existing design system. |
| `NO-01.3`, `NO-01.4` and Claude Design | Design requires Title (`"Add a title to save this."`); `NO-01.4` auto-generates Title from body's first line up to 60 chars and `NO-01.3` disallows saving only when both Title and Body are empty. | Resolved by **`U7`**: blank Title auto-generates from body (`D3`), and saving requires at least Title or Body (`D4`, `D5`). |
| `NO-04.2`, `NO-01.5` and `002`/Design patterns | `002` prompts Discard on Back, and Claude Design has no draft persistence UI; `NO-04.2` saves on Back and `NO-01.5` keeps drafts across background/close. | Resolved by **`U7`**: Back auto-saves (`D9`), Cancel prompts Discard, and auto-saved drafts persist with a resume banner (`D10`). |
| `NO-05.1`, `NO-05.2` and Claude Design | Design has no swipe-to-delete or multi-select delete UI. | Resolved by **`U8`**: reuse Certificates' swipe-to-delete (`D11`) and build multi-select + single 5-second Undo in the monochrome design system (`D12`, `D13`). |
| Claude Design and MVP scope (`U9`) | Design shows Search, Filter & sort, Home Quick Add / Favorites / Recently updated, and Settings > Recently Deleted (30 days); `U9` defers them out of MVP. | Resolved by **`U9`**: omit deferred screens/controls from MVP; drop `"Settings, Recently Deleted, for 30 days"` promise from delete copy (`D13`). |
| Claude Design Arabic digits and App rules | Design uses Eastern Arabic digits (`٤`); app rules (`001` D8, `002` D26) use Western digits (`0-9`). | Resolved by **`D15`**: keep Western digits (`0-9`) with Arabic month names across Arabic screens. |

There is no backend (`U2`), so there is no API contract source to conflict with.

## Assumptions

- One owner per device; no accounts or multi-user access.
- All timestamps (`Created at`, `Updated at`, `Deleted at`) come from the device's current local clock.
- Note body has no hard character limit beyond device storage capacity.
- Device backup follows the OS backup rules and size limits (same as `002-certificates`).

## Open Questions

No blocking `[NEEDS CLARIFICATION]` markers remain. The **Own Decisions (`D1`–`D16`)** and **New or Changed Copy** tables above are submitted for user confirmation at the Phase 02 checkpoint.
