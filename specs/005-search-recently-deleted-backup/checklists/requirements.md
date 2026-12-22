# Specification Quality Checklist: Search, Recently Deleted and Backup

**Purpose**: Validate specification completeness and quality before planning
**Created**: 2026-12-14
**Feature**: [spec.md](../spec.md)

Author self-check (solo, checked against `spec.md` on disk), 2026-12-14. Not a review verdict.

## Content Quality

- [x] No implementation details (no packages, tables, class or file names; file extension and name pattern in D17 are user-visible)
- [x] Focused on owner value
- [x] Intake inputs (`I0`–`I9`, `U2`–`U5`) recorded in the Intake record
- [x] All mandatory sections completed

## Requirement Completeness

- [x] Each of the 19 acceptance criteria of `SO-01`–`SO-04`, `HB-02`, `HB-03` has a scenario with its own ID (checked by search on disk)
- [x] No unlisted `[NEEDS CLARIFICATION]`; the three open questions (`Q-1`–`Q-3`) have defaults
- [x] Every requirement traces to a story, the design, an earlier feature rule, a user decision or a marked own decision (`D1`–`D24`)
- [x] Success criteria are measurable and technology-agnostic
- [x] Error paths covered: read failure, failed restore or purge, wrong password, foreign and newer files, damaged file, out of storage, partial failure
- [x] Edge cases cover the profile list: offline (n/a), empty, error with retry, permission denied (n/a), guest vs signed-in (n/a), app lock, Reset racing, UI matrix (light/dark × English/Arabic, small width, large text)
- [x] Scope bounded: Out of Scope lists Skills and Knowledge, bulk actions, scheduled backup, Home extras
- [x] Dependencies and assumptions identified (`FEAT-001`–`FEAT-004`; two assumptions to verify in Phase 03)

## Feature Readiness & Traceability

- [x] All functional requirements map to scenarios (`FR-001`–`FR-018`)
- [x] Conflicts between stories, design and app text listed with resolutions (8)
- [x] Own decisions marked for approval (`D1`–`D24`), including every Backup screen (`U3`)
- [x] New copy listed in both languages where the design has it; Backup and a few new Arabic strings are marked "to write" for Phase 03
- [x] Re-read from disk as a fresh reader (below)
- [ ] User approved at the Phase 02 checkpoint

## Independent re-read (fresh reader, from disk, 2026-12-14)

Scope kept small on purpose (the user finds full review loops costly): acceptance-criteria coverage by search (19 of 19 present once each), the conflict list against the design source and app text (`forgotBody` verified in `lib/l10n/app_en.arb`), and wording of the scenarios that quote user copy.

| # | Severity | Finding | Action |
|---|---|---|---|
| 1 | LOW | `SO-03.E5` wording was unclear | Reworded |
| 2 | LOW | `forgotBody` conflict was stated as "may not mention it" | Verified, made concrete, added `D24` |
| 3 | MEDIUM | Two assumptions (real `deleted_at` timestamps, files kept until purge) are not yet checked in code | Carried to Phase 03 as first research items |
| 4 | MEDIUM | Arabic for new strings not yet written | Planned for Phase 03, approved with the plan |

Verdict: no CRITICAL or HIGH finding. Not an independent agent review (solo mode).
