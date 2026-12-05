# Feature: Certificates (FEAT-002)

> Short form of the feature context. Behaviour is defined in `spec.md`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | DONE (verification approved 2026-12-05; device QA pending), WI-0003 |
| Version | 1.0.0 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `quickstart.md`, `tasks.md`, `verification.md` |

Acceptance criteria to task IDs: `tasks.md` *Coverage matrix*. Code context: `lib/features/certificates/certificates.md`.

## Overview and scope
The owner adds, lists, views, edits and deletes certificates (CE-01 to CE-05), each with an optional PDF, JPG or PNG file, and reaches them from a "Certificates" row on Home. No account, backend or API. Out of scope: search, filter and sort, favorites, Recently Deleted screen, LO-03, LO-04; full list in `spec.md`.

## Screens and navigation
List, add/edit form, detail, full-screen file viewer, delete dialog and swipe row, Home row. Routes: `plan.md` *Routing*. The viewer and swipe-to-delete are not in the design; they are built from the design system (`spec.md` D17, D18).

## States and rules
Fields, validations, states, copy and own decisions D1-D31: `spec.md`. The form and chosen file survive app locking; they are not kept if the app is closed. Undo lasts 5 seconds. Approved deviation from CE-05.3: Undo on the form, PIN screens or viewer restores and stays there. The camera-refused message applies to iOS only.

## Data
Local and permanent, not a cache: SQLite `my_hub.db` with forward-only migrations, soft delete, files in app private storage with crash-safe staging. A damaged database is kept, never shown as empty, and has no in-app repair. Phone backup includes certificates and files; lock data is excluded. See `data-model.md`.

## Code structure
Approved by the user after a restructure: certificates self-contained in `lib/features/certificates/` (domain, data, presentation); only the `lib/shared/certificate_count/` interface is shared, for Home; `lib/shared/local_data/` and `lib/handlers/*` stay generic. Details: `plan.md`. The restructure was not re-reviewed by `plan-reviewer`.

## Dependencies and platform
Depends on FEAT-001. Approved: new packages (`plan.md` *New dependencies*; bundled SQLite is downloaded at build time), iOS camera and photo usage strings, iOS restore fix with a non-backed-up file marker, and non-additive shared changes (`plan.md` *Shared-module changes*).

## Implementation deviations (agent decisions, both slices)
- Western digits in Arabic are set in code (`lib/app/app_locale.dart`); `research.md` wrongly says they are the default.
- The attach sheet uses a phone icon for Camera; adding a camera icon is not decided.
- Issuer and issue date are on separate lines.
- A new message replaces the one on screen.
- Undo that returns after "Saved" or a failure is offered only for the time left.
- The Undo duration is defined twice, with a test that the two are equal.

## Open items
- Open issues 1-8: `verification.md` *Open issues*. The user deferred fixing 1-4 (2026-12-05).
- Pending device QA: `verification.md` *Not verified*; steps in `quickstart.md`. Nothing was run on iOS.
- Deferred tasks: T083-T085 (`tasks.md`).
- Questions and follow-ups: work item §7.

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 0.1.0 | 2026-12-05 | context-registrar | Created after plan approval |
| 1.0.0 | 2026-12-05 | context-registrar | Handoff: built, verification approved, deviations and open items recorded; reset wording corrected in `tasks.md` and `quickstart.md` |
