# notes

## Purpose
The owner writes, formats, browses, favorites, reads, edits and deletes local notes in SQLite (`my_hub.db`); permanent on the device. Drafts survive backgrounding, app lock and restart. Spec: `specs/003-notes/`.

## Flows
- Home row -> list (`/notes`), newest updated first, 2-line plain preview, type, up to 2 tags +N, star toggle that never reorders, "Unsaved draft" banner (Continue/Discard).
- Add (`/notes/new`, no tabs): cursor in Title, Write/Preview toggle, toolbar for heading, bold, italic, bulleted list, numbered list, link; Type Idea/Work/Personal; up to 8 tags; empty note is not saved; blank title takes the body's first line (60 characters). Back saves, Cancel asks Discard or Keep editing.
- Reading (`/notes/:id`): formatted body, tags, Created and Updated dates, links open in the browser, star, Edit, Delete; tapping body text opens Edit in Body (`/notes/:id/edit?focus=body`).
- Edit (`/notes/:id/edit`, no tabs): Back saves changes and sets Updated; clean Back leaves the note alone; clearing Title and Body is refused.
- Delete: from Reading, by swiping a row, or long-press multi-select with one confirmation; Undo for 5 seconds for all of them at once; notes are soft-deleted (Recently Deleted screen is out of scope).
- Reset erases notes, deleted notes and drafts.

## State holders
| Holder | Role |
|---|---|
| `NotesListCubit` | the list, favorite, selection, drafts banner |
| `NoteDetailCubit` | one note detail |
| `NoteFormBloc` | new or edit, drafts, formatting, save |
| `NoteDeletionCubit` | delete, 5 s offer, Undo; app-wide, provided by `MyHubApp` |

## Decisions
- Zero-dependency Markdown parser `NoteMarkdown` (domain) and `NoteMarkdownView`.
- Drafts table `note_drafts` ('new' or 'edit:<id>'), written one at a time with a coalesced follow-up, nothing written after a save starts.
- `setFavorite` never changes `updated_at`.
- Link taps win over tap-to-edit.
- One Undo snack bar for Notes and Certificates in `lib/app/app_undo_listener.dart`.
- Arabic uses Western digits: `useWesternDigits()` in `lib/app/app_locale.dart`.

## Layers
- `domain/`: entities, repository interfaces, one use case per action.
- `data/`: row models, SQL datasource, repositories, `NoteCount`.
- `presentation/`: `bloc/`, `pages/`, `widgets/`.

## Depends on
`core/`, `handlers/database/`, `shared/local_data/`, `shared/note_count/`, `shared/link_opener/`, shared widgets (promoted from certificates), `navigation/app_routes.dart`.

## Status
Slices A and B of WI-0004 built. Pending device QA: live force-kill mid-edit, physical browser launch, OS backup/restore, real device run.

## Search, filter, sort and tags (WI-0006)
- The list has "Search in this list" (title, text, tags), the shared "Filter and sort" sheet (`lib/shared/list_query/`: Title, Created, Updated, Ascending / Descending, Favorites only, Type, Tags), chips with "Clear all" and "No matches". `NoteListQuery` holds the query; with no sort chosen the stored order is kept. The chosen sort is kept on the device.
- Tags in the form are suggested from every type (`SuggestingTagEditor`); every tag is tappable and opens the tag results page. Notes have no date of their own, so there is no date sort.
