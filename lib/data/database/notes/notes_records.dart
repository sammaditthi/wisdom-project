import 'dart:developer' as developer;

import 'package:dartz/dartz.dart';

import '../../../domain/entities/failure.dart';
import 'notes_database.dart';
import 'notes_tables.dart';

/// One table of `notes.db` as [T]s: what the study space's repositories share.
/// Every error comes back as a [Failure].
class NotesRecords<T> {
  NotesRecords(
    this._db,
    this._table, {
    required this._deviceId,
    required this._toValues,
    required this._fromRow,
  });

  final NotesDatabase _db;
  final NotesTable _table;
  final Future<String> Function() _deviceId;

  /// Every column of the table, by name.
  final Map<String, Object?> Function(T record) _toValues;

  /// Null for a row this app can't use, such as one changed by hand on the
  /// sheet. It is left out.
  final T? Function(Map<String, Object?> row) _fromRow;

  /// Every record, newest first, now and after each change to the table.
  Stream<Either<Failure, List<T>>> watchAll() => _db.watch(
    _table,
    () => _guard(_readFailed, () async {
      final rows = await _db.read(
        () => _db
            .customSelect(
              'SELECT * FROM ${_table.name} WHERE deleted = 0 '
              'ORDER BY ${_table.dateColumn} DESC, id',
            )
            .get(),
      );
      return [
        for (final row in rows)
          if (_fromRow(row.data) case final record?) record,
      ];
    }),
  );

  /// Saves [record] under [id], in place of any there. With [keepIf], one that
  /// passes it stays as it is.
  Future<Either<Failure, Unit>> save(
    String id,
    T record, {
    bool Function(T kept)? keepIf,
  }) => _guard(_saveFailed, () async {
    await _db.saveEdit(
      _table,
      id,
      writer: await _deviceId(),
      deleted: false,
      values: _toValues(record),
      keepIf: keepIf == null
          ? null
          : (row) => switch (_fromRow(row)) {
              final kept? => keepIf(kept),
              null => false,
            },
    );
    return unit;
  });

  /// Removes the record under [id]. One already gone is left as it is.
  Future<Either<Failure, Unit>> remove(String id) => _guard(
    _saveFailed,
    () async {
      await _db.saveEdit(_table, id, writer: await _deviceId(), deleted: true);
      return unit;
    },
  );

  // A person may see these messages, so they name no table. The error does.
  static Failure _readFailed(Object error) => Failure.dataLoadFailure(
    message: 'Could not read your notes',
    error: error,
  );

  static Failure _saveFailed(Object error) =>
      Failure.unexpectedFailure(message: 'Could not save', error: error);

  static Future<Either<Failure, R>> _guard<R>(
    Failure Function(Object error) toFailure,
    Future<R> Function() action,
  ) async {
    try {
      return Right(await action());
    } on OldTabException {
      // Typed, since a const Left is a Left<Failure, Never> here, and getOrElse
      // throws on one.
      return Left<Failure, R>(
        const Failure.reloadNeededFailure(
          message: 'A newer version of the app has changed notes.db',
        ),
      );
    } catch (error, stack) {
      // The screens show their own words, so only the log has the cause.
      developer.log(
        'notes.db failed',
        name: 'NotesRecords',
        error: error,
        stackTrace: stack,
      );
      return Left(toFailure(error));
    }
  }
}
