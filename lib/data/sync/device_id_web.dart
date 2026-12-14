import 'package:web/web.dart' as web;

import 'record_id.dart';

const _key = 'sync-device-id';

/// This browser's id, the `writer` of every record it edits; made on first use.
///
/// In `localStorage`, beside the site's other data: a browser has no OS backup
/// to copy it into a second device. Every tab shares it, as they share
/// `notes.db`. A new id after the site's data is cleared is safe; two devices
/// sharing one is not (`sheet-sync-design.md`, *Sign-in and privacy*).
Future<String> loadDeviceId() async {
  final storage = web.window.localStorage;
  final kept = storage.getItem(_key);
  if (kept != null && recordIdPattern.hasMatch(kept)) return kept;
  final id = newRecordId();
  storage.setItem(_key, id);
  return id;
}
