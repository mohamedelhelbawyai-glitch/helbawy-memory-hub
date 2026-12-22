# Feature Specification: Goals

**Feature Branch**: `004-goals` (from `003-notes`, baseline `80e450f`) · **Created**: 2026-12-09 · **Status**: Approved (U11, 2026-12-09)
**Work item**: `WI-0005`
**Input**: user stories `GO-01` to `GO-06` ("Build Goals Feature", "you must follow claude design")
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed>, local copy `specs/design_refs/goals/project/Main.dc.html` (section `goals`: list, detail `g1`, form) and artboards `GoalsEn`, `DetailEn`, `GoalArDark`, `FormAr`, `DeleteDlgEn`, `UndoEn`

## Intake record

| Input | Answer |
|---|---|
| Profile (`I0`, `U5`) | Existing `specs/project_profile.md` plus the Certificates and Notes feature context files, read without a Discovery refresh. |
| Stories and use cases (`I1`, `I2`) | `GO-01` to `GO-06`, quoted by meaning below. `GO-02` is Should / Release 2 and is included in this run (`A5`). |
| Backend (`I3`, `I4`, `U5`) | None. Goals live only on the device, with the app's other local data. No sync, no remote API (`I4`: not needed). |
| Extra notes, logic guide, design guide (`I6`, `I8`, `I9`, `U5`) | none |
| Design reference (`I7`, `U4`) | Claude design above. |
| Ruling principle (`U6`) | Behaviour follows the acceptance criteria; look, copy and extras follow the Claude design. Row progress bar with %; tabs In progress, Planned, Done, Abandoned with counts; milestone progress rounded to the nearest whole %; milestone drag plus Move up / Move down / Remove; ask whether to mark Done at 100%; past-target-date warning with new copy. |
| Form defaults (`U7`) | New form hides Status and Progress (new = Planned, 0%). Edit form shows Status chips, and the slider when there are no milestones. Detail slider and milestone checkboxes save at once. Target date and Area optional; Area is free text. Completion date stored, not shown. |
| Extras (`U8`) | In scope: Goals row on Home (below Notes), Favorite star (list and detail), Home "Goals in progress" (top 3), Search, filter and sort on the Goals list. Deferred: Recently Deleted screen; delete copy keeps no 30-day promise (`002` D19). |
| Digits (`U5`) | Arabic keeps Western digits (`003` D15, `002` D26). |
| Checkpoint (`U9`–`U11`) | U9: due badge only for Planned / In progress goals with a target date. U10: milestones ticked on a new goal count before the first save. U11: spec, D1–D20 and new copy approved. |
| Agent defaults (`A6`, `A7`) | `A6`: status never changes automatically when progress drops below 100%. `A7`: toggling favorite does not change Updated at. |

Markers used: **[Design]** behaviour or copy taken from the Claude design; **[Dn]** own decision, listed in *Own decisions*; **[U#] / [A#]** user or intake decision in `WI-0005` §6.

## User Scenarios & Testing *(mandatory)*

Scenarios numbered `GO-xx.n` carry the user's acceptance criteria. Scenarios numbered `GO-xx.En` add states, edge cases and error paths taken from the design, the intake decisions, existing app rules (`001`, `002`, `003`) or a marked own decision. Groups `GO-SF`, `GO-FAV`, `HOME-GO` and `HOME-GP` cover the `U8` extras.

### User Story 1 - Create a goal (Priority: P1) · GO-01 (Must, MVP)

As the owner, I want to set a goal with a target date, so that I commit to it and can track it.

**Why this priority**: Without creating goals the feature holds nothing.
**Independent Test**: Open Goals, tap "Add goal", try to save with no title, pick a past date and confirm the warning, then save a valid goal and find it in the Planned tab at 0%.

**Acceptance Scenarios**:

- **GO-01.1** Given I am on Goals, when I tap "Add goal", then a form ("New goal") opens with Title, Why it matters, Area, Target date, Milestones and Tags. Status and Progress are not shown on a new goal. [U7, Design]
- **GO-01.2** Given Title is empty (or only spaces), when I tap Save, then nothing is saved and Title shows the error "Add a title to save this." [Design]
- **GO-01.3** Given I picked a target date before today, when I tap Save, then I see a warning; I can still save after confirming. [U6, D1]
- **GO-01.4** Given the form is valid and no milestone is ticked, when I tap Save, then the goal is stored with status Planned and progress 0%. Ticked milestones on a new goal follow GO-01.E6. [U10]

Added scenarios:

- **GO-01.E1** Given the past-date warning is shown, when I tap "Save anyway", then the goal is saved; when I tap "Change date" or dismiss the warning, then nothing is saved and I stay on the form with my entries. [D1]
- **GO-01.E2** Given a goal was saved, then I return to the Goals list with the "Saved" confirmation, and the list shows the new goal's status tab. [Design, D9]
- **GO-01.E3** Given I typed or picked anything in the new form, when I tap Cancel, Back or use system back, then I am asked "Discard your changes?" ("What you typed here has not been saved.", Discard / Keep editing); Discard returns to the list without saving, Keep editing stays. Given I changed nothing, the form closes without asking. [Design, `002`/`003` precedent]
- **GO-01.E4** Given I fill the form, then: Title stops at 80 characters and shows "n / 80"; Why it matters, Area, Target date, Milestones and Tags are marked optional; Target date shows "Select a date" until picked and offers "Clear date" once set; Tags take up to 8 unique tags, one at a time ("Add a tag", "Add", "Up to 8 tags."), a leading `#` is dropped, and an empty, duplicate or 9th tag is not added; each tag can be removed. [Design]
- **GO-01.E5** Given saving fails because the device is out of storage, then the banner "Could not save" / "This device is out of storage. Free some space, then try again." with "Try again" shows and all entries stay. Any other save failure shows "Could not save. Try again." and keeps the entries. [Design, `002`/`003` precedent]
- **GO-01.E6** Given I add milestones in the new form and tick some of them, when I save, then progress is the share of ticked milestones (GO-02.2), the goal is saved In progress if progress is above 0%, and at 100% I am asked whether to mark it Done (GO-04.2). [U10]
- **GO-01.E7** Given a save is already running, when I tap Save again, then no second goal is created. [D17]
- **GO-01.E8** Given I am filling the form and the app goes to the background or App lock engages, when I come back or unlock, then I return to the form with my entries. Entries are not kept if the app is closed. [D16, AL-04.4]

Form layout [Design]: top bar `<` + "New goal" (or "Edit goal"); Title (placeholder "Read 24 books this year", counter "n / 80"); Why it matters (multi-line, placeholder "Why this goal matters to you"); Area (placeholder "Personal"); Target date; Status chips (Edit only, U7); Milestones (empty text "No milestones yet. Add steps to track this goal.", rows, "Add milestone", summary "n / m done · Progress p%"); Progress slider with "Drag to set progress in steps of 5%." (Edit only and only without milestones, U7); Tags; full-width "Save" (or "Save changes") and secondary "Cancel".

---

### User Story 2 - View goals by status (Priority: P1) · GO-03 (Must, MVP)

As the owner, I want to see my goals grouped by status, so that I know what I am working on.

**Why this priority**: The list is the way into every goal.
**Independent Test**: Create goals in each status with past, near, far and no target dates; open Goals and check the tabs, counts, row content and Overdue badges; empty every tab and the whole list.

**Acceptance Scenarios**:

- **GO-03.1** Given I have goals, when I open Goals, then I see tabs In progress, Planned, Done and Abandoned, each with its count; the In progress tab is selected. [U6, Design]
- **GO-03.2** Given a goal is listed, when I look at its row, then it shows the title, the area, a progress bar with its percentage, and days left or "Overdue". [U6] [U9: the days-left / Overdue badge shows only for Planned and In progress goals that have a target date; Done and Abandoned goals and goals without a date show no badge]
- **GO-03.3** Given a Planned or In progress goal's target date has passed, when the list is shown, then that goal shows an "Overdue" badge. [Design]

Added scenarios:

- **GO-03.E1** Given a row is shown, then it also shows the status badge, the target date after the area ("Personal · 31 Dec 2026"; only one of them if the other is missing; "—" if both are missing), up to 2 tags plus a "+N" pill, and the favorite star. The title stays on one line with an ellipsis. [Design]
- **GO-03.E2** Given a Planned or In progress goal with a target date, then its badge reads "Due today" on the target day, "1 day left" / "N days left" before it (warning style when 14 days or fewer, neutral outline otherwise), and "Overdue" (destructive style) after it. Days count by the device's local calendar date. [Design, D20]
- **GO-03.E3** Given I have no goals at all, when I open Goals, then the tabs show 0 and I see "$ ls goals/ → 0", "No goals yet", "Write your first goal and give it a date." with "Add goal"; search and filter are not shown. [Design]
- **GO-03.E4** Given I have goals but none in the selected tab, then the tab shows "In progress · 0" (the tab's name) and "Write your first goal and give it a date." [Design, D10]
- **GO-03.E5** Given goals are still being read, then loading placeholders show and "Add goal" is not offered yet. [Design]
- **GO-03.E6** Given goals cannot be read, then I see "Could not open your memories", "Something went wrong while reading this device. Try again, or reset the app if it keeps happening.", "Try again" and "Reset app" (which asks first); the empty state is never shown for a read failure. [Design, `002`/`003` precedent]
- **GO-03.E7** Given I tap a row, then the goal's detail screen opens; going back returns to the list on the same tab, with the same search, filters and sort. [D9, D12]
- **GO-03.E8** Given rows in a tab, then they are ordered by Updated at, newest first, unless another sort is chosen (GO-SF). Counts and rows never include deleted goals. [Design, D11]
- **GO-03.E9** Given a goal's detail is still being read, when its detail screen opens, then a loading placeholder shows; given it cannot be read, then the read error of GO-03.E6 ("Could not open your memories", "Try again", "Reset app") shows. [Design, `003` NO-03.E5 precedent]
- **GO-03.E10** Given the goal no longer exists (deleted, or erased by Reset) when its detail screen opens, for example from a stale Home row, then I see "This item is gone", "It may have been deleted. Go back to the list." and "Back to list", which opens the Goals list. [Design, `003` NO-03.E4 precedent]

Screen layout [Design]: top bar `<` + "Goals"; `$ ls goals/` heading (localized title in Arabic); subtitle "Where you are heading, with a date to aim for."; full-width "Add goal"; search field and "Filter and sort" (when there are goals); active filter chips; status tabs; rows or the matching state.

Detail layout [Design]: top bar `<` + "Goals" with star, Edit and Delete buttons; status badge + "Goals" label; full title; tags (if any); card with `// Area` (or "—") and `// Target date` ("31 Dec 2026 · 26 days left", "· Due today", "· Overdue by N days"; date only for Done and Abandoned; "—" without a date); `// Progress` with percentage, slider and help text; "Goal reached. Nice work." for Done or "You set this goal aside." for Abandoned; `// Milestones` with "n / m done" and a checkbox per milestone (when there are milestones); `// Why it matters` (when filled).

---

### User Story 3 - Update goal status and progress (Priority: P1) · GO-04 (Must, MVP)

As the owner, I want to update a goal's status and progress, so that it reflects where I really am.

**Why this priority**: Tracking progress is the point of a goal.
**Independent Test**: On a Planned goal without milestones, move the slider and see In progress; reach 100% and answer the question both ways; mark a goal Done and Abandoned from Edit and check the tabs; set an Abandoned goal back to Planned.

**Acceptance Scenarios**:

- **GO-04.1** Given a goal has no milestones, when I move the progress slider, then progress is saved in 5% steps; status becomes In progress if it was Planned and progress is above 0%. [U7: on the detail screen it saves at once; D7]
- **GO-04.2** Given a goal's progress reaches 100%, when it is saved, then I am asked whether to mark it Done. [U6, D2]
- **GO-04.3** Given I mark a goal Done, when it is saved, then the completion date is recorded; the goal moves to the Done tab. [U7: the completion date is not shown; D3]
- **GO-04.4** Given I mark a goal Abandoned, when it is saved, then it moves to the Abandoned tab; I can set it back to Planned or In progress later. [U7: status is changed with the Status chips in Edit]

Added scenarios:

- **GO-04.E1** Given I am asked "Mark this goal as done?" ("Progress is at 100%."), when I tap "Mark as Done", then the status becomes Done, the completion date is recorded and Updated at is set to now; when I tap "Not now" or dismiss it, then progress stays 100% and the status stays as it was. The question is not asked when the status is already Done. [D2]
- **GO-04.E2** Given progress drops below 100% (slider, unticking or adding a milestone), then the status does not change by itself, including for a Done goal. [A6]
- **GO-04.E3** Given a goal is Done or Abandoned, then the detail slider is shown but disabled; its milestone checkboxes still work. [Design, D7]
- **GO-04.E4** Given I choose Done in the Edit Status chips for a goal without milestones, then progress becomes 100%; with milestones, progress stays the share of ticked milestones. [Design, D6]
- **GO-04.E5** Given a Done goal is set back to another status, then its completion date is cleared; it is recorded again the next time the goal is marked Done. [D3]
- **GO-04.E6** Given progress was raised from 0% so the status became In progress, when I then pick another Status chip in the Edit form before saving, then my chosen status is saved. [D4]
- **GO-04.E7** Given saving a detail slider or checkbox change fails, then the slider or checkbox goes back to its saved value and "Could not save. Try again." shows. [`002`/`003` precedent]
- **GO-04.E8** Given a detail change was saved, then Updated at is set to now and the list and Home reflect the new progress and status. [D19]

---

### User Story 4 - Edit a goal (Priority: P1) · GO-05 (Must, MVP)

As the owner, I want to edit a goal's details, so that I can adjust it as plans change.

**Why this priority**: Plans change; goals must follow.
**Independent Test**: Open a goal, tap Edit, change fields, save and check Updated at; change fields and leave with Back to get the discard question; leave without changes.

**Acceptance Scenarios**:

- **GO-05.1** Given I am on a goal's detail screen, when I tap Edit, change fields and tap "Save changes", then the changes are stored and Updated at is set to now. [Design]
- **GO-05.2** Given I changed fields, when I tap Back without saving, then I am asked to Discard or Keep editing. [Design]

Added scenarios:

- **GO-05.E1** Given the Edit form ("Edit goal") opens, then it is filled with the goal's title, why it matters, area, target date, status, milestones (with their ticks and order), progress and tags. [Design, U7]
- **GO-05.E2** Given I changed nothing, when I tap Back, Cancel or "Save changes", then the form closes to the detail screen without asking and Updated at does not change. [D19, `003` precedent]
- **GO-05.E3** Given the discard question is open, when I tap Keep editing, then the form stays as it was; when I tap Discard, then I return to the detail screen with the saved goal unchanged. Cancel and system back behave like Back. [Design]
- **GO-05.E4** Given I cleared Title, when I tap "Save changes", then the error "Add a title to save this." shows and nothing is saved. [Design]
- **GO-05.E5** Given I changed the target date to a date before today, when I tap "Save changes", then the past-date warning of GO-01.3 shows; it does not show when the target date was not changed. [D1]
- **GO-05.E6** Given saving changes fails, then the error of GO-01.E5 shows, the form keeps my entries and the stored goal is unchanged. [`002`/`003` precedent]
- **GO-05.E7** Given the changes were saved, then I return to the detail screen with the "Saved" confirmation; if the saved progress is 100% and the status is not Done, GO-04.E1 asks whether to mark it Done. [Design, D2]
- **GO-05.E8** Given the goal was deleted or the app was reset while the edit form was open, when I save, then I see "This item is gone", "It may have been deleted. Go back to the list." and "Back to list". [Design]

---

### User Story 5 - Delete a goal (Priority: P1) · GO-06 (Must, MVP)

As the owner, I want to delete a goal, so that goals I no longer care about do not clutter the list.

**Why this priority**: Keeps the list tidy, with a safety net.
**Independent Test**: Delete a goal with milestones from its detail screen, check it is gone from the list, the counts and Home, then Undo within 5 seconds and check it comes back unchanged; delete again and wait 5 seconds.

**Acceptance Scenarios**:

- **GO-06.1** Given I am on a goal's detail screen, when I tap Delete and confirm, then the goal and its milestones move to Recently Deleted; an Undo option shows for 5 seconds. [Design, U8]

Added scenarios:

- **GO-06.E1** Given I tap Delete, then the dialog "Move to Recently Deleted?" with "You can undo this for 5 seconds right after deleting.", "Move to Recently Deleted" (destructive) and "Cancel" opens; Cancel or dismissing deletes nothing. [Design, `002` D19]
- **GO-06.E2** Given I confirm, then I return to the Goals list, the goal is no longer in its tab, the tab counts and Home (row count and "Goals in progress") no longer include it, and "Moved to Recently Deleted" with "Undo" shows for 5 seconds. [Design, D15]
- **GO-06.E3** Given I tap Undo within 5 seconds, then the goal comes back unchanged (title, why it matters, area, target date, status, progress, completion date, milestones with ticks and order, tags, favorite, created and updated dates) and its detail screen opens. [Design, D15]
- **GO-06.E4** Given 5 seconds pass without Undo, then the Undo option goes away; the goal stays stored as deleted and is not shown anywhere in this release. [U8]
- **GO-06.E5** Given another item is deleted while Undo is showing, then the new Undo replaces the earlier one. The 5 seconds keep running across screens and while the app is locked (Undo is hidden behind the lock screen; it is still offered after unlocking if time is left). [D15, `003` precedent]
- **GO-06.E6** Given the delete or the Undo cannot be saved, then "Could not save. Try again." shows and the goal stays where it was; after a failed Undo, Undo is offered again for 5 seconds. [`002` D31]
- **GO-06.E7** Given Undo is showing, when the app is reset ("Reset app" or "Reset the app"), then everything is erased, including the deleted goal, and the Undo option disappears. [D15, `003` precedent]
- **GO-06.E8** Given I delete the last goal, then the list shows the empty state of GO-03.E3 with the Undo option. [Design]
- **GO-06.E9** Given Delete or Undo was tapped and is still running, when I tap it again, then nothing more happens. [D17]

---

### User Story 6 - Add milestones to a goal (Priority: P2) · GO-02 (Should, Release 2; included per A5)

As the owner, I want to break a goal into milestones, so that progress is measured by real steps.

**Why this priority**: Adds real-step tracking on top of the MVP slider.
**Independent Test**: Add 3 milestones in the form, tick one and save (33%); tick on the detail screen; drag and use Move up / Move down to reorder, save, reopen and check the order; remove all milestones.

**Acceptance Scenarios**:

- **GO-02.1** Given I am creating or editing a goal, when I tap "Add milestone", then a new milestone row appears with a title field and a checkbox. [Design]
- **GO-02.2** Given a goal has milestones, when I tick or untick a milestone, then progress becomes the share of milestones done, rounded to the nearest whole percent. [U6, D5]
- **GO-02.3** Given a goal has two or more milestones, when I drag a milestone, then the new order is saved. [U6, D8]

Added scenarios:

- **GO-02.E1** Given a milestone row in the form, then it has a checkbox, a title field (placeholder "Milestone"), "Move up", "Move down" and "Remove milestone"; Move up is disabled on the first row and Move down on the last. [Design, U6]
- **GO-02.E2** Given milestones exist, then the form shows "n / m done · Progress p%" under them and the progress slider is not offered; the detail slider is disabled with "Set by your milestones". [Design, U7]
- **GO-02.E3** Given I tick or untick a milestone on the detail screen, then it is saved at once, progress is recalculated and Updated at is set to now; ticking can move a Planned goal to In progress and reaching 100% asks GO-04.E1. [U7, Design, D2, D4]
- **GO-02.E4** Given a milestone row has an empty title, then it is not counted in progress and is dropped when the goal is saved. [Design, D5]
- **GO-02.E5** Given I remove all milestones of a goal and save, then progress keeps its last value and the slider can be used again. [D5]
- **GO-02.E6** Given 1 of 8 milestones is done, then progress is 13% (halves round up); 1 of 3 is 33%; 2 of 3 is 67%. [U6, D5]

---

### User Story 7 - Goals on Home (Priority: P1) · U8

As the owner, I want to reach Goals and see how many goals I have from Home.

**Why this priority**: Home is the entry point; without the row Goals cannot be reached.
**Independent Test**: Check the Goals row below Notes with counts 0 / 1 / N, the Home empty state with only goals present, and the count after delete and Undo.

**Acceptance Scenarios**:

- **HOME-GO.1** Given I am on Home, then a "Goals" row shows directly below "Notes" with its count ("No items yet", "1 item", "N items"); tapping it opens Goals on the In progress tab with no search or filter. [U8, Design, D12]
  - *Amendment* 2026-12-11 (WI-0006, U13): Home order is now Certificates, Notes, Skills, Goals; Goals sits below Skills.
- **HOME-GO.2** Given at least one certificate, note or goal exists (not deleted), then Home's "Nothing here yet" state is hidden; it shows only when all three are 0. [D14]
- **HOME-GO.3** Given a goal is deleted, then Home's Goals count drops at once; after Undo it rises again. [D15]
- **HOME-GO.4** Given Home counts are still loading, then loading placeholders show; given stored data cannot be read, then Home shows the read error of GO-03.E6. [`003` precedent]

---

### User Story 8 - Goals in progress on Home (Priority: P3) · U8

As the owner, I want to see my goals in progress on Home, so that I see what I am working on first.

**Why this priority**: A shortcut; the list already shows the same goals.
**Independent Test**: With 0, 2 and 5 In progress goals, check the section's presence, its 3 newest-updated rows, opening a goal, and starring from Home.

**Acceptance Scenarios**:

- **HOME-GP.1** Given I have In progress goals, then Home shows a "// Goals in progress" section below the rows with up to 3 of them, most recently updated first. [U8, Design, D13]
- **HOME-GP.2** Given I have no In progress goals, then the section is not shown. [Design]
- **HOME-GP.3** Given I tap a goal in the section, then its detail screen opens; Back returns to Home. [Design]
- **HOME-GP.4** Given a row in the section, then it looks like a Goals list row (GO-03.2, GO-03.E1), including the star, which toggles favorite as in GO-FAV.1. [Design, D13]
- **HOME-GP.5** Given a goal's status, progress or details change, or it is deleted or restored, then the section shows the change when Home is next displayed. [D13]

---

### User Story 9 - Search, filter and sort goals (Priority: P3) · U8

As the owner, I want to find goals in a long list.

**Why this priority**: Useful once the list grows; not needed to track goals.
**Independent Test**: With several goals and tags, search by title and by tag, filter favorites only and by tags, sort three ways, switch tabs, and clear everything.

**Acceptance Scenarios**:

- **GO-SF.1** Given I type in "Search in this list", then the selected tab shows only goals whose title or tags contain the text, ignoring case. [Design]
- **GO-SF.2** Given I open "Filter and sort", then a sheet shows `// Sort by` with "Recently updated" (default), "Title A to Z" and "Target date"; a "Favorites only" switch; `// Tags` with every tag used by my goals as "#tag" chips; "Show N" (N = goals that match in the selected tab) and "Clear all". There is no status filter; tabs do that. [Design, U8]
- **GO-SF.3** Given I select tags, then goals with any of the selected tags are shown; with "Favorites only" on, only starred goals are shown. [Design]
- **GO-SF.4** Given "Target date" sort, then goals are ordered earliest date first and goals without a date come last; "Title A to Z" follows the app language's alphabetical order. [Design, D11]
- **GO-SF.5** Given filters or a non-default sort are active, then the button reads "Filter and sort (N)" and a chip per filter or sort ("Favorites only", "#tag", "Sort by: Target date") shows above the tabs, each with "Remove filter", plus "Clear all". [Design]
- **GO-SF.6** Given the search or filters match no goal in a tab that has goals, then I see "No matches", "Nothing in this list matches those filters. Try fewer filters or a shorter word." and "Clear all". [Design, D10]
- **GO-SF.7** Given I switch tabs, then the same search, filters and sort apply; tab counts always show all goals of that status, ignoring search and filters. [Design]
- **GO-SF.8** Given I leave Goals and open it again from Home, then search, filters and sort are back to their defaults. [Design, D12]

---

### User Story 10 - Favorite goals (Priority: P3) · U8

As the owner, I want to star goals that matter most.

**Why this priority**: Supports the "Favorites only" filter; not needed to track goals.
**Independent Test**: Star a goal on the list, check the detail screen and Home, unstar from detail, restart the app, and check Updated at and the order stayed the same.

**Acceptance Scenarios**:

- **GO-FAV.1** Given I tap the star on a list row, a Home row or the detail screen, then the goal is starred or unstarred at once ("Add to favorites" / "Remove from favorites"), the change is kept after restart and shows everywhere the goal appears. [Design, U8]
- **GO-FAV.2** Given I toggle the star, then Updated at does not change, the list does not reorder and the detail screen does not open. [A7, `003` D1]
- **GO-FAV.3** Given saving the star fails, then the star goes back and "Could not save. Try again." shows. [`003` precedent]

---

### Edge Cases

- **Offline**: Not applicable as a risk. Goals is device-only and makes no network call; everything works offline.
- **Empty**: GO-03.E3 (no goals), GO-03.E4 (empty tab), GO-SF.6 (no matches), GO-06.E8 (last goal deleted), HOME-GO.2, HOME-GP.2, GO-02 empty milestones text, missing area / date / why it matters shown as "—" or omitted (GO-03.E1, detail layout).
- **Errors**: read failure (GO-03.E6, GO-03.E9, HOME-GO.4), out of storage and other save failures with Try again (GO-01.E5, GO-05.E6), immediate saves on detail (GO-04.E7, GO-FAV.3), delete / Undo failure (GO-06.E6).
- **Item gone**: a goal deleted or erased by Reset while its detail or edit form is open, or reached from a stale Home row, shows "This item is gone" with "Back to list" (GO-03.E10, GO-05.E8).
- **App lock**: all Goals screens, dialogs and the Undo option are hidden when the app locks and in the app switcher; unlocking returns to the same screen with form entries kept (GO-01.E8, GO-06.E5, AL-04.4, AL-04.5).
- **App closed**: unsaved form entries are lost (D16); a goal deleted just before closing stays deleted and Undo is not offered again after restart.
- **Permission denied**: not applicable; Goals needs no device permission.
- **Guest vs signed-in**: not applicable; the app has no accounts.
- **Reset**: "Reset app" and "Reset the app" erase all goals, milestones and tags, including deleted goals (FR-007, GO-06.E7).
- **Dates and status**: a target date of today shows "Due today"; a Done or Abandoned goal with a passed date shows no Overdue (GO-03.3, U9); the date line on detail shows the date only for Done and Abandoned.
- **Progress boundaries**: slider 0–100 in 5% steps; milestones give whole percents with halves rounding up; 100% always asks unless already Done; dropping below 100% never changes status (A6).
- **Text and tag boundaries**: Title 1–80 characters, spaces-only counts as empty; up to 8 unique tags; long titles, areas, milestone titles and why-it-matters text wrap (detail, form) or truncate on one line (rows) without overflow.
- **Repeated taps**: Save, Save changes, Delete, Undo, Mark as Done and Save anyway ignore taps while running (D17).
- **UI matrix**: light and dark × English (LTR) and Arabic (RTL), small screen width and large text, with no clipping or overflow. In Arabic the tabs, chips, slider direction, Move up / Move down, the back arrow and the Undo timer bar follow right-to-left; the star, edit, delete and checkbox icons do not mirror. Arabic uses Western digits (0–9) in counts, percentages, days and dates, and Arabic month names (يناير، فبراير، مارس، أبريل، مايو، يونيو، يوليو، أغسطس، سبتمبر، أكتوبر، نوفمبر، ديسمبر) (`U5`, `002` D26). Mixed Arabic and English text in titles, areas, milestones and tags renders in its own direction.

## Requirements *(mandatory)*

### Functional Requirements

The scenario IDs above (`GO-01`–`GO-06`, `GO-SF`, `GO-FAV`, `HOME-GO`, `HOME-GP`) are the functional requirements, plus:

- **FR-001** (GO-01.1, GO-01.4, U7) Goal fields:

| Field | Required | Rules |
|---|---|---|
| Title | Yes | 1–80 characters; spaces only counts as empty (GO-01.2). |
| Why it matters | No | Multi-line plain text. |
| Area | No | Single-line free text (U7). |
| Target date | No | A calendar date; may be in the past after the warning (GO-01.3). |
| Status | Yes | Planned, In progress, Done or Abandoned. New goals start Planned (GO-01.4). Changed in the Edit form (U7) and by the rules in FR-002. |
| Progress | Yes | Whole percent 0–100. New goals start at 0% unless milestones are ticked before the first save (GO-01.4, GO-01.E6, U10). |
| Milestones | No | Ordered list; each has a non-empty title and a done tick (GO-02). |
| Tags | No | 0–8 unique tags. |
| Favorite | No | Off by default (U8). |
| Completion date | System | Set when the status becomes Done, cleared when it leaves Done; stored, not shown (U7, D3). |
| Created at, Updated at | System | Updated at follows D19. |

- **FR-002** (GO-02.2, GO-04.1, GO-04.2, A6) Progress rules: with no milestones, progress is set with the slider in 5% steps; with milestones, progress = done ÷ total, rounded to the nearest whole percent (halves up), and the slider is locked. When progress rises above 0% on a Planned goal, the status becomes In progress. When a save leaves progress at 100% and the status is not Done, the owner is asked whether to mark it Done. No other automatic status change happens.
- **FR-003** (U5) Goals are permanent records stored on the device with the app's other data and survive restarts and updates. No account, sign-in, backend or network call is added.
- **FR-004** (GO-06.1, U8) Deleted goals and their milestones are kept on the device marked as deleted, hidden from the list, counts, Home and detail; nothing erases them automatically in this release.
- **FR-005** (GO-03.1, GO-03.2, U6) The Goals list groups non-deleted goals into the four status tabs with counts; each row shows the anatomy of GO-03.2 / GO-03.E1.
- **FR-006** (AL-04.1, AL-04.4, AL-04.5) All Goals screens and dialogs are hidden when App lock engages and in the app switcher; unlocking returns to the screen that was open.
- **FR-007** (AL-06.3, existing Reset) "Reset the app" and "Reset app" also erase all goals, milestones and goal tags, including deleted goals.
- **FR-008** (`003` FR-006 precedent) Device backup includes goals with the other stored items; App lock data stays excluded.
- **FR-009** (`001` FR-003) Every user-facing string exists in English and Arabic, with the design's wording unless a decision below changes it.
- **FR-010** (U8) Home shows the "Goals" row below "Notes" with the live non-deleted count, and the "Goals in progress" section (HOME-GP).

### Key Entities *(include if feature involves data)*

- **Goal**: identity, title, why it matters, area, target date, status (Planned, In progress, Done, Abandoned), progress (whole percent), completion date, favorite, tags (0–8), created at, updated at, deleted marker and deleted at.
- **Milestone**: belongs to one goal; title, done tick, position in the goal's order. Deleted and restored with its goal.
- **Goal tag**: a short label on a goal, unique per goal; the set of all goal tags feeds the tag filter.

### Out of Scope

- Settings > Recently Deleted screen, restoring after the 5-second Undo, 30-day expiry and its wording (U8, `002` D19).
- Swipe-to-delete and multi-select delete on the Goals list (not in the stories or the design).
- Unsaved-form drafts that survive closing the app (D16).
- Reordering milestones on the detail screen (D8); showing the completion date (U7).
- Home Quick Add / Add tab, Home "Favorites", "Recently updated" and "Certificates expiring soon" sections, global "Search everything" (not chosen in U8).
- A status filter inside "Filter and sort" (tabs cover it, U8).
- Reminders or notifications for target dates, sharing or exporting goals, backend or sync.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The owner can open Goals from Home, create a goal with a title, a date and two milestones, and save it in under 60 seconds.
- **SC-002**: 100% of saved goals keep every field, milestone order and tick, tag, favorite and status after closing and reopening the app.
- **SC-003**: For every tested combination of ticked milestones, the shown progress equals done ÷ total rounded to the nearest whole percent; slider progress is always a multiple of 5% when there are no milestones.
- **SC-004**: Every goal appears in exactly one tab, matching its status, and every tab count equals the goals shown in that tab without search or filters.
- **SC-005**: 100% of deletes can be undone within 5 seconds with the goal and its milestones intact; after 5 seconds the goal is absent from the list, counts and Home.
- **SC-006**: No failed save, invalid title, past-date cancel or dismissed question changes a stored goal.
- **SC-007**: All Goals screens and dialogs render without clipping, overflow or unthemed surfaces in light and dark × English and Arabic, on a small screen and with large text.
- **SC-008**: Every scenario passes with the device offline.

## Own Decisions *(approved by the user, U11)*

| ID | Decision | Why / alternatives |
|---|---|---|
| D1 | **Past-date warning**: on Save, if the target date is before today, a dialog "This date has passed" / "The target date is before today. Save the goal anyway?" with "Save anyway" and "Change date" opens. "Change date" or dismissing keeps the form unsaved. On Edit it shows only when the target date was changed to a past date. | GO-01.3 asks for a warning with no copy (U6). Showing it on every edit of an old overdue goal would nag. |
| D2 | **"Mark as Done?" at 100%**: after any save that leaves progress at 100% with a status other than Done (detail slider, detail milestone tick, form save), "Mark this goal as done?" / "Progress is at 100%." with "Mark as Done" and "Not now" opens. The save has already happened; "Not now" or dismissing keeps the status. | GO-04.2 with U6; the design's automatic Done is not built. Asking after the save keeps GO-04.1's "progress is saved" true. |
| D3 | **Completion date** is set when the status becomes Done (Edit chip or D2) and cleared when it leaves Done. | GO-04.3 says when it is recorded, not what happens on undoing Done. |
| D4 | **Planned → In progress** applies when progress rises above 0% from the slider or a milestone tick (design); a status chip picked afterwards in the same Edit form wins. | GO-04.1 names the slider only; the design applies the same rule to milestones. |
| D5 | **Milestone rounding**: halves round up (12.5% → 13%). Milestones with an empty title are not counted and are dropped on save (design). Removing all milestones keeps the last progress value. | U6 says "nearest whole %" without a tie rule. |
| D6 | **Done chip and progress**: without milestones, choosing Done sets progress to 100% (design); with milestones, progress stays the milestone share. | The design forces 100% then recomputes from milestones and flips back; A6 forbids the flip. |
| D7 | **Slider**: the detail slider saves when the finger is lifted, not at every step; it is disabled for Done and Abandoned goals (design), so status is changed in Edit. | U7 says "saves immediately"; one save per gesture avoids many saves. |
| D8 | **Milestone order** is changed only in the form (drag, Move up, Move down) and saved with the form; the detail screen has no reorder. | GO-02.3 does not say where; the design's reorder controls are only in the form. |
| D9 | **Selected tab**: Goals opens on In progress (GO-03.1). Returning from a goal's detail or form keeps the tab. After saving a new goal the list shows that goal's status tab. | Otherwise a new Planned goal would be invisible under In progress. |
| D10 | **Empty-tab vs no-match**: a tab with no goals shows the tab-empty state even when search or filters are active; "No matches" shows only when the tab has goals. "Clear all" in "No matches" also clears the search text. | The design shows nothing when an empty tab has filters, and its "Clear all" leaves the search text, so the button could do nothing. |
| D11 | **Sort ties**: "Recently updated" ties go to the most recently created; "Target date" ties go to the most recently updated. | Stable, predictable order (`003` D1 precedent). |
| D12 | **List state lifetime**: search, filters, sort and tab are kept while moving inside Goals and reset when Goals is opened from Home (design). | Design's open-from-Home resets them. |
| D13 | **Home "Goals in progress"** sits below the area rows (Certificates, Notes, Goals), uses the list row anatomy including the progress bar and star, and is hidden with no In progress goals. | The design places it under the not-built Favorites section. |
| D14 | **Home empty state** shows only when certificates, notes and goals are all 0. | Extends `003` D14 to a third area. |
| D15 | **Delete and Undo**: after deleting, the Goals list shows; Undo restores the goal unchanged and opens its detail screen (design, as Certificates); a new delete replaces the Undo; the 5 seconds run across screens and while locked; failed Undo is offered again; Reset during the 5 seconds erases everything and removes the Undo. | Design flow plus `002`/`003` safety rules. Notes stays on the current screen after Undo; Goals follows the design. |
| D16 | **No drafts**: form entries survive background and App lock but not closing the app. | Not asked in GO-01/GO-05; Notes drafts came from a Notes story. |
| D17 | **Repeated taps** on Save, Save changes, Delete, Undo, Mark as Done and Save anyway are ignored while running. | `002` D29 precedent. |
| D18 | **Ask placement**: when an Edit save triggers both the past-date warning and the 100% question, the warning comes first (before saving) and the question after saving. | Two dialogs can meet on one save. |
| D19 | **Updated at** changes on create, on "Save changes" with real changes, on detail slider and milestone changes, and on "Mark as Done"; it does not change on favorite (A7), on an unchanged save, or on Undo. | GO-05.1 covers Edit only. |
| D20 | **Day counting** uses the device's local calendar date: target today = "Due today", tomorrow = "1 day left". | The design counts whole days; needed for testable badges. |

### New or Changed Copy *(both languages, approved U11)*

| Use | English | Arabic | Source |
|---|---|---|---|
| Past-date warning title | This date has passed | هذا التاريخ مضى | D1 (new) |
| Past-date warning body | The target date is before today. Save the goal anyway? | التاريخ المستهدف قبل اليوم. هل تريد حفظ الهدف على أي حال؟ | D1 (new) |
| Past-date warning buttons | Save anyway · Change date | حفظ على أي حال · تغيير التاريخ | D1 (new) |
| Done question title | Mark this goal as done? | هل تريد تعليم هذا الهدف كمنجز؟ | D2 (new) |
| Done question body | Progress is at 100%. | وصل التقدّم إلى 100%. | D2 (new) |
| Done question buttons | Mark as Done · Not now | تعليمه كمنجز · ليس الآن | D2 (new) |
| Delete dialog body | You can undo this for 5 seconds right after deleting. | يمكنك التراجع خلال 5 ثوانٍ بعد الحذف مباشرة. | `002` D19 (replaces the design's 30-day text) |
| Save failure (other than storage) | Could not save. Try again. | (existing `002` string) | `002`/`003` precedent |
| Slider help (Arabic digits) | Drag to set progress in steps of 5%. | اسحب لضبط التقدّم بخطوات 5٪. | Design, Western digit (U5) |
| Row progress | 60% | 60% | U6 (Western digits in Arabic) |

Design copy reused as is (Arabic with Western digits): "Goals" / "الأهداف", "Where you are heading, with a date to aim for." / "وجهتك القادمة، مع تاريخ تسعى إليه.", "Add goal" / "إضافة هدف", "New goal" / "هدف جديد", "Edit goal" / "تعديل الهدف", "No goals yet" / "لا توجد أهداف بعد", "Write your first goal and give it a date." / "اكتب هدفك الأول وحدّد له تاريخًا.", field labels "Title" / "العنوان", "Why it matters" / "لماذا يهمني", "Area" / "المجال", "Target date" / "التاريخ المستهدف", "Status" / "الحالة", "Milestones" / "المراحل", "Tags" / "الوسوم", placeholders ("Read 24 books this year" / "مثال: قراءة 24 كتابًا هذا العام", "Personal" / "مثال: شخصي", "Why this goal matters to you" / "لماذا يهمك هذا الهدف", "Milestone" / "مرحلة", "Select a date" / "اختر تاريخًا"), statuses "Planned" / "مخطط", "In progress" / "قيد التنفيذ", "Done" / "منجز", "Abandoned" / "متروك", "Overdue" / "متأخر", "Due today" / "يستحق اليوم", "N days left" / "باقي N أيام" (Arabic forms: يوم واحد، يومان، 3–10 أيام، 11+ يومًا), "Overdue by N days" / "متأخر N يومًا", "Progress" / "التقدّم", "Set by your milestones" / "يُحدَّد من مراحلك", "done" / "منجزة", "Goal reached. Nice work." / "تحقق الهدف. أحسنت.", "You set this goal aside." / "وضعت هذا الهدف جانبًا.", "No milestones yet. Add steps to track this goal." / "لا توجد مراحل بعد. أضف خطوات لتتابع هذا الهدف.", "Add milestone" / "إضافة مرحلة", "Move up" / "تحريك لأعلى", "Move down" / "تحريك لأسفل", "Remove milestone" / "إزالة المرحلة", "Goals in progress" / "أهداف قيد التنفيذ", "Search in this list" / "ابحث في هذه القائمة", "Filter and sort" / "تصفية وترتيب", "Sort by" / "ترتيب حسب", "Recently updated" / "الأحدث تحديثًا", "Title A to Z" / "العنوان من أ إلى ي", "Target date" / "التاريخ المستهدف", "Favorites only" / "المفضلة فقط", "Clear all" / "مسح الكل", "Show" / "عرض", "Remove filter" / "إزالة عامل التصفية", "No matches" / "لا نتائج مطابقة", its body, Home counts ("No items yet" / "لا عناصر", "1 item" / "عنصر واحد", "2 items" / "عنصران", "N items" / "N عناصر" or "N عنصرًا"), and the shared delete, Undo, discard, error, gone and Saved strings already in the app.

## Conflicts Found and How They Are Resolved

| Between | Conflict | Resolution |
|---|---|---|
| GO-03.2 and design | Row needs a progress bar with %; design rows have none. | U6: show it, styled from the design system. |
| GO-03.1 and design | Design tab order is Planned first. | U6: In progress, Planned, Done, Abandoned, with design counts. |
| GO-03.2 and design | "Days left or Overdue" on every row vs the design's badge only for open goals with a date. | U9: design rule (Planned / In progress with a date). |
| GO-02.2 and design | Design rounds milestone progress to 5% steps. | U6: nearest whole % (D5 ties). |
| GO-04.2 and design | Design marks Done automatically at 100% and back to In progress below it. | U6: ask at 100% (D2); A6: no automatic change below 100%. |
| GO-01.4 and GO-02.1 | New goal must be stored at 0%, but the new form has milestone checkboxes. | U10: progress follows the ticks (GO-01.E6); GO-01.4 covers the no-ticks case. |
| GO-01.3 and design | Warning has no design copy. | U6: new copy, D1. |
| Design and U8 | Design delete text promises 30 days in Settings; design shows Recently Deleted screen. | U8 / `002` D19: 5-second Undo wording; screen deferred. |
| Design and app rules | Design uses Eastern Arabic digits. | U5: Western digits. |

There is no backend (U5), so there is no API contract to conflict with.

## Assumptions

- One owner per device; no accounts.
- Dates and "today" come from the device's local clock and calendar.
- No limit on the number of milestones or on the length of Why it matters, Area or milestone titles beyond what the screen wraps.
- Device backup follows the OS rules, as for certificates and notes.

## Open Questions

None. Resolved at the Phase 02 checkpoint (2026-12-09):

| # | Question | User decision |
|---|---|---|
| Q-GO-1 | Due badge only for Planned / In progress goals with a target date, or on every row? | U9: "Planned/In progress with date" (design rule; GO-03.2). |
| Q-GO-2 | Do milestones ticked on the new-goal form count before the first save? | U10: "Progress follows ticks" (GO-01.4, GO-01.E6). |

U11: spec approved, including own decisions D1–D20 and the new EN/AR copy.
