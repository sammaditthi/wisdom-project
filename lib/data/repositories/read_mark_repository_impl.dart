import 'package:dartz/dartz.dart';

import '../../core/constants/canon_version.dart';
import '../../domain/entities/failure.dart';
import '../../domain/entities/study/read_mark.dart';
import '../../domain/repositories/read_mark_repository.dart';
import '../database/notes/notes_database.dart';
import '../database/notes/notes_records.dart';
import '../database/notes/notes_tables.dart';

/// [ReadMarkRepository] on `notes.db`. A mark's id is its `nodeKey`.
class ReadMarkRepositoryImpl implements ReadMarkRepository {
  ReadMarkRepositoryImpl(
    NotesDatabase db, {
    required Future<String> Function() deviceId,
  }) : _records = NotesRecords(
         db,
         readMarksTable,
         deviceId: deviceId,
         toValues: _toValues,
         fromRow: _fromRow,
       );

  final NotesRecords<ReadMark> _records;

  @override
  Stream<Either<Failure, List<ReadMark>>> watchReadMarks() =>
      _records.watchAll();

  @override
  Future<Either<Failure, Unit>> setReadMark(
    String nodeKey,
    ReadStatus status,
  ) => _records.save(
    nodeKey,
    ReadMark(
      nodeKey: nodeKey,
      status: status,
      since: DateTime.now(),
      canon: canonVersion,
    ),
    keepIf: (kept) => kept.status == status,
  );

  @override
  Future<Either<Failure, Unit>> removeReadMark(String nodeKey) =>
      _records.remove(nodeKey);

  @override
  Future<Either<Failure, Unit>> putBack(ReadMark mark) =>
      _records.save(mark.nodeKey, mark);

  static Map<String, Object?> _toValues(ReadMark mark) => {
    'node_key': mark.nodeKey,
    'status': mark.status.name,
    'since': mark.since.millisecondsSinceEpoch,
    'canon': mark.canon,
  };

  /// By `id`, as a bookmark is. Null for a status this app doesn't know.
  static ReadMark? _fromRow(Map<String, Object?> row) {
    final status = ReadStatus.values.asNameMap()[row['status']];
    if (status == null) return null;
    return ReadMark(
      nodeKey: row['id']! as String,
      status: status,
      since: storedTime(row['since']) ?? unknownTime,
      canon: storedText(row['canon']),
    );
  }
}
