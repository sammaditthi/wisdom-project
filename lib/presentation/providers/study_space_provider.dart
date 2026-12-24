import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/notes/notes_database.dart';
import '../../data/repositories/bookmark_repository_impl.dart';
import '../../data/repositories/read_mark_repository_impl.dart';
import '../../data/sync/device_id.dart';
import '../../domain/entities/failure.dart';
import '../../domain/entities/study/bookmark.dart';
import '../../domain/entities/study/read_mark.dart';
import '../../domain/repositories/bookmark_repository.dart';
import '../../domain/repositories/read_mark_repository.dart';

/// This device's `notes.db`, opened on first use: nothing reads it unless the
/// study space is on (`kEnableStudySpace`).
final notesDatabaseProvider = Provider<NotesDatabase>((ref) {
  final database = NotesDatabase.open();
  ref.onDispose(database.close);
  return database;
});

/// This device's id, the `writer` of every record it edits.
final deviceIdProvider = FutureProvider<String>((ref) => loadDeviceId());

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  return BookmarkRepositoryImpl(
    ref.watch(notesDatabaseProvider),
    deviceId: () => ref.read(deviceIdProvider.future),
  );
});

final readMarkRepositoryProvider = Provider<ReadMarkRepository>((ref) {
  return ReadMarkRepositoryImpl(
    ref.watch(notesDatabaseProvider),
    deviceId: () => ref.read(deviceIdProvider.future),
  );
});

/// Every bookmark, newest first, kept up to date. A failed read is an error
/// that keeps the last good list, and the next good one clears it.
final bookmarksProvider = StreamProvider<List<Bookmark>>((ref) {
  return ref.watch(bookmarkRepositoryProvider).watchBookmarks().map(_orThrow);
});

/// Every *Read later* and *Read* mark, as [bookmarksProvider].
final readMarksProvider = StreamProvider<List<ReadMark>>((ref) {
  return ref.watch(readMarkRepositoryProvider).watchReadMarks().map(_orThrow);
});

/// Throws the [Failure] itself, so a screen can tell a [ReloadNeededFailure]
/// from the rest.
T _orThrow<T>(Either<Failure, T> result) =>
    result.fold((failure) => throw failure, (value) => value);
