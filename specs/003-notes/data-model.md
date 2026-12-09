# Data Model: Notes

No backend contract exists (`U2`); every entity, field, and rule comes from `spec.md` (`FR-001`–`FR-010`, `D1`–`D16`) and the Claude design.

## Domain (`lib/features/notes/domain/entities/`)

| Type | Fields / Values |
|---|---|
| `NoteType` | `enum NoteType { idea, work, personal }` (default: `idea`) |
| `Note` | `id` (`int`), `title` (`String`), `body` (`String`), `type` (`NoteType`), `tags` (`List<String>`, 0–8), `isFavorite` (`bool`), `createdAt` (`DateTime`), `updatedAt` (`DateTime`) |
| `NoteDraft` | `draftKey` (`String`: `'new'` or `'edit:$noteId'`), `noteId` (`int?`), `title` (`String`), `body` (`String`), `type` (`NoteType`), `tags` (`List<String>`), `updatedAt` (`DateTime?`) |
| `NoteMarkdown` | Pure-Dart parser, block/inline AST (`NoteHeadingBlock`, `NoteParagraphBlock`, `NoteBulletItemBlock`, `NoteNumberedItemBlock`; `NotePlainSpan`, `NoteBoldSpan`, `NoteItalicSpan`, `NoteLinkSpan`), `plainTextPreview`, `autoTitleOf`, and toolbar edit transforms |

### Domain rules & invariants

- **Title & Body (`FR-001`, `D3`, `D4`, `D5`)**:
  - Typed Title limit: `maxTitleLength = 80` runes (`limitTitle` keeps at most 80 runes without splitting surrogate pairs).
  - Whitespace-only Title or Body counts as empty (`trim().isEmpty`).
  - Both trimmed Title and trimmed Body empty -> invalid (`NoteError.contentRequired`: `"Add a title or write something to save this."`).
  - Non-empty Title with empty Body -> valid (saved with `body = ''`).
  - Empty Title with non-empty Body -> auto-title extracted via `NoteMarkdown.autoTitleOf(body)`: first non-whitespace line after stripping leading Markdown markers (`#` headings, `- ` / `* ` bullet prefix, `1. ` numbered prefix, `**`, `*`, `[label](url)` -> `label`), trimmed, truncated to `maxAutoTitleLength = 60` characters (`runes.take(60)`), no `...` appended.
- **Type**: defaults to `NoteType.idea` (`Idea`).
- **Tags (`D15`)**: `maxTags = 8`; on add: `trim()`, strip one leading `#`, `trim()` again; ignore if empty, already present (case-sensitive exact match), or `tags.length >= 8`.
- **Links (`D6`)**: `http://` or `https://` (case-insensitive), contains no whitespace, and `Uri.tryParse(url)?.host.contains('.') ?? false`.
- **Body preview (`D2`, `NO-02.1`, `NO-02.E4`)**: `NoteMarkdown.plainTextPreview(body)` strips `#`, `- `, `1. `, `**`, `*`, and maps `[label](url)` -> `label`; empty body returns `''` so the list row omits the preview area cleanly.
- **Draft identity (`D10`)**:
  - New-note draft uses `draftKey = 'new'`, `noteId = null`.
  - Edit-note draft uses `draftKey = 'edit:$noteId'`, `noteId = noteId`.
  - New-note drafts are persisted only while `hasContent` (`title.trim().isNotEmpty || body.trim().isNotEmpty`).
  - Edit-note drafts are persisted only while `draft != openingDraft` (where `openingDraft = NoteDraft.of(savedNote)`).

## Database (`lib/handlers/database/app_schema.dart`)

File `<support>/hub/db/my_hub.db`, opened with `databaseFactoryFfi` (`PRAGMA foreign_keys = ON`, `PRAGMA temp_store = MEMORY`).

`appMigrations` becomes `[_createCertificates, _createNotes]` (schema version = `2`). Migration 1 (`_createCertificates`) is untouched.

```sql
-- migration 2
CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  note_type TEXT NOT NULL CHECK (note_type IN ('idea', 'work', 'personal')),
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,         -- epoch ms
  updated_at INTEGER NOT NULL,         -- epoch ms
  deleted_at INTEGER                   -- null = visible
);
CREATE INDEX notes_listing
ON notes (deleted_at, updated_at, created_at, id);

CREATE TABLE note_tags (
  note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (note_id, position)
);

CREATE TABLE note_drafts (
  draft_key TEXT PRIMARY KEY,          -- 'new' or 'edit:<note_id>'
  note_id INTEGER UNIQUE REFERENCES notes(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  note_type TEXT NOT NULL CHECK (note_type IN ('idea', 'work', 'personal')),
  tags_json TEXT NOT NULL,             -- JSON array of 0..8 strings
  updated_at INTEGER NOT NULL,         -- epoch ms
  CHECK (
    (draft_key = 'new' AND note_id IS NULL) OR
    (draft_key = 'edit:' || note_id AND note_id IS NOT NULL)
  )
);
```

### Queries, writes & invariants

- **List (`NO-02.1`, `NO-02.E5`, `D1`)**: `WHERE deleted_at IS NULL ORDER BY updated_at DESC, created_at DESC, id DESC`. Favorite star does NOT alter sort order or create a Pinned group.
- **Count (`HOME-NO.1`, `HOME-NO.3`)**: `SELECT COUNT(*) FROM notes WHERE deleted_at IS NULL`.
- **Find (`NO-03.1`, `NO-03.E4`)**: `WHERE deleted_at IS NULL AND id = ?` + tags ordered by `position`. Absent or soft-deleted returns `FailureKind.notFound`.
- **Create (`NO-01`, `NO-01.E7`)**: in one transaction: insert into `notes` (`created_at = now, updated_at = now, is_favorite = 0`), insert `note_tags`, delete `note_drafts WHERE draft_key = 'new'`. Emits change on `notes` and `drafts`.
- **Update (`NO-04.2`)**: in one transaction: update `notes` (`title`, `body`, `note_type`, `updated_at = now`) `WHERE deleted_at IS NULL AND id = ?` (if 0 rows changed, throws `MissingNote` -> `notFound`; keeps `created_at` and `is_favorite`), replace `note_tags`, delete `note_drafts WHERE draft_key = 'edit:$id'`. Emits change on `notes` and `drafts`.
- **Set favorite (`NO-02.E6`, `NO-03.3`)**: update ONLY `is_favorite = ?` on `WHERE deleted_at IS NULL AND id = ?` (if 0 rows changed -> `notFound`). **Must NOT change `updated_at`**, so list order never jumps on star tap (`NO-02.E6`).
- **Delete (`NO-05.1`, `NO-05.2`, `NO-05.E9`)**: in one transaction for `List<int> ids` (deduplicated, non-empty):
  1. Update `notes SET deleted_at = ? WHERE deleted_at IS NULL AND id IN (...)`; if `changed != uniqueIds.length`, throw `MissingNote` (rolls back). **Must NOT change `updated_at`**.
  2. Delete `note_drafts WHERE note_id IN (...)` (`NO-05.E9`: prevents orphaned edit drafts on deleted notes).
  Emits change on `notes` and `drafts`.
- **Restore (`NO-05.E3`)**: in one transaction for `List<int> ids`: update `notes SET deleted_at = NULL WHERE deleted_at IS NOT NULL AND id IN (...)`; if `changed != uniqueIds.length`, throw `MissingNote` (rolls back). **Preserves `title`, `body`, `note_type`, `is_favorite`, `created_at`, `updated_at`, and `note_tags` unchanged**. Emits change on `notes`.
- **Most recent active draft (`NO-01.E10`, `NO-02.E7`, `D10`)**:
  ```sql
  SELECT d.*
  FROM note_drafts d
  LEFT JOIN notes n ON n.id = d.note_id
  WHERE d.note_id IS NULL OR n.deleted_at IS NULL
  ORDER BY d.updated_at DESC, (d.note_id IS NULL) DESC, d.draft_key DESC
  LIMIT 1
  ```
  Deterministic tie-break when timestamps match: `'new'` (`note_id IS NULL`) precedes `'edit:<id>'`, then higher `draft_key`.
- **Find specific draft**: `WHERE d.draft_key = ? AND (d.note_id IS NULL OR n.deleted_at IS NULL)`.
- **Save draft**: `INSERT OR REPLACE INTO note_drafts (...)` with `updated_at = now.millisecondsSinceEpoch`. On foreign-key failure for `'edit:<id>'` (e.g. target note already gone), maps cleanly to `notFound` without corrupting data.
- **Delete draft**: `DELETE FROM note_drafts WHERE draft_key = ?`.

## Migrations, Damaged Storage & Reset

- **Migration v1 → v2**: `onUpgrade` runs `_createNotes` inside sqflite's version transaction. Earlier `file_cleanup`, `certificates`, `certificate_tags`, and `certificate_files` rows remain untouched. Tested explicitly in `app_database_test.dart` by populating a v1 database and reopening with `appMigrations` (v2).
- **Damaged or lost database (`NO-02.E2`, `NO-03.E5`, `HOME-NO.4`)**: `AppDatabase` behavior is unchanged — bundled SQLite never deletes a corrupt file, sidecar `db.initialized` prevents empty-DB replacement, and read errors map to `FailureKind.storageUnreadable` (`"Could not open your memories"`), never the empty state.
- **Storage full (`NO-01.E8`, `NO-04.E7`)**: `ENOSPC` (`28`) / `SQLITE_FULL` (`13`) maps to `FailureKind.storageFull`; any other write exception maps to `FailureKind.saveFailed`.
- **Reset (`FR-005`)**: `EraseAppData` calls `LocalData.eraseAll()` -> `AppDatabase.delete()`, removing `db.initialized`, `db/my_hub.db`, and SQLite journals — erasing all visible and soft-deleted `notes`, `note_tags`, and `note_drafts` (including on a corrupt DB).
- **Backup (`FR-006`)**: `<support>/hub/db/my_hub.db` is already included in Android and iOS device backups; App lock keys remain excluded.
