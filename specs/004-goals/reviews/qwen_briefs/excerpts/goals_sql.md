## 3. Database (`lib/handlers/database/app_schema.dart`, migration 3, R5-1)

`appMigrations` becomes `[_createCertificates, _createNotes, _createGoals]` (schema version 3). Migrations 1 and 2 are untouched.

```sql
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  why_it_matters TEXT,                -- null = not filled
  area TEXT,                          -- null = not filled
  target_date TEXT,                   -- 'yyyy-MM-dd', null = no date (same encoding as certificates.issue_date)
  status TEXT NOT NULL CHECK (status IN ('planned', 'in_progress', 'done', 'abandoned')),
  progress INTEGER NOT NULL CHECK (progress BETWEEN 0 AND 100),
  completed_at INTEGER,               -- epoch ms; set only while status = 'done'
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,        -- epoch ms
  updated_at INTEGER NOT NULL,        -- epoch ms
  deleted_at INTEGER,                 -- null = visible
  CHECK ((status = 'done') = (completed_at IS NOT NULL))
);
CREATE INDEX goals_listing
ON goals (deleted_at, status, updated_at, created_at, id);

CREATE TABLE goal_milestones (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  title TEXT NOT NULL CHECK (length(trim(title)) > 0),
  is_done INTEGER NOT NULL DEFAULT 0 CHECK (is_done IN (0, 1)),
  UNIQUE (goal_id, position)
);

CREATE TABLE goal_tags (
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (goal_id, position)
);
```

Status names in storage (`GoalRowModel.statusNames`): `planned`, `in_progress`, `done`, `abandoned` ↔ `GoalStatus.planned`, `.inProgress`, `.done`, `.abandoned`.

### 3.1 Queries and writes (`GoalLocalDatasource`)
