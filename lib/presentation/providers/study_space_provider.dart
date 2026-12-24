import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/notes/notes_database.dart';
import '../../data/repositories/bookmark_repository_impl.dart';
import '../../data/repositories/read_mark_repository_impl.dart';
import '../../data/sync/device_id.dart';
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
