# Data Model: Search, Recently Deleted and Backup

## 1. Storage changes

### Migration 4 (the only schema change)
```sql
ALTER TABLE certificates
  ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1));
```
Schema version = number of migrations = 4. Existing rows get `0`. No data is rewritten. `certificates_listing` index stays. No other table changes: `notes.is_favorite`, `goals.is_favorite`, `*_tags`, `deleted_at` and `file_cleanup` already exist.

### Preferences (shared_preferences, not secret)
| Key | Value | Written when |
|---|---|---|
| `list_sort.certificates` | `title\|created\|updated\|date` + `:` + `asc\|desc` | the owner picks a sort |
| `list_sort.notes` | same (no `date`) | same |
| `list_sort.goals` | same | same |
Missing or unparsable value = the list's default order. Reset removes preferences (existing `PreferencesRepository.clear`). Keys are named in one `ListId` mapping, never as raw strings elsewhere.

### Files
No new durable folder. Backup uses existing `staging/` and the transient directory; restored attachments go under `attachments/<token>/<name>` as today.

## 2. Domain entities (no storage types)

| Entity | Fields | Rules |
|---|---|---|
| `EntryType` | `certificate`, `note`, `goal` | Order = group order in Search and tag results |
| `EntryRef` | `type`, `id` | Equality by both |
| `IndexedEntry` | `ref`, `title`, `preview` (string, may be empty), `tags` (list), `isFavorite`, `createdAt`, `updatedAt`, `statusKey` (nullable) | `normalizedText` is derived from title + preview + tags; never stored |
| `SearchHit` | `entry`, `titleMatches` (list of ranges), `previewMatches` (list of ranges), `previewText` | Ranges refer to the shown text |
| `SearchGroup` | `type`, `hits`, `count` | `count == hits.length` |
| `TagGroup` | same as `SearchGroup` for a tag | tag equality ignores case |
| `ListSort` | `field` (`title`, `created`, `updated`, `date`), `direction` (`ascending`, `descending`) | `date` only where the list supports it |
| `DeletedEntry` | `ref`, `title`, `deletedAt`, `daysLeft` | `daysLeft` = 30 − whole local days since `deletedAt`, min 1 |
| `RestoreMode` | `replaceAll`, `merge` | sealed, no boolean flag |
| `BackupHeader` | `formatVersion`, `iterations`, `chunkSize` | rejects unknown magic/version |
| `BackupSummary` | per type: `restored`, `skipped`; `attachments` | `skipped` is 0 for Replace |
| `BackupPassword` | text, at least 8 characters | never written anywhere |

Failures (`FailureKind`, existing `Result` style): new kinds `backupWrongPasswordOrDamaged`, `backupNotABackup`, `backupFromNewerVersion`, `backupFailed`, `backupStorageFull`, `purgeFailed`, `restoreFailed`; existing `storageFull`/`readFailed` reused.

## 3. Queries (SQL shape, in data layer)

- **Index**: for each type, `SELECT id, title, <preview source>, is_favorite, created_at, updated_at, <status> FROM <table> WHERE deleted_at IS NULL`, plus `SELECT <fk>, label FROM <type>_tags ORDER BY position`. Preview source: certificates `issuer`; notes `substr(body, 1, 2000)`; goals `COALESCE(area,'') || ' ' || COALESCE(why_it_matters,'')`.
- **Deleted list**: for each type `SELECT id, title, deleted_at FROM <table> WHERE deleted_at IS NOT NULL`, merged and sorted by `deleted_at` desc in memory.
- **Purge**: for each type, in one transaction: insert `relative_path` of its file (certificates only) into `file_cleanup`; `DELETE FROM <table> WHERE deleted_at IS NOT NULL AND deleted_at <= ?` (cutoff = now − 30 days in ms). Children cascade (`ON DELETE CASCADE`, foreign keys on, as today).
- **Permanent delete** of one entry: same two statements with `id = ? AND deleted_at IS NOT NULL`.
- **Tag suggestions**: `SELECT label, COUNT(*) FROM (union of three tag tables joined to non-deleted rows) GROUP BY lower(label)`.

## 4. Backup manifest (JSON)

```json
{
  "format": 1,
  "schemaVersion": 4,
  "createdAt": 1797000000000,
  "certificates": [ {"id": 1, "title": "...", "issuer": "...", "issue_date": "...", "expiry_date": null,
                     "credential_id": null, "verification_link": null, "description": null,
                     "is_favorite": 0, "created_at": 0, "updated_at": 0} ],
  "certificate_tags": [ {"certificate_id": 1, "position": 0, "label": "..."} ],
  "certificate_files": [ {"certificate_id": 1, "relative_path": "attachments/x/a.pdf", "name": "a.pdf",
                          "kind": "pdf", "size_bytes": 123} ],
  "notes": [...], "note_tags": [...],
  "goals": [...], "goal_milestones": [...], "goal_tags": [...]
}
```
Rows use the column names of the schema. A backup with `schemaVersion` greater than the app's is refused (`HB-03.E6`). A backup with a smaller one is accepted: missing columns take their defaults (version 3 certificates have no `is_favorite` → 0).

Merge duplicate key: `(type, lower(title), created_at)`.

## 5. Invariants

- No row of a restored backup keeps its old id; children follow the id map.
- After Replace the 8 tables contain exactly the backup's rows; `note_drafts` is cleared with them (a draft of a replaced note would point nowhere).
- After a failed restore or export the database and attachment folders are byte-for-byte what they were before (except unlisted staging, which is removed).
- A purge or permanent delete never touches entries with `deleted_at IS NULL`.
