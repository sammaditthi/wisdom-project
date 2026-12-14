import 'package:dartz/dartz.dart';

import '../entities/failure.dart';
import '../entities/study/bookmark.dart';
import '../entities/study/text_place.dart';

/// The person's bookmarks, kept on this device and synced to their sheet.
abstract class BookmarkRepository {
  /// Every bookmark, newest first.
  Future<Either<Failure, List<Bookmark>>> getBookmarks();

  /// The bookmarks in the sutta [nodeKey]: on the sutta, or on one of its
  /// paragraphs.
  Future<Either<Failure, List<Bookmark>>> getBookmarksIn(String nodeKey);

  /// Bookmarks [place], a sutta or one paragraph. A place already bookmarked
  /// returns that bookmark, unchanged.
  Future<Either<Failure, Bookmark>> addBookmark(TextPlace place);

  /// Removes [bookmark] here, and on every device once it syncs.
  Future<Either<Failure, Unit>> removeBookmark(Bookmark bookmark);
}
