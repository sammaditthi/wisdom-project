import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';

import 'fake_sheet.dart';
import 'memory_sync_store.dart';

// Fixed steps through what the random runs can't pin down: what one pass
// sends, and what it does when the sheet isn't what it expects.

const _tab = '_items';
const _text = 'එවං මෙ සුතං';

void main() {
  test('a new record costs the index and a write; then the index alone', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet)..edit(async, 'h1');

      expect(_syncNow(phone, sheet, async), SyncOutcome.done);
      expect(sheet.sent, ['index', 'write']);
      expect(phone.store.hasUnsent(_tab), isFalse);

      sheet.sent.clear();
      _syncNow(phone, sheet, async);
      expect(sheet.sent, ['index']);
    });
  });

  test('a fresh install fetches what the sheet holds and writes nothing', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet)
        ..edit(async, 'h1')
        ..edit(async, 'h2');
      _syncNow(phone, sheet, async);

      final laptop = _Device('laptop', sheet);
      sheet.sent.clear();
      _syncNow(laptop, sheet, async);

      expect(sheet.sent, ['index', 'rows']);
      expect(laptop.store.records(_tab).keys, unorderedEquals(['h1', 'h2']));
      expect(laptop.store.records(_tab)['h1']!.cells, [_text]);
      expect(laptop.store.hasUnsent(_tab), isFalse);
    });
  });

  test('a tab the index lacks stops the pass before it writes', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet, tabs: [_tab, '_notes'])
        ..edit(async, 'h1');

      final run = _start(phone, async);
      _landAll(sheet, async);

      expect(run.error, isA<StateError>());
      expect(sheet.sent, ['index']);
      expect(phone.store.hasUnsent(_tab), isTrue);
    });
  });

  test('a sheet from a newer app is left alone, and the edits wait', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab])..layout = 2;
      final phone = _Device('phone', sheet)..edit(async, 'h1');

      expect(_syncNow(phone, sheet, async), SyncOutcome.newerLayout);
      expect(sheet.sent, ['index']);
      expect(sheet.rows[_tab], isEmpty);
      expect(phone.store.hasUnsent(_tab), isTrue);
    });
  });

  test('a sync asked for during a pass sends the edit made meanwhile', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet)..edit(async, 'h1');

      final first = _start(phone, async);
      _land(sheet, async, 'phone'); // the index: the pass now writes h1
      phone.edit(async, 'h2'); // too late for this pass
      final second = _start(phone, async);
      _landAll(sheet, async);

      expect(first.outcome, SyncOutcome.done);
      expect(second.outcome, SyncOutcome.done);
      expect(sheet.sent, ['index', 'write', 'index', 'write']);
      expect(sheet.rows[_tab]!.map((r) => r?.id), ['h1', 'h2']);
      expect(phone.store.hasUnsent(_tab), isFalse);
    });
  });

  test('an edit made while its write is in flight stays unsent', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet)..edit(async, 'h1');

      _start(phone, async);
      _land(sheet, async, 'phone'); // the index: the pass now writes h1
      phone.edit(async, 'h1');
      _landAll(sheet, async);

      expect(phone.store.hasUnsent(_tab), isTrue);
    });
  });

  test('a version restored from the sheet\'s history is written over', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet)..edit(async, 'h1');
      _syncNow(phone, sheet, async);
      final before = sheet.snapshot();

      phone
        ..edit(async, 'h1', deleted: true)
        ..edit(async, 'h2');
      _syncNow(phone, sheet, async);
      sheet.restore(before); // h1 back as it was, h2 gone
      _syncNow(phone, sheet, async);

      final rows = sheet.rows[_tab]!.nonNulls;
      expect(rows.map((r) => r.id), ['h1', 'h2']);
      expect(rows.first.deleted, isTrue);
    });
  });

  test('two devices that first connect at once both end up whole', () {
    fakeAsync((async) {
      final sheet = FakeSheet([_tab]);
      final phone = _Device('phone', sheet);
      final laptop = _Device('laptop', sheet);
      for (var i = 0; i < 200; i++) {
        phone.edit(async, 'p$i');
        laptop.edit(async, 'l$i');
      }

      // Both read the empty sheet, so both write rows 0 to 199, and the
      // laptop's write covers the phone's: the "sent" window.
      _start(phone, async);
      _start(laptop, async);
      _land(sheet, async, 'phone');
      _land(sheet, async, 'laptop');
      _land(sheet, async, 'phone');
      _land(sheet, async, 'laptop');
      expect(sheet.rows[_tab]!.map((r) => r!.id[0]).toSet(), {'l'});
      expect(phone.store.hasUnsent(_tab), isFalse);

      // The phone's next pass finds its records missing and sends them again.
      _syncNow(phone, sheet, async);
      _syncNow(laptop, sheet, async);

      final ids = [for (final r in sheet.rows[_tab]!) r!.id];
      expect(ids.toSet(), hasLength(400));
      expect(ids, hasLength(400));
      for (final device in [phone, laptop]) {
        expect(device.store.records(_tab), hasLength(400));
        expect(device.store.hasUnsent(_tab), isFalse);
      }
    });
  });
}

/// One simulated device: its database and its sync.
class _Device {
  _Device(this.name, FakeSheet sheet, {List<String> tabs = const [_tab]}) {
    sync = SheetSync(
      api: sheet.clientFor(name),
      store: store,
      tabs: tabs,
      layout: 1,
    );
  }

  final String name;
  final store = MemorySyncStore();
  late final SheetSync sync;
  int _clock = 1765000000000;

  /// Makes or edits [id], as a tap in the app does.
  void edit(FakeAsync async, String id, {bool deleted = false}) {
    store.edit(
      _tab,
      id,
      writer: name,
      now: _clock += 1000,
      deleted: deleted,
      cells: const [_text],
    );
    async.flushMicrotasks();
  }
}

/// A started sync, and how it ended once it has.
final class _Run {
  SyncOutcome? outcome;
  Object? error;
}

_Run _start(_Device device, FakeAsync async) {
  final run = _Run();
  device.sync.syncOnce().then<void>(
    (outcome) {
      run.outcome = outcome;
    },
    onError: (Object e) {
      run.error = e;
    },
  );
  async.flushMicrotasks();
  return run;
}

SyncOutcome? _syncNow(_Device device, FakeSheet sheet, FakeAsync async) {
  final run = _start(device, async);
  _landAll(sheet, async);
  if (run.error case final error?) throw error;
  return run.outcome;
}

/// Lands every request in the order sent, and the ones they lead to.
void _landAll(FakeSheet sheet, FakeAsync async) {
  while (sheet.pending.isNotEmpty) {
    sheet.pending.removeAt(0).land();
    async.flushMicrotasks();
  }
}

/// Lands the first request [device] has in flight.
void _land(FakeSheet sheet, FakeAsync async, String device) {
  final request = sheet.pending.firstWhere((r) => r.device == device);
  sheet.pending.remove(request);
  request.land();
  async.flushMicrotasks();
}
