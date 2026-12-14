import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

/// `notes.db` in the app's support folder, on every platform: never the cache
/// folder, which the OS may clear, and never beside the content databases
/// (`databases/`), which Android's backup rules leave out. So it is in the OS
/// backup (`study-space-design.md`, *`notes.db`*).
Future<DatabaseConnection> openNotesConnection() async {
  final support = await getApplicationSupportDirectory();
  await support.create(recursive: true);
  return DatabaseConnection(
    // Queries run on a background isolate, off the UI thread.
    NativeDatabase.createInBackground(File(join(support.path, 'notes.db'))),
  );
}
