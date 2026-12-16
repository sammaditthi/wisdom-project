import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/sync/device_id_native.dart';

// Two devices sharing an id can make two edits with one version, and neither
// ever fetches the other's. So the id stays where no OS backup copies it: the
// cache folder (`sheet-sync-design.md`, *Sign-in and privacy*).

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  late Directory root;
  late Directory cache;

  setUp(() {
    root = Directory.systemTemp.createTempSync('device_id_');
    cache = Directory('${root.path}/cache')..createSync();
    // Every folder but the cache sits in a backup.
    final backedUp = Directory('${root.path}/backed-up')..createSync();
    messenger.setMockMethodCallHandler(
      pathProvider,
      (call) async => call.method == 'getApplicationCacheDirectory'
          ? cache.path
          : backedUp.path,
    );
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(pathProvider, null);
    root.deleteSync(recursive: true);
  });

  final anId = matches(RegExp(r'^[a-z][a-z0-9]{11}$'));

  test('is made once, then kept', () async {
    final id = await loadDeviceId();

    expect(id, anId);
    expect(await loadDeviceId(), id);
  });

  test('is written to the cache folder alone', () async {
    final id = await loadDeviceId();

    final files = root.listSync(recursive: true).whereType<File>().toList();
    expect(files, hasLength(1));
    expect(files.single.parent.path, cache.path);
    expect(files.single.readAsStringSync(), id);
  });

  test('a device without the cache folder, as one restored from a backup, '
      'gets a new one', () async {
    final id = await loadDeviceId();
    cache.deleteSync(recursive: true);

    final restored = await loadDeviceId();

    expect(restored, anId);
    expect(restored, isNot(id));
    expect(await loadDeviceId(), restored);
  });

  test('a damaged file is replaced by a new id', () async {
    await loadDeviceId();
    final file = cache.listSync().whereType<File>().single;
    for (final damaged in ['', 'abc', 'ABCDEFGHIJKL']) {
      file.writeAsStringSync(damaged);

      final id = await loadDeviceId();

      expect(id, anId, reason: '"$damaged"');
      expect(await loadDeviceId(), id);
    }
  });
}
