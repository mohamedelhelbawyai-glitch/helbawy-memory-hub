import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/result.dart';
import '../../../../handlers/database/app_database.dart';
import '../../../local_data/data/repositories/startup_cleanup.dart';
import '../../../local_data/domain/data_changes.dart';
import '../../domain/entities/entry_ref.dart';
import '../../domain/entities/entry_type.dart';
import '../../domain/entities/indexed_entry.dart';
import '../../domain/repositories/entry_catalog.dart';

final class EntryCatalogImpl implements EntryCatalog {
  EntryCatalogImpl(this._database, this._cleanup, this._bus);

  /// A note's body is indexed only up to this many characters (research R-2).
  static const _bodyLimit = 2000;

  final AppDatabase _database;
  final StartupCleanup _cleanup;
  final DataChanges _bus;

  @override
  Stream<void> get changes => _bus.changes;

  @override
  Future<Result<List<IndexedEntry>>> index() =>
      Result.guard(FailureKind.storageUnreadable, () async {
        await _cleanup.run();
        final db = await _database.open();
        final entries = <IndexedEntry>[
          ...await _read(db, _certificates),
          ...await _read(db, _notes),
          ...await _read(db, _goals),
        ];
        return entries..sort(_newestFirst);
      });

  Future<List<IndexedEntry>> _read(Database db, _Source source) async {
    final rows = await db.rawQuery(source.query);
    final tags = await _tagsOf(db, source);
    return [
      for (final row in rows)
        IndexedEntry(
          ref: EntryRef(source.type, row['id']! as int),
          title: row['title']! as String,
          preview: (row['preview'] as String?)?.trim() ?? '',
          tags: tags[row['id']] ?? const [],
          isFavorite: (row['is_favorite']! as int) == 1,
          createdAt: _dateOf(row['created_at']! as int),
          updatedAt: _dateOf(row['updated_at']! as int),
        ),
    ];
  }

  Future<Map<Object?, List<String>>> _tagsOf(
    Database db,
    _Source source,
  ) async {
    final rows = await db.rawQuery(
      'SELECT ${source.tagOwner} AS owner, label FROM ${source.tagTable} '
      'ORDER BY ${source.tagOwner}, position',
    );
    final tags = <Object?, List<String>>{};
    for (final row in rows) {
      (tags[row['owner']] ??= []).add(row['label']! as String);
    }
    return tags;
  }

  DateTime _dateOf(int milliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(milliseconds);

  int _newestFirst(IndexedEntry a, IndexedEntry b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    if (updated != 0) return updated;
    final created = b.createdAt.compareTo(a.createdAt);
    return created != 0 ? created : b.ref.id.compareTo(a.ref.id);
  }

  static const _certificates = _Source(
    type: EntryType.certificate,
    tagTable: 'certificate_tags',
    tagOwner: 'certificate_id',
    query:
        'SELECT id, title, issuer AS preview, is_favorite, created_at, '
        'updated_at FROM certificates WHERE deleted_at IS NULL',
  );

  static const _notes = _Source(
    type: EntryType.note,
    tagTable: 'note_tags',
    tagOwner: 'note_id',
    query:
        'SELECT id, title, substr(body, 1, $_bodyLimit) AS preview, '
        'is_favorite, created_at, updated_at FROM notes '
        'WHERE deleted_at IS NULL',
  );

  static const _goals = _Source(
    type: EntryType.goal,
    tagTable: 'goal_tags',
    tagOwner: 'goal_id',
    query:
        "SELECT id, title, TRIM(COALESCE(area, '') || ' ' || "
        "COALESCE(why_it_matters, '')) AS preview, is_favorite, created_at, "
        'updated_at FROM goals WHERE deleted_at IS NULL',
  );
}

final class _Source {
  const _Source({
    required this.type,
    required this.tagTable,
    required this.tagOwner,
    required this.query,
  });

  final EntryType type;
  final String tagTable;
  final String tagOwner;
  final String query;
}
