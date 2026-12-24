import 'package:dartz/dartz.dart';

import '../../core/constants/canon_version.dart';
import '../../domain/entities/failure.dart';
import '../../domain/entities/study/bookmark.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../database/notes/notes_database.dart';
import '../database/notes/notes_records.dart';
import '../database/notes/notes_tables.dart';

/// [BookmarkRepository] on `notes.db`. A bookmark's id is its `nodeKey`.
class BookmarkRepositoryImpl implements BookmarkRepository {
  BookmarkRepositoryImpl(
    NotesDatabase db, {
    required Future<String> Function() deviceId,
  }) : _records = NotesRecords(
         db,
         bookmarksTable,
         deviceId: deviceId,
         toValues: _toValues,
         fromRow: _fromRow,
       );

  final NotesRecords<Bookmark> _records;

  @override
  Stream<Either<Failure, List<Bookmark>>> watchBookmarks() =>
      _records.watchAll();

  @override
  Future<Either<Failure, Unit>> addBookmark(String nodeKey) => _records.save(
    nodeKey,
    Bookmark(nodeKey: nodeKey, created: DateTime.now(), canon: canonVersion),
    keepIf: (_) => true,
  );

  @override
  Future<Either<Failure, Unit>> removeBookmark(String nodeKey) =>
      _records.remove(nodeKey);

  @override
  Future<Either<Failure, Unit>> putBack(Bookmark bookmark) =>
      _records.save(bookmark.nodeKey, bookmark);

  static Map<String, Object?> _toValues(Bookmark bookmark) => {
    'created': bookmark.created.millisecondsSinceEpoch,
    'node_key': bookmark.nodeKey,
    'canon': bookmark.canon,
  };

  /// By `id`, not `node_key`: a cell changed by hand must not list a bookmark
  /// that removing can't find.
  static Bookmark _fromRow(Map<String, Object?> row) => Bookmark(
    nodeKey: row['id']! as String,
    created: storedTime(row['created']) ?? unknownTime,
    canon: storedText(row['canon']),
  );
}
