# Feature: Skills (FEAT-005)

> Short form of the feature context. Behaviour is defined in `spec.md`; structure and contracts in `plan.md` and `contracts/`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | Done (pending device QA) — `WI-0006` Completed 2026-12-11; spec approved (`U14`), plan approved (`U15`), verification approved (`U17`); not committed |
| Version | 1.0.0 |
| Related | `spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `contracts/file-plan.md`, `checklists/requirements.md`, `verification.md` |

Code context (written in Phase 05): `lib/features/skills/skills.md`.

## Overview and scope
The owner adds a skill (`SK-01`), views skills grouped by category with a 3-step level indicator (`SK-02`), links saved certificates as evidence (`SK-03`, Could, built in this run per `U4`), edits (`SK-04`) and deletes a skill with a 5-second Undo (`SK-05`). Extras chosen in `U6`, `U11`, `U12`: a Skills row on Home (`HOME-SK`), filter and sort (`SK-FS`) and a favorite star (`SK-FAV`). Behaviour follows the stories; look follows the Claude design (`U5`).

No account, backend or API (`U3`). Out of scope (`spec.md` *Out of Scope*): search; Settings > Recently Deleted screen and restore after the 5-second Undo; a "Recently updated" sort (`U12`); backend, sync, sharing or export; plus the other items listed there.

## Key decisions
Full text: `spec.md` *Own decisions* (`D1`–`D24`), `plan.md` *Own Decisions*, `WI-0006` §6.
- `D1` group heading spelling and group order (app language's order, "No category" last).
- `D5` duplicate-name warning dialog; `D6` "Open existing skill" goes through "Discard your changes?".
- `D14` the certificate side is unchanged by links; hidden links stay stored.
- `D19` when Updated at changes (not on favorite, unchanged save, Undo, or certificate delete/restore).
- `D24` tags trimmed and compared ignoring case.
- `U9` while a skill or certificate is soft-deleted its links are hidden; Undo restores them unchanged.
- `U13` Home order Certificates, Notes, Skills, Goals (amends `004` HOME-GO.1).
- Plan `A1` links stored by Skills and hidden by filtering against `CertificateLookup.listVisible()`; plan `A2` `SkillRepository.changes` also emits on certificate changes; plan `A3` save removes only links the owner removed (`unlinkedSince`). (`WI-0006` §6.1 rows `P-A1`–`P-A3`; intake `A1`–`A4` are different decisions.)
- Plan exceptions `E1`–`E5`: `plan.md` *Complexity Tracking*.

## Dependencies
- **Feature dependencies**: `FEAT-001`, `FEAT-002` (certificate links).
- **Code**: `lib/core/`; `lib/handlers/database/` (migration 4); `lib/shared/certificate_lookup/` (new); `lib/shared/skill_count/` (new); shared widgets in `lib/shared/widgets/`; `lib/navigation/`.
- **Approved R5 items (`U15`)**: listed in `plan.md` *R5 Items*.
- **New pub packages / permissions / native changes**: none.

## Built (Phase 05)
- Skills module: `lib/features/skills/` (domain, data, presentation); code doc `lib/features/skills/skills.md`.
- Shared contracts: `lib/shared/certificate_lookup/` (adapter `lib/features/certificates/data/repositories/certificate_lookup_impl.dart`), `lib/shared/skill_count/`.
- Storage: migration 4 in `lib/handlers/database/app_schema.dart` — tables `skills`, `skill_tags`, `skill_certificates`; indexes `skills_listing`, `skill_certificates_by_certificate`.
- Home Skills row: `lib/features/home/presentation/widgets/home_skills_row.dart`, `bloc/home_skills_cubit.dart`.
- Undo: `lib/app/app_undo_listener.dart` covers four areas.
- Deviations from `plan.md`: `WI-0006` §6.1 `IM-1`–`IM-30`.

## Links
- Spec: `specs/005-skills/spec.md`
- Plan: `specs/005-skills/plan.md`
- Contracts: `specs/005-skills/contracts/`
- Code doc: `lib/features/skills/skills.md` (Phase 05)
- Verification: `specs/005-skills/verification.md` (Phase 06)

## Verification (Phase 06)
Full report: `specs/005-skills/verification.md`. Format 571 files, 0 changed; analyze 0 issues; 1278 tests passed / 0 failed; coverage skills 95.7%, `lib/` 94.7%. 101 IDs: 95 verified, 4 partial, 2 not verified (all device/OS-only). UI matrix 16/16 runs pass. 1 LOW accepted (inline `'#label'` in `skills_filter_chips.dart:47`).

## Open items
Pending device QA (from `verification.md`):
1. `SC-001`: add a skill from Home in under 45 s.
2. Real out-of-storage banner (`SK-01.E9`).
3. OS backup includes skills and links and excludes App lock data (`FR-009`).
4. Airplane mode run of every scenario (`SC-009`).
5. App lock hides Skills screens, sheets, dialogs and Undo in the app switcher; unlocking returns to the same screen with form entries (`FR-007`, `SK-01.E11`).
6. Visual clipping, fonts, Arabic shaping, unthemed surfaces, and the Undo bar in RTL (`SC-008`).
7. iOS: re-check the build and run on a device (CocoaPods-to-SPM rewrite reverted, `IM-27`).
8. `quickstart.md` device checks 1–13 (Android and iOS).

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 0.1.0 | 2026-12-11 | context-registrar | Created after Phase 03 plan approval (`U15`) (`WI-0006`) |
| 0.2.0 | 2026-12-11 | context-registrar | Phase 05 built and reviewed: files built, deviations, pending device QA (T106 proposal, T107) |
| 1.0.0 | 2026-12-11 | context-registrar | Phase 06/07: verified (`verification.md`, `U17`), status Done (pending device QA), device-QA list (T109) |
