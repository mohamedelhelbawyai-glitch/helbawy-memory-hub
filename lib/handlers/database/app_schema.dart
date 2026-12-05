import 'package:sqflite_common_ffi/sqflite_ffi.dart';

typedef Migration = Future<void> Function(DatabaseExecutor db);

/// The schema version is the length of this list. A released migration is never
/// edited: later features append one.
const List<Migration> appMigrations = [_createCertificates];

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
