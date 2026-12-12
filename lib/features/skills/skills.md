# skills

## Purpose
The owner records skills with a name, category, level (Beginner, Intermediate, Advanced), years of experience (0-60), last used, notes, tags, a star and links to certificates; stored locally in SQLite (`my_hub.db`, tables `skills` and `skill_certificates`, schema version 4); no network. Spec: `specs/005-skills/`.

## Flows
- Home row "Skills" (between Notes and Goals) with the count -> list (`/skills`).
- List: "Add skill"; groups by category with `// category` headings A to Z in the app language, spellings merged ignoring case (heading from the most recently updated skill, D1), "No category" last; rows A to Z by name with years (none for 0), the level indicator, up to 2 tags +N and a star that never opens the row (D8); empty state `$ ls skills/ → 0`; placeholders while reading; read error with Try again and Reset app.
- Detail (`/skills/:id`): name, tags, facts card (category, years, last used; a dash when not set), `// Level` with the indicator and its name (D7, D9), notes when filled, `// Linked certificates` A to Z by title with issuer, hidden when none are visible (D13); a linked certificate opens on top and Back returns; star; failed saves revert and say "Could not save. Try again."; a missing skill shows "This item is gone".
- Add (`/skills/new`, no tabs) and Edit (`/skills/:id/edit`): name (80 characters), category, level (segmented), years with Less / More (0-60, D3), last used up to today (D4; a stored later date is kept), notes, tags (up to 8, ignoring case, D24), linked certificates with "Remove link" and "Link certificate" (bottom sheet, A to Z, ticked from the current links, "Done" applies, dismiss changes nothing; empty, loading and "Try again" states, D11, A4, A9). A new or renamed name already used asks "You already have this skill": "Save anyway" saves, "Open existing skill" asks to discard, then closes the form and opens that skill on top (D5, D6, A5); dismiss keeps the form. Saved -> list (new) or detail (edit) with "Saved"; unchanged edit leaves without writing; discard question on Cancel / Back with changes; storage-full banner, other failures "Could not save. Try again."; a skill deleted meanwhile shows "This item is gone".
- Delete (from detail): "Move to Recently Deleted?" with the 5-second note, then the list; "Moved to Recently Deleted" with Undo for 5 seconds, one offer shared with Certificates, Notes, Goals and To learn (a new delete in any area withdraws the others); Undo restores the skill with its links and opens its detail when browsing; the links of a deleted skill are kept; reset erases skills, tags and links and withdraws the offer (D15). Skills detail and delete do not inspect or modify learning topics (`FR-012`).
- Additive cross-feature integration (WI-0007): `SkillLookupImpl` exposes visible skills and change events via `lib/shared/skill_lookup/` (`SkillLookup`, `SkillReference`); `/skills/new` accepts an optional `SkillPrefill` (`name`, `notes`) with `SkillFormCompletion.returnId` so another area can pre-fill a new skill and receive the saved `skillId` on pop (untouched pre-fill skips the Discard dialog on `"Open existing skill"`, edited/normal forms keep it).
- Filter and sort (list, once there are skills): "Filter and sort (N)" opens a sheet with `// Sort by` (Name A to Z default, Last used with undated last, D18), "Favorites only", `// Level` (three chips) and `// Tags` (one chip per tag ignoring case, D24; hidden with no tags) and "Show N"; dismiss changes nothing; active choices show as chips with "Remove filter" and "Clear all"; empty groups hide; "No matches" (Skills body, D23) with "Clear all"; the detail's Back keeps them and opening Skills from Home resets them (D17).
- Level indicator: three equal segments filled 1 / 2 / 3 from the start side, read aloud as "Level: {level}" (D7).

## State holders
| Holder | Role |
|---|---|
| `SkillsListCubit` | list, filters and sort, star |
| `SkillDetailCubit` | one skill with its visible linked certificates, star |
| `SkillFormBloc` | new or edited skill, duplicate check under `isSaving` (A6), Save anyway, saves keeping hidden links (A3) |
| `LinkableCertificatesCubit` | the picker's certificates, read each time it opens (A4) |
| `SkillDeletionCubit` | app-wide delete and 5-second Undo, owned by `MyHubApp`, shown by `AppUndoListener`, cleared by `AppGate` on erase (A10) |
| `HomeSkillsCubit` (Home) | the Skills count, through `shared/skill_count/` |

## Decisions
- Point to D1-D24 in `specs/005-skills/spec.md` and A1-A10 in `specs/005-skills/plan.md`.
- Links are stored by Skills and hidden by filtering against `CertificateLookup.listVisible()`; certificate deletes never write to skills (A1, D14, U9).
- `SkillRepository.changes` also emits on certificate changes, so an open detail updates live (A2).

## Layers
- `domain/`: entities (`Skill`, `SkillLevel`, `SkillDetail`, `SkillDraft`, `SkillDuplicates`, `SkillListQuery`, `SkillGroup`, `NameOrder`), repository interface, one use case per action.
- `data/`: row model, SQL datasource, `SkillRepositoryImpl`, `SkillCountImpl`, `SkillLookupImpl`.
- `presentation/`: `bloc/`, `pages/`, `widgets/`.

## Depends on
`core/`, `handlers/database/`, `shared/certificate_lookup/` (never `features/certificates`), `shared/skill_count/`, `shared/skill_lookup/` (never `features/learning`), `shared/local_data/`, shared widgets, `navigation/app_routes.dart`. Home reads skills only through `shared/skill_count/`.

## Status
WI-0006 built: S1a/S1b domain and data (migration 4, `skill_certificates`), S2 list, detail and Home row, S3 add / edit form, duplicate question and certificate links, S4 delete with Undo, filter and sort, UI matrix. Status: done (pending review: code review and registry run by the orchestrator). Device checks in `specs/005-skills/quickstart.md` are pending device QA.
