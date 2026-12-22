# Feature Specification: Search, Recently Deleted and Backup

**Feature Branch**: `005-search-recently-deleted-backup` (from `004-goals`, baseline `094328f`) · **Created**: 2026-12-14 · **Status**: Draft, waiting for the Phase 02 checkpoint
**Work item**: `WI-0006`
**Input**: user stories `SO-01` to `SO-04`, `HB-02`, `HB-03` ("Build Search Feature + Recently Deleted and backup part", "you must follow claude design", "not a feature as itself")
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed>, local copy `specs/design_refs/search/project/` (`AppV1.dc.html` screens `search`, `trash`, `settings`, `home`, `list` with the filter sheet; artboards `SearchEn`, `FilterEn`, `TrashEn`, `DeleteDlgEn`, `UndoEn`, `HomeEn`, `SettingsEnDark`, `SettingsArDark`, `FlowSearch`, `FlowDelete`). **There is no Backup screen in the design** (`U3`).

## Intake record

| Input | Answer |
|---|---|
| Profile (`I0`) | `specs/project_profile.md` is stale (dated 2026-12-03, says no features). The feature context files of `001`–`004` were read instead. A Discovery refresh was not asked for. |
| Stories and use cases (`I1`, `I2`, `U5`) | `SO-01`–`SO-04`, `HB-02`, `HB-03`, in `WI-0006` §8. Their acceptance criteria are the use cases. |
| Backend (`I3`, `I4`, `U5`) | None. Everything stays on the device. Backup is a local encrypted file. No new package (`cryptography`, `file_picker`, `share_plus` are already installed). |
| Extra notes, logic guide, design guide (`I6`, `I8`, `I9`, `U5`) | none |
| Design reference (`I7`) | Claude design above. |
| Search scope (`U2`) | Certificates, Notes and Goals only (Skills and Knowledge are not built). The wording "five types" is met when those types exist. |
| Backup screens (`U3`) | Built from existing components and Settings patterns; each Backup screen is an own decision for approval here. |
| Scope of SO-02 to SO-04 (`U4`) | All three existing types get the same filter and sort sheet, tag suggestions, tag results and favorites. |
| Ruling principle (as `U6` in `004`) | Behaviour follows the acceptance criteria; look, copy and extras follow the Claude design. |
| Digits | Arabic keeps Western digits (`003` D15, `002` D26, `004`). |

Markers used: **[Design]** behaviour or copy taken from the Claude design; **[Dn]** own decision, listed in *Own Decisions*; **[U#]** user decision in `WI-0006` §6.2.

## User Scenarios & Testing *(mandatory)*

Scenarios `SO-xx.n` and `HB-xx.n` carry the user's acceptance criteria. Scenarios `.En` add states, edge cases and error paths from the design, existing app rules (`001`–`004`) or a marked own decision.

### User Story 1 - Search across everything (Priority: P1) · SO-01 (Should, Release 2)

As the owner, I want one search box over all my data, so that I can find anything without remembering where I saved it.

**Why this priority**: Finding things is the main reason to keep data in one place.
**Independent Test**: With a certificate, a note and a goal sharing a word, open Search from Home, type it, check the groups, counts and highlights; then search Arabic text with and without tashkeel and alef forms; then search a word nothing contains.

**Acceptance Scenarios**:

- **SO-01.1** Given I am on Home, when I open Search and type at least 2 characters, then results from every type that has matches appear as I type, grouped by type (Certificates, Notes, Goals), with a count per group. [D1, D3, Design]
- **SO-01.2** Given results are shown, when I look at a result, then the matching words are highlighted in its title or preview. [D4]
- **SO-01.3** Given I search with Arabic text, when results are computed, then matching ignores diacritics (tashkeel) and treats the alef forms ا أ إ آ as the same letter. [D2]
- **SO-01.4** Given nothing matches, when the search runs, then I see "No matches" and "Try a different word." [Q-1, Design layout]

Added scenarios:

- **SO-01.E1** Given Search is open and nothing is typed (or fewer than 2 characters), then I see the hint "Search across everything" / "Find a certificate, note or goal by its title, tag or text." and no result list. [Design, D1]
- **SO-01.E2** Given I tap a result, then that entry's detail screen opens; going back returns to Search with the same text and results. [D5]
- **SO-01.E3** Given an entry is in Recently Deleted, then it never appears in Search. [D1]
- **SO-01.E4** Given I tap "Clear search" (the clear button in the field), then the text is cleared and the hint shows again. [Design]
- **SO-01.E5** Given only one type has matches, then only that group shows. Given a group has matches, its header reads "Certificates · 3" (name, then count). [D3]
- **SO-01.E6** Given entries are still being read, then loading placeholders show; given they cannot be read, then the read error "Could not open your memories" / "Something went wrong while reading this device. Try again, or reset the app if it keeps happening." with "Try again" and "Reset app" shows, never the "No matches" state. [`002`–`004` precedent]
- **SO-01.E7** Given I have no entries at all and type 2 characters, then I see "No matches" (nothing else is offered). [D1]
- **SO-01.E8** Given the app locks while Search is open and I unlock, then I return to Search with my text. [`001` AL-04 precedent]

Screen layout [Design]: top bar `<` + "Search"; search field (placeholder "Search titles, tags and notes") with a clear button; below it the hint, the grouped results or the "No matches" state. Home shows a "Search everything" row that opens it. Result rows reuse the list row of the entry's type (type label, status, tags).

---

### User Story 2 - Recently Deleted (Priority: P1) · HB-02 (Should, Release 2)

As the owner, I want deleted entries kept for a while, so that I can recover a mistake.

**Why this priority**: Without it every delete after the 5-second Undo is final, and Backup is not a safety net for a single mistake.
**Independent Test**: Delete one entry of each type, wait out the Undo, open Settings > Recently Deleted, restore one, erase one for good, and move the device clock 30 days on for the third.

**Acceptance Scenarios**:

- **HB-02.1** Given I deleted entries, when I open Settings > Recently Deleted, then I see them with their type and the days left before permanent removal. [Design, D6]
- **HB-02.2** Given I selected a deleted entry, when I tap Restore, then it returns to its list with all its data and files. [D7]
- **HB-02.3** Given I selected a deleted entry, when I tap "Delete permanently" and confirm, then the entry and its files are erased and cannot be recovered. [Design, D8]
- **HB-02.4** Given an entry has been deleted for 30 days, when the app next opens, then it is erased permanently. [D9]

Added scenarios:

- **HB-02.E1** Given I delete an entry from its detail screen and confirm, then the dialog said "Move to Recently Deleted?" / "You can restore it from Settings, Recently Deleted, for 30 days. After that it is deleted for good." (confirm "Move to Recently Deleted"), the 5-second Undo shows "Moved to Recently Deleted", and after the Undo window the entry is in Recently Deleted. This replaces the delete wording of Certificates, Notes and Goals. [Design, D10]
- **HB-02.E2** Given the list has deleted entries, then each row shows the title, the type (Certificate, Note, Goal), "N days left" ("1 day left" for the last day) and two buttons, Restore and "Delete permanently"; rows are ordered by deletion time, newest first. [Design, D6]
- **HB-02.E3** Given I tap Restore, then the row leaves the list and a confirmation reads "restored" / "The item is back in your list." [Design]
- **HB-02.E4** Given I tap "Delete permanently", then a dialog asks "Delete this for good?" / "This item will be erased from this device. It cannot be restored." with "Delete permanently" and Cancel; Cancel or dismissing changes nothing; confirming shows "deleted_for_good" / "The item was erased from this device." [Design]
- **HB-02.E5** Given nothing is deleted, then I see "Nothing deleted" / "Items you delete wait here for 30 days before they are gone for good." [Design]
- **HB-02.E6** Given an entry is restored, then it keeps its tags, favorite, Created at and Updated at; a restored certificate has its file, a restored goal its milestones. Restoring changes nothing else. [D7]
- **HB-02.E7** Given Recently Deleted cannot be read or an action fails, then a banner "Could not do that. Try again." shows and the list stays as it was; the other entries are untouched. [D11, `002`–`004` precedent]
- **HB-02.E8** Given I am in Recently Deleted, then the tab bar stays (Settings tab current). [Design]
- **HB-02.E9** Given I use Reset app, then Recently Deleted entries and their files are erased with everything else. [`001` precedent]

Screen layout [Design]: Settings > "// your data" section with the row "Recently Deleted" ("Restore items for 30 days."); the page has the heading "Recently Deleted", the line "Items stay here for 30 days, then are deleted for good." and the rows above.

---

### User Story 3 - Filter and sort a list (Priority: P2) · SO-02 (Should, Release 2)

As the owner, I want to filter and sort each list, so that I can narrow down what I see.

**Why this priority**: Useful once there is data, but nothing depends on it.
**Independent Test**: On each of the three lists, open "Filter and sort", filter by a tag, favorites and the type's own field, change the sort, leave the app and come back.

**Acceptance Scenarios**:

- **SO-02.1** Given I am on any type's list, when I open Filter, then I can filter by tags, favorites and that type's own fields. [D12]
- **SO-02.2** Given I am on any type's list, when I open Sort, then I can sort by title, created date, updated date or the type's date field, ascending or descending. [D12, D13]
- **SO-02.3** Given filters are active, when the list is shown, then a row of chips shows each active filter, with "Clear all". [Design]
- **SO-02.4** Given I set a sort order on a list, when I come back to that list later, then the same sort order is applied. [D14]

Added scenarios:

- **SO-02.E1** Given a list has entries, then it shows a search field "Search in this list" and a "Filter and sort" button (as Goals does today). Given the list has no entries, neither shows. [Design, `004` GO-SF]
- **SO-02.E2** Given I open "Filter and sort", then I see "Sort by", "Favorites only", "Tags" (the tags used in this list) and the type's own group (Certificates: Status; Notes: Type; Goals: Area), then "Clear all" and "Show". [Design, D12]
- **SO-02.E3** Given filters match nothing, then I see "No matches" / "Nothing in this list matches those filters. Try fewer filters or a shorter word." and "Clear all". [Design]
- **SO-02.E4** Given I tap the x on a filter chip ("Remove filter"), then only that filter is removed. [Design]
- **SO-02.E5** Given I leave the list and come back from Home, then the sort is kept and search text and filters are reset. [D14, `004` D12]
- **SO-02.E6** Given Goals already has search, tag and favorites filters and three sorts, then they keep working as approved in `004` and now sit in the same shared sheet; the Goals tabs stay and are not repeated as a Status filter. [`004` U8, D12]

---

### User Story 4 - Tag entries (Priority: P2) · SO-03 (Should, Release 2)

As the owner, I want to add tags to any entry, so that I can group related things across types.

**Why this priority**: Tags exist already; suggestions and the tag results screen make them useful across types.
**Independent Test**: Tag a note "work", open a goal form and type "wo", pick the suggestion, save, tap the tag on the goal and see both.

**Acceptance Scenarios**:

- **SO-03.1** Given I am on any entry form, when I type in Tags, then existing tags are suggested; pressing Enter creates a new tag. [D15]
- **SO-03.2** Given an entry shows a tag, when I tap the tag, then I see all entries with that tag across all types. [D16]

Added scenarios:

- **SO-03.E1** Given I type in Tags, then suggestions are the tags already used by any type that contain what I typed (ignoring case), not yet on this entry, at most 5. Tapping a suggestion adds it. [D15]
- **SO-03.E2** Given I press Enter on text that matches an existing tag ignoring case, then the existing spelling is used and no duplicate is made; the existing limits (up to 8 unique tags per entry) still apply. [D15, `004` GO-01.E4]
- **SO-03.E3** Given I tap a tag, then a page titled with the tag ("#work") lists its entries grouped by type with counts, like Search results; tapping an entry opens it and going back returns here. [D16]
- **SO-03.E4** Given no entry has that tag any more, then I see "No matches" / "Try a different word." [D16]
- **SO-03.E5** Given a tag is shown in a list row, a detail screen or a search result, then tapping it opens the tag results page. [D16]

---

### User Story 5 - Mark favorites (Priority: P2) · SO-04 (Could, Release 3)

As the owner, I want to star important entries, so that I reach them fast.

**Why this priority**: Notes and Goals already have the star; Certificates and the Home section are missing.
**Independent Test**: Star a certificate, a note and a goal; see them in Favorites on Home; unstar one.

**Acceptance Scenarios**:

- **SO-04.1** Given I am on any entry's detail screen, when I tap the star, then the entry is marked favorite; it appears in the Favorites section on Home. [Design]

Added scenarios:

- **SO-04.E1** Given Home has favorites, then "Favorites" shows up to 4, most recently updated first, each as the entry's row with its type; given there are none, it shows "Tap the star on any entry to keep it here." [Design]
- **SO-04.E2** Given I tap the star again, then the favorite is removed and the entry leaves the section. [Design]
- **SO-04.E3** Given I star an entry, then its Updated at does not change. [`004` A7 precedent]
- **SO-04.E4** Given a favorite entry is deleted, then it leaves Favorites; when restored it returns (HB-02.E6). [D7]
- **SO-04.E5** Given a certificate, then its detail screen has the same star (new for Certificates), with the labels "Add to favorites" / "Remove from favorites". [Design, U4]

---

### User Story 6 - Back up and restore (Priority: P2) · HB-03 (Should, Release 3)

As the owner, I want to export a backup and restore it, so that I don't lose everything if I change or lose my phone.

**Why this priority**: The only protection against losing the phone; there is no account or cloud.
**Independent Test**: Export with a password, change some data, restore with Replace and with Merge, try a wrong password and a damaged file, and stop a restore partway.

**Acceptance Scenarios**:

- **HB-03.1** Given I am in Settings > Backup, when I tap Export and set a backup password, then one encrypted file with all entries and attachments is created; I can save or share it through the OS share sheet. [D17, D18]
- **HB-03.2** Given I have a backup file, when I tap Restore, pick it and enter its password, then I choose Replace all data or Merge; I see a summary of what was restored. [D19, D20]
- **HB-03.3** Given the password is wrong or the file is damaged, when I restore, then I see a clear error; my current data is unchanged. [D21]
- **HB-03.4** Given a restore is running, when it fails partway, then no partial data is written. [D22]

Added scenarios (all **own decisions**, `U3`: the design has no Backup screen):

- **HB-03.E1** Given Settings, then the "// your data" section has a "Backup" row below "Recently Deleted" ("Export or restore everything in one file.") that opens the Backup page with two actions, Export and Restore. [D17]
- **HB-03.E2** Given I tap Export, then I enter a password and its confirmation; Create is enabled only when the password has at least 8 characters and both match, otherwise the fields show "Use at least 8 characters." / "The passwords do not match." and nothing is created. A line says "There is no way to recover this password." [D18]
- **HB-03.E3** Given the file is created, then the OS share sheet opens with it (save to Files, send to another app); closing the sheet without choosing leaves the file in app storage only until the next export or app restart, then it is deleted. [D17]
- **HB-03.E4** Given I have no entries, then Export still works and the file holds nothing; the summary after restoring it says 0 of each. [D17]
- **HB-03.E5** Given I pick a file that is not a backup of this app, then I see "This is not a My Hub backup." and nothing changes. [D21]
- **HB-03.E6** Given I pick a backup made by a newer version of the app, then I see "This backup was made by a newer version of the app. Update the app to restore it." and nothing changes. [D21]
- **HB-03.E7** Given the password step, then a wrong password shows "That password does not open this backup, or the file is damaged." with Try again and Cancel; there is no attempt limit. [D21]
- **HB-03.E8** Given I choose Replace all data, then I am asked first "Replace all data?" / "Everything on this device is erased and replaced by the backup. This cannot be undone." with "Replace" and Cancel; the Recently Deleted entries on the device are erased too. [D19]
- **HB-03.E9** Given I choose Merge, then everything on the device stays, and the backup's entries are added; an entry that is already on the device (same type, title and creation time) is not added again. [D20, Q-2]
- **HB-03.E10** Given a restore finished, then the summary lists, per type, how many entries were restored (and with Merge how many were skipped as already present) and the number of attachments, with Done. [D19, D20]
- **HB-03.E11** Given the restore is running, then a progress state shows and Back, Cancel and the system back are ignored until it finishes or fails; a failure shows "Restore failed. Your data is unchanged." with Try again and Close. [D22]
- **HB-03.E12** Given the device runs out of storage during export or restore, then the failure is shown as above ("This device is out of storage. Free some space, then try again.") and nothing partial remains. [D22, `002` precedent]
- **HB-03.E13** Given the app locks while Backup is open, then I return to the same page after unlocking; an export or restore running at that time finishes or fails on its own. [`001` AL-04 precedent]
- **HB-03.E14** Given the backup, then it holds certificates (with their files), notes, goals (with milestones), tags and favorites, with Created at and Updated at. It does not hold the PIN, lock settings, theme, language or entries in Recently Deleted. [D17]

### Edge Cases

- **Offline**: not applicable; everything is local. Every scenario passes with the device offline.
- **Empty**: no entries (Search, lists, Favorites, Recently Deleted, Backup), no favorites, no tags, no matches (all covered above).
- **Error with retry**: read failure for Search, lists and Recently Deleted; failed restore, failed purge, failed export (above).
- **Permission denied**: not applicable; no new platform permission. Picking a file and sharing use the system pickers.
- **Guest vs signed-in**: not applicable (no accounts).
- **Reset racing**: Reset app while an Undo is pending erases everything (as `004`); a restore running while Reset is chosen is not possible because Back and Reset are blocked (HB-03.E11).
- **App lock**: relock keeps screen state in Search and Backup (SO-01.E8, HB-03.E13).
- **UI matrix**: every new screen, sheet and dialog is checked in light and dark × English and Arabic (right to left), at 320 px width and with large text.
- **Time**: days left use the device's local calendar date; a device clock that moves back does not extend the 30 days. [D9]
- **Large data**: a few thousand entries must not freeze Search or the lists. [SC-005]

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001** Search over Certificates, Notes and Goals from Home, minimum 2 characters, as-you-type, grouped by type with counts (SO-01.1, D1, D3).
- **FR-002** Matching words are highlighted in the result title or preview (SO-01.2, D4).
- **FR-003** Arabic matching ignores tashkeel and unifies ا أ إ آ; Latin matching ignores case (SO-01.3, D2).
- **FR-004** "No matches" state with "Try a different word." (SO-01.4, Q-1).
- **FR-005** Every list (Certificates, Notes, Goals) has a "Filter and sort" sheet with favorites, tags and its own field; chips with "Clear all" for active filters (SO-02.1, SO-02.3, D12).
- **FR-006** Every list sorts by title, created date, updated date or its own date field, ascending or descending, and keeps the chosen sort across visits (SO-02.2, SO-02.4, D13, D14).
- **FR-007** Tag fields suggest existing tags; Enter creates a tag; case-insensitive reuse (SO-03.1, D15).
- **FR-008** Tapping a tag shows all entries with it across types (SO-03.2, D16).
- **FR-009** Certificates get a favorite star; Home shows a Favorites section with entries of all types (SO-04.1, SO-04.E1, SO-04.E5).
- **FR-010** Delete moves an entry to Recently Deleted for 30 days; Settings > Recently Deleted lists them with type and days left, restores them with all data and files, or erases them with their files after a confirmation (HB-02.1–3).
- **FR-011** Entries deleted 30 days or more are erased permanently, with their files, the next time the app opens (HB-02.4, D9).
- **FR-012** Delete dialogs and the Undo snackbar of the three types use the Recently Deleted wording (HB-02.E1, D10).
- **FR-013** Export creates one password-encrypted file with all entries and attachments and offers it to the OS share sheet (HB-03.1, D17, D18).
- **FR-014** Restore needs the file and its password, offers Replace all data or Merge, and shows a summary (HB-03.2, D19, D20).
- **FR-015** A wrong password, damaged file, foreign file or newer-version file shows a clear error and changes nothing (HB-03.3, D21).
- **FR-016** A restore that fails partway leaves no partial data and no partial files (HB-03.4, D22).
- **FR-017** Every new user-facing string exists in English and Arabic; every new screen works in light and dark and in right to left (project rules).
- **FR-018** No new package, no new platform permission, no network use (`U5`).

### Key Entities *(include if feature involves data)*

- **Entry**: a certificate, note or goal (existing), with tags, a favorite flag (new for certificates) and a deleted time (existing).
- **Tag**: a label on entries of any type; two tags are the same when they match ignoring case.
- **Search result**: an entry with the part of its title or preview that matched.
- **List preferences**: the sort field and direction chosen for each list.
- **Deleted entry**: an entry with a deleted time, shown with its days left (30 minus whole days since deletion).
- **Backup file**: one encrypted file with a format version, all entries, tags, favorites, milestones and attachment files.

### Out of Scope

- Skills and Knowledge types and their level and priority filters (not built; `U2`).
- Automatic or scheduled backups, cloud storage, sync, backup of PIN, lock settings, theme or language, backup of Recently Deleted entries, selecting only some entries to back up.
- Select-several and bulk actions in Recently Deleted; "Empty trash" (not in the stories or the design).
- Home sections "Certificates expiring soon" and "Recently updated"; the Add tab (in the design but not in these stories).
- A status filter for Goals inside the sheet (the tabs cover it; `004`).
- Fuzzy matching, spelling fixes, accent folding for Latin letters, searching inside attached files.
- Password recovery for backups (impossible by design).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: With 3 types holding matching entries, the owner finds a given entry from Home in under 15 seconds.
- **SC-002**: For every tested Arabic pair differing only in tashkeel or alef form, both spellings return the same results.
- **SC-003**: 100% of tested favorites, tags and sort choices survive closing and reopening the app (sort) or saving the entry (tags, favorite).
- **SC-004**: 100% of deleted entries listed in Recently Deleted can be restored with identical fields, tags, favorite and files; 100% of permanently deleted entries leave no row and no file.
- **SC-005**: With 2,000 entries, Search shows results within 1 second of typing and lists stay scrollable without freezing.
- **SC-006**: A backup exported and restored with Replace all data gives data identical to the source (all fields, tags, favorites, milestones, files); with Merge on an empty device, the same.
- **SC-007**: No wrong password, damaged file, killed restore or full storage ever changes or partly changes existing data (tested at each restore step).
- **SC-008**: All new screens, sheets and dialogs render without clipping, overflow or unthemed surfaces in light and dark × English and Arabic, on a small screen and with large text.
- **SC-009**: Every scenario passes with the device offline.

## Own Decisions *(for approval at the Phase 02 checkpoint)*

| ID | Decision | Why / alternatives |
|---|---|---|
| D1 | **What Search reads**: title, tags and the preview text of Certificates (issuer), Notes (body) and Goals (area, why it matters). Search is live from 2 characters (spaces trimmed); deleted entries never match. | SO-01 does not list fields; the design matches title, tags, issuer, area. Notes body is added because the placeholder says "Search titles, tags and notes". |
| D2 | **Matching rule**: the text is split into words; an entry matches when every word occurs somewhere in the searched text. Case is ignored. For Arabic, the diacritics U+064B–U+0652 and U+0670 are removed and ا أ إ آ are treated as ا, on both the query and the text. Tatweel, hamza on و/ي and ة/ه are not unified. | Exactly what SO-01.3 names; nothing more. |
| D3 | **Group order and size**: Certificates, Notes, Goals (Home order), header "Name · count", all matches listed (no cap). | AC asks for groups with counts; the design's flat list with "N results" is replaced (Conflicts). |
| D4 | **Highlight**: matched words are shown bold with a highlighted background from the theme in the row's title or preview line; the preview is one line from the matched field with the first match visible. | AC asks for highlighting; the design has none. |
| D5 | **Open from results**: a tap pushes the entry's detail, so Back returns to Search. | Same as Home rows in `004`. |
| D6 | **Recently Deleted rows**: title, type label, "N days left" (days left = 30 − whole days since deleted, never below 1 while listed), Restore and "Delete permanently" on each row, newest deleted first. | The AC says "select an entry"; the design uses per-row buttons. |
| D7 | **Restore** clears the deleted time only; fields, tags, favorite, Created at and Updated at stay; files stay where they were until a permanent delete. | HB-02.2 "all its data and files". |
| D8 | **Delete permanently** erases the entry, its tags, milestones and attachment files in one step; if file removal fails the entry stays listed and the banner of HB-02.E7 shows. | HB-02.3 "cannot be recovered". |
| D9 | **30-day purge** runs once at each app start, before the first list is shown, for entries deleted 30 days or more ago (by the stored deletion time). | HB-02.4 "when the app next opens". |
| D10 | **Delete wording** of Certificates, Notes and Goals changes to the design's ("Move to Recently Deleted?" etc.). | `004` D19 kept the 30-day promise out until this screen existed; it now does. |
| D11 | **Failure banner** on Recently Deleted: "Could not do that. Try again." | `002`–`004` precedent for failed actions. |
| D12 | **Filter fields per type**: Certificates: Status (Valid, Expiring soon, Expired as today); Notes: Type (Idea, Work, Personal); Goals: Area. All: Favorites only and Tags. Level and priority belong to types not built. | SO-02.1 lists "status, area, level, priority" generally; design `filterGroup`. |
| D13 | **Sort fields**: Title, Created, Updated for all; plus Expiry date (Certificates) and Target date (Goals). Notes have no own date field, so three. Each has Ascending and Descending. The default order of each list stays as today until a sort is chosen. | SO-02.2. |
| D14 | **Persistence**: the chosen sort (field and direction) of each list is kept on the device across app restarts; search text and filters are not kept and reset when the list is opened from Home. | SO-02.4 names the sort only; `004` D12 precedent. |
| D15 | **Tag suggestions**: up to 5, from tags used by any type, containing the typed text, not yet on the entry, ignoring case; Enter or a tap adds; the existing spelling wins. | SO-03.1. |
| D16 | **Tag results page**: heading "#tag", entries grouped by type with counts (as Search), reached by tapping a tag anywhere it is shown. | SO-03.2 "all entries with that tag across all types". |
| D17 | **Backup page and file**: Settings row "Backup" with Export and Restore; one file named `my_hub_backup_YYYY-MM-DD.mhbackup`; it holds the entries listed in HB-03.E14 and not the PIN, theme or deleted entries; Export opens the OS share sheet. | HB-03 has no design (`U3`). |
| D18 | **Backup password**: at least 8 characters, typed twice, never stored on the device, no recovery. | HB-03.1 asks for a password and nothing about rules. |
| D19 | **Replace all data** erases every entry and file on the device (also Recently Deleted) after a confirmation, then writes the backup; the summary shows counts per type and attachments. | HB-03.2. |
| D20 | **Merge** keeps everything on the device and adds the backup's entries as new entries; an entry with the same type, title and creation time is skipped. The summary shows restored and skipped counts. | HB-03.2 does not define Merge (Q-2). |
| D21 | **Restore errors**: one message for wrong password or damaged file (they cannot be told apart); separate messages for a foreign file and a newer-version file. No attempt limit. | HB-03.3 "clear error". |
| D22 | **All or nothing**: a restore is prepared fully before anything on the device changes, then applied as one step; any failure undoes it. Entries and files are never half written. | HB-03.4. |
| D23 | **Settings layout**: "Recently Deleted" and "Backup" sit in the "// your data" section of Settings. | Design shows the first; Backup is placed beside it. |
| D24 | **Forgot-PIN text** ends "...unless you restore a backup afterwards." (design) once Backup exists. | Conflict 8. |

## New or Changed Copy *(both languages, for approval)*

English strings are marked [Design] (taken from `AppV1.dc.html`, Arabic included) or [New] (own; Arabic to be written in Phase 03 and approved with the plan). [Q-1]: the Search "no matches" pair differs between story and design.

| Key area | English | Arabic | Source |
|---|---|---|---|
| Search title, field, entry | Search · Search titles, tags and notes · Search everything | البحث · ابحث في العناوين والوسوم والملاحظات · ابحث في كل شيء | [Design] |
| Search hint | Search across everything / Find a certificate, note or goal by its title, tag or text. | ابحث في كل الأقسام / (to write, without skills and topics) | [Design], text changed for 3 types |
| No matches (search) | No matches / Try a different word. | (to write) | [Q-1] story wording |
| Group header | Certificates · 3 | الشهادات · 3 | [New] |
| Favorites | Favorites · Tap the star on any entry to keep it here. | المفضلة · اضغط على النجمة في أي عنصر ليظهر هنا. | [Design] |
| List search, filter | Search in this list · Filter and sort · Sort by · Favorites only · Tags · Clear all · Show · Remove filter · Title A to Z · Recently updated | ابحث في هذه القائمة · تصفية وترتيب · ترتيب حسب · المفضلة فقط · الوسوم · مسح الكل · عرض · إزالة عامل التصفية · العنوان من أ إلى ي · الأحدث تحديثًا | [Design] |
| Sort extras | Created · Expiry date · Target date · Ascending · Descending | (to write) | [New] |
| No matches (filter) | No matches / Nothing in this list matches those filters. Try fewer filters or a shorter word. | لا نتائج مطابقة / لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل أو كلمة أقصر. | [Design] |
| Delete, Undo | Move to Recently Deleted? · You can restore it from Settings, Recently Deleted, for 30 days. After that it is deleted for good. · Move to Recently Deleted · Moved to Recently Deleted · Undo | نقل إلى المحذوفات الأخيرة؟ · يمكنك استعادته من الإعدادات، ثم المحذوفات الأخيرة، خلال 30 يومًا. بعد ذلك يُحذف نهائيًا. · نقل إلى المحذوفات · نُقل إلى المحذوفات الأخيرة · تراجع | [Design] |
| Recently Deleted | Recently Deleted · Restore items for 30 days. · Items stay here for 30 days, then are deleted for good. · Nothing deleted · Items you delete wait here for 30 days before they are gone for good. · Restore · Delete permanently · N days left · 1 day left | المحذوفات الأخيرة · استعد العناصر خلال 30 يومًا. · تبقى العناصر هنا 30 يومًا ثم تُحذف نهائيًا. · لا شيء محذوف · العناصر التي تحذفها تنتظر هنا 30 يومًا قبل أن تُحذف نهائيًا. · استعادة · حذف نهائي · متبقٍ · يوم واحد متبقٍ | [Design] |
| Purge dialog and toasts | Delete this for good? · This item will be erased from this device. It cannot be restored. · restored / The item is back in your list. · deleted_for_good / The item was erased from this device. | حذف هذا نهائيًا؟ · سيُمحى هذا العنصر من هذا الجهاز ولا يمكن استعادته. · تمت الاستعادة / عاد العنصر إلى قائمتك. · حُذف نهائيًا / مُحي العنصر من هذا الجهاز. | [Design] |
| Backup (all) | Backup, Export, Restore, passwords, errors, Replace dialog, summary, progress (HB-03.E1–E12) | (to write) | [New], `U3` |

Arabic digits: Western digits are kept in Arabic (precedent), so the design's "٣٠" is written "30".

## Conflicts Found and How They Are Resolved

| # | Conflict | Resolution |
|---|---|---|
| 1 | SO-01.4 quotes "No matches" / "Try a different word."; the design's Search shows "No results" / "Nothing matches that. Try a shorter word or check the spelling." | Story wording for Search (`Q-1`); the design's wording stays for the filtered-list state, which the story does not quote. |
| 2 | SO-01.1 asks for groups with counts; the design's Search is a flat list with "N results". | Groups with counts (acceptance criteria rule behaviour). |
| 3 | SO-01.1 says "all five types"; three exist. | `U2`: three now. |
| 4 | `004` spec D19 kept the 30-day delete wording out; the design already shows it. | D10: the wording is changed for all three types now that Recently Deleted exists. |
| 5 | The design's Home also shows "Certificates expiring soon", "Recently updated" and an Add tab; the stories do not ask for them. | Not built (Out of Scope). |
| 6 | The design's Search result rows carry no highlight; SO-01.2 asks for one. | D4 adds it. |
| 7 | HB-03 has no screen in the design. | `U3`: built from sibling components; every Backup scenario is an own decision. |
| 8 | The design's "Forgot your PIN?" text ends "This erases everything on this device, unless you restore a backup afterwards."; the app's `forgotBody` ends "This erases everything on this device." | Once Backup exists the design sentence is true, so `forgotBody` takes the design wording (both languages) in the plan (`D24`: own decision, small copy change in the app-lock feature). |

## Assumptions

- The three existing types keep their approved behaviour (`002`, `003`, `004`) except where this spec says it changes (delete wording, favorite on Certificates, shared sheet, tag results).
- Stored deletion time (`deleted_at`) of existing soft-deleted entries is a real timestamp, so days left can be computed (checked in Phase 03).
- Deleted entries keep their attachment files until a permanent delete or the 30-day purge (checked in Phase 03).
- The OS share sheet offers "Save to Files" on iOS and a save target on Android, so no storage permission is needed.

## Open Questions

Defaults below apply unless you say otherwise at the checkpoint.

- **Q-1** Search "No matches" wording: use the story's ("No matches" / "Try a different word.", default) or the design's ("No results" / "Nothing matches that. Try a shorter word or check the spelling.")?
- **Q-2** Merge duplicates: skip an entry whose type, title and creation time already exist (default), or always add every backup entry as a new one (may create duplicates)?
- **Q-3** Should the backup include entries that are in Recently Deleted? Default: no (only current entries).
