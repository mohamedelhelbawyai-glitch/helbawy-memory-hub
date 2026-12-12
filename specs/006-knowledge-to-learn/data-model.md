# Data Model: Knowledge to learn ("To learn")

There is no backend and no API contract (`U3`). Every entity, field and rule below comes from `spec.md` (`FR-001`–`FR-012`, `D1`–`D18`, `U3`–`U12`) and the Claude design. Nothing here adds a field the spec does not name; storage-only columns (`id`, `position`, `deleted_at`) carry the spec's "identity", "order" and "deleted marker".

## 1. Shared domain (narrow contracts, `lib/shared/`)

Each shared type exists because a second module must read or pass data across a feature boundary without importing the owning feature (`mobile-clean-architecture.md` §2; memory rule "only narrow contracts go in `lib/shared`").

| Type | Path | Fields / members | Why shared |
|---|---|---|---|
| `SkillReferenceLevel` | `lib/shared/skill_lookup/domain/entities/skill_reference.dart` | `enum SkillReferenceLevel { beginner, intermediate, advanced }` | Displays the linked skill's level on topic detail (`KL-05.E5`) without exposing or moving Skills' internal `SkillLevel` |
| `SkillReference` | `lib/shared/skill_lookup/domain/entities/skill_reference.dart` | `id` (`int`), `name` (`String`), `level` (`SkillReferenceLevel`). Value equality (`==`, `hashCode`) | Learning shows a linked skill's live name and level (`KL-05.E5`) and may not import `features/skills` |
| `SkillPrefill` | `lib/shared/skill_lookup/domain/entities/skill_prefill.dart` | `name` (`String`), `notes` (`String`). Value equality (`==`, `hashCode`) | Learning opens Skills' `/skills/new` route pre-filled with Name and Notes (Level defaults to `Beginner`, `KL-05.2`) without importing Skills |
| `SkillLookup` | `lib/shared/skill_lookup/domain/repositories/skill_lookup.dart` | `Stream<void> get changes`; `Future<Result<SkillReference?>> findVisible(int id)` | Read-only. Implemented by Skills (`SkillLookupImpl`), read by Learning. Returns `Success(null)` when soft-deleted or absent |
| `LearningCount` | `lib/shared/learning_count/domain/learning_count.dart` | `Stream<Result<int>> watch()` | Home shows the `"To learn"` count (`HOME-KL`) without importing Learning. Copy of `SkillCount` / `NoteCount` / `CertificateCount` |

## 2. Learning domain (`lib/features/learning/domain/entities/`)

| Type | Fields / values |
|---|---|
| `LearningStage` (`learning_stage.dart`) | `enum LearningStage { toLearn, learning, learned }` — declaration order = tab order (`KL-02.1`, `D1`) and detail/edit segmented control order (`U7`) |
| `LearningPriority` (`learning_priority.dart`) | `enum LearningPriority { low, medium, high }` — declaration order = segmented control & filter chip order (`U8`); `int get sortRank` (`high` → 0, `medium` → 1, `low` → 2) for High-first sorting (`KL-02.1`) |
| `LearningTopic` (`learning_topic.dart`) | `id` (`int`), `title` (`String`), `source` (`String?`, trimmed, null = none), `whatToCover` (`String?`, trimmed, null = none), `resourceLinks` (`List<String>`, trimmed valid URLs in order), `priority` (`LearningPriority`), `reviewOn` (`DateTime?`, calendar date only), `stage` (`LearningStage`), `stageChangedAt` (`DateTime?`, null until stage first changes), `learningNotes` (`String?`, trimmed, null = none), `linkedSkillId` (`int?`, at most one), `isFavorite` (`bool`), `tags` (`List<String>`, in order), `createdAt`, `updatedAt` (`DateTime`). Value equality; `copyWith(isFavorite:, stage:, stageChangedAt:)` for optimistic UI; `String get savedNotesForSkill` = `learningNotes` when non-empty, else `whatToCover` when non-empty, else `''` (`KL-05.2`, `U7`) |
| `LearningTopicDetail` (`learning_topic_detail.dart`) | `topic` (`LearningTopic`), `linkedSkill` (`SkillReference?`, null when unlinked OR when the linked skill is soft-deleted; `KL-05.E5`–`E7`, `D11`). `bool get hasVisibleLinkedSkill => linkedSkill != null`. `bool get canAddAsSkill => topic.stage == LearningStage.learned && linkedSkill == null` (`D10`, `KL-05.E1`, `KL-05.E2`). Value equality |
| `LearningLinkDraft` (`learning_link_draft.dart`) | `key` (`int`, local identity within one form session for `ValueKey`), `url` (`String`, default `''`) |
| `LearningTopicDraft` (`learning_topic_draft.dart`) | `title` (`String`), `source` (`String`), `whatToCover` (`String`), `links` (`List<LearningLinkDraft>`, defaults to `[LearningLinkDraft(key: 0)]`), `priority` (`LearningPriority`, default `medium`), `reviewOn` (`DateTime?`), `stage` (`LearningStage`, default `toLearn`), `tags` (`List<String>`) |
| `LearningSort` (`learning_list_query.dart`) | `enum LearningSort { priorityThenReviewDate, reviewDate, titleAToZ, recentlyUpdated }` — default `priorityThenReviewDate` (`KL-02.1`, `D4`) |
| `LearningListQuery` (`learning_list_query.dart`) | `stage` (`LearningStage`, default `toLearn`), `priorities` (`Set<LearningPriority>`), `favoritesOnly` (`bool`), `tags` (`Set<String>`, tag keys), `sort` (`LearningSort`, default `priorityThenReviewDate`) |
| `LearningTagOption` (`learning_list_query.dart`) | `key` (`String`, trimmed lower case), `label` (`String`, spelling shown) |
| `LearningTitleOrder` (`learning_title_order.dart`) | `enum LearningTitleOrder { latinFirst, arabicFirst }` + `int compare(String a, String b)` (same locale-aware folding rule as Skills' `NameOrder`) |
| `LearningValidation` (`validate_learning_topic.dart`) | `titleRequired` (`bool`), `invalidLinkKeys` (`Set<int>`); `bool get isValid => !titleRequired && invalidLinkKeys.isEmpty`. Value equality |

### 2.1 Rules (pure Dart, unit-tested)

**Text keys (`learning_text.dart`; `U8`)**

- `String keyOf(String text) => text.trim().toLowerCase()`. Single canonical function for case-insensitive tag deduplication and tag filter matching.

**Title order (`LearningTitleOrder`, `KL-FS.3`, `D4`)**

- `compare(a, b)`: compares `keyOf(a)` and `keyOf(b)` after folding Arabic letter variants (`أ`, `إ`, `آ`, `ٱ` → `ا`; `ة` → `ه`; `ى` → `ي`). First-character bucket ranking puts the app language's script first (`arabicFirst` or `latinFirst`), then the other of the two scripts, then **other** (digits, punctuation, emoji, other scripts), breaking ties by lower-cased code-point order. Total and transitive. Presentation picks the order from `Localizations.localeOf(context).languageCode == 'ar'`.

**Resource link URL validation (`ValidateLearningTopic`, `KL-01.2`, `KL-01.E4`, `FR-003`, `L1`)**

- Exact `002-certificates` D8 rule:
  - `isValidWebUrl(String raw)`:
    1. `final link = raw.trim();`
    2. Reject if `link.isEmpty` or `link.contains(RegExp(r'\s'))`.
    3. Reject if `!link.startsWith(RegExp('https?://', caseSensitive: false))`.
    4. Accept iff `Uri.tryParse(link)?.host.contains('.') == true`.
- `ValidateLearningTopic.call(LearningTopicDraft draft)`:
  - `titleRequired`: `draft.title.trim().isEmpty` (`KL-01.3`).
  - `invalidLinkKeys`: `{for (final row in draft.links) if (row.url.trim().isNotEmpty && !isValidWebUrl(row.url)) row.key}` (`KL-01.2`, `KL-01.E4`). Blank/whitespace-only link rows are never errors and are dropped on save.

**Draft (`learning_topic_draft.dart`; `FR-001`, `KL-01.E1`–`E3`, `KL-04.E1`, `U8`)**

- `static const maxTitleLength = 80`, `maxTags = 8`; `static String limitTitle(String)` by runes (same as `GoalDraft.limitTitle` / `SkillDraft.limitName`).
- `factory LearningTopicDraft.of(LearningTopic topic)` (Edit opening; `KL-04.E1`): copies `title`, `source ?? ''`, `whatToCover ?? ''`, `priority`, `reviewOn`, `stage`, `tags`, and maps `resourceLinks` to `[for (final (index, url) in topic.resourceLinks.indexed) LearningLinkDraft(key: index, url: url)]` — or `[const LearningLinkDraft(key: 0)]` when `resourceLinks` is empty. Does **not** carry `learningNotes` (`D6`).
- `withTag(String raw)`: trim, drop one leading `#` and trim again; ignore when empty, when `keyOf(tag)` matches an existing tag (`U8`), or when 8 tags already exist. `withoutTag(String tag)`.
- `withLinkAdded(int key)`: appends `LearningLinkDraft(key: key)`.
- `withLinkChanged(int key, String url)`: replaces `url` on the matching row.
- `withLinkRemoved(int key, {required int replacementKey})`: if `links.length > 1`, removes the row with `key`; if `links.length == 1`, replaces it with `[LearningLinkDraft(key: replacementKey)]` so the sole row clears to empty (`KL-01.E3`).
- `withReviewOn(DateTime? date)`: sets or clears `reviewOn` (calendar date only; any past, today or future date allowed, `U8`).
- `List<String> get resolvedLinks`: `[for (final link in links) if (link.url.trim().isNotEmpty) link.url.trim()]` (blank rows dropped, remaining URLs trimmed in order, `KL-01.E3`, `KL-01.E4`).
- `LearningTopicDraft resolvedForSave()`: trims `title` (limit 80 runes), trims `source` and `whatToCover`, drops blank link rows and trims remaining URLs.
- Value equality (`==`, `hashCode`): compares `title`, `source`, `whatToCover`, `priority`, `reviewOn`, `stage`, `tags` in order, and `links` by their `url` strings in order (ignoring local `key`).

**Stage-change date (`LearningStageChange`, `learning_stage_change.dart`; `KL-03.1`, `KL-03.E1`, `KL-04.E5`, `D7`)**

- `static DateTime? dateFor({required LearningStage newStage, required LearningStage previousStage, required DateTime? previousDate, required DateTime now})`:
  - `newStage == previousStage` → `previousDate` (kept unchanged, including `null` if never changed).
  - `newStage != previousStage` → `now`.

**List query & sorting (`LearningListQuery`; `KL-02.1`, `KL-02.E1`, `KL-FS.1`–`KL-FS.7`, `D1`, `D2`, `D4`, `D5`, `L3`)**

- `bool matchesFilters(LearningTopic topic)` (tab-independent filters):
  - `priorities.isEmpty || priorities.contains(topic.priority)`
  - `!favoritesOnly || topic.isFavorite`
  - `tags.isEmpty || topic.tags.any((tag) => tags.contains(keyOf(tag)))`
  - All three groups combine with AND; within `priorities` and `tags`, options combine with OR (`KL-FS.2`).
- `bool matches(LearningTopic topic)` = `topic.stage == stage && matchesFilters(topic)`.
- `List<LearningTopic> select(List<LearningTopic> topics, LearningTitleOrder order)`: `topics.where(matches)` sorted by `sort` (every sort breaks final ties with `updatedAt DESC, id DESC` per `L3` / `KL-02.E1` / `KL-FS.3`):
  1. `priorityThenReviewDate` (default, `KL-02.1`): `a.priority.sortRank.compareTo(b.priority.sortRank)`, then `_compareReviewOn(a.reviewOn, b.reviewOn)` (earliest date first, `null` last), then `b.updatedAt.compareTo(a.updatedAt)`, then `b.id.compareTo(a.id)`.
  2. `reviewDate`: `_compareReviewOn(a.reviewOn, b.reviewOn)`, then `a.priority.sortRank.compareTo(b.priority.sortRank)`, then `b.updatedAt.compareTo(a.updatedAt)`, then `b.id.compareTo(a.id)`.
  3. `titleAToZ`: `order.compare(a.title, b.title)`, then `b.updatedAt.compareTo(a.updatedAt)`, then `b.id.compareTo(a.id)`.
  4. `recentlyUpdated`: `b.updatedAt.compareTo(a.updatedAt)`, then `b.id.compareTo(a.id)`.
- `int matchCount(List<LearningTopic> topics)`: count of `topics` matching `matches(topic)` in the **selected tab** (`"Show N"`, `KL-FS.1`).
- `static Map<LearningStage, int> countByStage(List<LearningTopic> topics)`: every stage present (0 when none); counts all non-deleted topics per stage, ignoring filters (`KL-FS.6`, `SC-003`).
- `static List<LearningTagOption> tagOptionsOf(List<LearningTopic> topics, LearningTitleOrder order)`: one option per `keyOf(tag)` across all non-deleted topics; label = spelling on the most recently updated topic (ties: higher `id`) using that tag; sorted by `order.compare(label)` (`KL-FS.1`).
- `int get activeCount` = `priorities.length + tags.length + (favoritesOnly ? 1 : 0) + (sort != LearningSort.priorityThenReviewDate ? 1 : 0)` (`KL-FS.4`).
- `LearningListQuery cleared()`: keeps `stage`, resets `priorities: {}`, `favoritesOnly: false`, `tags: {}`, `sort: LearningSort.priorityThenReviewDate` (`KL-FS.5`).
- `copyWith(...)`, `withoutPriority`, `withoutTag`, `withoutFavoritesOnly`, `withDefaultSort`.

## 3. Database (`lib/handlers/database/app_schema.dart`, migration 5)

`appMigrations` becomes `[_createCertificates, _createNotes, _createGoals, _createSkills, _createLearningTopics]` (schema version 5). Migrations 1–4 are untouched. `PRAGMA foreign_keys = ON` is already set in `AppDatabase._configure`.

```sql
CREATE TABLE learning_topics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  source TEXT,                          -- trimmed; null = not filled
  what_to_cover TEXT,                   -- trimmed; null = not filled
  priority TEXT NOT NULL CHECK (priority IN ('low', 'medium', 'high')),
  review_on TEXT,                       -- 'yyyy-MM-dd', null = no review date
  stage TEXT NOT NULL CHECK (stage IN ('to_learn', 'learning', 'learned')),
  stage_changed_at INTEGER,             -- epoch ms; null until stage first changes
  learning_notes TEXT,                  -- trimmed; null = not filled
  linked_skill_id INTEGER REFERENCES skills(id) ON DELETE SET NULL,
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,          -- epoch ms
  updated_at INTEGER NOT NULL,          -- epoch ms
  deleted_at INTEGER                    -- null = visible
);
CREATE INDEX learning_topics_listing
ON learning_topics (deleted_at, stage, updated_at, id);
CREATE INDEX learning_topics_by_skill
ON learning_topics (linked_skill_id) WHERE linked_skill_id IS NOT NULL;

CREATE TABLE learning_topic_links (
  topic_id INTEGER NOT NULL REFERENCES learning_topics(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  url TEXT NOT NULL CHECK (length(trim(url)) > 0),
  PRIMARY KEY (topic_id, position)
);

CREATE TABLE learning_topic_tags (
  topic_id INTEGER NOT NULL REFERENCES learning_topics(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (topic_id, position)
);
```

Stored enum strings (`LearningTopicRowModel`):
- `priorityNames`: `low`, `medium`, `high` ↔ `LearningPriority.low`, `.medium`, `.high`.
- `stageNames`: `to_learn`, `learning`, `learned` ↔ `LearningStage.toLearn`, `.learning`, `.learned`.

### 3.1 How the skill link lifecycle works (`U4`, `FR-004`, `D11`, `D13`)

- `linked_skill_id` lives only on `learning_topics`. The Skills feature never reads or writes `learning_topics` (`FR-012`, `D13`).
- **Topic soft-deleted**: topic is absent from all reads; `skills` is completely untouched; Undo clears `deleted_at` and restores `linked_skill_id` (`KL-04.E10`, `KL-04.E11`).
- **Linked skill soft-deleted**: `skills.deleted_at` is set; `learning_topics.linked_skill_id` is untouched. `LearningTopicRepositoryImpl.find(id)` calls `SkillLookup.findVisible(linkedSkillId)` → returns `Success(null)` → link is hidden on topic detail, `updated_at` stays unchanged, and (if `Learned`) `"Add as skill"` is offered again (`KL-05.E6`).
- **Linked skill restored via Undo within 5 s**: `SkillLookup.changes` fires → `LearningTopicRepository.changes` fires → open topic detail re-reads → `findVisible` returns the skill again → `// Linked skill` reappears (`KL-05.E7`). If a newer skill was already linked in the meantime, `linked_skill_id` points to the newer skill and is unaffected.
- **Topic moved back from `Learned` to `Learning` or `To learn`**: `linked_skill_id` is untouched and remains visible while the skill is not deleted (`KL-05.E9`).
- **Topic edited in Edit form**: `update` does not touch `linked_skill_id`, `learning_notes`, `is_favorite`, or `created_at` (`KL-04.E1`, `D6`, `D11`).

### 3.2 Queries and writes (`LearningTopicLocalDatasource`)

| Operation | SQL behaviour | Spec |
|---|---|---|
| `readVisible({int? id})` | `learning_topics WHERE deleted_at IS NULL [AND id = ?] ORDER BY updated_at DESC, id DESC`, plus `learning_topic_links ORDER BY topic_id, position` and `learning_topic_tags ORDER BY topic_id, position`, in one read transaction | `KL-02.1`, `FR-006` |
| `countVisible()` | `SELECT COUNT(*) FROM learning_topics WHERE deleted_at IS NULL` | `HOME-KL.1`, `HOME-KL.3` |
| `insert(LearningTopicDraft draft, {required DateTime now})` | one transaction: insert `learning_topics` (`stage = 'to_learn'`, `stage_changed_at = NULL`, `learning_notes = NULL`, `linked_skill_id = NULL`, `is_favorite = 0`, `created_at = updated_at = now`), insert `learning_topic_links` `position` 0.., insert `learning_topic_tags` `position` 0..; returns id | `KL-01.1`, `KL-01.4`, `KL-01.E7` |
| `update(int id, LearningTopicDraft draft, {required DateTime now})` | one transaction: read `stage, stage_changed_at` where visible (none → `MissingLearningTopic`); compute `nextStageChangedAt = LearningStageChange.dateFor(...)`; update `title, source, what_to_cover, priority, review_on, stage, stage_changed_at, updated_at = now` where visible; replace `learning_topic_links` and `learning_topic_tags`. Keeps `learning_notes`, `linked_skill_id`, `is_favorite`, `created_at` | `KL-04.1`, `KL-04.E1`, `KL-04.E5`, `KL-04.E8`, `D6` |
| `updateStage(int id, LearningStage stage, {required DateTime now})` | one transaction: read `stage` where visible (none → `MissingLearningTopic`); if already `stage` → no-op; else `UPDATE learning_topics SET stage = ?, stage_changed_at = ?, updated_at = ? WHERE deleted_at IS NULL AND id = ?` | `KL-03.1`, `KL-03.E1`, `KL-03.E2`, `D7` |
| `updateLearningNotes(int id, String? notes, {required DateTime now})` | `UPDATE learning_topics SET learning_notes = ?, updated_at = ? WHERE deleted_at IS NULL AND id = ?` (0 rows → `MissingLearningTopic`); empty trimmed stored as `NULL` | `KL-03.2`, `KL-03.E5`, `D8` |
| `setLinkedSkill(int id, {required int skillId, required DateTime now})` | `UPDATE learning_topics SET linked_skill_id = ?, updated_at = ? WHERE deleted_at IS NULL AND id = ?` (0 rows → `MissingLearningTopic`) | `KL-05.3`, `KL-05.E10`, `D16` |
| `setFavorite(int id, {required bool isFavorite})` | `UPDATE learning_topics SET is_favorite = ? WHERE deleted_at IS NULL AND id = ?` (0 rows → `MissingLearningTopic`); **never** touches `updated_at` | `KL-FAV.2`, `D16` |
| `markDeleted(int id, {required DateTime now})` | `UPDATE learning_topics SET deleted_at = ? WHERE deleted_at IS NULL AND id = ?` (0 rows → `MissingLearningTopic`); links, tags, `linked_skill_id` and `updated_at` stay | `KL-04.2`, `KL-04.E10` |
| `unmarkDeleted(int id)` | `UPDATE learning_topics SET deleted_at = NULL WHERE deleted_at IS NOT NULL AND id = ?` (0 rows → `MissingLearningTopic`); everything else stays | `KL-04.E11`, `D16` |

Error mapping (`LearningTopicRepositoryImpl`, copied from `SkillRepositoryImpl`): reads → `storageUnreadable` (also when `SkillLookup.findVisible` fails during `find`); writes → `notFound` for `MissingLearningTopic`, `storageFull` for `ENOSPC` (28) / `SQLITE_FULL` (13), else `saveFailed`. `StartupCleanup.run()` is awaited before each read and write.

## 4. Migrations, damaged storage, reset, backup

- **v4 → v5**: `onUpgrade` runs `_createLearningTopics` in sqflite's version transaction; certificates, notes, goals and skills rows stay (tested in `app_database_test.dart`).
- **Damaged database**: unchanged `AppDatabase` behaviour; a read failure is `storageUnreadable` and shows the read error, never the empty state (`KL-02.E6`, `KL-02.E8`, `HOME-KL.4`).
- **Reset** (`FR-008`, `KL-04.E15`): `EraseAppData` → `LocalData.eraseAll()` → `AppDatabase.delete()` removes `my_hub.db`, erasing all learning topics, links and tags (including deleted ones). No change to `lib/shared/local_data/`.
- **Backup** (`FR-009`): `my_hub.db` is already in device backup; App lock data stays excluded. No platform change.

## 5. Updated at (`D16`)

| Action | `updated_at` | `stage_changed_at` |
|---|---|---|
| Create | now | `null` |
| `"Save changes"` with real changes, Stage unchanged | now | untouched |
| `"Save changes"` with real changes, Stage changed | now | now |
| `"Save changes"` with no changes | untouched (no write, `KL-04.E2`) | untouched |
| Stage changed on detail (different stage) | now | now |
| Tap already-selected stage on detail | untouched (no-op, `KL-03.E2`) | untouched |
| `"Save notes"` on detail | now | untouched |
| Link newly created skill (`KL-05.3`) | now | untouched |
| Favorite toggle, delete, Undo | untouched | untouched |
| Linked skill deleted or restored in Skills | untouched (no Learning write) | untouched |
