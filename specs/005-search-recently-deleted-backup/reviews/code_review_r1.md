# Code review, round 1: Search, Recently Deleted and Backup (WI-0006)

**Reviewer**: solo mode, the author re-reading the diff from disk as `code-reviewer` (workflow R6: no independent agent; user chose solo mode and one end review, `U1`, memory *orchestrator-run-cost*). **Date**: 2026-12-14. **Scope**: everything under `lib/` and `test/` changed since baseline `094328f` for slices A–E.

## Method
Re-read the risky parts and ran searches over the new code (`lib/shared/{entry_catalog,list_query,recycle_bin,backup}`, `lib/features/{search,settings}`, the changes to Goals, Notes, Certificates, Home, DI, router):

- **Security of Backup** (`mobile-security`: secure-storage, secrets-management, MASVS-STORAGE/CRYPTO): the password is only a method argument and a bloc field while the form is shown; no `print`, `debugPrint` or logger call in the new code mentions it; a test checks it never appears in a failure. Authenticated encryption (AES-256-GCM) with a PBKDF2-SHA256 key, random salt and nonce per file, chunk number, header and last-chunk flag authenticated; tests flip every byte, cut the file at every length, drop, swap and append chunks. No plaintext copy of entries stays outside the database and attachments (test scans both devices' storage). The picker copy and exports live in transient storage, cleared at the next export and at every start. A damaged header could ask for minutes of key work: limited (`maxIterations`, `maxChunkSize`, found by a failing test).
- **All or nothing**: restore stages everything, moves files, then writes in one transaction; failure is injected at the second file move, a refused value at the last table, an unlisted file and a wrong kind of value; every case leaves rows and files unchanged and removes moved files.
- **Architecture** (`mobile-clean-architecture`): no cross-feature imports (searched); no presentation → data imports; domain folders import no Flutter, SQL or router; new shared modules do not import features; state holders keep the standard error fields; pages are thin with extracted widgets; no hardcoded colors or strings (searched); every new string is in both `.arb` files.
- **Goals refactor** (R5-4): Goals behaviour is pinned by its existing tests, ported only where the API changed; the one behaviour change (sort now kept, `D14`) is deliberate and its tests were updated.
- **Clean code**: small functions, no boolean flag parameters (`RestoreMode` is sealed), catch-all blocks in new code all clean up and `rethrow` (searched).

## Findings

| # | Severity | Finding | Action |
|---|---|---|---|
| 1 | MEDIUM | `EntryCatalogImpl.index()` rereads all three tables and every tag (note bodies up to 2,000 characters) on each change event for every subscriber: Home Favorites always, Search while open, the tag suggestions after the first form. With thousands of entries each write costs up to three full reads. SC-005 measures only the matching, not this. | Accepted and recorded; a shared cached index stream is the next step if lists grow. Not a correctness issue. |
| 2 | MEDIUM | The 30-day purge uses the device clock, so a clock set far forward erases entries early. | Inherent to `HB-02.4` ("when the app next opens"); documented in `research.md` R-3. |
| 3 | LOW | The share sheet is opened without a position origin; on an iPad it may need one. | The app targets phones; listed as pending device QA. |
| 4 | LOW | A failure to save the chosen sort is ignored (`unawaited`), so it is just not remembered. | Accepted: the sort in use is not affected. |
| 5 | LOW | `BackupRepositoryImpl` holds export, open, apply and mapping (about 190 lines). | Accepted; splitting it would add indirection without a second user. |
| 6 | LOW | The tag results title `#label` is not translated. | By design (`D16`). |
| 7 | LOW | Two earlier plan notes were wrong (change streams lived in repositories, not datasources; `Notes` had no search). | Corrected in the work item (`IM1`, intake line). |

**Verdict: PASS.** No CRITICAL or HIGH finding; no fix round needed. MEDIUM and LOW findings are recorded above and in `verification.md`.
