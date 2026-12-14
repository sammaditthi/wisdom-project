import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import 'record_id.dart';

const _fileName = 'sync-device-id';

/// This device's id, the `writer` of every record it edits; made on first use.
///
/// Kept in the cache folder, never in a feature's database: iOS and Android
/// leave that folder out of their backups, so a phone restored from one is a
/// new device. The OS may also clear it, and a new id is then made. That is
/// safe. Two devices sharing one id is not (`sheet-sync-design.md`,
/// *Sign-in and privacy*).
Future<String> loadDeviceId() async {
  final cache = await getApplicationCacheDirectory();
  final file = File(join(cache.path, _fileName));
  try {
    final kept = (await file.readAsString()).trim();
    if (recordIdPattern.hasMatch(kept)) return kept;
  } on FileSystemException {
    // No id yet, or the OS cleared it: make one.
  }
  final id = newRecordId();
  await cache.create(recursive: true);
  await file.writeAsString(id, flush: true);
  return id;
}
