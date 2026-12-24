import 'package:dartz/dartz.dart';

import '../entities/failure.dart';
import '../entities/study/bookmark.dart';

/// The person's bookmarks, kept on this device and synced to their sheet.
abstract class BookmarkRepository {
  /// Every bookmark, newest first: now, and again after each change, one the
  /// sync brings in too. A failed read doesn't end the stream.
  Stream<Either<Failure, List<Bookmark>>> watchBookmarks();

  /// Bookmarks the tree entry [nodeKey]. One already there keeps its date.
  Future<Either<Failure, Unit>> addBookmark(String nodeKey);

  /// Removes the bookmark here, and on every device once it syncs.
  Future<Either<Failure, Unit>> removeBookmark(String nodeKey);

  /// Puts [bookmark] back as it was, with its old date: *Undo*.
  Future<Either<Failure, Unit>> putBack(Bookmark bookmark);
}
