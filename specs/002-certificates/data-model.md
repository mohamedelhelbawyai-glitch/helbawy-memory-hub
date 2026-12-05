# Data Model: Certificates

No backend contract exists; every field comes from FR-001 and *Key entities*.

## Domain (`lib/features/certificates/domain/entities/`)

| Type | Fields |
|---|---|
| `Certificate` | `id`, `title`, `issuer`, `issueDate`, `expiryDate?`, `credentialId?`, `verificationLink?`, `description?`, `tags` (0-8), `file?`, `createdAt`, `updatedAt` |
| `CertificateFile` | `relativePath`, `name`, `kind` (`pdf`, `jpg`, `png`), `sizeBytes` |
| `CertificateDraft` | editable values; `issueDate?` (can be cleared); `attachment`: none, stored, or staged |
| `CertificateStatus` | `active`, `expiringSoon` (today to +30), `expired` (before today); never stored |
| `FileCondition` | `none`, `ready(path)`, `unavailable` (missing, size differs) |

Dates are calendar dates (no time zone); day differences are computed on UTC date values to avoid daylight-saving errors.

Rules: texts are trimmed; blank optional text is stored as absent. Title max 80. Tag: trim, drop one leading `#`, ignore empty, exact repeat or ninth (as the design). Link: `http://` or `https://`, no spaces, host containing a dot (D8). Expiry >= issue date.

## Database

File `<support>/hub/db/my_hub.db`, shared by future features, opened with `databaseFactoryFfi`. `PRAGMA foreign_keys = ON`, `PRAGMA temp_store = MEMORY`.

```sql
-- migration 1
CREATE TABLE file_cleanup (            -- shared: files that must be removed if still listed at start
  relative_path TEXT PRIMARY KEY
);
CREATE TABLE certificates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  issuer TEXT NOT NULL,
  issue_date TEXT NOT NULL,            -- YYYY-MM-DD
  expiry_date TEXT,
  credential_id TEXT,
  verification_link TEXT,
  description TEXT,
  created_at INTEGER NOT NULL,         -- epoch ms
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER                   -- null = visible
);
CREATE INDEX certificates_listing ON certificates (deleted_at, issue_date, created_at);
CREATE TABLE certificate_tags (
  certificate_id INTEGER NOT NULL REFERENCES certificates(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (certificate_id, position)
);
CREATE TABLE certificate_files (
  certificate_id INTEGER PRIMARY KEY REFERENCES certificates(id) ON DELETE CASCADE,
  relative_path TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('pdf','jpg','png')),
  size_bytes INTEGER NOT NULL
);
```

List: `deleted_at IS NULL ORDER BY issue_date DESC, created_at DESC, id DESC` (D3). Count uses the same filter. Delete sets `deleted_at`; Undo clears it; neither changes `updated_at` (CE-05.3 "unchanged").

## Versioning and migrations

- `app_schema.dart` holds an ordered list; schema version = list length. Create runs all; upgrade runs those after the stored version, inside sqflite's version transaction.
- A released migration is never edited; later features append one.
- No destructive fallback: a failed migration, a newer stored version (downgrade) or an unreadable file yields the load error. The database is erased only by Reset.
- A failed open is not cached, so "Try again" reopens.
- Each new migration gets a test upgrading a populated earlier version.

## Damaged or lost database

- The bundled SQLite (`sqflite_common_ffi`) has no handler that deletes a damaged file. Open or query errors map to `storageUnreadable`; the file stays on disk.
- A sidecar `<support>/hub/db.initialized` is written after a successful open (also added if a valid database lacks it). It is included in backups.
- Sidecar present and database missing or empty: do not open; `storageUnreadable`.
- `onCreate` throws, rolling back, if the sidecar exists or `hub/attachments` is not empty. A new empty database can therefore never replace lost records, and the empty state is never shown.
- Reset removes the sidecar before the database.

## Files

```
<support>/hub/staging/<token>/<name>        chosen, not yet saved (excluded from Android backup)
<support>/hub/attachments/<token>/<name>    saved
```

`token` is time-based plus random. `name` keeps the original (separators and control characters removed, length capped, extension kept) so sharing shows it. Rows store paths relative to `hub/`, because the iOS container path changes across updates. Fallback names: `scan-YYYY-MM-DD.jpg` (camera), `photo-YYYY-MM-DD.jpg` (gallery without a usable name, including picker-generated names) (D15).

## File and row consistency

Save with a newly staged file:
1. Insert the final path into `file_cleanup` (committed).
2. Rename staging to attachments (same volume, atomic).
3. One transaction: write certificate, tags and file row; remove the final path from `file_cleanup`; add the replaced or removed old path to it.
4. Delete old files, then their `file_cleanup` rows. A failure here does not fail the save.

If step 2 or 3 fails: move the file back to staging, drop the cleanup row if possible, report the failure; the form stays intact.

`file_cleanup` writes use `INSERT OR REPLACE`.

Once per process, before the first read or write: delete everything in `staging/` (no form can be alive yet), the contents of the transient directory, and, once the database is open, every path listed in `file_cleanup`. Only listed paths are deleted from `attachments/`, so a missing or freshly created database never causes files to be swept.

Discard, replace or remove inside a form deletes only staged files; stored files change only on a successful save (D16). Closing a form bloc without saving removes its staged files.

Transient directory (injected into `FileStore`): Android `cacheDir` (`share_plus` copies in `cacheDir/share_plus`, `file_picker` in `cacheDir/file_picker`, `image_picker` in `cacheDir`); iOS `tmp/` (`file_picker`, `image_picker`). The app keeps nothing durable there. Startup removal is best effort; during erase a failure fails the reset. It is not cleared right after sharing, since the receiving app may still be reading.

Erase (Reset): delete `hub/attachments`, `hub/staging` and the transient contents, then the sidecar, then the database with its journal files; reset the once-per-process state. Idempotent.
