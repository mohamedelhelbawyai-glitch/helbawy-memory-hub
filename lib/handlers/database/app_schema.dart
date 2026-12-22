import 'package:sqflite_common_ffi/sqflite_ffi.dart';

typedef Migration = Future<void> Function(DatabaseExecutor db);

/// The schema version is the length of this list. A released migration is never
/// edited: later features append one.
const List<Migration> appMigrations = [
  _createCertificates,
  _createNotes,
  _createGoals,
  _addCertificateFavorite,
  _createSkills,
  _createLearningTopics,
];

Future<void> _createCertificates(DatabaseExecutor db) async {
  const statements = [
    // Files that must be removed if still listed when the app starts.
    '''
CREATE TABLE file_cleanup (
  relative_path TEXT PRIMARY KEY
)''',
    '''
CREATE TABLE certificates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  issuer TEXT NOT NULL,
  issue_date TEXT NOT NULL,
  expiry_date TEXT,
  credential_id TEXT,
  verification_link TEXT,
  description TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
)''',
    '''
CREATE INDEX certificates_listing
ON certificates (deleted_at, issue_date, created_at)''',
    '''
CREATE TABLE certificate_tags (
  certificate_id INTEGER NOT NULL REFERENCES certificates(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (certificate_id, position)
)''',
    '''
CREATE TABLE certificate_files (
  certificate_id INTEGER PRIMARY KEY REFERENCES certificates(id) ON DELETE CASCADE,
  relative_path TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('pdf','jpg','png')),
  size_bytes INTEGER NOT NULL
)''',
  ];
  for (final statement in statements) {
    await db.execute(statement);
  }
}

Future<void> _createNotes(DatabaseExecutor db) async {
  const statements = [
    '''
CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  note_type TEXT NOT NULL CHECK (note_type IN ('idea', 'work', 'personal')),
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
)''',
    '''
CREATE INDEX notes_listing
ON notes (deleted_at, updated_at, created_at, id)''',
    '''
CREATE TABLE note_tags (
  note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (note_id, position)
)''',
    '''
CREATE TABLE note_drafts (
  draft_key TEXT PRIMARY KEY,
  note_id INTEGER UNIQUE REFERENCES notes(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  note_type TEXT NOT NULL CHECK (note_type IN ('idea', 'work', 'personal')),
  tags_json TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (
    (draft_key = 'new' AND note_id IS NULL) OR
    (draft_key = 'edit:' || note_id AND note_id IS NOT NULL)
  )
)''',
  ];
  for (final statement in statements) {
    await db.execute(statement);
  }
}

Future<void> _createGoals(DatabaseExecutor db) async {
  const statements = [
    '''
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  why_it_matters TEXT,
  area TEXT,
  target_date TEXT,
  status TEXT NOT NULL CHECK (status IN ('planned', 'in_progress', 'done', 'abandoned')),
  progress INTEGER NOT NULL CHECK (progress BETWEEN 0 AND 100),
  completed_at INTEGER,
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER,
  CHECK ((status = 'done') = (completed_at IS NOT NULL))
)''',
    '''
CREATE INDEX goals_listing
ON goals (deleted_at, status, updated_at, created_at, id)''',
    '''
CREATE TABLE goal_milestones (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  title TEXT NOT NULL CHECK (length(trim(title)) > 0),
  is_done INTEGER NOT NULL DEFAULT 0 CHECK (is_done IN (0, 1)),
  UNIQUE (goal_id, position)
)''',
    '''
CREATE TABLE goal_tags (
  goal_id INTEGER NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (goal_id, position)
)''',
  ];
  for (final statement in statements) {
    await db.execute(statement);
  }
}

Future<void> _addCertificateFavorite(DatabaseExecutor db) => db.execute(
  'ALTER TABLE certificates ADD COLUMN is_favorite '
  'INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1))',
);
Future<void> _createSkills(DatabaseExecutor db) async {
  const statements = [
    // last_used is a 'yyyy-MM-dd' calendar date, like goals.target_date.
    '''
CREATE TABLE skills (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  category TEXT,
  level TEXT NOT NULL CHECK (level IN ('beginner', 'intermediate', 'advanced')),
  years_of_experience INTEGER NOT NULL DEFAULT 0
    CHECK (years_of_experience BETWEEN 0 AND 60),
  last_used TEXT,
  notes TEXT,
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
)''',
    '''
CREATE INDEX skills_listing
ON skills (deleted_at, updated_at, id)''',
    '''
CREATE TABLE skill_tags (
  skill_id INTEGER NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (skill_id, position)
)''',
    // One row per link. Rows stay while either side is soft-deleted.
    '''
CREATE TABLE skill_certificates (
  skill_id INTEGER NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  certificate_id INTEGER NOT NULL REFERENCES certificates(id) ON DELETE CASCADE,
  PRIMARY KEY (skill_id, certificate_id)
)''',
    '''
CREATE INDEX skill_certificates_by_certificate
ON skill_certificates (certificate_id)''',
  ];
  for (final statement in statements) {
    await db.execute(statement);
  }
}

Future<void> _createLearningTopics(DatabaseExecutor db) async {
  const statements = [
    // review_on is a 'yyyy-MM-dd' calendar date, like goals.target_date.
    '''
CREATE TABLE learning_topics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  source TEXT,
  what_to_cover TEXT,
  priority TEXT NOT NULL CHECK (priority IN ('low', 'medium', 'high')),
  review_on TEXT,
  stage TEXT NOT NULL CHECK (stage IN ('to_learn', 'learning', 'learned')),
  stage_changed_at INTEGER,
  learning_notes TEXT,
  linked_skill_id INTEGER REFERENCES skills(id) ON DELETE SET NULL,
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER
)''',
    '''
CREATE INDEX learning_topics_listing
ON learning_topics (deleted_at, stage, updated_at, id)''',
    '''
CREATE INDEX learning_topics_by_skill
ON learning_topics (linked_skill_id) WHERE linked_skill_id IS NOT NULL''',
    '''
CREATE TABLE learning_topic_links (
  topic_id INTEGER NOT NULL REFERENCES learning_topics(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  url TEXT NOT NULL CHECK (length(trim(url)) > 0),
  PRIMARY KEY (topic_id, position)
)''',
    '''
CREATE TABLE learning_topic_tags (
  topic_id INTEGER NOT NULL REFERENCES learning_topics(id) ON DELETE CASCADE,
  position INTEGER NOT NULL,
  label TEXT NOT NULL,
  PRIMARY KEY (topic_id, position)
)''',
  ];
  for (final statement in statements) {
    await db.execute(statement);
  }
}
