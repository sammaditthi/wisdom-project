import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

import 'fake_sheet.dart';
import 'memory_sync_store.dart';

// The proof the light sync needs (docs/todo/notes/sheet-sync-design.md,
// *What it costs*). Random runs of devices that edit, sync, race each other,
// drop their connection (sometimes after a write landed), get killed, go
// offline for days, run on wrong clocks and meet rows changed by hand. Then
// everything settles, and the sheet and every device must hold the same,
// newest version of every record, deletes included.
//
// The deep check, after any big change (docs/todo/notes/sheet-sync-tests.md):
//   flutter test test/data/sync/sheet_sync_simulation_test.dart --dart-define=SYNC_SIM_RUNS=3000

/// Runs per scenario.
const _runs = int.fromEnvironment('SYNC_SIM_RUNS', defaultValue: 100);
const _steps = 400;

/// A tab of records with random ids (like highlights), and one whose ids are
/// places (like bookmarks), so two devices can make the same record.
const _tabs = ['_items', '_places'];

const _hour = 3600000;
const _day = 24 * _hour;

/// The one loss the design accepts: a version a device took as sent was
/// covered by another device's write, and the device was lost before its next
/// sync sent it again (*The "sent" window*).
const _window = 'sent, then lost with its device';

/// What went wrong in a run: [kind] to count it by, [detail] to find it.
typedef _Problem = ({String kind, String detail});

/// What a person does to a tab's rows by hand, now and then.
typedef _HandEdit = void Function(FakeSheet sheet, String tab, Random rng);

final _scenarios = <_Scenario>[
  const _Scenario('two or three devices'),
  const _Scenario('six devices', devices: _six),
  const _Scenario('one device offline for days, still editing', oneAway: true),
  const _Scenario(
    'every device offline for days, back at the same moment',
    allAway: true,
  ),
  const _Scenario(
    'clocks up to a day wrong, and jumping',
    wrongClocks: true,
    oneAway: true,
  ),
  const _Scenario(
    'writes split, and cut off partway',
    partialWrites: true,
    oneAway: true,
  ),
  const _Scenario(
    'a device joins late with old data',
    devices: _three,
    latecomer: true,
  ),
  const _Scenario('a fresh install joins', freshInstall: true),
  const _Scenario('a phone restored from an OS backup', backupRestore: true),
  const _Scenario('a device lost for good', deviceLost: true),
  const _Scenario(
    'two web tabs on one store, with no lock',
    devices: _two,
    twoTabs: true,
  ),
  _Scenario('rows sorted by hand', hand: (s, t, r) => s.sortByHand(t, r)),
  _Scenario(
    'rows deleted by hand',
    hand: (s, t, r) => s.deleteRowsByHand(t, r),
  ),
  _Scenario(
    'blank rows inserted by hand',
    hand: (s, t, r) => s.insertRowsByHand(t, r),
  ),
  _Scenario(
    'a row copied and pasted by hand',
    hand: (s, t, r) => s.copyRowByHand(t, r),
  ),
  const _Scenario('an old version of the sheet restored', versionRestore: true),
  _Scenario(
    'all of it at once',
    oneAway: true,
    wrongClocks: true,
    partialWrites: true,
    backupRestore: true,
    versionRestore: true,
    hand: (s, t, r) => switch (r.nextInt(4)) {
      0 => s.sortByHand(t, r),
      1 => s.deleteRowsByHand(t, r),
      2 => s.insertRowsByHand(t, r),
      _ => s.copyRowByHand(t, r),
    },
  ),
];

/// Two devices in seven runs of ten, three in the rest.
int _twoOrThree(int run) => run % 10 < 7 ? 2 : 3;
int _two(int _) => 2;
int _three(int _) => 3;
int _six(int _) => 6;

void main() {
  for (final scenario in _scenarios) {
    test(scenario.name, () {
      final result = _Result();
      for (var run = 0; run < _runs; run++) {
        fakeAsync((async) {
          final trial = _Trial(run, scenario, async);
          result.add(trial, trial.play());
        });
      }
      // ignore: avoid_print
      print('${scenario.name}: ${result.summary}');
      expect(
        result.failures,
        isEmpty,
        reason: result.failures.take(8).join('\n'),
      );
    }, timeout: Timeout.none);
  }
}

class _Scenario {
  const _Scenario(
    this.name, {
    this.devices = _twoOrThree,
    this.oneAway = false,
    this.allAway = false,
    this.wrongClocks = false,
    this.partialWrites = false,
    this.latecomer = false,
    this.freshInstall = false,
    this.backupRestore = false,
    this.deviceLost = false,
    this.twoTabs = false,
    this.hand,
    this.versionRestore = false,
  });

  final String name;
  final int Function(int run) devices;

  /// One device, or every device, goes offline for days, then comes back.
  final bool oneAway;
  final bool allAway;

  /// Clocks up to a day off, and now and then a clock jumps.
  final bool wrongClocks;

  /// A write cut off partway lands only some of its rows.
  final bool partialWrites;

  /// The last of three devices joins late, with data made long before.
  final bool latecomer;
  final bool freshInstall;

  /// A phone is replaced by one restored from its OS backup: an older copy
  /// of its database, under a new device id.
  final bool backupRestore;
  final bool deviceLost;

  /// The first device has a second web tab: one store, its own sync.
  final bool twoTabs;
  final _HandEdit? hand;

  /// Now and then the sheet goes back to an earlier version, as File →
  /// Version history → Restore does.
  final bool versionRestore;
}

class _Result {
  /// The first problem of each failed run.
  final failures = <String>[];

  /// Runs per kind of problem.
  final kinds = <String, int>{};
  int runs = 0;
  int passes = 0;
  int requests = 0;

  void add(_Trial trial, List<_Problem> problems) {
    runs++;
    passes += trial.sheet.sent.where((kind) => kind == 'index').length;
    requests += trial.sheet.sent.length;
    for (final kind in {for (final p in problems) p.kind}) {
      kinds[kind] = (kinds[kind] ?? 0) + 1;
    }
    final real = [
      for (final p in problems)
        if (p.kind != _window) p.detail,
    ];
    if (real.isNotEmpty) failures.add(real.first);
  }

  String get summary => [
    'runs=$runs failed=${failures.length} '
        'requests-per-sync=${(requests / passes).toStringAsFixed(2)}',
    for (final MapEntry(:key, :value) in kinds.entries) '  $value runs: $key',
  ].join('\n');
}

class _Device {
  _Device(this.name, this.id, this.skew, this.trial, this.store) {
    restart();
  }

  /// Its client's name: a second web tab has its own.
  final String name;

  /// The writer id it stamps on its edits.
  final String id;
  int skew;
  final _Trial trial;
  final MemorySyncStore store;
  late SheetSync sync;
  bool online = true;
  bool joined = true;
  bool lost = false;

  /// Offline for days: short drops neither start nor end it.
  bool away = false;

  int get now => trial.t + skew;

  /// The app is killed and opened again: what it had sent may still land.
  void restart() {
    _orphanRequests();
    sync = SheetSync(
      api: trial.sheet.clientFor(name),
      store: store,
      tabs: _tabs,
      layout: 1,
    );
  }

  void startSync() {
    if (online && !lost) sync.syncOnce().ignore();
  }

  /// The connection drops: what it has in flight fails, some after landing.
  void goOffline() {
    online = false;
    for (final p in [...trial.sheet.pending.where((p) => p.device == name)]) {
      trial.sheet.pending.remove(p);
      p.fail(afterLanding: trial.rng.nextBool(), partly: trial.partly);
    }
    trial.async.flushMicrotasks();
  }

  /// Gone for good: phone lost, app deleted. What it sent may still land.
  void lose() {
    lost = true;
    _orphanRequests();
    for (final tab in _tabs) {
      for (final r in store.sent(tab)) {
        trial.lostButSent.add((tab, r.id, r.version));
      }
    }
  }

  void _orphanRequests() {
    for (final p in trial.sheet.pending) {
      if (p.device == name) p.orphaned = true;
    }
  }
}

class _Trial {
  _Trial(this.run, this.scenario, this.async)
    : rng = Random(run),
      sheet = FakeSheet(_tabs) {
    for (var i = 0; i < scenario.devices(run); i++) {
      devices.add(_Device('d$i', 'd$i', _skew(), this, MemorySyncStore()));
    }
    if (scenario.twoTabs) {
      final d0 = devices.first;
      devices.add(_Device('d0#tab2', d0.id, d0.skew, this, d0.store));
    }
  }

  final int run;
  final _Scenario scenario;
  final FakeAsync async;
  final Random rng;
  final FakeSheet sheet;
  final devices = <_Device>[];
  int t = 1765000000000; // real stamps are never near 0
  int _nextId = 0;

  /// Per tab and id, every version ever made.
  final _versions = <String, Map<String, List<SyncRecord>>>{};

  /// Per version, the versions later edits were made on top of it.
  final _madeOnTop = <(String, String, SyncVersion), List<SyncVersion>>{};

  /// What lost devices took as sent when they were lost.
  final lostButSent = <(String, String, SyncVersion)>{};

  Random? get partly => scenario.partialWrites ? rng : null;

  int _skew() => scenario.wrongClocks && rng.nextDouble() < 0.4
      ? rng.nextInt(2 * _day) - _day
      : rng.nextInt(4001) - 2000;

  List<_Problem> play() {
    final latecomer = scenario.latecomer ? devices.last : null;
    final joinAt = latecomer == null ? -1 : rng.nextInt(_steps);
    if (latecomer != null) {
      latecomer.joined = false;
      for (var i = 0; i < 3; i++) {
        _edit(latecomer, '_items', 'old$i', deleted: false, at: t - 10 * _day);
      }
      _edit(latecomer, '_places', 'p0', deleted: false, at: t - 10 * _day);
    }

    final away = scenario.allAway
        ? [...devices]
        : [if (scenario.oneAway) devices[rng.nextInt(devices.length)]];
    final awayFrom = away.isEmpty ? -1 : rng.nextInt(_steps ~/ 3);
    final awayTo = away.isEmpty ? -1 : awayFrom + 100 + rng.nextInt(150);

    final freshAt = scenario.freshInstall
        ? _steps ~/ 4 + rng.nextInt(_steps ~/ 2)
        : -1;

    final backedUp = devices[rng.nextInt(devices.length)];
    final backupAt = scenario.backupRestore ? rng.nextInt(_steps ~/ 2) : -1;
    final restoreAt = backupAt + 20 + rng.nextInt(_steps ~/ 2);
    MemorySyncStore? backup;

    final doomed = devices[rng.nextInt(devices.length)];
    final loseAt = scenario.deviceLost ? rng.nextInt(_steps) : -1;

    final versions = <SheetRows>[];

    for (var step = 0; step < _steps; step++) {
      // Seconds between actions; now and then a night, or days away.
      if (step >= awayFrom && step < awayTo && rng.nextDouble() < 0.05) {
        t += 6 * _hour + rng.nextInt(14 * _hour);
      } else if (rng.nextDouble() < 0.02) {
        t += rng.nextInt(3 * _day);
      } else {
        t += 500 + rng.nextInt(5000);
      }
      if (scenario.wrongClocks && rng.nextDouble() < 0.003) {
        devices[rng.nextInt(devices.length)].skew = _skew();
      }

      if (step == joinAt) latecomer!.joined = true;
      if (step == freshAt) {
        devices.add(_Device('d9', 'd9', _skew(), this, MemorySyncStore()));
      }
      if (step == awayFrom) {
        for (final d in away) {
          d
            ..away = true
            ..goOffline();
        }
      }
      if (step == awayTo) {
        for (final d in away) {
          d
            ..away = false
            ..online = true;
        }
        for (final d in away) {
          d.startSync(); // back together: they sync at the same moment
        }
      }
      if (step == backupAt) backup = MemorySyncStore.copyOf(backedUp.store);
      if (step == restoreAt && backup != null && !backedUp.lost) {
        backedUp.lose();
        devices.add(
          _Device('r1', 'r1', _skew(), this, MemorySyncStore.copyOf(backup)),
        );
      }
      if (step == loseAt && devices.where((d) => !d.lost).length > 1) {
        doomed.lose();
      }
      if (scenario.versionRestore && step % 40 == 0) {
        versions.add(sheet.snapshot());
      }

      // Short connection drops, for anyone.
      if (rng.nextDouble() < 0.01) {
        final d = devices[rng.nextInt(devices.length)];
        if (!d.away && !d.lost) d.goOffline();
      }
      for (final d in devices) {
        if (!d.online && !d.away && rng.nextDouble() < 0.1) d.online = true;
      }

      final active = [
        for (final d in devices)
          if (d.joined && !d.lost) d,
      ];
      final d = active[rng.nextInt(active.length)];
      final x = rng.nextDouble();
      if (x < 0.35) {
        _randomEdit(d);
      } else if (x < 0.55) {
        d.startSync();
      } else if (x < 0.90) {
        _landOne(withFailures: true);
      } else if (x < 0.93) {
        d.restart();
      } else if (x < 0.95) {
        scenario.hand?.call(sheet, _tabs[rng.nextInt(_tabs.length)], rng);
        if (versions.isNotEmpty && rng.nextDouble() < 0.3) {
          sheet.restore(versions[rng.nextInt(versions.length)]);
        }
      }
      async.flushMicrotasks();
    }

    // What the survivors hold before settling must not be lost.
    final held = {
      for (final d in devices)
        if (!d.lost)
          for (final tab in _tabs)
            for (final r in d.store.records(tab).values) (tab, r.id, r.version),
    };
    return [
      if (!_settle()) (kind: 'never settles', detail: 'run $run'),
      ..._check(held),
    ];
  }

  void _randomEdit(_Device d) {
    if (rng.nextBool()) {
      // A place: tap to mark it, tap again to unmark it.
      final id = 'p${rng.nextInt(6)}';
      final mine = d.store.records('_places')[id];
      _edit(d, '_places', id, deleted: mine != null && !mine.deleted);
      return;
    }
    final live = [
      for (final r in d.store.records('_items').values)
        if (!r.deleted) r.id,
    ];
    final x = rng.nextDouble();
    if (live.isEmpty || x < 0.4) {
      _edit(d, '_items', 'i${_nextId++}', deleted: false);
    } else {
      _edit(d, '_items', live[rng.nextInt(live.length)], deleted: x > 0.8);
    }
  }

  void _edit(
    _Device d,
    String tab,
    String id, {
    required bool deleted,
    int? at,
  }) {
    d.store
        .edit(
          tab,
          id,
          writer: d.id,
          now: at ?? d.now,
          deleted: deleted,
          cells: ['${d.name}@$t'],
        )
        .then((made) {
          final (previous, record) = made;
          if (previous != null) {
            (_madeOnTop[(tab, id, previous)] ??= []).add(record.version);
          }
          ((_versions[tab] ??= {})[id] ??= []).add(record);
        });
    async.flushMicrotasks();
  }

  void _landOne({required bool withFailures}) {
    if (sheet.pending.isEmpty) return;
    final request = sheet.pending.removeAt(rng.nextInt(sheet.pending.length));
    if (withFailures && rng.nextDouble() < 0.1) {
      request.fail(afterLanding: rng.nextBool(), partly: partly);
    } else {
      request.land();
    }
    async.flushMicrotasks();
  }

  /// Everything in flight lands, then every device syncs in turn until a
  /// whole round writes nothing.
  bool _settle() {
    void drain() {
      while (sheet.pending.isNotEmpty) {
        _landOne(withFailures: false);
      }
    }

    drain();
    for (var round = 0; round < 12; round++) {
      final writes = sheet.writes;
      for (final d in devices.where((d) => !d.lost)) {
        d
          ..joined = true
          ..away = false
          ..online = true
          ..startSync();
        drain();
      }
      if (round > 0 && sheet.writes == writes) return true;
    }
    return false;
  }

  List<_Problem> _check(Set<(String, String, SyncVersion)> held) {
    final problems = <_Problem>[];
    void problem(String kind, String detail) =>
        problems.add((kind: kind, detail: 'run $run, $detail'));
    final survivors = [
      for (final d in devices)
        if (!d.lost) d,
    ];
    final survivorIds = {for (final d in survivors) d.id};

    // A version that must not be lost: made or held by a device still here,
    // or taken as sent by a device that was then lost.
    bool kept(String tab, String id, SyncVersion v) =>
        survivorIds.contains(v.writer) ||
        held.contains((tab, id, v)) ||
        lostButSent.contains((tab, id, v));

    for (final tab in _tabs) {
      final onSheet = <String, SyncRecord>{};
      for (final r in sheet.rows[tab]!.nonNulls) {
        if (onSheet.containsKey(r.id)) {
          problem('a record on two rows', '$tab ${r.id}');
        }
        onSheet[r.id] = r;
        if (r.deleted && r.cells.isNotEmpty) {
          problem('a delete kept its text', '$tab ${r.id}');
        }
      }
      for (final d in survivors) {
        if (d.store.hasUnsent(tab)) {
          problem('unsent after settling', '${d.name} $tab');
        }
      }

      for (final MapEntry(key: id, value: all)
          in (_versions[tab] ?? const <String, List<SyncRecord>>{}).entries) {
        final sheetCopy = onSheet[id];
        for (final d in survivors) {
          final mine = d.store.records(tab)[id];
          if (mine?.version != sheetCopy?.version) {
            problem(
              'a device and the sheet disagree',
              '$tab: ${d.name} holds $mine, the sheet $sheetCopy',
            );
          } else if (mine != null && !_sameCells(mine, sheetCopy!)) {
            problem('same version, other cells', '$tab: ${d.name} $mine');
          }
        }

        final keep = [
          for (final r in all)
            if (kept(tab, id, r.version)) r,
        ];
        if (keep.isEmpty) continue;
        final newest = keep.reduce((a, b) => a.version > b.version ? a : b);
        final onTop = _madeOnTop[(tab, id, newest.version)] ?? const [];
        if (onTop.any((v) => kept(tab, id, v))) {
          problem('an edit lost to the version it was made from', '$newest');
        }
        if (sheetCopy == null || sheetCopy.version < newest.version) {
          final onlyLost =
              !survivorIds.contains(newest.version.writer) &&
              !held.contains((tab, id, newest.version));
          problem(
            onlyLost ? _window : 'the newest version lost',
            '$tab: the sheet holds $sheetCopy, the newest is $newest',
          );
        }
      }
    }
    return problems;
  }

  static bool _sameCells(SyncRecord a, SyncRecord b) =>
      a.cells.length == b.cells.length &&
      [for (var i = 0; i < a.cells.length; i++) a.cells[i] == b.cells[i]]
          .every((same) => same);
}
