import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';

import '../../core/constants/canon_version.dart';
import '../../domain/entities/content/content_language.dart';
import '../../domain/entities/failure.dart';
import '../../domain/entities/study/bookmark.dart';
import '../../domain/entities/study/text_place.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../database/notes/notes_database.dart';
import '../database/notes/notes_tables.dart';

/// [BookmarkRepository] on `notes.db`. A bookmark is found by its place, never
/// by its id: a place that moves after a canon update keeps its id
/// (`study-space-design.md`, *Ids*).
class BookmarkRepositoryImpl implements BookmarkRepository {
  BookmarkRepositoryImpl(this._db, {required this._deviceId});

  final NotesDatabase _db;
  final Future<String> Function() _deviceId;

  static const _select =
      'SELECT id, created, node_key, from_entry, lang, words, canon '
      'FROM bookmarks WHERE deleted = 0';

  @override
  Future<Either<Failure, List<Bookmark>>> getBookmarks() =>
      _read(() => _query('$_select ORDER BY created DESC, id', const []));

  @override
  Future<Either<Failure, List<Bookmark>>> getBookmarksIn(String nodeKey) =>
      _read(
        () => _query('$_select AND node_key = ? ORDER BY created DESC, id', [
          Variable.withString(nodeKey),
        ]),
      );

  @override
  Future<Either<Failure, Bookmark>> addBookmark(TextPlace place) async {
    if (!place.isWholeSutta && !place.isOneParagraph) {
      return const Left(
        Failure.invalidOperationFailure(
          message: 'A bookmark marks a sutta or one paragraph, not a run.',
        ),
      );
    }
    try {
      final kept = await _at(place);
      if (kept != null) return Right(kept);

      final words = place.words;
      final bookmark = Bookmark(
        id: Bookmark.idFor(place),
        place: place.copyWith(
          to: null,
          words: words != null && words.length > TextPlace.maxWords
              ? words.substring(0, TextPlace.maxWords)
              : words,
        ),
        // Whole milliseconds, as stored, so this equals the bookmark read back.
        created: DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
        ),
        canon: canonVersion,
      );
      await _db.saveEdit(
        bookmarksTable,
        bookmark.id,
        writer: await _deviceId(),
        deleted: false,
        values: {
          'created': bookmark.created.millisecondsSinceEpoch,
          'node_key': bookmark.place.nodeKey,
          'from_entry': bookmark.place.from?.text,
          'lang': bookmark.place.language?.isoCode,
          'words': bookmark.place.words,
          'canon': bookmark.canon,
        },
      );
      return Right(bookmark);
    } catch (error) {
      return Left(
        Failure.unexpectedFailure(
          message: 'Could not save the bookmark',
          error: error,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> removeBookmark(Bookmark bookmark) async {
    try {
      await _db.saveEdit(
        bookmarksTable,
        bookmark.id,
        writer: await _deviceId(),
        deleted: true,
      );
      return const Right(unit);
    } catch (error) {
      return Left(
        Failure.unexpectedFailure(
          message: 'Could not remove the bookmark',
          error: error,
        ),
      );
    }
  }

  Future<Bookmark?> _at(TextPlace place) async {
    final found = await _query(
      '$_select AND node_key = ? AND from_entry IS ?',
      [Variable.withString(place.nodeKey), Variable<String>(place.from?.text)],
    );
    return found.firstOrNull;
  }

  Future<List<Bookmark>> _query(String sql, List<Variable> variables) async {
    final rows = await _db.customSelect(sql, variables: variables).get();
    return [
      for (final QueryRow(:data) in rows)
        if (_bookmarkOf(data) case final bookmark?) bookmark,
    ];
  }

  /// Null for a row that names no sutta: one changed by hand on the sheet.
  static Bookmark? _bookmarkOf(Map<String, Object?> data) {
    final nodeKey = data['node_key'];
    if (nodeKey is! String || nodeKey.isEmpty) return null;
    final from = data['from_entry'];
    final language = data['lang'];
    final created = data['created'];
    final words = data['words'];
    final canon = data['canon'];
    return Bookmark(
      id: data['id']! as String,
      place: TextPlace(
        nodeKey: nodeKey,
        from: from is String ? EntryRef.tryParse(from) : null,
        language: language is String ? ContentLanguage.fromIso(language) : null,
        words: words is String ? words : null,
      ),
      created: DateTime.fromMillisecondsSinceEpoch(
        created is int ? created : 0,
      ),
      canon: canon is String ? canon : '',
    );
  }

  Future<Either<Failure, T>> _read<T>(Future<T> Function() read) async {
    try {
      return Right(await read());
    } catch (error) {
      return Left(
        Failure.dataLoadFailure(
          message: 'Could not read bookmarks',
          error: error,
        ),
      );
    }
  }
}
