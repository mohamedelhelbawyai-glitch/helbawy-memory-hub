# learning

## Purpose
The owner tracks knowledge to learn ("To learn") with a title, source, what to cover, resource links, priority (`Low`, `Medium`, `High`), optional review date, stage (`To learn`, `Learning`, `Learned`) with stage-change date, separate learning notes, tags, favorite star, and an optional link to a skill; stored locally in SQLite (`my_hub.db`, tables `learning_topics`, `learning_topic_links`, `learning_topic_tags`, schema version 5); offline-first (only external browser handoff for resource links). Spec: `specs/006-knowledge-to-learn/`.

## Flows
- Home row `"To learn"` (5th row below Goals, open-book icon) with live count → list (`/learning`).
- List: `"Add topic"`, filter & sort button and chips once topics exist, three stage tabs (`To learn`, `Learning`, `Learned`) with filter-independent counts; default sort Priority (High → Medium → Low), then earliest Review on date (undated last), then `updatedAt DESC, id DESC`; rows show single-line ellipsis title, resource link count (Arabic CLDR plurals with Western digits) + formatted Review on date (or `"No review date"`), priority badge (`High` warning, `Medium` outline, `Low` neutral), up to 2 tags + `+N`, and star that never opens detail; empty state `$ ls learning/ → 0`, empty tab `"{Stage} · 0"` (precedence over no matches), no-matches state with `"Clear all"`, loading placeholders, and read error with Try again and Reset app.
- Detail (`/learning/:id`): priority badge + caption, wrapping title, tags, facts card (`// Source`, `// Priority`, `// Review on` with `—` when unset), `// Stage` 3-option immediate control with `"Stage updated {date}"` once changed, `// Linked skill` tile (pushing skill detail on top; hidden when soft-deleted and restored on skill Undo) or `"Add as skill"` action when `Learned` and unlinked, `// Resource links` (stripped scheme in LTR, external browser launch via `LinkOpener`), `// What to cover`, `// Learning notes` with controlled sync (`notesSyncVersion`), `"Save notes"` button, out-of-storage banner, and Back/Edit/Add-as-skill discard guard; star, Edit and Delete in top bar.
- Add (`/learning/new`, no tabs) and Edit (`/learning/:id/edit`): title (80 runes), optional source, optional what to cover, dynamic keyed resource links (`http://`/`https://` with non-empty host, `"Add another link"`, `"Remove link"`), priority (`Low`/`Medium`/`High`, default `Medium`), optional review date (any date allowed), stage (Edit only), tags (up to 8, ignoring case). Saved → `/learning?created=id` selecting `To learn` tab (new) or `/learning/:id` (edit, with `offerSkill` token if moved to `Learned` while unlinked) with `"Saved"`; unchanged edit leaves without writing; discard question on Cancel/Back with changes; storage-full banner, other failures `"Could not save. Try again."`; missing topic shows `"This item is gone"`.
- Turn learned topic into a skill (`KL-05`): moving an unlinked topic to `Learned` (from detail or Edit) asks `"Add as a skill?"` once; accepting (or tapping `"Add as skill"` on a `Learned` unlinked topic) checks unsaved learning notes (`L2`), pushes `/skills/new` pre-filled via `SkillPrefill(name: title, notes: savedNotesForSkill)` with `SkillFormCompletion.returnId`, and links the returned `skillId` to the topic. Moving back from `Learned` keeps an existing skill link; soft-deleting a linked skill hides the tile without mutating the topic and Undo restores it.
- Delete (from detail): `"Move to Recently Deleted?"` with the 5-second note, then `/learning`; `"Moved to Recently Deleted"` with Undo for 5 seconds, one offer shared with Certificates, Notes, Goals and Skills (a new delete in any area withdraws the others); Undo restores the topic unchanged (links, tags, notes, stage, stage-change date, favorite, skill link) and opens its detail when browsing; deleting a topic never modifies its linked skill; reset erases all learning topics, links and tags (including deleted) and withdraws the offer.
- Filter and sort (list, once topics exist): `"Filter and sort (N)"` opens a sheet with `// Sort by` (`"Priority, then review date"` default, `"Review date"`, `"Title A to Z"`, `"Recently updated"`), `"Favorites only"`, `// Priority` (`Low`, `Medium`, `High`), `// Tags` (case-merged `#tag` chips, hidden when none), live `"Show N"` for the selected tab, and `"Clear all"`; dismiss changes nothing; active choices show as chips with `"Remove filter"` and `"Clear all"`; switching tabs keeps filters & sort while tab counts ignore filters; detail Back keeps filters & sort, reopening from Home resets tab, filters and sort.

## State holders
| Holder | Role |
|---|---|
| `LearningListCubit` | tabbed list, filters/sort query, optimistic row favorite |
| `LearningTopicDetailCubit` | single topic, immediate stage change, learning notes draft/save, external links, star, skill link |
| `LearningTopicFormBloc` | new or edited topic, keyed dynamic links, validation, `D16` `updated_at` rules, `offerSkillToken` |
| `LearningTopicDeletionCubit` | app-wide delete and 5-second Undo, owned by `MyHubApp`, shown by `AppUndoListener`, cleared by `AppGate` on erase |
| `HomeLearningCubit` (Home) | live topic count via `shared/learning_count/` |

## Decisions
- Spec decisions `D1`–`D18` in `specs/006-knowledge-to-learn/spec.md`; technical decisions `A1`–`A11` and carried notes `M1`, `L1`–`L3`, `P-M1`, `P-L1`–`P-L3` in `specs/006-knowledge-to-learn/plan.md`.
- Zero cross-feature imports: Learning reads linked skills only through `lib/shared/skill_lookup/` (`SkillLookup`, `SkillReference`, `SkillReferenceLevel`, `SkillPrefill`), backed by additive `SkillLookupImpl` in Skills; Home reads topic counts only through `lib/shared/learning_count/` (`LearningCount`).
- `LearningTopicRepository.changes` merges topic writes with `SkillLookup.changes` only while listened, so open detail screens reflect skill edits, soft-deletes, and Undos live.

## Layers
- `domain/`: entities (`LearningStage`, `LearningPriority`, `LearningTopic`, `LearningTopicDetail`, `LearningLinkDraft`, `LearningTopicDraft`, `LearningStageChange`, `LearningTitleOrder`, `LearningListQuery`, `LearningSort`, `LearningTagOption`, `keyOf`), `LearningTopicRepository`, 13 use cases.
- `data/`: `LearningTopicRowModel`, `LearningTopicLocalDatasource`, `LearningTopicRepositoryImpl`, `LearningCountImpl`.
- `presentation/`: `bloc/`, `pages/`, `widgets/`.

## Depends on
`core/`, `handlers/database/`, `shared/skill_lookup/` (never `features/skills`), `shared/learning_count/`, `shared/link_opener/`, `shared/local_data/`, shared widgets, `navigation/app_routes.dart`.

## Status
WI-0007 built: S1a/S1b domain and data (migration 5, `learning_topics`, `learning_topic_links`, `learning_topic_tags`, `SkillLookupImpl`), S2 tabbed list, detail and Home 5th row, S3 topic form and `KL-05` add-as-skill conversion, S4 delete with 5-area Undo, filter & sort, 16-run UI matrix and docs. Status: done (pending review: code review and registry run by the orchestrator). Device checks in `specs/006-knowledge-to-learn/quickstart.md` are pending device QA.
