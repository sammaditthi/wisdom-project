import 'package:dartz/dartz.dart';

import '../entities/failure.dart';
import '../entities/study/read_mark.dart';

/// The person's *Read later* and *Read* marks, kept on this device and synced
/// to their sheet.
abstract class ReadMarkRepository {
  /// Every mark of both kinds, newest first: now, and again after each change,
  /// one the sync brings in too. A failed read doesn't end the stream.
  Stream<Either<Failure, List<ReadMark>>> watchReadMarks();

  /// Marks the tree entry [nodeKey], in place of its other mark. The same mark
  /// already there keeps its date.
  Future<Either<Failure, Unit>> setReadMark(String nodeKey, ReadStatus status);

  /// Removes the mark here, and on every device once it syncs.
  Future<Either<Failure, Unit>> removeReadMark(String nodeKey);

  /// Puts [mark] back as it was, with its old date: *Undo*.
  Future<Either<Failure, Unit>> putBack(ReadMark mark);
}
