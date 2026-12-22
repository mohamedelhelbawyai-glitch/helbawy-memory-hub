# Feature: Search, Recently Deleted and Backup (FEAT-005)

> Short form. Behaviour: `spec.md`. Structure and contracts: `plan.md`, `contracts/`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | Implemented (`WI-0006`): spec (`U6`) and plan (`U7`) approved 2026-12-14; 144 tasks; Slices A–E built and green (1451 tests before the polish tests); code review, verification and handoff follow |
| Version | 0.1.0 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `contracts/file-plan.md`, `tasks.md`, `checklists/requirements.md` |

## Overview and scope
Stories `SO-01`–`SO-04`, `HB-02`, `HB-03`. Search over Certificates, Notes and Goals (Skills and Knowledge not built, `U2`); one shared Filter-and-sort sheet and saved sort for the three lists; tag suggestions and tag results; favorites incl. Certificates and a Home Favorites section; Settings > Recently Deleted (restore, delete permanently, 30-day purge at app start); Settings > Backup (password-encrypted file, Replace all data or Merge, all-or-nothing). The Backup screens have no design (`U3`).

## Code structure
Shared modules `lib/shared/{entry_catalog,list_query,recycle_bin,backup}`, shared change bus `lib/shared/local_data/domain/data_changes.dart`, UI-only `lib/features/search/`, new pages in `lib/features/settings/`, additions in Home. Migration 4 adds `certificates.is_favorite`. No new package, no permission, no network.

## Behaviour in short
- **Search** (`/search`, Home row): 2+ characters, every word must occur in title, preview or tags; Arabic tashkeel removed and alef forms unified; grouped by type with counts; matches highlighted. Tag results (`/tags/:label`).
- **Filter and sort**: one shared sheet and chip row for Certificates, Notes and Goals; sort (Title, Created, Updated, own date; ascending or descending) kept on the device per list; filters and search are not.
- **Favorites**: certificates got a star (migration 4); Home shows up to 4.
- **Recently Deleted**: 30 days, restore or erase for good, purge at app start.
- **Backup**: PBKDF2-SHA256 (200,000 iterations, in the file header) and chunked AES-256-GCM; Replace all data or Merge; all or nothing; the password is never stored.

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 0.1.0 | 2026-12-14 | solo | Created at Phase 03 (`WI-0006`) |
| 1.0.0 | 2026-12-14 | solo | Slices A–E implemented; docs updated (`WI-0006`) |
