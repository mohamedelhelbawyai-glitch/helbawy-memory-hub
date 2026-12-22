# Data Model: Skills

There is no backend and no API contract (`U3`). Every entity, field and rule below comes from `spec.md` (`FR-001`–`FR-012`, `D1`–`D24`, `U5`–`U14`) and the Claude design. Nothing here adds a field the spec does not name; storage-only columns (`id`, `position`, `deleted_at`) carry the spec's "identity", "order" and "deleted marker".

## 1. Shared domain (narrow contracts, `lib/shared/`)

Each shared type exists because a second module must read it without importing the owning feature (`mobile-clean-architecture.md` §2; memory rule "only narrow contracts go in `lib/shared`").

| Type | Path | Fields / members | Why shared |
|---|---|---|---|
| `CertificateReference` | `lib/shared/certificate_lookup/domain/entities/certificate_reference.dart` | `id` (`int`), `title` (`String`), `issuer` (`String`). Value equality. | Skills shows and picks certificates (`SK-03`) and may not import `features/certificates` |
| `CertificateLookup` | `lib/shared/certificate_lookup/domain/repositories/certificate_lookup.dart` | `Stream<void> get changes`; `Future<Result<List<CertificateReference>>> listVisible()` | Read-only. Implemented by Certificates (`CertificateLookupImpl`), read by Skills |
| `SkillCount` | `lib/shared/skill_count/domain/skill_count.dart` | `Stream<Result<int>> watch()` | Home shows the Skills count (`HOME-SK`) without importing Skills. Copy of `NoteCount` / `CertificateCount` |

`certificates.issuer` is `NOT NULL` in migration 1, so "issuer (when set)" (`SK-03.E1`) always has a value in stored data; the widget still hides an empty issuer.

## 2. Skills domain (`lib/features/skills/domain/entities/`)

| Type | Fields / values |
|---|---|
| `SkillLevel` (`skill_level.dart`) | `enum SkillLevel { beginner, intermediate, advanced }`; `int get filledSegments => index + 1` (`D7`); `static const segments = 3`. Declaration order = segment order and filter chip order |
| `Skill` (`skill.dart`) | `id` (`int`), `name` (`String`), `category` (`String?`, trimmed, null = none), `level` (`SkillLevel`), `yearsOfExperience` (`int` 0–60), `lastUsed` (`DateTime?`, date only), `notes` (`String?`), `isFavorite` (`bool`), `tags` (`List<String>`, in order), `createdAt`, `updatedAt` (`DateTime`). Value equality; `copyWith(isFavorite:)` for the optimistic star |
| `SkillDetail` (`skill_detail.dart`) | `skill` (`Skill`), `linkedCertificates` (`List<CertificateReference>`, only visible certificates; shown title A to Z with `NameOrder` in presentation). Pattern `CertificateDetail` |
| `SkillDraft` (`skill_draft.dart`) | `name` (`String`), `category` (`String`), `level` (`SkillLevel`, default `beginner`), `yearsOfExperience` (`int`, default 0), `lastUsed` (`DateTime?`), `notes` (`String`), `tags` (`List<String>`), `linkedCertificates` (`List<CertificateReference>`) |
| `SkillSort` (`skill_list_query.dart`) | `enum SkillSort { nameAToZ, lastUsed }` (default `nameAToZ`, `U12`) |
| `SkillListQuery` (`skill_list_query.dart`) | `levels` (`Set<SkillLevel>`), `favoritesOnly` (`bool`), `tags` (`Set<String>`, tag keys), `sort` (`SkillSort`) |
| `SkillTagOption` (`skill_list_query.dart`) | `key` (`String`, trimmed lower case), `label` (`String`, spelling shown) |
| `SkillGroup` (`skill_groups.dart`) | `category` (`String?`, heading spelling; null = "No category"), `skills` (`List<Skill>`, ordered) |
| `NameOrder` (`name_order.dart`) | `enum NameOrder { latinFirst, arabicFirst }` + `int compare(String a, String b)` (see §2.1, research R-7) |
| `SkillDuplicate` (`skill_duplicate.dart`) | `sealed class DuplicateCheck`; `NoDuplicate`; `DuplicateOf(int skillId)` |

### 2.1 Rules (pure Dart, unit-tested)

**Text keys (`skill_text.dart`; `U7`, `U8`, `D24`)**

- `String keyOf(String text) => text.trim().toLowerCase()`. One function for category grouping, duplicate names and tag identity.

**Name order (`NameOrder`, `D1`, `D2`, `D11`)**

- `compare(a, b)`: compares `keyOf(a)` and `keyOf(b)` after folding Arabic letter variants for comparison only (`أ`, `إ`, `آ`, `ٱ` → `ا`; `ة` → `ه`; `ى` → `ي`). Each key falls in a bucket by its first character: the app language's script (Arabic for `arabicFirst`, Latin for `latinFirst`), then the other of the two, then **other** (digits, punctuation, emoji, any other script). Buckets compare first; inside a bucket, lower-cased code-point order; equal keys compare equal. Ranking by bucket then by one total order keeps `compare` total and transitive. Presentation picks the value from the current locale. Resolved by `U15` (Q1: `NameOrder`, no collation package).

**Draft (`skill_draft.dart`; `FR-001`, `SK-01.E2`, `D3`, `D24`)**

- `static const maxNameLength = 80`, `maxTags = 8`, `maxYears = 60`; `static String limitName(String)` by runes (same as `GoalDraft.limitTitle`).
- `factory SkillDraft.of(SkillDetail detail)` (Edit opening; visible links only, `SK-04.E1`).
- `withTag(String raw)`: trim, drop one leading `#` and trim again; ignore when empty, when `keyOf(tag)` equals the key of an existing tag (`D24`), or when 8 tags exist. `withoutTag(String tag)`.
- `withYearsIncreased()` / `withYearsDecreased()`: ±1, clamped to 0–60 (`D3`). `bool get canIncreaseYears`, `canDecreaseYears`.
- `withLinkedCertificates(List<CertificateReference>)`: replaces the list, keeping one entry per id (`D10`). `withoutLinkedCertificate(int certificateId)` (`SK-03.E3`).
- `Set<int> get linkedCertificateIds`.
- `Set<int> unlinkedSince(SkillDraft opening)` = `opening.linkedCertificateIds.difference(linkedCertificateIds)`. Only these links are removed on save, so links hidden because their certificate is deleted are kept (`SK-03.E12`, `D14`).
- `bool nameChangedSince(SkillDraft opening)` = `name.trim() != opening.name.trim()` (`FR-003`, `SK-04.E5`).
- `SkillDraft resolvedForSave()`: trims name (limit 80), category and notes.
- Value equality over every field; linked certificates compared as a set of ids (`SK-03.E10` dirty check, `SK-04.E2`).

**Validation (`ValidateSkill`)**: `enum SkillError { nameRequired }`; `Set<SkillError> call(SkillDraft draft)` → `nameRequired` when `draft.name.trim().isEmpty` (`SK-01.2`, `SK-04.E4`).

**Duplicate (`SkillDuplicates.find`, `D5`, `FR-003`)**: `static DuplicateCheck find(String name, List<Skill> visible, {int? excludingId})` → among visible skills other than `excludingId` whose `keyOf(name)` equals `keyOf(name)`, the one with the latest `updatedAt` (ties: higher `id`) as `DuplicateOf(id)`; none → `NoDuplicate`. Deleted skills never reach the list (`SK-01.E5`).

**Last used limit (`D4`)**: the picker's last date is `today`; a stored later date is kept unless the owner picks a new one (`SK-04.E9`). No domain error exists for it.

**List query (`SkillListQuery`; `SK-FS.1`–`SK-FS.6`, `U11`, `U12`)**

- `bool matches(Skill skill)`: `levels` empty or contains `skill.level`; `favoritesOnly` → `skill.isFavorite`; `tags` empty or any `keyOf(tag)` of the skill is in `tags` (`D24`). All three must hold (`SK-FS.2`).
- `List<SkillGroup> groupsOf(List<Skill> skills, NameOrder order)`: keeps matching skills; groups by `keyOf(category)` (empty or null → no-category group); heading = trimmed category of the group's most recently updated skill (`D1`, `SK-02.E2`); groups ordered by `order.compare` on the heading, no-category last (`SK-02.E1`); inside a group:
  - `nameAToZ`: `order.compare(name)`, then `updatedAt` desc, then `id` desc (`SK-02.E3`, `D2`).
  - `lastUsed`: `lastUsed` desc, missing last, then `order.compare(name)`, then `updatedAt` desc, `id` desc (`SK-FS.3`, `D2`).
- `int matchCount(List<Skill> skills)` ("Show N", `SK-FS.1`).
- `static List<SkillTagOption> tagOptionsOf(List<Skill> skills, NameOrder order)`: one option per tag key over all visible skills; label = spelling on the most recently updated skill using it (`D24`); sorted by `order.compare(label)`.
- `int get activeCount` = `levels.length + tags.length + (favoritesOnly ? 1 : 0) + (sort == lastUsed ? 1 : 0)` (`SK-FS.4`).
- `SkillListQuery cleared()` (defaults, `SK-FS.5`), `copyWith(...)`, `withoutLevel`, `withoutTag`, `withoutFavoritesOnly`, `withDefaultSort`.

## 3. Database (`lib/handlers/database/app_schema.dart`, migration 4)

`appMigrations` becomes `[_createCertificates, _createNotes, _createGoals, _createSkills]` (schema version 4). Migrations 1–3 are untouched. `PRAGMA foreign_keys = ON` is already set in `AppDatabase._configure`.

```sql
CREATE TABLE skills (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  category TEXT,                      -- trimmed; null = no category
  level TEXT NOT NULL CHECK (level IN ('beginner', 'intermediate', 'advanced')),
  years_of_experience INTEGER NOT NULL DEFAULT 0
    CHECK (years_of_experience BETWEEN 0 AND 60),
  last_used TEXT,                     -- 'yyyy-MM-dd', null = not set (same encoding as goals.target_date)
  notes TEXT,                         -- null = not filled
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,        -- epoch ms
  updated_at INTEGER NOT NULL,        -- epoch ms
  deleted_at INTEGER                  -- null = visible
);
CREATE INDEX skills_listing ON skills (deleted_at, updated_at, id);

CREATE TABLE skill_tags (
  skill_id INTEGER NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (skill_id, position)
);

-- One row per link (D10). Rows stay while either side is soft-deleted (U9).
CREATE TABLE skill_certificates (
  skill_id INTEGER NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  certificate_id INTEGER NOT NULL REFERENCES certificates(id) ON DELETE CASCADE,
  PRIMARY KEY (skill_id, certificate_id)
);
CREATE INDEX skill_certificates_by_certificate ON skill_certificates (certificate_id);
```

Level names in storage (`SkillRowModel.levelNames`): `beginner`, `intermediate`, `advanced` ↔ `SkillLevel` values. Neither side is ever hard-deleted outside Reset, so the cascades only matter for data integrity.

### 3.1 Where links live and how hiding works (`U9`, `FR-004`, `D14`)

- Link rows live only in `skill_certificates`, owned by the Skills datasource. The Certificates feature never reads or writes them (`FR-012`).
- **Skill soft-deleted**: the skill is absent from every Skills read, so its links are never read. Undo clears `deleted_at`; the link rows were never touched (`SK-05.E4`).
- **Certificate soft-deleted**: the Skills datasource returns the stored link ids; `SkillRepositoryImpl.find` keeps only ids present in `CertificateLookup.listVisible()`. The deleted certificate is absent from that list, so its link is hidden; after the certificate's Undo it is present again and the link shows (`SK-03.E7`, `SK-03.E8`). No skill row is written, so `updated_at` stays (`D14`, `D19`).
- **Live refresh**: `SkillRepository.changes` emits after Skills writes **and** after `CertificateLookup.changes`, so an open skill detail re-reads when a certificate is deleted or restored (`SC-006`).
- **Saving the form**: removes only `draft.unlinkedSince(opening)` and inserts the draft's ids with `INSERT OR IGNORE`. Hidden links are not in the opening set, so they survive (`SK-03.E12`).

### 3.2 Queries and writes (`SkillLocalDatasource`)

| Operation | SQL behaviour | Spec |
|---|---|---|
| `readVisible({int? id})` | `skills WHERE deleted_at IS NULL [AND id = ?] ORDER BY updated_at DESC, id DESC` plus `skill_tags ORDER BY skill_id, position`, one read transaction | `SK-02.1`, `FR-006` |
| `readLinkedCertificateIds(int skillId)` | `SELECT certificate_id FROM skill_certificates WHERE skill_id = ?` | `SK-02.2`, `SK-03.E6` |
| `countVisible()` | `SELECT COUNT(*) FROM skills WHERE deleted_at IS NULL` | `HOME-SK.1`, `HOME-SK.3` |
| `insert(SkillDraft draft, {required DateTime now})` | one transaction: skill (`created_at = updated_at = now`, `is_favorite = 0`), tags `position` 0.., links; returns id | `SK-01.4`, "never stored without its tags and links" |
| `update(int id, SkillDraft draft, {required Set<int> unlinked, required DateTime now})` | one transaction: update fields and `updated_at = now` where visible (0 rows → `MissingSkill`); replace tags; `DELETE FROM skill_certificates WHERE skill_id = ? AND certificate_id IN (unlinked)`; `INSERT OR IGNORE` each draft link. Keeps `created_at`, `is_favorite` | `SK-04.1`, `SK-03.E12`, `SK-04.E8` |
| `setFavorite(int id, {required bool isFavorite})` | `is_favorite` only, where visible (0 rows → `MissingSkill`); never `updated_at` | `SK-FAV.2` |
| `markDeleted(int id, {required DateTime now})` | `deleted_at = now` where visible (0 rows → `MissingSkill`); tags and links stay | `SK-05.1` |
| `unmarkDeleted(int id)` | `deleted_at = NULL WHERE deleted_at IS NOT NULL AND id = ?` (0 rows → `MissingSkill`) | `SK-05.E4`, `D19` |

Error mapping (`SkillRepositoryImpl`, copied from `GoalRepositoryImpl`): reads → `storageUnreadable` (also when `CertificateLookup.listVisible()` fails during `find`); writes → `notFound` for `MissingSkill`, `storageFull` for `ENOSPC` (28) / `SQLITE_FULL` (13), else `saveFailed`. `StartupCleanup.run()` is awaited before each read and write. A link to a certificate id that no longer exists cannot occur (foreign key).

## 4. Migrations, damaged storage, reset, backup

- **v3 → v4**: `onUpgrade` runs `_createSkills` in sqflite's version transaction; certificates, notes and goals rows stay (test in `app_database_test.dart`).
- **Damaged database**: unchanged `AppDatabase` behaviour; a read failure is `storageUnreadable` and shows the read error, never the empty state (`SK-02.E8`, `HOME-SK.4`).
- **Reset** (`FR-008`, `SK-05.E8`): `EraseAppData` → `LocalData.eraseAll()` → `AppDatabase.delete()` removes `my_hub.db`, so skills, deleted skills, tags and links go with it. No change to `lib/shared/local_data/` or `EraseAppData`.
- **Backup** (`FR-009`): `my_hub.db` is already in device backup; App lock data stays excluded. No platform change.

## 5. Updated at (`D19`)

| Action | `updated_at` |
|---|---|
| Create | now |
| "Save changes" with a real change (fields, tags or links) | now |
| "Save changes" with no change | untouched (no write, `SK-04.E2`) |
| Favorite, delete, Undo | untouched |
| A linked certificate deleted or restored | untouched (no Skills write) |
