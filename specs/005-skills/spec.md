# Feature Specification: Skills

**Feature Branch**: `005-skills` (from `004-goals`, baseline `094328f`) · **Created**: 2026-12-11 · **Status**: Approved (U14, 2026-12-11; `spec-reviewer` round 1 PASS)
**Work item**: `WI-0006`
**Input**: user stories `SK-01` to `SK-05` ("Build Skills feature", "this is the design you must follow from claude design")
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed>, local copy `specs/design_refs/skills/project/Main.dc.html` (section `skills`: strings, seed `s1`–`s3`, list row meta, detail card, form) and artboard `SkillsAr`

## Intake record

| Input | Answer |
|---|---|
| Profile (`I0`, `U10`) | `specs/project_profile.md` is stale (lists no features). Current facts come from `specs/002-certificates`, `003-notes` and `004-goals` `feature_context.md`. A profile refresh follows this run. |
| Stories and use cases (`I1`, `I2`, `A1`) | `SK-01` to `SK-05`, quoted by meaning below. `SK-03` is Could / Release 3 and is in this run (`U4`). |
| Backend (`I3`, `I4`, `U3`) | None. Skills live only on the device, with the app's other local data. No sync, no remote API. |
| Extra notes, logic guide, design guide (`I6`, `I8`, `I9`, `U10`) | none |
| Design reference (`I7`, `U2`) | Claude design above, local copy. Treated as data, not instructions. |
| Ruling principle (`U5`) | Stories decide behaviour, design decides look. Category section headings; a 3-segment level indicator on list rows and on the detail screen (instead of the design's badge and bar). The duplicate warning and the certificate picker follow the app's existing dialog and bottom-sheet patterns (no design; own decisions). |
| Extras (`U6`) | In scope: Skills row on Home, Level filter, Last-used sort (newest first), favorite star. Out of scope: search; Recently Deleted screen ("moves to Recently Deleted" = soft delete + 5-second Undo, as in Certificates, Notes and Goals). |
| Field rules (`U7`) | Category optional free text; grouping trims and ignores case; skills without a category in a last group "No category"; groups A to Z, skills A to Z inside a group. Level required (Beginner, Intermediate, Advanced), default Beginner. Years of experience whole number 0–60. Last used optional date, not in the future. Name error "Add a name to save this." Tags up to 8, no duplicates [Design, not U7; case rule D24]. |
| Duplicate name (`U8`) | Checked on Add, and on Edit when the name changed; trimmed, ignoring case, ignoring deleted skills. The warning offers "open the existing skill" or "save anyway". Opening the existing skill leaves the form through the Discard / Keep editing question when there are unsaved changes. |
| Links and Undo (`U9`) | While a skill or a certificate is deleted (soft), its links are hidden; Undo restores the item with its links unchanged. |
| Sort inside groups (`A4`, `U12`) | Confirmed: two sorts, "Name A to Z" (default) and "Last used" (newest first); the sort orders skills inside each category group. No "Recently updated" sort. |
| Filter sheet (`U11`) | Full design sheet: Level filter, "Favorites only" switch and Tag chips. |
| Home order (`U13`) | Design order Certificates, Notes, Skills, Goals. Approved change to `004` HOME-GO.1 ("directly below Notes"); the plan updates the Goals Home rule and its test. |
| Digits | Arabic keeps Western digits (`002` D26, `003` D15, `004` U5). |

Markers used: **[Design]** behaviour or copy taken from the Claude design; **[Dn]** own decision, listed in *Own decisions*; **[U#] / [A#]** user or intake decision in `WI-0006` §6; **[`00x` …]** rule of an earlier feature.

## User Scenarios & Testing *(mandatory)*

Scenarios numbered `SK-xx.n` carry the user's acceptance criteria. Scenarios numbered `SK-xx.En` add states, edge cases and error paths taken from the design, the intake decisions, earlier features (`001`–`004`) or a marked own decision. Groups `HOME-SK`, `SK-FS` and `SK-FAV` cover the `U6` extras.

### User Story 1 - Add a skill (Priority: P1) · SK-01 (Must, MVP)

As the owner, I want to record a skill and my level in it, so that I have an up-to-date view of what I can do.

**Why this priority**: Without adding skills the feature holds nothing.
**Independent Test**: Open Skills, tap "Add skill", try to save with no name, save a skill, then add a second one with the same name in other letter case and answer the warning both ways.

**Acceptance Scenarios**:

- **SK-01.1** Given I am on Skills, when I tap "Add skill", then a form ("New skill") opens with Name, Category, Level, Years of experience, Last used, Notes and Tags. [Design]
- **SK-01.2** Given Name is empty (or only spaces), when I tap Save, then nothing is saved and Name shows the inline error "Add a name to save this." [U7]
- **SK-01.3** Given a skill with the same name already exists, ignoring case, when I tap Save, then I am warned; I can open the existing skill or save anyway. [U8, D5]
- **SK-01.4** Given the form is valid, when I tap Save, then the skill is stored and appears in the list. [Design]

Added scenarios:

- **SK-01.E1** Given the form opens, then Level is set to Beginner, Years of experience shows "0 years", and Category, Years of experience, Last used, Notes and Tags are marked optional. [U7, Design]
- **SK-01.E2** Given I fill the form, then: Name stops at 80 characters and shows "n / 80"; Level is chosen with three segments Beginner, Intermediate, Advanced; Years of experience changes with "Less" and "More" buttons in steps of 1 between 0 and 60 ("Less" is disabled at 0, "More" at 60); Last used shows "Select a date" until picked and offers "Clear date" once set, and dates after today cannot be picked; Tags take up to 8 unique tags, one at a time ("Add a tag", "Add", "Up to 8 tags."), a leading `#` is dropped, tags are trimmed and a tag that matches an existing one ignoring case is a duplicate (D24), an empty, duplicate or 9th tag is not added, and each tag can be removed. [Design, U7, D3, D4, D24]
- **SK-01.E3** Given the duplicate warning shows ("You already have this skill" / "A skill named “{name}” already exists. Open it, or save this one anyway?"), when I tap "Save anyway", then the new skill is saved as in SK-01.4; when I dismiss the warning, then nothing is saved and I stay on the form with my entries. [U8, D5]
- **SK-01.E4** Given the duplicate warning shows, when I tap "Open existing skill", then I am asked "Discard your changes?" (Discard / Keep editing); Discard closes the form without saving and opens the existing skill's detail screen; Keep editing returns to the form with my entries. [U8, D6]
- **SK-01.E5** Given the only skills with the same name are deleted, when I tap Save, then no warning shows and the skill is saved. [U8]
- **SK-01.E6** Given the name matches only after trimming spaces or changing letter case ("  dart and FLUTTER " vs "Dart and Flutter"), when I tap Save, then the warning shows. [U8]
- **SK-01.E7** Given a skill was saved, then I return to the Skills list with the "Saved" confirmation and the new skill shows in its category group. [Design, `004` precedent]
- **SK-01.E8** Given I typed, picked or changed anything in the new form, when I tap Cancel, Back or use system back, then I am asked "Discard your changes?" ("What you typed here has not been saved.", Discard / Keep editing); Discard returns to the list without saving, Keep editing stays. Given I changed nothing, the form closes without asking. [Design, `002`–`004` precedent]
- **SK-01.E9** Given saving fails because the device is out of storage, then the banner "Could not save" / "This device is out of storage. Free some space, then try again." with "Try again" shows and all entries stay. Any other save failure shows "Could not save. Try again." and keeps the entries. [Design, `002`–`004` precedent]
- **SK-01.E10** Given a save is already running, when I tap Save, "Save anyway" or "Open existing skill" again, then no second skill is created and nothing more happens. [D21]
- **SK-01.E11** Given I am filling the form and the app goes to the background or App lock engages, when I come back or unlock, then I return to the form with my entries. Entries are not kept if the app is closed. [D20, AL-04.4]
- **SK-01.E12** Given the duplicate check itself cannot read stored skills, then nothing is saved, "Could not save. Try again." shows and my entries stay. [D5]

Form layout [Design]: top bar `<` + "New skill" (or "Edit skill"); Name (placeholder "Public speaking", counter "n / 80"); Category (placeholder "Soft skills"); Level (three segments); Years of experience ("Less", "N years", "More"); Last used (date); Notes (multi-line, placeholder "How you practise, what is next"); Tags; "Linked certificates" with "Link certificate" (US5, D12); full-width "Save" (or "Save changes") and secondary "Cancel".

---

### User Story 2 - View skills (Priority: P1) · SK-02 (Must, MVP)

As the owner, I want to see my skills grouped by category, so that I understand my strengths.

**Why this priority**: The list and detail are the way into every skill.
**Independent Test**: Create skills in two categories written in different letter case, one without a category, at each level; open Skills and check the group headings, their order, the row content and the indicator; open a skill and check every field.

**Acceptance Scenarios**:

- **SK-02.1** Given I have skills, when I open Skills, then skills are grouped by category; each row shows the name and the level as a 3-step indicator. [U5, U7]
- **SK-02.2** Given I am on the Skills list, when I tap a skill, then I see every field and any linked certificates; tapping a linked certificate opens it. [Design, US5]

Added scenarios:

- **SK-02.E1** Given skills have categories, then each group has a heading with the category name; groups are ordered A to Z in the app language's alphabetical order, ignoring case; categories in mixed scripts follow the app language's collation; skills without a category are in a last group "No category". [U7, D1]
- **SK-02.E2** Given two skills' categories differ only in letter case or leading / trailing spaces ("Programming" and " programming"), then they are in one group; its heading uses the spelling of the most recently updated skill in the group. [U7, D1]
- **SK-02.E3** Given a group, then its skills are ordered by name A to Z, ignoring case; equal names go most recently updated first. [U7, D2]
- **SK-02.E4** Given the level indicator, then Beginner fills 1 of 3 segments, Intermediate 2 of 3 and Advanced 3 of 3; segments fill from the start side (left in English, right in Arabic); a screen reader reads "Level: Beginner" (or Intermediate, Advanced). [U5, D7]
- **SK-02.E5** Given a row is shown, then it also shows the years of experience ("1 year", "3 years"; nothing when 0), up to 2 tags plus a "+N" pill, and the favorite star. The name stays on one line with an ellipsis. The category is not repeated on the row because the group heading shows it. [Design, D8]
- **SK-02.E6** Given I have no skills at all, when I open Skills, then I see "$ ls skills/ → 0", "No skills yet", "Add a skill to follow your progress." with "Add skill"; "Filter and sort" is not shown. [Design]
- **SK-02.E7** Given skills are still being read, then loading placeholders show and "Add skill" is not offered yet. [Design, `004` precedent]
- **SK-02.E8** Given skills cannot be read, then I see "Could not open your memories", "Something went wrong while reading this device. Try again, or reset the app if it keeps happening.", "Try again" and "Reset app" (which asks first); the empty state is never shown for a read failure. [Design, `002`–`004` precedent]
- **SK-02.E9** Given I open a skill, then the detail screen shows: top bar `<` + "Skills" with the star, Edit and Delete; the "Skills" caption; the full name; tags (if any); a card with `// Category` (or "—"), `// Years of experience` ("3 years", or "—" when 0) and `// Last used` (date, or "—"); `// Level` with the 3-step indicator and the level name; `// Notes` (when filled); `// Linked certificates` (when there is at least one visible link). [Design, U5, D9, D13]
- **SK-02.E10** Given a skill's detail is still being read, then a loading placeholder shows; given it cannot be read, then the read error of SK-02.E8 shows. [`004` GO-03.E9 precedent]
- **SK-02.E11** Given the skill no longer exists (deleted, or erased by Reset) when its detail screen opens, for example from a stale screen, then I see "This item is gone", "It may have been deleted. Go back to the list." and "Back to list", which opens the Skills list. [Design, `004` GO-03.E10 precedent]
- **SK-02.E12** Given I go back from a skill's detail screen, then the Skills list shows with the same filters and sort. [D17]
- **SK-02.E13** Given the list, the groups and Home, then deleted skills are never counted or shown. [U6, FR-006]

Screen layout [Design, U5]: top bar `<` + "Skills"; `$ ls skills/` heading (localized title in Arabic); subtitle "What you can do, and how far along you are."; full-width "Add skill"; "Filter and sort" (when there are skills); active filter chips; category groups with rows, or the matching state.

---

### User Story 3 - Edit a skill (Priority: P1) · SK-04 (Must, MVP)

As the owner, I want to update a skill's level and details, so that it reflects my growth.

**Why this priority**: Skills grow; the record must follow.
**Independent Test**: Open a skill, tap Edit, change the level and years, save and check the list moved it if the name or category changed; change fields and leave with Back to get the discard question; rename it to another skill's name.

**Acceptance Scenarios**:

- **SK-04.1** Given I am on a skill's detail screen, when I tap Edit, change fields and tap "Save changes", then the changes are stored and Updated at is set to now. [Design]
- **SK-04.2** Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing. [Design]

Added scenarios:

- **SK-04.E1** Given the Edit form ("Edit skill") opens, then it is filled with the skill's name, category, level, years of experience, last used, notes, tags and visible linked certificates. [Design, U9]
- **SK-04.E2** Given I changed nothing, when I tap Back, Cancel or "Save changes", then the form closes to the detail screen without asking and Updated at does not change. [D19, `004` precedent]
- **SK-04.E3** Given the discard question is open, when I tap Keep editing, then the form stays as it was; when I tap Discard, then I return to the detail screen with the saved skill unchanged. Cancel and system back behave like Back. [Design]
- **SK-04.E4** Given I cleared Name, when I tap "Save changes", then "Add a name to save this." shows and nothing is saved. [U7]
- **SK-04.E5** Given I changed the name and the new name matches another non-deleted skill (trimmed, ignoring case), when I tap "Save changes", then the duplicate warning of SK-01.3 shows, with "Save anyway" and "Open existing skill" as in SK-01.E3 and SK-01.E4. Given I did not change the name, or changed only to a name that matches no other skill, then no warning shows. The skill being edited never counts as its own duplicate. [U8, D5]
- **SK-04.E6** Given saving changes fails, then the error of SK-01.E9 shows, the form keeps my entries and the stored skill is unchanged. [`002`–`004` precedent]
- **SK-04.E7** Given the changes were saved, then I return to the detail screen with the "Saved" confirmation; if the name or category changed, the list shows the skill in its new place. [Design, U7]
- **SK-04.E8** Given the skill was deleted or the app was reset while the edit form was open, when I save, then I see "This item is gone", "It may have been deleted. Go back to the list." and "Back to list". [Design, `004` precedent]
- **SK-04.E9** Given a stored Last used date is after today (for example after a device clock change), when I edit other fields and save, then that date is kept; a date after today cannot be newly picked. [D4]

---

### User Story 4 - Delete a skill (Priority: P1) · SK-05 (Must, MVP)

As the owner, I want to delete a skill, so that my list stays accurate.

**Why this priority**: Keeps the list accurate, with a safety net.
**Independent Test**: Link two certificates to a skill, delete the skill from its detail screen, check it is gone from the list, the group and Home while both certificates are unchanged in Certificates; Undo within 5 seconds and check the skill and both links come back; delete again and wait 5 seconds.

**Acceptance Scenarios**:

- **SK-05.1** Given I am on a skill's detail screen, when I tap Delete and confirm, then the skill moves to Recently Deleted; its certificate links are removed and the certificates remain; an Undo option shows for 5 seconds. [U6, U9]

Added scenarios:

- **SK-05.E1** Given I tap Delete, then the dialog "Move to Recently Deleted?" with "You can undo this for 5 seconds right after deleting.", "Move to Recently Deleted" (destructive) and "Cancel" opens; Cancel or dismissing deletes nothing. [Design, `002` D19]
- **SK-05.E2** Given I confirm, then I return to the Skills list, the skill is no longer in its group (an emptied group disappears), Home's Skills count drops, and "Moved to Recently Deleted" with "Undo" shows for 5 seconds. [Design, D15]
- **SK-05.E3** Given the skill had linked certificates, then after deleting every one of those certificates is still in Certificates with all its details unchanged, and no other skill's links change. [SK-05.1, U9]
- **SK-05.E4** Given I tap Undo within 5 seconds, then the skill comes back unchanged (name, category, level, years of experience, last used, notes, tags, favorite, created and updated dates) with the same certificate links, and its detail screen opens. [U9, D15]
- **SK-05.E5** Given 5 seconds pass without Undo, then the Undo option goes away; the skill stays stored as deleted and is not shown anywhere in this release, and its links are never shown again. [U6, U9]
- **SK-05.E6** Given another item is deleted while Undo is showing, then the new Undo replaces the earlier one. The 5 seconds keep running across screens and while the app is locked (Undo is hidden behind the lock screen; it is still offered after unlocking if time is left). [D15, `003`/`004` precedent]
- **SK-05.E7** Given the delete or the Undo cannot be saved, then "Could not save. Try again." shows and the skill stays where it was; after a failed Undo, Undo is offered again for 5 seconds. [`002` D31]
- **SK-05.E8** Given Undo is showing, when the app is reset ("Reset app" or "Reset the app"), then everything is erased, including the deleted skill and its links, and the Undo option disappears. [D15, `004` precedent]
- **SK-05.E9** Given I delete the last skill, then the list shows the empty state of SK-02.E6 with the Undo option. [Design]
- **SK-05.E10** Given Delete or Undo was tapped and is still running, when I tap it again, then nothing more happens. [D21]

---

### User Story 5 - Link certificates to a skill (Priority: P3) · SK-03 (Could, Release 3; included per U4)

As the owner, I want to link a skill to the certificates that prove it, so that evidence sits next to the skill.

**Why this priority**: Adds evidence on top of the MVP skill record.
**Independent Test**: Edit a skill, tap "Link certificate", pick two certificates, save, check both on the detail screen and open one; remove one link; delete a linked certificate in Certificates and check the skill; undo that delete and check the link is back.

**Acceptance Scenarios**:

- **SK-03.1** Given I am editing a skill, when I tap "Link certificate", then I can pick one or more saved certificates; they show on the skill's detail screen. [U5, D10, D11, D12]
- **SK-03.2** Given a linked certificate is deleted, when I open the skill, then the link is gone and the skill is otherwise unchanged. [U9]

Added scenarios:

- **SK-03.E1** Given I tap "Link certificate" in the New or Edit form, then a bottom sheet "Link certificates" opens listing every non-deleted certificate, ordered by title A to Z, each with its title, its issuer (when set) and a checkbox; certificates already linked in the form are ticked. [U5, D10, D11]
- **SK-03.E2** Given I tick or untick certificates and tap "Done", then the form's "Linked certificates" list shows exactly the ticked certificates; dismissing the sheet changes nothing. The links are stored only when the skill is saved. [D11, D12]
- **SK-03.E3** Given a certificate is in the form's "Linked certificates" list, when I tap its "Remove link", then it leaves the list; the certificate itself is not changed. [D12]
- **SK-03.E4** Given I have no certificates, when I tap "Link certificate", then the sheet shows "No certificates yet" and "Add a certificate first, then link it here." and nothing can be picked. [D11]
- **SK-03.E5** Given certificates are still being read, then the sheet shows loading placeholders; given they cannot be read, then it shows "Could not open your memories" with "Try again", and the form keeps my entries. [D11, `002`–`004` precedent]
- **SK-03.E6** Given a skill has visible links, then the detail screen's `// Linked certificates` section lists each certificate by title and issuer (when set), ordered by title A to Z; tapping one opens that certificate's detail screen, and Back returns to the skill. [SK-02.2, D13]
- **SK-03.E7** Given a linked certificate is deleted and its Undo is not used, then the link is not shown on the skill's detail screen or in its Edit form, the skill's Updated at and all other fields stay the same, and the section is hidden when no visible link is left. [U9, D14]
- **SK-03.E8** Given a linked certificate is deleted and I tap that certificate's Undo within 5 seconds, then the link shows again on the skill. [U9]
- **SK-03.E9** Given I tap a linked certificate that was deleted or erased just before, then the certificate screen shows "This item is gone" as Certificates already does. [`002` precedent]
- **SK-03.E10** Given I change only the linked certificates and tap "Save changes", then the change counts as a change: it is stored and Updated at is set to now; leaving with Back first asks Discard or Keep editing. [D12, D19]
- **SK-03.E11** Given a certificate is linked to several skills, then it shows on each of those skills; one certificate is linked to a skill at most once. [D10]
- **SK-03.E12** Given links are hidden because their certificate is deleted, when I save the skill's Edit form, then those hidden links are kept, so a later certificate Undo restores them. [U9, D14]

---

### User Story 6 - Skills on Home (Priority: P1) · U6

As the owner, I want to reach Skills and see how many skills I have from Home.

**Why this priority**: Home is the entry point; without the row Skills cannot be reached.
**Independent Test**: Check the Skills row's place, its counts 0 / 1 / N, the Home empty state with only skills present, and the count after delete and Undo.

**Acceptance Scenarios**:

- **HOME-SK.1** Given I am on Home, then a "Skills" row shows directly below "Notes" and above "Goals" (order Certificates, Notes, Skills, Goals) with its count ("No items yet", "1 item", "N items"); tapping it opens Skills with the default filter and sort. [U6, U13, Design, D17] This amends `004` HOME-GO.1: Goals is now directly below Skills (approved change, U13).
- **HOME-SK.2** Given at least one certificate, note, skill or goal exists (not deleted), then Home's "Nothing here yet" state is hidden; it shows only when all four are 0. [D16]
- **HOME-SK.3** Given a skill is deleted, then Home's Skills count drops at once; after Undo it rises again. [D15]
- **HOME-SK.4** Given Home counts are still loading, then loading placeholders show; given stored data cannot be read, then Home shows the read error of SK-02.E8. [`003`/`004` precedent]

---

### User Story 7 - Filter and sort skills (Priority: P3) · U6, U11, U12

As the owner, I want to narrow the list by level, favorites or tags and see what I used most recently.

**Why this priority**: Useful once the list grows; not needed to record skills.
**Independent Test**: With skills at each level, some starred, several tags, and with and without Last used, filter by one and two levels, by favorites and by tags, sort by Last used, check the chips and the empty-match state, and clear everything.

**Acceptance Scenarios**:

- **SK-FS.1** Given I open "Filter and sort", then a sheet shows `// Sort by` with "Name A to Z" (default) and "Last used"; a "Favorites only" switch; `// Level` with chips Beginner, Intermediate, Advanced; `// Tags` with every tag used by my non-deleted skills as "#tag" chips, case variants merged into one chip (D24), hidden when no non-deleted skill has a tag; "Show N" (N = skills that match) and "Clear all". There is no "Recently updated" sort. [Design, U6, U11, U12, D18, D24]
- **SK-FS.2** Given I select levels, then only skills at any of the selected levels are shown; given I select tags, then only skills with any of the selected tags are shown; with "Favorites only" on, only starred skills are shown; the three filters combine (all must match); groups with no shown skill are hidden. [Design, U11]
- **SK-FS.3** Given "Last used" sort, then inside each category group skills are ordered by Last used, newest first; skills without a Last used date come last; equal dates go by name A to Z. Groups stay A to Z. [U6, U12, D2]
- **SK-FS.4** Given a filter or the "Last used" sort is active, then the button reads "Filter and sort (N)" and a chip per filter or sort ("Favorites only", "Beginner", "#tag", "Sort by: Last used") shows above the list, each with "Remove filter", plus "Clear all". [Design, U11]
- **SK-FS.5** Given the filters match no skill while I have skills, then I see "No matches", "Nothing in this list matches those filters. Try fewer filters." and "Clear all", which clears every filter and the sort. [Design, D23]
- **SK-FS.6** Given I leave Skills and open it again from Home, then the filter and sort are back to their defaults. [Design, D17]

---

### User Story 8 - Favorite skills (Priority: P3) · U6

As the owner, I want to star the skills that matter most.

**Why this priority**: A marker for the owner; not needed to record skills.
**Independent Test**: Star a skill on the list, check the detail screen, unstar from detail, restart the app, and check Updated at and the order stayed the same.

**Acceptance Scenarios**:

- **SK-FAV.1** Given I tap the star on a list row or the detail screen, then the skill is starred or unstarred at once ("Add to favorites" / "Remove from favorites"), the change is kept after restart and shows everywhere the skill appears. [Design, U6]
- **SK-FAV.2** Given I toggle the star, then Updated at does not change, the list does not reorder and the detail screen does not open. [D19, `003` D1, `004` A7]
- **SK-FAV.3** Given saving the star fails, then the star goes back and "Could not save. Try again." shows. [`003`/`004` precedent]

---

### Edge Cases

- **Offline**: Not applicable as a risk. Skills is device-only and makes no network call; everything works offline.
- **Empty**: SK-02.E6 (no skills), SK-FS.5 (no matches), SK-05.E9 (last skill deleted), HOME-SK.2, SK-03.E4 (no certificates to link), missing category / years / last used shown as "No category" group or "—" (SK-02.E1, SK-02.E9), no visible links hides the section (SK-03.E7).
- **Loading**: list, detail, Home and certificate sheet placeholders (SK-02.E7, SK-02.E10, HOME-SK.4, SK-03.E5).
- **Errors**: read failure (SK-02.E8, SK-02.E10, HOME-SK.4, SK-03.E5), duplicate check read failure (SK-01.E12), out of storage and other save failures with Try again (SK-01.E9, SK-04.E6), star save failure (SK-FAV.3), delete / Undo failure (SK-05.E7).
- **Storage full**: SK-01.E9 banner with "Try again"; entries kept; nothing partly saved (a skill is never stored without its tags and links).
- **Item gone**: a skill deleted or erased by Reset while its detail or edit form is open shows "This item is gone" with "Back to list" (SK-02.E11, SK-04.E8); a linked certificate gone at tap uses the Certificates gone screen (SK-03.E9).
- **Deleted certificate**: links hidden while it is deleted, back after its Undo, never shown after its 5 seconds (SK-03.E7, SK-03.E8, U9).
- **Duplicates**: trimmed, case-insensitive, deleted skills ignored, self ignored on Edit; several existing matches → "Open existing skill" opens the most recently updated one (D5).
- **App lock**: all Skills screens, sheets, dialogs and the Undo option are hidden when the app locks and in the app switcher; unlocking returns to the same screen with form entries kept (SK-01.E11, SK-05.E6, AL-04.4, AL-04.5).
- **App closed**: unsaved form entries are lost (D20); a skill deleted just before closing stays deleted and Undo is not offered again after restart.
- **Permission denied**: not applicable; Skills needs no device permission.
- **Guest vs signed-in**: not applicable; the app has no accounts.
- **Reset**: "Reset app" and "Reset the app" erase all skills, skill tags and skill–certificate links, including deleted skills (FR-008, SK-05.E8).
- **Boundaries**: Name 1–80 characters, spaces only counts as empty; Years 0–60 whole numbers; Last used today or earlier; up to 8 unique tags; Category, Notes and certificate titles wrap on detail and truncate on one line in rows and headings without overflow.
- **Repeated taps**: Save, Save changes, Save anyway, Open existing skill, Done in the sheet, Delete and Undo ignore taps while running (D21).
- **UI matrix**: light and dark × English (LTR) and Arabic (RTL), small screen width (320 px) and large text (2.0×), with no clipping or overflow. In Arabic the level segments fill from the right, the Less / More stepper, the back arrow, chips, group headings and the Undo timer bar follow right-to-left; the star, edit, delete, checkbox and stepper icons do not mirror. Arabic uses Western digits (0–9) in counts, years and dates, and Arabic month names (يناير … ديسمبر) (`002` D26). Arabic year forms follow D22. Mixed Arabic and English text in names, categories, notes, tags and certificate titles renders in its own direction.

## Requirements *(mandatory)*

### Functional Requirements

The scenario IDs above (`SK-01`–`SK-05`, `HOME-SK`, `SK-FS`, `SK-FAV`) are the functional requirements, plus:

- **FR-001** (SK-01.1, U7) Skill fields:

| Field | Required | Rules |
|---|---|---|
| Name | Yes | 1–80 characters; spaces only counts as empty (SK-01.2). Duplicates warn but are allowed (SK-01.3). |
| Category | No | Single-line free text; used for grouping, trimmed and ignoring case (U7). |
| Level | Yes | Beginner, Intermediate or Advanced; default Beginner (U7). |
| Years of experience | No | Whole number 0–60; default 0 (U7). |
| Last used | No | A calendar date, today or earlier when picked (U7, D4). |
| Notes | No | Multi-line plain text. |
| Tags | No | 0–8 unique tags, trimmed, unique ignoring case (Design, D24, U14). |
| Linked certificates | No | 0 or more non-deleted certificates, each at most once (SK-03, D10). |
| Favorite | No | Off by default (U6). |
| Created at, Updated at | System | Updated at follows D19. |

- **FR-002** (SK-02.1, U7) Grouping: the list groups non-deleted skills by category (trimmed, ignoring case), groups A to Z, "No category" last, skills A to Z inside a group (D1, D2).
- **FR-003** (SK-01.3, U8) Duplicate rule: a name is a duplicate when, trimmed and ignoring case, it equals the name of another non-deleted skill. Checked on Save in the New form, and on "Save changes" only when the name changed.
- **FR-004** (SK-03, U9) Links: a skill can be linked to many certificates and a certificate to many skills. A link is shown only while both the skill and the certificate are not deleted. Deleting either item does not change the other item. Undo of either item shows the link again.
- **FR-005** (U3) Skills, their tags and links are permanent records stored on the device with the app's other data and survive restarts and updates. No account, sign-in, backend or network call is added.
- **FR-006** (SK-05.1, U6) Deleted skills are kept on the device marked as deleted, hidden from the list, groups, counts, Home and detail; nothing erases them automatically in this release.
- **FR-007** (AL-04.1, AL-04.4, AL-04.5) All Skills screens, sheets and dialogs are hidden when App lock engages and in the app switcher; unlocking returns to the screen that was open.
- **FR-008** (AL-06.3, existing Reset) "Reset the app" and "Reset app" also erase all skills, skill tags and links, including deleted skills.
- **FR-009** (`003` FR-006, `004` FR-008 precedent) Device backup includes skills and links with the other stored items; App lock data stays excluded.
- **FR-010** (`001` FR-003) Every user-facing string exists in English and Arabic, with the design's wording unless a decision below changes it.
- **FR-011** (U6) Home shows the "Skills" row with the live non-deleted count (HOME-SK).
- **FR-012** (D14) The Certificates feature keeps its current screens and behaviour: its detail screen does not list linked skills, and its delete dialog does not mention links.

### Key Entities *(include if feature involves data)*

- **Skill**: identity, name, category, level (Beginner, Intermediate, Advanced), years of experience (0–60), last used date, notes, favorite, tags (0–8), created at, updated at, deleted marker and deleted at.
- **Skill tag**: a short label on a skill, unique per skill; the set of tags on non-deleted skills feeds the Tag filter (U11).
- **Skill–certificate link**: joins one skill and one certificate; unique per pair; shown only while neither side is deleted; kept when either side is deleted (U9).
- **Certificate** (existing, `002`): read for the picker and the detail section (title, issuer, deleted marker); not changed by this feature.

### Out of Scope

- Search in the Skills list and global search (U6).
- Settings > Recently Deleted screen, restoring after the 5-second Undo, 30-day expiry and its wording (U6, `002` D19).
- Showing linked skills on a certificate's screen, or linking from the certificate side (not in the stories or design).
- Swipe-to-delete and multi-select delete on the Skills list (not in the stories or design).
- Category suggestions, renaming or merging categories, collapsing groups (not in the stories or design).
- Unsaved-form drafts that survive closing the app (D20).
- Home Quick Add / Add tab, Home "Favorites" and "Recently updated" sections (not chosen in U6).
- A "Recently updated" sort (U12).
- Backend, sync, sharing or exporting skills.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The owner can open Skills from Home, add a skill with a name, category, level and years, and save it in under 45 seconds.
- **SC-002**: 100% of saved skills keep every field, tag, favorite and link after closing and reopening the app.
- **SC-003**: Every non-deleted skill appears in exactly one group; categories that differ only by letter case or outer spaces never form two groups.
- **SC-004**: For every tested name pair that matches after trimming and ignoring case, the duplicate warning shows before anything is saved; for deleted skills and for unchanged names on Edit it never shows.
- **SC-005**: 100% of skill deletes can be undone within 5 seconds with the skill and its links intact; linked certificates are unchanged in every case.
- **SC-006**: A deleted certificate's links are hidden on every skill the next time the skill's detail or edit screen opens or rebuilds, and return after its Undo; no skill field or Updated at changes.
- **SC-007**: No failed save, invalid name, dismissed warning or dismissed sheet changes a stored skill or link.
- **SC-008**: All Skills screens, sheets and dialogs render without clipping, overflow or unthemed surfaces in light and dark × English and Arabic, on a small screen and with large text.
- **SC-009**: Every scenario passes with the device offline.

## Own Decisions *(for the user checkpoint)*

| ID | Decision | Why / alternatives |
|---|---|---|
| D1 | **Group heading spelling**: a group's heading uses the trimmed category of its most recently updated skill. Group order uses the app language's alphabetical order (collation, also for mixed scripts), ignoring case; "No category" is always last. | U7 merges spellings but does not say which one is shown. |
| D2 | **Ties**: equal names inside a group go most recently updated first; under "Last used", equal or missing dates go by name A to Z. Missing Last used dates come last (design). | Stable, predictable order (`004` D11 precedent). |
| D3 | **Years stepper**: Years of experience is set only with "Less" / "More" (design), disabled at 0 and 60. | Design has a stepper and no text input; U7 gives the range. |
| D4 | **Last used in the future**: the date picker ends at today, so no error message is needed; a stored later date (clock change) is kept on save. | U7 says "not in the future" with no copy; blocking at the picker avoids new error copy. |
| D5 | **Duplicate warning**: a dialog (existing confirm-dialog pattern) "You already have this skill" / "A skill named “{name}” already exists. Open it, or save this one anyway?" with "Open existing skill" and "Save anyway". Dismissing it keeps the form unsaved. Name validation runs first. With several matches, "Open existing skill" opens the most recently updated one. If stored skills cannot be read for the check, nothing is saved and "Could not save. Try again." shows. | U5: no design for the dialog; U8 gives the two choices. |
| D6 | **Leaving to the existing skill**: "Open existing skill" always asks "Discard your changes?" first (a new or renamed form always has unsaved changes). Discard closes the form and opens the existing skill's detail; Back from there returns to where the form was opened (Skills list for New, the edited skill's detail for Edit). | U8 says leave through the Discard prompt; the Back target is not stated. |
| D7 | **Level indicator**: three equal segments filled 1 / 2 / 3 for Beginner / Intermediate / Advanced, one accent from the design system for all levels, filling from the start side; read aloud as "Level: {level}". Rows show the indicator only; the detail screen shows the indicator plus the level name. | U5 replaces the design's badge (rows) and bar (detail); colour and text placement are not designed. |
| D8 | **Row meta**: the row shows years of experience (design meta) but not the category, which the group heading already shows. | Design meta is "Category · N years"; grouping makes the category repeat on every row. |
| D9 | **Detail top**: the design's level badge at the top of the detail screen is dropped; the level shows once, in `// Level` with the indicator. | U5 replaces the bar; showing the level twice adds noise. |
| D10 | **Link cardinality**: many-to-many; a certificate is linked to a skill at most once; only non-deleted certificates can be picked. | SK-03.1 says "one or more"; nothing limits a certificate to one skill. |
| D11 | **Certificate picker**: a modal bottom sheet (existing filter-sheet pattern) "Link certificates", certificates by title A to Z with issuer and a checkbox, "Done" to apply, dismiss to cancel; empty, loading and read-error states as listed (SK-03.E4, SK-03.E5). | U5: no design; follows the existing bottom-sheet pattern. |
| D12 | **Link editing in the form**: "Link certificate" is offered in both the New and the Edit form; the form shows a "Linked certificates" list with "Remove link" per row (new copy with its own key; the design's "Remove link" labels verification-URL rows); links are saved with the form and count as a change for the discard question and Updated at. | SK-03.1 says "editing a skill"; allowing it on New avoids a save-then-edit round trip. Saving at once was rejected to keep one save path. |
| D13 | **Detail section**: `// Linked certificates` lists title and issuer, A to Z by title, below Notes; hidden when no visible link exists. Tapping opens the certificate detail; Back returns to the skill. | SK-02.2 asks for links on detail; placement not designed. |
| D14 | **Certificate side unchanged**: deleting a certificate does not warn about links and does not change any skill or its Updated at; hidden links stay stored (U9) and are kept when the skill's form is saved. The certificate screens do not show skills. | SK-03.2 "otherwise unchanged"; U9 Undo must bring links back. |
| D15 | **Delete and Undo**: after deleting, the Skills list shows; Undo restores the skill with its links and opens its detail screen (as Certificates and Goals); a new delete replaces the Undo; the 5 seconds run across screens and while locked; failed Undo is offered again; Reset during the 5 seconds erases everything and removes the Undo. | `002`/`004` precedent. |
| D16 | **Home empty state** shows only when certificates, notes, skills and goals are all 0. | Extends `004` D14 to a fourth area. |
| D17 | **List state lifetime**: filter and sort are kept while moving inside Skills and reset when Skills is opened from Home. | Design and `004` D12. |
| D18 | **Sort label**: "Name A to Z" / "الاسم من أ إلى ي" instead of the design's shared "Title A to Z", because the skill field is Name. | Design label names a field Skills does not have. |
| D19 | **Updated at** changes on create and on "Save changes" with real changes (including link changes); it does not change on favorite, on an unchanged save, on Undo, or when a linked certificate is deleted or restored. | SK-04.1 covers Edit only (`004` D19 precedent). |
| D20 | **No drafts**: form entries survive background and App lock but not closing the app. | `004` D16 precedent; not asked in SK-01/SK-04. |
| D21 | **Repeated taps** on Save, Save changes, Save anyway, Open existing skill, Done, Delete and Undo are ignored while running. | `002` D29 precedent. |
| D22 | **Arabic year forms**: "سنة واحدة", "سنتان", "3–10 سنوات", "11+ سنة", and "0 سنة" for zero (Western digits), instead of the design's single "سنة / سنوات". | Correct Arabic number agreement, as Goals did for days. |
| D23 | **"No matches" body**: "Nothing in this list matches those filters. Try fewer filters." / "لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل." — the design's "…or a shorter word" is dropped because Skills has no search (U6). Notes and Goals keep their string. | The shared design text points to a search box Skills does not have. |
| D24 | **Tags ignore case**: tags are trimmed and compared ignoring case, like skill names; "Flutter" and "flutter" are the same tag, so the second is not added to a skill, and the Tag filter shows one chip for both (spelling of the most recently updated skill using it, as D1) matching skills with either spelling. Overrides the design's case-sensitive check (U14). | U14. |

### New or Changed Copy *(both languages, for approval)*

| Use | English | Arabic | Source |
|---|---|---|---|
| Name required | Add a name to save this. | أضف اسمًا لتتمكن من الحفظ. | U7 (new; Arabic follows the existing title error) |
| No-category group | No category | بلا تصنيف | U7 (new) |
| Duplicate title | You already have this skill | لديك هذه المهارة بالفعل | D5 (new) |
| Duplicate body | A skill named “{name}” already exists. Open it, or save this one anyway? | توجد مهارة باسم “{name}” بالفعل. هل تريد فتحها، أم حفظ هذه على أي حال؟ | D5 (new) |
| Duplicate buttons | Open existing skill · Save anyway | فتح المهارة الموجودة · حفظ على أي حال | SK-01.3 wording; "Save anyway" reuses the Goals string |
| Link button | Link certificate | ربط شهادة | SK-03.1 wording (new) |
| Picker title | Link certificates | ربط الشهادات | D11 (new) |
| Picker apply | Done | تم | D11 (new) |
| Picker empty | No certificates yet · Add a certificate first, then link it here. | لا توجد شهادات بعد · أضف شهادة أولًا، ثم اربطها هنا. | first part existing Certificates string; second new (D11) |
| Form and detail section | Linked certificates | الشهادات المرتبطة | D12, D13 (new) |
| Remove a certificate link | Remove link | إزالة الرابط | D12 (new key for certificate links; wording matches the design's `fRemoveLink`, which is for URL rows) |
| Sort | Name A to Z | الاسم من أ إلى ي | D18 (changed) |
| No-matches body | Nothing in this list matches those filters. Try fewer filters. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل. | D23 (changed; Skills only) |
| Level read aloud | Level: {level} | المستوى: {level} | D7 (new) |
| Years (Arabic forms) | 0 years · 1 year · N years | 0 سنة · سنة واحدة · سنتان · N سنوات · N سنة | Design + D22 (zero form U14) |
| Delete dialog body | You can undo this for 5 seconds right after deleting. | (existing string) | `002` D19 (replaces the design's 30-day text) |

Design copy reused as is (Arabic with Western digits): "Skills" / "المهارات", "What you can do, and how far along you are." / "ما تجيده، وإلى أي مدى وصلت.", "Add skill" / "إضافة مهارة", "New skill" / "مهارة جديدة", "Edit skill" / "تعديل المهارة", "No skills yet" / "لا توجد مهارات بعد", "Add a skill to follow your progress." / "أضف مهارة لتتابع تقدّمك فيها.", labels "Name" / "الاسم", "Category" / "التصنيف", "Level" / "المستوى", "Years of experience" / "سنوات الخبرة", "Last used" / "آخر استخدام", "Notes" / "ملاحظات", "Tags" / "الوسوم", placeholders "Public speaking" / "مثال: التحدث أمام الجمهور", "Soft skills" / "مثال: مهارات شخصية", "How you practise, what is next" / "كيف تتدرب وما التالي", levels "Beginner" / "مبتدئ", "Intermediate" / "متوسط", "Advanced" / "متقدم", "Less" / "أقل", "More" / "أكثر", "Select a date" / "اختر تاريخًا", "Clear date", "Add a tag", "Up to 8 tags.", "Filter and sort", "Sort by", "Last used", "Clear all", "Show N", "Favorites only", "Remove filter", "No matches", Home counts, and the shared delete, Undo, discard, error, gone, Saved, favorites and Reset strings already in the app.

## Conflicts Found and How They Are Resolved

| Between | Conflict | Resolution |
|---|---|---|
| SK-02.1 and design | Design list is flat; story groups by category. | U5: category section headings (D1). |
| SK-02.1 and design | Design rows show a level badge; detail shows a level bar (25 / 55 / 85%). | U5: 3-segment indicator on rows and detail (D7, D9). |
| U7 and design | Design default sort is "Recently updated"; U7 orders A to Z. | U12: "Name A to Z" default and "Last used", both inside groups; no "Recently updated". |
| U6 and design | Design filter sheet also has "Favorites only" and Tags. | U11: full sheet (Level, Favorites only, Tags). |
| Design and `004` HOME-GO.1 | Design Home order Certificates, Notes, Skills, Goals; Goals is currently directly below Notes. | U13: design order; approved change to `004` HOME-GO.1 (Goals now below Skills); the plan updates the Goals Home rule and its test. |
| Design "No matches" body and U6 | Body says "or a shorter word", but Skills has no search. | D23: shortened Skills-only body. |
| SK-01.2 and design | Design error "Add a title to save this." | U7: "Add a name to save this." |
| SK-05.1 and U9 | "Links are removed" vs Undo restoring links. | U9: links hidden while deleted, restored by Undo, never shown after the 5 seconds. |
| SK-01.3, SK-03 and design | No design for the duplicate warning, the picker or the linked-certificates section. | U5: existing dialog and bottom-sheet patterns; D5, D11–D13 with new copy. |
| Design and U6 | Design delete text promises 30 days in Settings and shows a Recently Deleted screen. | U6 / `002` D19: 5-second Undo wording; screen out of scope. |
| Design and app rules | Design uses Eastern Arabic digits. | Western digits (`002` D26). |

There is no backend (U3), so there is no API contract to conflict with. The project constitution (`.specify/memory/constitution.md`) is an unfilled template and adds no constraint.

## Assumptions

- One owner per device; no accounts.
- Dates and "today" come from the device's local clock and calendar.
- No limit on the length of Category or Notes, or on the number of linked certificates, beyond what the screen wraps or scrolls.
- Device backup follows the OS rules, as for certificates, notes and goals.

## Open Questions

None. Resolved by the user (2026-12-11):

| # | Question | User decision |
|---|---|---|
| Q-SK-1 | Filter sheet extras beyond Level? | U11: full design sheet (Level, "Favorites only", Tags). |
| Q-SK-2 | Sort options and Last used inside groups? | U12: "Name A to Z" (default) and "Last used" (newest first), inside each group; no "Recently updated". |
| Q-SK-3 | Home row order? | U13: Certificates, Notes, Skills, Goals; approved change to `004` HOME-GO.1. |
