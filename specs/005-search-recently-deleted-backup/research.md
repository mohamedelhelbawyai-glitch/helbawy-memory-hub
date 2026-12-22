# Research: Search, Recently Deleted and Backup

Checked against the code on 2026-12-14. Each item: question, finding, decision.

## R-1 Do the spec assumptions hold?
- `deleted_at` is a real millisecond timestamp (`certificate_local_datasource.dart` `markDeleted` writes `now.millisecondsSinceEpoch`; notes and goals the same by their tests). **Holds.**
- Soft delete leaves files in place; only `file_cleanup` listing removes them (replace/purge). **Holds**: Restore needs no file work; Permanent delete must list the file for removal and delete rows.
- Each datasource owns a private `StreamController<void>.broadcast()` named `_changes`. **Decision**: one shared `DataChanges` bus (plan E1/E2) so shared modules can announce changes and listen to them.

## R-2 Search design (D1–D4)
- Loading everything per keystroke is wasteful, so `EntryCatalog.watchIndex()` emits a snapshot (`List<IndexedEntry>`) on each `DataChanges` event; the `SearchCubit` filters the snapshot in memory per keystroke (as `GoalListQuery.matches` does).
- `IndexedEntry` holds: type, id, title, preview source (certificate: issuer; note: first 2,000 characters of the body; goal: area then why it matters), tags, favorite, created and updated times, a status label key where the type has one. Normalized text is computed once per snapshot, lazily.
- `SearchText.normalize`: lowercase; remove U+064B–U+0652 and U+0670; map أ إ آ (and ٱ is not included) to ا. Applies to query and text. Highlight ranges are found on the normalized string and mapped back by index: removing a diacritic shortens the string, so normalization produces an index map (list of original offsets) to keep highlights aligned.
- Words: split the trimmed query on whitespace; match when every word is contained in the entry's normalized (title + preview + tags) text. Minimum: the trimmed query has at least 2 characters.
- Performance: 2,000 entries × a few hundred characters → tens of microseconds per entry; measured in a unit test (`SC-005`).

## R-3 Recently Deleted (D6–D9)
- Days left = `30 − whole local days since deleted_at`, shown as at least 1 while the entry is listed (an entry exactly 30 days old is purged at the next start, so it is never listed after a start).
- Purge: `DELETE` the entry rows where `deleted_at <= now − 30 days` per table (children cascade: `ON DELETE CASCADE` on tags, milestones, files), after inserting the entry's attachment path into `file_cleanup` in the same transaction; `StartupCleanup` then removes the files. A rolled-back transaction leaves everything. Same code path as "Delete permanently".
- Restore: `UPDATE ... SET deleted_at = NULL WHERE deleted_at IS NOT NULL AND id = ?`, then `DataChanges.notify()`. The 5-second Undo keeps its own cubits and is unchanged.
- The device clock moving backwards cannot extend the 30 days beyond what is stored (days are computed from the stored time and the current time; a negative result counts as 0 elapsed).

## R-4 Filter and sort (D12–D14)
- Today only Goals has query logic (`GoalListQuery`: status tab, search on title and tags, favorites, tags any-of, three sorts). It becomes a thin type-specific query that uses shared pieces: `ListSort`, `TagFilter`, `ListSortRepository`, the sheet and the chips.
- Sort persistence: `shared_preferences` key `list_sort.<list>` with value `<field>:<asc|desc>` (`field` ∈ `title|created|updated|date`). Unknown or missing value → the list's default order. Chosen by the owner at once when picking in the sheet.
- Fields per type: Certificates `date` = expiry date (null expiry sorts last in both directions, ties by title); Goals `date` = target date (null last); Notes: no `date` (3 fields).
- Goals' existing "recently updated / title A to Z / target date" map to `updated desc / title asc / date asc`; the saved sort starts empty, so the default stays "recently updated".
- Certificates and Notes need a list query entity each (`CertificateListQuery`, `NoteListQuery`) with the same shape as `GoalListQuery` (search, favorites, tags, own-field filter, sort).

## R-5 Backup design (D17–D22, HB-03)
Security rules applied (skill `mobile-security`: secure-storage, secrets-management, mobile-owasp-masvs STORAGE/CRYPTO): password never stored or logged, key derived with a salted KDF, authenticated encryption, no plaintext copy left behind, errors do not reveal which of password or file is wrong beyond the single message.

- **KDF**: PBKDF2-HMAC-SHA256 from `cryptography` (`Pbkdf2.hmacSha256`), 32-byte key, 16-byte random salt, iterations stored in the header. Start at 200,000 and tune after measuring on a low-end Android device in Slice E (the PIN hasher uses the same package; Argon2id exists in `cryptography` but is slow in pure Dart).
- **Cipher**: AES-256-GCM (`AesGcm.with256bits`). Chunked: plaintext is cut into 1 MiB chunks; chunk *i* uses nonce = 12-byte random base with the last 4 bytes XOR *i*; AAD = header bytes ‖ chunk index (u32) ‖ final-flag (u8). A flipped, reordered, dropped or truncated chunk fails authentication.
- **File layout (format version 1)**: `magic "MHBK"` (4) · `version` u8 · `kdf` u8 (1 = PBKDF2-SHA256) · `iterations` u32 · `salt` 16 · `baseNonce` 12 · `chunkSize` u32 · then repeated `[cipherLength u32][ciphertext ‖ 16-byte tag]`; the last chunk has the final flag.
- **Plaintext stream**: `manifestLength` u32 · manifest JSON (UTF-8) · then for each attachment `pathLength` u16 · relative path · `size` u64 · bytes. Manifest: `format`, `schemaVersion` (4), `createdAt`, rows of `certificates`, `certificate_tags`, `certificate_files`, `notes`, `note_tags`, `goals`, `goal_milestones`, `goal_tags` as JSON objects keyed by column name. Not included: `note_drafts`, `file_cleanup`, anything with `deleted_at` set, lock settings, preferences.
- **Export**: read a consistent snapshot in one read transaction; write the encrypted file to the transient directory (`FileStore` transient dir) in a new folder with the name `my_hub_backup_YYYY-MM-DD.mhbackup`; hand the path to the share sheet; the transient folder is cleared by `clearTransient()` at next start and before the next export (HB-03.E3).
- **Restore (all or nothing, D22)**: (1) copy the picked file to transient, read header; magic or version errors stop here; (2) derive key, decrypt chunk by chunk **to the staging directory** (manifest in memory, files written to `staging/<token>/`); any authentication failure → "wrong password or damaged" and staging is deleted; (3) validate the manifest (schemaVersion ≤ 4, required columns, integer ids, relative paths inside `attachments/`, no `..`); (4) move staged files into `attachments/<new token>/<name>` (a move within one volume is atomic per file); (5) one database transaction: Replace → delete all rows of the 8 tables and list old attachment paths in `file_cleanup`; then insert rows with new ids (maps old id → new id for tags, milestones, files; file paths rewritten); Merge → skip entries whose (type, title, created_at) exists, insert the rest; (6) commit; on any failure rollback, delete the moved files and staging, report "Restore failed. Your data is unchanged."; (7) after commit notify `DataChanges`; `StartupCleanup`-style removal deletes listed old files.
- **Out of storage**: staging needs the free space of the attachments; a `FileSystemException` with the no-space code maps to the existing storage-full failure.
- **No plaintext left**: no decrypted copy exists outside `staging/` and `attachments/`; staging is cleared on success, failure and at next start (`clearStaging` exists).

**Measured (2026-12-14, Slice E, `flutter test` on the development Mac, JIT, not a phone):** deriving the key with 200,000 iterations took about 1.0 s; AES-256-GCM encrypted 16 chunks of 256 KiB (4 MiB) in 0.42 s, about 10 MB/s. A phone in release mode is expected to be within a few times of that, so 200,000 iterations stay (a 3-second budget). The chunk size is 256 KiB (not 1 MiB) and the writer and reader yield to the UI between chunks, so a large backup does not freeze the screen. **A low-end Android device was not available; real timing is listed as pending device QA.** Limits added after a test found that a damaged header could ask for hours of work: iterations above 5,000,000 or chunks above 64 MiB are "not a backup" (`BackupHeader.maxIterations`, `maxChunkSize`).

## R-6 File picking and sharing
- `file_picker` is used for certificates already (`attachment_picker_gateway.dart`). For Backup: `FileType.any`, then the header check, because iOS cannot be taught `.mhbackup` without an `Info.plist` type declaration (a platform change not worth it). Android SAF needs no permission. The picker copy lands in the transient directory; it is deleted after reading.
- `share_plus` `ShareParams(files: [XFile(path)])`; `certificate_sharing_gateway.dart` shows the project's wrapper style; a `BackupSharingGateway` mirrors it.

## R-7 Tags (D15, D16)
- Tag labels live per entry in `*_tags(label)`. Suggestions: `SELECT DISTINCT label` from the three tables once per `DataChanges`, case-insensitive duplicates collapsed keeping the most used spelling; filter by contains-text, exclude those already on the entry, take 5.
- `TagEditor` gets `suggestions: List<String> Function(String text)` and shows them as tappable chips below the field; Enter already adds (existing `onAdded`); case-insensitive reuse is done in the form blocs via the same `SuggestTags`/`ResolveTag` use case so the three forms behave the same.
- Route `/tags/:label` (label URL-encoded). Page title `#label` is not translated.

## R-8 Favorites on Certificates and Home
- Migration 4 adds the column with a default so existing rows stay valid. `SetCertificateFavorite` updates only `is_favorite` (like Notes and Goals). Home: `EntryCatalog.watchFavorites(limit: 4)` sorted by `updated_at` desc (design). Rows use the catalog's `EntryRow`.

## R-9 Delete wording (D10)
- The three features have their own dialog widgets and ARB keys (`certificate_delete_dialog.dart`, `note_delete_dialog.dart`, `goal_delete_dialog.dart`). Keys are kept per feature if they differ in nouns; titles, bodies and snackbar change to the design wording. Existing widget tests for the old wording are updated, not deleted.

## R-10 Home design lookup
- Design `HomeEn`: a "Search everything" row at the top (opens Search), then Favorites (top 4), then areas. The three extra Home sections of the design (expiring, recent) stay out of scope (spec Conflict 5). The exact order with the existing Goals-in-progress section is fixed in Phase 05 by reading `AppV1.dc.html` lines 94 and 563–566 (favorites `slice(0, 4)`).
