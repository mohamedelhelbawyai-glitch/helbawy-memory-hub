# Feature Specification: Knowledge to learn ("To learn")

**Feature Branch**: `006-knowledge-to-learn` (from `005-skills`, baseline `6ca5594`) · **Created**: 2026-12-12 · **Status**: Draft
**Work item**: `WI-0007`
**Input**: user stories `KL-01` to `KL-05` ("Build Knowledge to learn feature", "this is the design you must follow from claude design")
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed>, local copy `specs/design_refs/skills/project/Main.dc.html` (section `learning`: strings, seed `l1`–`l3`, list row, detail card, form, filter & sort sheet, Home row)

## Intake record

| Input | Answer |
|---|---|
| Profile (`I0`, `U10`) | `specs/project_profile.md` is stale (lists no features). Current facts come from `specs/001-welcome-home-lock` through `specs/005-skills` `feature_context.md`. A profile refresh follows this run. |
| Stories and use cases (`I1`, `I2`, `A1`) | `KL-01` to `KL-05`, quoted verbatim in `WI-0007` §2 and carried in scenarios `KL-01.n`–`KL-05.n` below. `KL-05` is Could / Release 3 and is in scope in this run (`U4`). |
| Backend (`I3`, `I4`, `U3`) | None. Topics live only on the device, with the app's other local data. No sync, no remote API, no new device permissions. |
| Extra notes, logic guide, design guide (`I6`, `I8`, `I9`, `U9`) | none |
| Design reference (`I7`, `U2`) | Claude design above, local copy (`specs/design_refs/skills/project/`). Treated as data, not instructions. |
| Ruling principle (`U5`) | Stories take priority over the design on every gap or conflict; design decides visual look and copy. Three stage tabs (`To learn`, `Learning`, `Learned`) with counts; default sort Priority (high first) then Review on date; list row shows title, priority badge, number of resource links and Review on date. |
| KL-05 scope (`U4`) | In scope: offer `"Add as skill"` prompt right after saving stage = `Learned` AND show an `"Add as skill"` action on a `Learned` topic's detail screen while unlinked; pre-fill Skill Name from topic Title and Skill Notes from Learning notes (falling back to What to cover if empty) with Level = `Beginner`; after saving the new skill, topic stays under `Learned` and shows a link to the skill; if the linked skill is soft-deleted, hide the link and restore on Undo; if the topic is later moved back from `Learned` to `Learning` or `To learn`, keep the link stored. |
| Extras (`U6`) | In scope (only where non-conflicting with user stories): Home `"To learn"` row (5th row below Goals, open-book icon, live count, included in Home empty check), Favorite star (list and detail), Filter & sort sheet (Priority, Favorites only, Tags, plus non-conflicting alternative sorts keeping `KL-02.1` as default). Out of scope: in-list search; Settings > Recently Deleted screen ("moves to Recently Deleted" = soft delete + 5-second Undo, as in features `002`–`005`). |
| Detail stage & notes (`U7`) | 3-option stage control (`To learn` / `Learning` / `Learned`) directly on detail saves immediately (and stage is editable in Edit), recording and showing the stage-change date; Learning notes is separate from What to cover, editable directly on detail with a Save button, and pre-fills Skill Notes in `KL-05` (fallback to What to cover if Learning notes is empty). |
| Field, validation & sort rules (`U8`) | Title required, max 80 characters (`"Add a title to save this."`); Priority required (`Low` / `Medium` / `High`, default `Medium`); Review on optional, any calendar date (earliest first, undated last, tie-break most recently updated then most recently added); Resource links optional, blank rows ignored on save, non-empty must be a valid `http://` or `https://` URL with an inline error mentioning both `http://` and `https://`; Source optional, shown on detail; Tags optional, max 8, trimmed and deduplicated ignoring case. |
| Digits | Arabic keeps Western digits (`002` D26, `003` D15, `004` U5, `005` Intake). |

Markers used: **[Design]** behaviour or copy taken from the Claude design; **[Dn]** own decision, listed in *Own Decisions*; **[U#] / [A#]** user or intake decision in `WI-0007` §6; **[`00x` …]** rule of an earlier feature.

## User Scenarios & Testing *(mandatory)*

Scenarios numbered `KL-xx.n` carry the user's acceptance criteria verbatim in meaning. Scenarios numbered `KL-xx.En` add states, edge cases and error paths taken from the design, the intake decisions, earlier features (`001`–`005`) or a marked own decision. Groups `HOME-KL`, `KL-FS` and `KL-FAV` cover the `U6` extras.

### User Story 1 - Add a topic to learn (Priority: P1) · KL-01 (Must, MVP)

As the owner, I want to save something I want to learn with its resources, so that I have a learning backlog.

**Why this priority**: Without adding topics the learning backlog holds nothing.
**Independent Test**: Open `To learn`, tap `"Add topic"`, try to save with an empty title and with an invalid resource link, fix both, add a second valid `http://` link and a blank link row, save, and verify the new topic appears under the `To learn` tab with its fields and valid links only.

**Acceptance Scenarios**:

- **KL-01.1** Given I am on `To learn`, when I tap `"Add topic"`, then a form (`"New topic"`) opens with Title, Source, What to cover, Resource links, Priority, Review on date and Tags; the stage is set to `To learn` (not shown on the new-topic form). [Design, U8]
- **KL-01.2** Given I added a resource link, when it is not a valid `http://` or `https://` URL, then that link row shows an inline error mentioning `http://` and `https://` (`"Enter a link that starts with http:// or https://"`) and nothing is saved. [U8, `002` precedent]
- **KL-01.3** Given Title is empty (or only spaces), when I tap `"Save"`, then nothing is saved and Title shows the inline error `"Add a title to save this."` [U8, Design]
- **KL-01.4** Given the form is valid, when I tap `"Save"`, then the topic is stored under `To learn` and appears in the `To learn` tab. [Design, U5]

Added scenarios:

- **KL-01.E1** Given the `"New topic"` form opens, then Priority is set to `Medium`, Resource links starts with one empty row, and Source, What to cover, Resource links, Review on and Tags are marked optional. [Design, U8]
- **KL-01.E2** Given I fill the form, then: Title stops at 80 characters and shows `"n / 80"`; Priority is chosen with three segments `Low`, `Medium`, `High`; Review on shows `"Select a date"` until picked and offers `"Clear date"` once set, and any calendar date (past, today or future) can be picked; Tags take up to 8 unique tags, one at a time (`"Add a tag"`, `"Add"`, `"Up to 8 tags."`), a leading `#` is dropped, tags are trimmed and compared ignoring case, an empty, duplicate or 9th tag is not added, and each tag can be removed. [Design, U8, `005` D24 precedent]
- **KL-01.E3** Given I work with Resource links, when I tap `"Add another link"`, then a new link input row is appended; when I tap `"Remove link"` on a row while more than one row exists, then that row is removed; when only one row exists and I tap `"Remove link"`, then that row is cleared to empty. Blank or whitespace-only rows are ignored and dropped on save. [Design, U8]
- **KL-01.E4** Given I enter both an `http://` URL (e.g. `http://example.com/guide`) and an `https://` URL (e.g. `https://dart.dev/language/concurrency`), with surrounding spaces, when I tap `"Save"`, then both are trimmed and accepted; given one row has an invalid URL (e.g. `example.com`, `ftp://example.com`, `https://`, or `https://no-host`) while another row is valid, then only the invalid row shows the inline error and nothing is saved. [KL-01.2, U8]
- **KL-01.E5** Given a topic was saved, then I return to the `To learn` list on the `To learn` tab with the `"Saved"` confirmation and the new topic shows in its sorted position. [Design, D1, `004`/`005` precedent]
- **KL-01.E6** Given I typed, picked or changed anything in the new form, when I tap `"Cancel"`, Back or use system back, then I am asked `"Discard your changes?"` (`"What you typed here has not been saved."`, `"Discard"` / `"Keep editing"`); `"Discard"` returns to the list without saving, `"Keep editing"` stays. Given I changed nothing, the form closes without asking. [Design, `002`–`005` precedent]
- **KL-01.E7** Given saving fails because the device is out of storage, then the banner `"Could not save"` / `"This device is out of storage. Free some space, then try again."` with `"Try again"` shows and all entries stay. Any other save failure shows `"Could not save. Try again."` and keeps the entries. Nothing is partially saved. [Design, `002`–`005` precedent]
- **KL-01.E8** Given a save is already running, when I tap `"Save"` again, then no second topic is created and nothing more happens. [D17]
- **KL-01.E9** Given I am filling the form and the app goes to the background or App lock engages, when I come back or unlock, then I return to the form with my entries. Entries are not kept if the app is closed. [D18, AL-04.4]

Form layout [Design]: top bar `<` + `"New topic"` (or `"Edit topic"`); Title (placeholder `"Dart isolates"`, counter `"n / 80"`); Source (placeholder `"Official docs"`); What to cover (multi-line, placeholder `"What to cover"`); Resource links (URL rows with placeholder `"https://"`, `"Remove link"` per row, inline error per invalid row, and `"Add another link"`); Priority (three segments `Low`, `Medium`, `High`); Review on (date picker); Stage (three segments `To learn`, `Learning`, `Learned` — Edit form only, U7); Tags; full-width `"Save"` (or `"Save changes"`) and secondary `"Cancel"`.

---

### User Story 2 - View the learning backlog (Priority: P1) · KL-02 (Must, MVP)

As the owner, I want to see my learning topics by stage, so that I know what to study next.

**Why this priority**: The tabbed list and detail screen are how the owner reviews the backlog and chooses what to study next.
**Independent Test**: Create topics across all three stages with High, Medium and Low priorities, dated and undated Review on dates, and 0, 1 and 3 resource links; open `To learn` and verify the three tabs, counts, default sorting, row anatomy, empty tab state, and opening a topic's detail screen.

**Acceptance Scenarios**:

- **KL-02.1** Given I have topics, when I open `To learn`, then I see tabs `To learn`, `Learning` and `Learned`, each with its count; the `To learn` tab is selected by default, and each tab is sorted by priority (High, then Medium, then Low), then by Review on date (earliest first, undated last). [U5, U8, D1]
- **KL-02.2** Given a topic is listed, when I look at its row, then it shows the title, a priority badge, the number of resource links and the Review on date. [U5, Design, D3]

Added scenarios:

- **KL-02.E1** Given two topics in the same tab have the same priority and the same Review on date (or both have no Review on date), then the most recently updated topic comes first; if still tied, the most recently added topic comes first. [U8]
- **KL-02.E2** Given a row is shown, then: the title stays on one line with an ellipsis; the metadata line shows the resource-link count (`"0 links"`, `"1 link"`, `"N links"`) and the formatted Review on date (or `"No review date"` when unset); below it sits the priority badge (`High` warning style, `Medium` outline style, `Low` neutral style) plus up to 2 tag pills and a `"+N"` pill when more than 2 tags exist; on the trailing side sits the favorite star. Source is shown on the detail screen rather than repeated on the row. [Design, U5, U6, U8, D3]
- **KL-02.E3** Given I have no topics at all, when I open `To learn`, then the tabs show 0 and I see `"$ ls learning/ → 0"`, `"No topics yet"`, `"Add the first thing you want to learn."` with `"Add topic"`; `"Filter and sort"` is not shown. [Design, `004` GO-03.E3 precedent]
- **KL-02.E4** Given I have topics in other tabs but none in the selected tab, then the tab shows `"{Stage} · 0"` and `"Add the first thing you want to learn."` (even if filters are active). [Design, D2, `004` D10 precedent]
- **KL-02.E5** Given topics are still being read, then loading placeholders show and `"Add topic"` is not offered yet. [Design, `004`/`005` precedent]
- **KL-02.E6** Given topics cannot be read, then I see `"Could not open your memories"`, `"Something went wrong while reading this device. Try again, or reset the app if it keeps happening."`, `"Try again"` and `"Reset app"` (which asks first); the empty state is never shown for a read failure. [Design, `002`–`005` precedent]
- **KL-02.E7** Given I tap a topic row, then its detail screen opens showing: top bar `<` + `"To learn"` with star, Edit and Delete; priority badge + `"To learn"` caption; full wrapping title; tags (if any); a card with `// Source` (or `"—"`), `// Priority` and `// Review on` (formatted date, or `"—"`); `// Stage` with the 3-option stage control and stage-change date (once changed); `// Linked skill` (when linked to a visible skill) or `"Add as skill"` (when `Learned` and unlinked); `// Resource links` (when at least one link exists); `// What to cover` (when filled); and `// Learning notes` with its editable text area and `"Save notes"` button. [Design, U4, U5, U7, D7, D8]
- **KL-02.E8** Given a topic's detail is still being read, then a loading placeholder shows; given it cannot be read, then the read error of `KL-02.E6` shows. [`004`/`005` precedent]
- **KL-02.E9** Given the topic no longer exists (deleted, or erased by Reset) when its detail screen opens, then I see `"This item is gone"`, `"It may have been deleted. Go back to the list."` and `"Back to list"`, which opens the `To learn` list. [Design, `004`/`005` precedent]
- **KL-02.E10** Given I go back from a topic's detail screen, then the `To learn` list shows on the same selected tab with the same filters and sort. [D5, `004`/`005` precedent]
- **KL-02.E11** Given the list, tabs, counts and Home, then deleted topics are never counted or shown. [U6, FR-006]

Screen layout [Design, U5, U6]: top bar `<` + `"To learn"`; `$ ls learning/` heading (localized title in Arabic); subtitle `"Knowledge you want to learn, one topic at a time."`; full-width `"Add topic"`; `"Filter and sort"` (when there are topics); active filter/sort chips; three stage tabs (`To learn`, `Learning`, `Learned`) with counts; topic rows or the matching state.

---

### User Story 3 - Track learning progress (Priority: P1) · KL-03 (Must, MVP)

As the owner, I want to move a topic through To learn, Learning and Learned and keep notes, so that I can see what I have learned.

**Why this priority**: Moving topics through stages, recording notes, and opening study resources is the core study loop.
**Independent Test**: Open a topic in `To learn`, change its stage to `Learning` on the detail screen and verify the stage-change date appears and the topic moved tabs; type learning notes and save; tap a resource link to open it in the device browser; restart the app and verify stage, stage-change date and learning notes persisted.

**Acceptance Scenarios**:

- **KL-03.1** Given I am on a topic's detail screen, when I change its stage (`To learn`, `Learning` or `Learned`), then it saves immediately, moves to the matching tab, and the date of the change is recorded and shown. [U7, D7]
- **KL-03.2** Given I am on a topic's detail screen, when I add or edit learning notes and tap `"Save notes"`, then the learning notes are stored with the topic separately from `What to cover`. [U7, D8]
- **KL-03.3** Given the topic has resource links, when I tap one, then its full URL opens in the device browser. [Design]

Added scenarios:

- **KL-03.E1** Given a newly created topic whose stage has not yet been changed, when I view its detail screen, then `To learn` is selected and no stage-change date caption is shown yet; as soon as I change its stage (e.g. to `Learning`), then `"Stage updated {date}"` shows with today's formatted date and `Updated at` is set to now. Changing stage again updates that date to the latest change date. [U7, D7, D16]
- **KL-03.E2** Given I tap the stage segment that is already selected, then nothing is saved and `Updated at` and the stage-change date do not change. [D7]
- **KL-03.E3** Given saving a stage change fails, then the stage control reverts to the previously saved stage and `"Could not save. Try again."` shows. [`004` GO-04.E7 precedent]
- **KL-03.E4** Given I have unsaved edits in the Learning notes box, when I change the topic's stage, then the stage saves immediately and my typed text in the Learning notes box stays intact (not overwritten or discarded). [D8]
- **KL-03.E5** Given the Learning notes text matches the saved learning notes, then `"Save notes"` is disabled; when I edit the text so it differs (including clearing previously saved notes), then `"Save notes"` is enabled; when I tap `"Save notes"`, then the trimmed learning notes are stored (empty if cleared), `Updated at` is set to now, `"Saved"` confirmation shows, and `"Save notes"` disables again. [U7, D8, D16]
- **KL-03.E6** Given I have unsaved edits in the Learning notes box, when I tap Back (or system back), Edit, or `"Add as skill"`, then I am asked `"Discard your changes?"` (`"What you typed here has not been saved."`, `"Discard"` / `"Keep editing"`); `"Discard"` leaves the detail screen without saving the notes, `"Keep editing"` stays with my typed notes. [D8]
- **KL-03.E7** Given saving learning notes fails because the device is out of storage, then the storage-full message (`"Could not save"` / `"This device is out of storage. Free some space, then try again."` with `"Try again"`) shows and my typed notes stay; any other save failure shows `"Could not save. Try again."` and keeps my typed notes. [D8, `002`–`005` precedent]
- **KL-03.E8** Given a topic has resource links, then each row displays the URL without its `http://` or `https://` prefix (single line with ellipsis, left-to-right) and tapping it launches the full stored URL in the device's external browser; if the device cannot open the link, then `"Could not open the link."` shows. [Design, `002`/`003` precedent]
- **KL-03.E9** Given I am editing learning notes on the detail screen and the app goes to the background or App lock engages, when I come back or unlock, then my unsaved learning notes remain in the box. Unsaved notes are not kept if the app is closed. [D18, AL-04.4]
- **KL-03.E10** Given a stage change or notes save is already running, when I tap again, then the repeated tap is ignored. [D17]

---

### User Story 4 - Edit or delete a topic (Priority: P1) · KL-04 (Must, MVP)

As the owner, I want to edit or delete a learning topic, so that the backlog stays current.

**Why this priority**: Topics, resources and priorities evolve over time, and finished or obsolete topics need safe removal.
**Independent Test**: Open a topic, tap Edit, change title, links, priority and stage, save and verify changes and Updated at; leave Edit with unsaved changes to verify Discard; then delete the topic, verify tab counts and Home count drop, tap Undo within 5 seconds to verify full restoration, delete again and wait 5 seconds.

**Acceptance Scenarios**:

- **KL-04.1** Given I am on a topic's detail screen, when I tap Edit, change fields and tap `"Save changes"`, then the changes are stored and `Updated at` is set to now. [Design]
- **KL-04.2** Given I am on a topic's detail screen, when I tap Delete and confirm, then the topic moves to Recently Deleted; an `"Undo"` option shows for 5 seconds. [Design, U6]

Added scenarios (Edit):

- **KL-04.E1** Given the Edit form (`"Edit topic"`) opens, then it is pre-filled with the topic's Title, Source, What to cover, Resource links (or one empty row if none), Priority, Review on date, Stage (`To learn`, `Learning`, `Learned`) and Tags. Learning notes stay on the detail screen and are preserved unchanged when Edit is saved. [Design, U7, D6]
- **KL-04.E2** Given I changed nothing in the Edit form, when I tap Back, `"Cancel"` or `"Save changes"`, then the form closes to the detail screen without asking and `Updated at` does not change. [D16, `004`/`005` precedent]
- **KL-04.E3** Given I changed fields in the Edit form, when I tap Back, `"Cancel"` or system back without saving, then I am asked `"Discard your changes?"` (`"Discard"` / `"Keep editing"`); `"Keep editing"` stays with my edits, `"Discard"` returns to the detail screen with the saved topic unchanged. [Design]
- **KL-04.E4** Given I cleared Title or entered an invalid resource link in Edit, when I tap `"Save changes"`, then the matching inline error (`"Add a title to save this."` or `"Enter a link that starts with http:// or https://"`) shows and nothing is saved. [KL-01.2, KL-01.3, U8]
- **KL-04.E5** Given I change the topic's Stage in the Edit form and tap `"Save changes"`, then the stage-change date is set to now; given I did not change Stage in Edit, then the existing stage-change date is kept unchanged. [U7, D7]
- **KL-04.E6** Given saving changes fails, then the error of `KL-01.E7` shows, the form keeps my entries and the stored topic is unchanged. [`002`–`005` precedent]
- **KL-04.E7** Given changes were saved, then I return to the detail screen with the `"Saved"` confirmation; if Priority, Review on date or Stage changed, the list reflects the topic's new tab and sorted position; if Stage changed to `Learned` and the topic has no visible linked skill, `KL-05.1` offers `"Add as skill"`. [Design, U4, D10]
- **KL-04.E8** Given the topic was deleted or the app was reset while the Edit form was open, when I save, then I see `"This item is gone"`, `"It may have been deleted. Go back to the list."` and `"Back to list"`. [Design, `004`/`005` precedent]

Added scenarios (Delete & Undo):

- **KL-04.E9** Given I tap Delete on a topic's detail screen, then the dialog `"Move to Recently Deleted?"` with `"You can undo this for 5 seconds right after deleting."`, `"Move to Recently Deleted"` (destructive) and `"Cancel"` opens; `"Cancel"` or dismissing deletes nothing. [Design, `002` D19]
- **KL-04.E10** Given I confirm delete, then I return to the `To learn` list, the topic is no longer in its tab, tab counts and Home's `"To learn"` count drop at once, any linked skill in Skills remains completely unchanged, and `"Moved to Recently Deleted"` with `"Undo"` shows for 5 seconds. [Design, D14, U4]
- **KL-04.E11** Given I tap `"Undo"` within 5 seconds, then the topic comes back unchanged (title, source, what to cover, resource links in order, priority, review on date, stage, stage-change date, learning notes, tags, favorite, linked skill reference if still visible, created and updated dates) and its detail screen opens. [D14, `002`/`004`/`005` precedent]
- **KL-04.E12** Given 5 seconds pass without Undo, then the Undo option goes away; the topic stays stored as deleted and is not shown anywhere in this release. [U6]
- **KL-04.E13** Given another item (in any area) is deleted while Undo is showing, then the new Undo replaces the earlier one. The 5 seconds keep running across screens and while the app is locked (Undo is hidden behind the lock screen; it is still offered after unlocking if time is left). [D14, `003`–`005` precedent]
- **KL-04.E14** Given the delete or the Undo cannot be saved, then `"Could not save. Try again."` shows and the topic stays where it was; after a failed Undo, Undo is offered again for 5 seconds. [`002` D31]
- **KL-04.E15** Given Undo is showing, when the app is reset (`"Reset app"` or `"Reset the app"`), then everything is erased, including the deleted topic, and the Undo option disappears. [D14, `004`/`005` precedent]
- **KL-04.E16** Given I delete the last topic, then the list shows the empty state of `KL-02.E3` with the Undo option. Given Delete or Undo was tapped and is still running, repeated taps do nothing. [Design, D17]

---

### User Story 5 - To learn on Home (Priority: P1) · U6

As the owner, I want to reach `To learn` and see how many topics I have from Home.

**Why this priority**: Home is the entry point; without the row `To learn` cannot be reached.
**Independent Test**: Check the `"To learn"` row below `"Goals"` with counts 0 / 1 / N, verify Home's `"Nothing here yet"` state hides when only a learning topic exists, and verify the count updates after delete and Undo.

**Acceptance Scenarios**:

- **HOME-KL.1** Given I am on Home, then a `"To learn"` row with an open-book icon shows directly below `"Goals"` (area order: `Certificates`, `Notes`, `Skills`, `Goals`, `To learn`) with its live non-deleted count (`"No items yet"`, `"1 item"`, `"N items"`); tapping it opens `To learn` on the `To learn` tab with the default sort and no filters. [U6, Design, D1, D5]
- **HOME-KL.2** Given at least one non-deleted certificate, note, skill, goal or learning topic exists, then Home's `"Nothing here yet"` state is hidden; it shows only when all five areas are 0. [U6, D15]
- **HOME-KL.3** Given a topic is added, deleted or restored with Undo, then Home's `"To learn"` count reflects the change at once. [D14]
- **HOME-KL.4** Given Home counts are still loading, then loading placeholders show; given stored data cannot be read, then Home shows the read error of `KL-02.E6`. [`003`–`005` precedent]

---

### User Story 6 - Turn a learned topic into a skill (Priority: P3) · KL-05 (Could, Release 3; included per U4)

As the owner, I want to turn a learned topic into a skill, so that my skills list grows as I learn.

**Why this priority**: Bridges completed learning topics into the Skills area once the MVP learning backlog is working.
**Independent Test**: Move a topic with Learning notes to `Learned`, accept `"Add as skill"` from the prompt, verify Name, Notes and Level = `Beginner` are pre-filled, save the skill, verify the topic stays under `Learned` with a tappable link to the skill; repeat on a second topic with empty Learning notes and non-empty `What to cover` by dismissing the prompt and using the detail screen's `"Add as skill"` button; soft-delete the linked skill in Skills and verify the link hides and returns on Undo; move a linked topic back to `Learning` and verify the link stays stored.

**Acceptance Scenarios**:

- **KL-05.1** Given I set a topic's stage to `Learned` (on detail or in Edit) and the topic has no visible linked skill, when it is saved, then I am offered `"Add as skill"` (`"Add as a skill?"` dialog with `"Add as skill"` and `"Not now"`). [U4, D10]
- **KL-05.2** Given I tap `"Add as skill"` (from the prompt or from the `Learned` topic's detail screen), when the `"New skill"` form opens, then Name is pre-filled from the topic's Title, Notes is pre-filled from the topic's Learning notes (falling back to What to cover if Learning notes is empty), and Level defaults to `Beginner`. [U4, U7, D12]
- **KL-05.3** Given I save the new skill, when it is stored, then I return to the topic's detail screen; the topic stays under `Learned` and shows a link to the skill under `// Linked skill`, and tapping the link opens that skill's detail screen. [U4, D11]

Added scenarios:

- **KL-05.E1** Given the `"Add as a skill?"` prompt shows, when I tap `"Not now"` or dismiss it, then no skill is created, the topic stays under `Learned`, and an `"Add as skill"` button shows on its detail screen so I can convert it later. [U4, D10]
- **KL-05.E2** Given a topic is in `To learn` or `Learning` and has no visible linked skill, then neither the `"Add as skill"` prompt nor the `"Add as skill"` button is shown. [U4, D10]
- **KL-05.E3** Given the pre-filled `"New skill"` form opens from a topic, then I can edit any field before saving; all existing Skills rules apply (empty Name error, 80-character limit, duplicate skill name warning, storage-full / save error handling). If I tap `"Cancel"` or Back without editing anything in the pre-filled form, it returns to the topic detail without asking `"Discard your changes?"`; if I edited any field, it asks `"Discard your changes?"`. [D12, `005` SK-01]
- **KL-05.E4** Given a skill with the same name already exists when I tap `"Save"` on the pre-filled `"New skill"` form, then the Skills duplicate warning shows: tapping `"Save anyway"` creates the new skill and links it to the topic; tapping `"Open existing skill"` (and confirming Discard) closes the form without linking and opens the existing skill. [D12, `005` SK-01.3]
- **KL-05.E5** Given a topic has a visible linked skill, then the detail screen's `// Linked skill` row shows the skill's current name and level (updates if the skill is edited in Skills); tapping it opens that skill's detail screen, and Back returns to the topic's detail screen. While a visible link exists, `"Add as skill"` is not shown. [U4, D11]
- **KL-05.E6** Given a linked skill is soft-deleted in Skills, when I view the topic's detail screen, then the skill link is hidden, the topic's other fields and `Updated at` stay unchanged, and (if the topic is `Learned`) `"Add as skill"` is offered again. [U4, D11, D13]
- **KL-05.E7** Given a linked skill is soft-deleted in Skills and I tap `"Undo"` on that skill within 5 seconds (before linking a different skill to the topic), then the link shows again on the topic's detail screen. [U4, D11]
- **KL-05.E8** Given a linked skill was deleted or erased right before I tap its link on the topic's detail screen, then Skills shows `"This item is gone"` as Skills already does. [`005` SK-02.E11 precedent]
- **KL-05.E9** Given a topic with a linked skill is later moved back from `Learned` to `Learning` or `To learn`, then the link stays stored and remains visible while the skill is not deleted; if the topic is later moved back to `Learned`, `"Add as a skill?"` is not offered again. [U4, D10, D11]
- **KL-05.E10** Given the new skill is saved from `KL-05` but storing the link on the topic fails, then the new skill remains saved in Skills, `"Could not save. Try again."` shows, and the topic stays unlinked; given the topic itself was deleted or reset before returning, then the topic detail shows `"This item is gone"` while the new skill stays saved. [D12]
- **KL-05.E11** Given a topic with empty Learning notes and empty `What to cover`, when I tap `"Add as skill"`, then the skill's Notes field opens empty. [U7]

---

### User Story 7 - Filter and sort topics (Priority: P3) · U6

As the owner, I want to narrow the current stage tab by priority, favorites or tags, or temporarily change the sort order.

**Why this priority**: Helpful once a stage tab grows; not required for the core learning backlog.
**Independent Test**: With topics at High, Medium and Low priorities, some starred, several tags in mixed letter case, and dated/undated review dates, filter by priority, favorites and tags, try each of the four sort orders, switch tabs, check active chips and no-matches state, and clear all.

**Acceptance Scenarios**:

- **KL-FS.1** Given I open `"Filter and sort"`, then a sheet shows `// Sort by` with `"Priority, then review date"` (default), `"Review date"`, `"Title A to Z"` and `"Recently updated"`; a `"Favorites only"` switch; `// Priority` with chips `Low`, `Medium`, `High`; `// Tags` with every tag used by non-deleted topics as `"#tag"` chips (case variants merged into one chip using the spelling of the most recently updated topic using that tag, hidden when no non-deleted topic has a tag); `"Show N"` (N = topics that match in the selected tab) and `"Clear all"`. [Design, U6, U8, D4, `005` D24 precedent]
- **KL-FS.2** Given I select priorities, then only topics at any of the selected priorities are shown; given I select tags, then only topics with any of the selected tags (ignoring case) are shown; with `"Favorites only"` on, only starred topics are shown; the three filter groups combine (all active groups must match). [Design, U6]
- **KL-FS.3** Given a non-default sort is chosen, then topics in the selected tab are ordered by:
  - `"Review date"`: earliest Review on date first, undated last; ties broken by priority (High first), then most recently updated, then most recently added.
  - `"Title A to Z"`: alphabetical in the app language's order, ignoring case; ties broken by most recently updated, then most recently added.
  - `"Recently updated"`: most recently updated first; ties broken by most recently added.
  Choosing `"Priority, then review date"` restores the `KL-02.1` default sort. [Design, U6, U8, D4]
- **KL-FS.4** Given any filter or a non-default sort is active, then the button reads `"Filter and sort (N)"` and a chip per active filter or non-default sort (`"Favorites only"`, `"High"`, `"#tag"`, `"Sort by: Review date"`) shows above the tabs, each with `"Remove filter"`, plus `"Clear all"`. [Design, U6]
- **KL-FS.5** Given the filters match no topic in a tab that has topics, then I see `"No matches"`, `"Nothing in this list matches those filters. Try fewer filters."` and `"Clear all"`, which clears every filter and resets the sort to `"Priority, then review date"`. [Design, D5, `005` D23 precedent]
- **KL-FS.6** Given I switch stage tabs, then the active filters and sort remain applied; tab counts always show all non-deleted topics in each stage, ignoring filters. [Design, D5, `004` GO-SF.7 precedent]
- **KL-FS.7** Given I leave `To learn` and open it again from Home, then the selected tab (`To learn`), filters (none) and sort (`"Priority, then review date"`) are back to their defaults. [Design, D1, D5]

---

### User Story 8 - Favorite topics (Priority: P3) · U6

As the owner, I want to star learning topics that matter most.

**Why this priority**: Supports marking priority items and the `"Favorites only"` filter; not needed for the core backlog.
**Independent Test**: Star a topic on the list, check its detail screen, unstar from detail, restart the app, and verify `Updated at` and the list order did not change.

**Acceptance Scenarios**:

- **KL-FAV.1** Given I tap the star on a list row or the detail screen, then the topic is starred or unstarred at once (`"Add to favorites"` / `"Remove from favorites"`), the change is kept after restart and shows everywhere the topic appears. [Design, U6]
- **KL-FAV.2** Given I toggle the star, then `Updated at` does not change, the list does not reorder and (from a list row) the detail screen does not open. [D16, `003` D1, `004` A7, `005` SK-FAV.2]
- **KL-FAV.3** Given saving the star fails, then the star reverts and `"Could not save. Try again."` shows. [`003`–`005` precedent]

---

### Edge Cases

- **Offline**: Not applicable as a risk for storing/viewing/editing/deleting topics or converting to a skill; everything is device-only and works offline. Tapping an external resource link (`KL-03.3`) hands off to the device browser, which handles connectivity itself.
- **Empty**: `KL-02.E3` (no topics at all), `KL-02.E4` (empty stage tab), `KL-FS.5` (no matches in a non-empty tab), `KL-04.E16` (last topic deleted), `HOME-KL.2` (all five areas 0), missing Source / Review on shown as `"—"` on detail and `"No review date"` on rows, 0 resource links hides `// Resource links` on detail and shows `"0 links"` on rows, empty `What to cover` hides `// What to cover` on detail, empty Learning notes shows the input with placeholder on detail.
- **Loading**: list, detail and Home placeholders (`KL-02.E5`, `KL-02.E8`, `HOME-KL.4`).
- **Errors**: read failure on list, detail and Home (`KL-02.E6`, `KL-02.E8`, `HOME-KL.4`), out-of-storage and generic save failure with `"Try again"` on form (`KL-01.E7`, `KL-04.E6`) and learning notes (`KL-03.E7`), stage save failure (`KL-03.E3`), star save failure (`KL-FAV.3`), delete / Undo failure (`KL-04.E14`), link launch failure (`KL-03.E8`), link-to-skill failure (`KL-05.E10`).
- **Storage full**: `KL-01.E7` and `KL-03.E7` show the out-of-storage message with `"Try again"`, keep user entries, and never partially save (a topic is never saved without its resource links and tags).
- **Item gone**: a topic deleted or erased by Reset while its detail or Edit form is open shows `"This item is gone"` with `"Back to list"` (`KL-02.E9`, `KL-04.E8`, `KL-05.E10`); a linked skill gone at tap uses Skills' `"This item is gone"` screen (`KL-05.E8`).
- **Soft-deleted linked skill**: link is hidden on the topic while the skill is deleted, restored if the skill's Undo is tapped within 5 seconds (unless a new skill was already linked), and never shown again after 5 seconds; topic fields and `Updated at` stay unchanged (`KL-05.E6`, `KL-05.E7`, U4).
- **Moving back from Learned**: moving a linked topic from `Learned` back to `Learning` or `To learn` keeps the link stored and visible, and moving back to `Learned` does not re-prompt `"Add as skill"` (`KL-05.E9`, U4).
- **Unsaved learning notes on detail**: preserved when stage is toggled; prompts `"Discard your changes?"` when leaving via Back, Edit or `"Add as skill"` (`KL-03.E4`, `KL-03.E6`).
- **App lock**: all `To learn` screens, sheets, dialogs and the Undo bar are hidden when App lock engages and in the app switcher; unlocking returns to the same screen with form entries and unsaved learning notes preserved (`KL-01.E9`, `KL-03.E9`, `KL-04.E13`, AL-04.4, AL-04.5).
- **App closed**: unsaved form entries and unsaved learning notes are lost (`D18`); a topic deleted just before closing stays deleted and Undo is not offered again after restart.
- **Permission denied**: not applicable; `To learn` needs no device permission.
- **Guest vs signed-in**: not applicable; the app has no accounts.
- **Reset**: `"Reset app"` and `"Reset the app"` erase all learning topics, resource links and topic tags, including deleted topics (`FR-008`, `KL-04.E15`).
- **Boundaries**: Title 1–80 characters (spaces-only counts as empty); arbitrary number of resource links, blank rows ignored on save, every non-empty link validated for `http://` or `https://`; Review on allows any calendar date (past, today, future); up to 8 unique tags ignoring case; long titles, sources, URLs, `What to cover` and `Learning notes` wrap on detail/form and truncate cleanly on one line in rows without overflow.
- **Repeated taps**: Save, Save changes, Save notes, stage change, Delete, Undo and `"Add as skill"` ignore repeated taps while running (`D17`).
- **UI matrix**: Light and Dark × English (LTR) and Arabic (RTL), small screen width (320 px) and large text (2.0×), with no clipping, overlap, horizontal overflow or unthemed surfaces. In Arabic the stage tabs, segmented controls, back arrow, chevrons, filter chips and Undo timer bar follow right-to-left; URLs stay left-to-right; star, edit, delete, link and external-link icons do not mirror. Arabic uses Western digits (`0–9`) in counts, link counts, counters (`n / 80`) and dates, and Arabic month names (`يناير` … `ديسمبر`) (`002` D26). Arabic plural forms for link counts follow `D9`. Mixed Arabic and English text in titles, sources, notes, tags and linked skill names renders in its own direction.

## Requirements *(mandatory)*

### Functional Requirements

The scenario IDs above (`KL-01`–`KL-05`, `HOME-KL`, `KL-FS`, `KL-FAV`) are the functional requirements, plus:

- **FR-001** (KL-01.1, U7, U8) Topic fields:

| Field | Required | Rules |
|---|---|---|
| Title | Yes | 1–80 characters; spaces only counts as empty (`KL-01.3`). |
| Source | No | Single-line free text; shown on detail (`U8`). |
| What to cover | No | Multi-line plain text; separate from Learning notes (`U7`). |
| Resource links | No | Ordered list of URLs; blank rows ignored on save; each non-empty entry must be a valid `http://` or `https://` URL (`KL-01.2`, `U8`). |
| Priority | Yes | `Low`, `Medium` or `High`; default `Medium` (`U8`). |
| Review on | No | Any calendar date (past, today or future) (`U8`). |
| Stage | Yes | `To learn`, `Learning` or `Learned`; new topics start in `To learn` (`KL-01.1`); changed directly on detail or in Edit (`U7`). |
| Stage-change date | System | Empty on creation; set to now whenever Stage changes (`KL-03.1`, `U7`, `D7`). |
| Learning notes | No | Multi-line plain text, separate from What to cover; edited and saved directly on detail (`KL-03.2`, `U7`, `D8`). |
| Tags | No | 0–8 unique tags, trimmed, deduplicated ignoring case (`U8`, `005` D24). |
| Linked skill | No | At most one skill created via `KL-05`; shown only while that skill is not deleted; kept stored if topic leaves `Learned` (`U4`, `D11`). |
| Favorite | No | Off by default (`U6`). |
| Created at, Updated at | System | `Updated at` follows `D16`. |

- **FR-002** (KL-02.1, U5, U8) Stage tabs and default sorting: the list partitions non-deleted topics into three tabs (`To learn`, `Learning`, `Learned`) with counts; default sort inside each tab is Priority (`High`, `Medium`, `Low`), then Review on date (earliest first, undated last), then most recently updated, then most recently added.
- **FR-003** (KL-01.2, KL-03.3, U8) Resource links: non-empty links must be valid `http://` or `https://` URLs; blank rows are ignored on save; tapping a saved link on detail opens the full URL in the device browser.
- **FR-004** (KL-05, U4) Topic-to-skill conversion: setting stage to `Learned` when unlinked offers `"Add as skill"` and shows `"Add as skill"` on detail while `Learned` and unlinked; opens `"New skill"` pre-filled with Name = Title, Notes = Learning notes (or What to cover if empty), Level = `Beginner`; saving the skill stores the link on the topic. Deleting the skill hides the link (restored by skill Undo) without modifying the topic; deleting the topic leaves the skill unchanged; moving the topic out of `Learned` keeps the link stored.
- **FR-005** (U3) Topics, their resource links, tags and skill reference are permanent records stored on the device with the app's other local data and survive restarts and updates. No account, sign-in, backend, remote API or new device permission is added.
- **FR-006** (KL-04.2, U6) Deleted topics are kept on the device marked as deleted, hidden from tabs, counts, filters, Home and detail; nothing erases them automatically in this release.
- **FR-007** (AL-04.1, AL-04.4, AL-04.5) All `To learn` screens, sheets, dialogs and Undo bars are hidden when App lock engages and in the app switcher; unlocking returns to the screen that was open.
- **FR-008** (AL-06.3, existing Reset) `"Reset the app"` and `"Reset app"` also erase all learning topics, resource links and topic tags, including deleted topics.
- **FR-009** (`003` FR-006, `004` FR-008, `005` FR-009 precedent) Device backup includes learning topics, resource links and tags with the other stored items; App lock data stays excluded.
- **FR-010** (`001` FR-003) Every user-facing string exists in English and Arabic, using the design's wording unless an approved decision below changes it, with Western digits in Arabic.
- **FR-011** (U6) Home shows the `"To learn"` row below `"Goals"` (5th row) with its live non-deleted count and includes it in the Home empty check (`HOME-KL`).
- **FR-012** (D13) The Skills feature keeps its existing detail and delete behaviour: a skill's detail screen does not list source learning topics, and deleting a skill does not warn about learning-topic links. Only the `"New skill"` flow gains optional pre-fill and created-skill link handoff for `KL-05`.

### Key Entities *(include if feature involves data)*

- **Learning topic**: identity, title, source, what to cover, priority (`Low`, `Medium`, `High`), review on date, stage (`To learn`, `Learning`, `Learned`), stage-change date, learning notes, favorite, linked skill reference (optional, at most one), created at, updated at, deleted marker and deleted at.
- **Resource link**: belongs to one learning topic; validated `http://` or `https://` URL and display order. Deleted and restored with its topic.
- **Topic tag**: a short label on a learning topic, unique per topic ignoring case (0–8); the set of tags on non-deleted topics feeds the Tag filter.
- **Skill** (existing, `005`): created via the pre-filled `"New skill"` flow in `KL-05` and read (name, level, deleted marker) to show the `// Linked skill` row on the topic detail screen.

### Out of Scope

- In-list search in `To learn` and global `"Search everything"` (U6).
- `Settings > Recently Deleted` screen, restoring after the 5-second Undo, 30-day expiry and its wording (U6, `002` D19).
- Swipe-to-delete and multi-select delete on the `To learn` list (not in the stories or design).
- Unsaved-form or unsaved-learning-notes drafts that survive closing the app (`D18`).
- Showing source learning topics on a skill's detail screen, or linking an existing skill without creating a new one (not in `KL-05` or design).
- Reminders or notifications for Review on dates (not in stories or design).
- Home Quick Add / Add tab, Home `"Favorites"`, `"Certificates expiring soon"` and `"Recently updated"` sections (not chosen in U6).
- Backend, sync, sharing or exporting learning topics.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The owner can open `To learn` from Home, add a topic with a title, priority, review date and two resource links, and save it in under 45 seconds.
- **SC-002**: 100% of saved topics keep every field, resource links in order, stage, stage-change date, learning notes, tags, favorite and linked skill reference after closing and reopening the app.
- **SC-003**: Every non-deleted topic appears in exactly one stage tab matching its stage; every tab count equals all non-deleted topics in that stage; default order inside every tab strictly follows Priority (`High` → `Medium` → `Low`), then Review on date (earliest first, undated last), then most recently updated.
- **SC-004**: 100% of invalid resource link entries are rejected with an inline error mentioning `http://` and `https://`, while valid `http://` and `https://` URLs save cleanly and blank link rows are dropped.
- **SC-005**: 100% of stage changes on detail save immediately, record and display the change date, and move the topic to the matching tab; 100% of saved learning notes persist independently of `What to cover`.
- **SC-006**: 100% of topic deletes can be undone within 5 seconds with all topic data and links intact; any linked skill in Skills remains untouched.
- **SC-007**: Turning a `Learned` topic into a skill pre-fills Name, Notes (Learning notes with `What to cover` fallback) and Level = `Beginner`, links the created skill to the topic on save, hides the link when the skill is soft-deleted and restores it on skill Undo, and keeps the link stored if the topic leaves `Learned`.
- **SC-008**: No failed save, invalid title, invalid URL or dismissed dialog changes a stored topic or skill.
- **SC-009**: All `To learn` screens, sheets and dialogs render without clipping, overlap, overflow or unthemed surfaces in Light and Dark × English (LTR) and Arabic (RTL), at 320 px narrow width and 2.0× text scale.
- **SC-010**: Every non-browser scenario passes with the device offline.

## Own Decisions *(for the user checkpoint)*

| ID | Decision | Why / alternatives |
|---|---|---|
| D1 | **Default selected tab**: opening `To learn` from Home selects the `To learn` tab (first tab in `KL-02.1`: `To learn`, `Learning`, `Learned`). After saving a new topic, the list shows the `To learn` tab. | `KL-02.1` puts `To learn` first and `KL-01.4` adds new topics there. |
| D2 | **Empty tab vs no-matches**: a stage tab with 0 topics shows `"{Stage} · 0"` and `"Add the first thing you want to learn."` even when filters are active; `"No matches"` shows only when the tab has topics that filters exclude. | Same clean distinction as `004-goals` D10. |
| D3 | **Row metadata**: each list row shows `"{link count} · {Review on date or 'No review date'}"` (e.g. `"2 links · 10 Dec 2026"` or `"0 links · No review date"`), plus Title, Priority badge, up to 2 tags + `"+N"` and favorite star. Source is shown on the detail screen only. | Satisfies `KL-02.2` explicitly even with 0 links or no review date; keeps rows uncluttered (`U8` places Source on detail; mirrors `005` D8). |
| D4 | **Sort options in Filter & sort**: four sorts — `"Priority, then review date"` (default, `KL-02.1`), `"Review date"` (earliest first, undated last; tie: priority high→low, updated, added), `"Title A to Z"` (locale collation; tie: updated, added) and `"Recently updated"` (tie: added). | Keeps `KL-02.1` as default while preserving the design's three alternative sorts without conflict (`U6`). |
| D5 | **List state lifetime & tab counts**: active filters and sort stay active across stage tab switches and detail round-trips, and reset (along with selected tab → `To learn`) when `To learn` is opened from Home. Tab counts always show all non-deleted topics per stage. `"No matches"` uses the search-free wording from `005-skills`. | Matches `004` D12 / `GO-SF.7` and `005` D17 / D23. |
| D6 | **Learning notes on detail only**: the Edit form edits the `KL-01.1` fields plus Stage (`U7`); Learning notes is edited only on the detail screen and preserved untouched when saving Edit. | Avoids duplicating Learning notes alongside `What to cover` in the form; matches `U7`. |
| D7 | **Stage-change date display**: empty on topic creation (caption hidden); set to now and displayed as `"Stage updated {date}"` below the stage control whenever stage is changed (via detail or Edit). Tapping the already-selected stage is a no-op; editing other fields without changing Stage preserves the existing stage-change date. | Matches `KL-03.1` ("when I change its stage … the date of the change is recorded") and `U7`. |
| D8 | **Learning notes UX on detail**: `// Learning notes` shows a multi-line input and a `"Save notes"` button enabled only when text differs from saved notes. Changing Stage preserves unsaved notes text. Leaving detail (Back, Edit, `"Add as skill"`) with unsaved notes asks `"Discard your changes?"`. | Prevents accidental loss of typed notes without interfering with instant stage switching. |
| D9 | **Arabic link-count forms**: `0 روابط`, `رابط واحد`, `رابطان`, `3–10 روابط`, `11–99 رابطًا`, `100+ رابط` (Western digits). | Correct Arabic plural agreement, matching `004` days and `005` years (D22). |
| D10 | **KL-05 prompt dialog & re-prompt rule**: changing Stage to `Learned` (on detail or Edit) when no visible linked skill exists opens `"Add as a skill?"` (`"Add as skill"` / `"Not now"`). Dismissing keeps `"Add as skill"` available on detail while `Learned` and unlinked. Not offered when a visible linked skill already exists (including if moved out of `Learned` and back). | No design exists for `KL-05`; follows `004` D2 dialog pattern and `U4`. |
| D11 | **Linked skill display & cardinality**: at most one linked skill per topic. Shown under `// Linked skill` (name + level, tappable to open skill detail) whenever the linked skill is not deleted, including if the topic moved back from `Learned` (`U4`). While the linked skill is soft-deleted, the link hides (and a `Learned` topic shows `"Add as skill"` again); skill Undo restores the link unless a newer skill was linked in the meantime. | Resolves every `U4` lifecycle interaction deterministically. |
| D12 | **KL-05 pre-filled New skill behaviour**: pre-fills Name = Title, Notes = Learning notes (fallback `What to cover`), Level = `Beginner`; Tags and other skill fields remain at normal defaults. Cancel/Back with no user edits closes cleanly without asking Discard; with edits asks Discard. Existing Skills validation and duplicate warning apply (`"Save anyway"` links; `"Open existing skill"` does not link). If link persistence fails after skill creation, the skill stays saved and an error shows. | Follows `KL-05.2` / `U4` / `U7` without inventing extra pre-fill fields. |
| D13 | **Skills detail & delete unchanged**: Skills' detail screen does not list source learning topics, and deleting a skill does not warn about learning-topic links. | Mirrors `005` D14 / FR-012; not requested in stories or design. |
| D14 | **Delete and Undo**: deleting returns to the `To learn` list, drops tab and Home counts immediately, leaves any linked skill untouched, and offers 5-second Undo across screens and App lock; Undo restores the topic unchanged and opens its detail screen; failed Undo re-offers 5 seconds; Reset erases everything and clears Undo. | Matches `002`, `004` and `005` D15 precedent. |
| D15 | **Home empty state**: `"Nothing here yet"` shows only when all five areas (certificates, notes, skills, goals, topics to learn) have 0 non-deleted items. | Extends `005` D16 to the fifth area (`U6`). |
| D16 | **Updated at**: changes on create, on `"Save changes"` with real changes, on stage change, on saving learning notes, and on linking a newly created skill; does not change on favorite toggle, on unchanged Edit save, on Undo, or when a linked skill is deleted or restored in Skills. | Consistent with `004` D19 and `005` D19. |
| D17 | **Repeated taps**: Save, Save changes, Save notes, stage toggle, Delete, Undo and `"Add as skill"` ignore repeated taps while running. | `002`–`005` precedent. |
| D18 | **No persistent drafts**: unsaved form entries and unsaved learning notes survive backgrounding and App lock, but not closing the app. | `004` D16 and `005` D20 precedent; not asked in `KL-01`–`KL-04`. |

### New or Changed Copy *(both languages, for approval)*

| Use | English | Arabic | Source |
|---|---|---|---|
| Stage label | Stage | المرحلة | U7 (new) |
| Stage: To learn | To learn | للتعلّم | KL-02.1 (matches design section label) |
| Stage: Learning | Learning | قيد التعلّم | KL-02.1 (new) |
| Stage: Learned | Learned | تم تعلّمه | KL-02.1 (new) |
| Stage changed caption | Stage updated {date} | تحديث المرحلة {date} | U7, D7 (new) |
| Learning notes heading | Learning notes | ملاحظات التعلّم | KL-03.2, U7 (new) |
| Learning notes placeholder | Write what you learned | اكتب ما تعلّمته | D8 (new) |
| Save learning notes button | Save notes | حفظ الملاحظات | KL-03.2, U7, D8 (new) |
| Row link count | 0 links · 1 link · {n} links | 0 روابط · رابط واحد · رابطان · {n} روابط · {n} رابطًا · {n} رابط | KL-02.2, D3, D9 (new; Western digits) |
| Row missing review date | No review date | بلا موعد مراجعة | KL-02.2, D3 (new) |
| Default sort option | Priority, then review date | الأولوية ثم موعد المراجعة | KL-02.1, U5, D4 (new) |
| KL-05 prompt title | Add as a skill? | إضافة كمهارة؟ | KL-05.1, D10 (new) |
| KL-05 prompt body | Turn “{title}” into a skill in your Skills list. You can edit the details before saving. | حوّل “{title}” إلى مهارة في قائمة مهاراتك. يمكنك تعديل التفاصيل قبل الحفظ. | KL-05.1, D10 (new) |
| KL-05 action button | Add as skill | إضافة كمهارة | KL-05.1, U4 (new) |
| KL-05 dismiss button | Not now | ليس الآن | Reuses existing `004` string |
| KL-05 linked skill section | Linked skill | المهارة المرتبطة | KL-05.3, D11 (new) |
| Invalid resource link error | Enter a link that starts with http:// or https:// | أدخل رابطًا يبدأ بـ http:// أو https:// | Reuses existing `002` string (replaces design's `https://`-only error per U8) |
| No-matches body | Nothing in this list matches those filters. Try fewer filters. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل. | Reuses existing `005` search-free string (D5, U6) |
| Delete dialog body | You can undo this for 5 seconds right after deleting. | يمكنك التراجع خلال 5 ثوانٍ بعد الحذف مباشرة. | Reuses existing `002` string (replaces design's 30-day text per U6) |

Design copy reused as is (Arabic with Western digits): `"To learn"` / `"للتعلّم"`, `"Knowledge you want to learn, one topic at a time."` / `"معرفة تريد تعلّمها، موضوعًا بعد موضوع."`, `"Add topic"` / `"إضافة موضوع"`, `"New topic"` / `"موضوع جديد"`, `"Edit topic"` / `"تعديل الموضوع"`, `"No topics yet"` / `"لا توجد مواضيع بعد"`, `"Add the first thing you want to learn."` / `"أضف أول موضوع تريد تعلّمه."`, field labels `"Title"` / `"العنوان"`, `"Source"` / `"المصدر"`, `"What to cover"` / `"ما الذي سأغطيه"`, `"Resource links"` / `"روابط المصادر"`, `"Priority"` / `"الأولوية"`, `"Review on"` / `"موعد المراجعة"`, `"Tags"` / `"الوسوم"`, placeholders `"Dart isolates"` / `"مثال: التزامن في دارت"`, `"Official docs"` / `"مثال: التوثيق الرسمي"`, `"What to cover"` / `"ما الذي ستغطيه"`, `"https://"`, priorities `"Low"` / `"منخفضة"`, `"Medium"` / `"متوسطة"`, `"High"` / `"عالية"`, `"Add another link"` / `"أضف رابطًا آخر"`, `"Remove link"` / `"إزالة الرابط"`, `"Review date"` / `"موعد المراجعة"`, `"Filter and sort"`, `"Sort by"`, `"Title A to Z"`, `"Recently updated"`, `"Favorites only"`, `"Clear all"`, `"Show N"`, `"Remove filter"`, `"No matches"`, `"Open link"`, `"Could not open the link."`, `"Add a title to save this."`, `"Select a date"`, `"Clear date"`, `"Add a tag"`, `"Up to 8 tags."`, Home counts, and the shared delete, Undo, discard, error, gone, Saved, favorites and Reset strings already in the app.

## Conflicts Found and How They Are Resolved

| Between | Conflict | Resolution |
|---|---|---|
| `KL-02.1` and design | Design list for `learning` is flat with no stages or stage tabs; story requires `To learn`, `Learning`, `Learned` tabs. | `U5`: add 3 stage tabs with counts (mirroring Goals tabs), default `To learn` (`D1`). |
| `KL-02.1` and design | Design default sort is `"Recently updated"`; story requires Priority (high first) then Review on date. | `U5`, `U6`, `U8`: `"Priority, then review date"` is the default sort; design sorts remain optional alternatives (`D4`). |
| `KL-02.2` and design | Design row meta shows `Source · Review on`; story requires title, priority badge, number of resource links and Review on date. | `U5`, `U8`: row shows title, priority badge, link count and Review on date (or `"No review date"`); Source sits on detail (`D3`). |
| `KL-03.1`, `KL-03.2` and design | Design has no Stage control, stage-change date, or separate Learning notes on detail. | `U5`, `U7`: 3-option Stage control saves immediately recording & showing stage-change date (`D7`); separate `// Learning notes` editable on detail with `"Save notes"` (`D8`). |
| `KL-05` and design | Design has no `"Add as skill"` prompt, button, pre-fill handoff or linked-skill display. | `U4`, `U5`: existing dialog and row patterns (`D10`–`D12`). |
| `KL-01.2` and design | Design link error mentions only `https://`; story allows `http` or `https`. | `U8`: reuse app's `"Enter a link that starts with http:// or https://"` error and accept both schemes. |
| Design `"No matches"` body and `U6` | Design body says `"or a shorter word"`, but `To learn` has no in-list search (`U6`). | `D5`: reuse `005-skills` search-free `"No matches"` body. |
| Design and `U6` | Design delete text promises 30 days in Settings and includes a Recently Deleted screen and in-list search. | `U6` / `002` D19: 5-second Undo wording only; Recently Deleted screen and in-list search out of scope. |
| Design and app rules | Design uses Eastern Arabic digits. | Western digits (`002` D26). |

There is no backend (`U3`), so there is no API contract to conflict with. The project constitution (`.specify/memory/constitution.md`) is an unfilled template and adds no constraint.

## Assumptions

- One owner per device; no accounts.
- Dates and `"today"` come from the device's local clock and calendar.
- No limit on the length of Source, `What to cover` or `Learning notes`, or on the number of resource links, beyond what the screen wraps or scrolls.
- Device backup follows the OS rules, as for certificates, notes, goals and skills.

## Open Questions

None. All Phase 01 intake questions (`Q1`–`Q8`) were answered by the user (`U3`–`U11`). Own design decisions `D1`–`D18` and new EN/AR copy above are ready for approval at the Phase 02 user checkpoint.
