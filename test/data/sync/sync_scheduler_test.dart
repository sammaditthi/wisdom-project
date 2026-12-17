import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';
import 'package:the_wisdom_project/data/sync/sync_scheduler.dart';

// When syncs start, on a fake clock. Times are counted from the start of each
// test. Rules: `sheet-sync-design.md`, *When it runs*.

const _zero = Duration.zero;
const _day = Duration(days: 1);

Duration _s(int seconds) => Duration(seconds: seconds);

void main() {
  group('the limit', () {
    test('a trigger syncs at once; one inside the limit waits for its end', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(10));
        app.scheduler.requestSync();
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [_zero, _s(60)]);
      });
    });

    test('an edit syncs 5 seconds later, with the edits made meanwhile', () {
      _run((app) {
        app.scheduler.edited();
        app.until(_s(3));
        app.scheduler.edited();
        app.until(_day);

        expect(app.starts, [_s(5)]);
      });
    });

    test('an edit inside the limit waits for its end', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(20));
        app.scheduler.edited();
        app.until(_day);

        expect(app.starts, [_zero, _s(60)]);
      });
    });

    test('an edit near the limit\'s end still gets its 5 seconds', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(58));
        app.scheduler.edited();
        app.until(_day);

        expect(app.starts, [_zero, _s(63)]);
      });
    });

    test('going to the background doesn\'t wait for an edit\'s 5 seconds', () {
      _run((app) {
        app.scheduler.edited();
        app.until(_s(2));
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [_s(2)]);
      });
    });

    test('Sync now ignores it, and the next automatic sync counts from '
        'there', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(10));
        app.syncNow();
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [_zero, _s(10), _s(70)]);
      });
    });

    test('stays between 1 minute and 24 hours', () {
      _run((app) {
        app.scheduler.limit = _s(1);
        app.scheduler.requestSync();
        app.until(_s(1));
        app.scheduler.requestSync();
        app.until(_s(100));
        expect(app.starts, [_zero, _s(60)]);

        app.scheduler.limit = const Duration(days: 7);
        app.scheduler.requestSync();
        app.until(const Duration(days: 8));
        expect(app.starts, [_zero, _s(60), _s(60) + _day]);
      });
    });

    test('made longer, holds back the sync already waiting', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(10));
        app.scheduler.requestSync();
        app.scheduler.limit = const Duration(minutes: 5);
        app.until(_day);

        expect(app.starts, [_zero, _s(300)]);
      });
    });

    test('made shorter, applies from the next trigger', () {
      _run(limit: const Duration(minutes: 10), (app) {
        app.scheduler.requestSync();
        app.until(_s(10));
        app.scheduler.requestSync();
        app.scheduler.limit = const Duration(minutes: 1);
        app.until(_s(20));
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [_zero, _s(60)]);
      });
    });

    test('a clock set back a day holds no sync off past it', () {
      _run((app) {
        app.scheduler.requestSync();
        app.until(_s(10));
        app.clockError = -_day;
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [_zero, _s(70)]);
      });
    });

    test('nothing syncs on its own', () {
      _run((app) {
        app.until(_day);
        expect(app.starts, isEmpty);
      });
    });
  });

  group('a failed sync', () {
    // 30 seconds, 2, 10 and 30 minutes, each after the try before it.
    final tries = [_zero, _s(30), _s(150), _s(750), _s(2550)];

    test('is retried after 30 s, 2, 10 and 30 min whatever the limit, then '
        'stops', () {
      for (final limit in [const Duration(minutes: 1), _day]) {
        _run(limit: limit, (app) {
          app.error = const _Offline();
          app.scheduler.requestSync();
          app.until(_day * 3);

          expect(app.starts, tries, reason: 'limit $limit');
        });
      }
    });

    test('after the stop, each trigger tries once', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(const Duration(hours: 1));
        app.starts.clear();

        app.scheduler.requestSync();
        app.until(const Duration(hours: 2));
        app.scheduler.edited();
        app.until(_day);

        expect(app.starts, [
          const Duration(hours: 1),
          const Duration(hours: 2, seconds: 5),
        ]);
      });
    });

    test('a success after the stop starts the retries over', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(const Duration(hours: 1));
        app.error = null;
        app.scheduler.requestSync();
        app.until(const Duration(hours: 2));
        app.starts.clear();

        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_day);

        expect(app.starts, [
          for (final at in tries) const Duration(hours: 2) + at,
        ]);
      });
    });

    test('a retry that succeeds is the last, and the next failure starts at '
        '30 s again', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(40)); // the first retry, at 30, failed too
        app.error = null;
        app.until(const Duration(hours: 1));
        expect(app.starts, [_zero, _s(30), _s(150)]);

        app.starts.clear();
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(const Duration(hours: 1, minutes: 1));
        expect(app.starts, [
          const Duration(hours: 1),
          const Duration(hours: 1, seconds: 30),
        ]);
      });
    });

    test('a trigger while a retry waits waits for it', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(10));
        app.error = null;
        app.scheduler.requestSync();
        app.scheduler.edited();
        app.until(_day);

        expect(app.starts, [_zero, _s(30)]);
      });
    });

    test('isn\'t tried early by a trigger during a long wait', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(300)); // the 10-minute wait, from 150 to 750
        app.scheduler.requestSync();
        app.scheduler.edited();
        app.until(_s(800));

        expect(app.starts, [_zero, _s(30), _s(150), _s(750)]);
      });
    });

    test('keeps its retry\'s time when the limit changes', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(10));
        app.error = null;
        app.scheduler.limit = _day;
        app.until(_day);

        expect(app.starts, [_zero, _s(30)]);
      });
    });

    test('stops at once when only the person can fix it', () {
      _run((app) {
        app.error = const SyncNeedsPerson(PersonStep.reconnect);
        app.scheduler.requestSync();
        app.until(_day);
        expect(app.starts, [_zero]);

        app.scheduler.requestSync();
        app.until(_day * 2);
        expect(app.starts, [_zero, _day]);

        // Still stopped, so being offline now brings no retries either.
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_day * 3);
        expect(app.starts, [_zero, _day, _day * 2]);
      });
    });
  });

  group('Sync now', () {
    test('throws when it fails, and the waiting retry still runs', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(10));

        expect(app.syncNow(), isA<_Offline>());

        app.error = null;
        app.until(_day);
        expect(app.starts, [_zero, _s(10), _s(30)]);
      });
    });

    test('is not retried when it fails', () {
      _run((app) {
        app.error = const _Offline();
        app.syncNow();
        app.until(_day);

        expect(app.starts, [_zero]);
      });
    });

    test('that succeeds turns a waiting retry into an ordinary sync', () {
      _run((app) {
        app.error = const _Offline();
        app.scheduler.requestSync();
        app.until(_s(10));
        app.error = null;

        expect(app.syncNow(), isNull);

        app.until(_day);
        expect(app.starts, [_zero, _s(10), _s(70)]);
      });
    });
  });

  test('a sheet from a newer app stops the automatic syncs until Sync now '
      'succeeds', () {
    _run((app) {
      app.outcome = SyncOutcome.newerLayout;
      app.scheduler.requestSync();
      app.until(_s(100));
      app.scheduler.requestSync();
      app.scheduler.edited();
      app.until(_s(200));
      expect(app.starts, [_zero]);

      app.syncNow();
      app.scheduler.requestSync();
      app.until(_s(300));
      expect(app.starts, [_zero, _s(200)]);

      app.outcome = SyncOutcome.done;
      app.syncNow();
      app.scheduler.requestSync();
      app.until(_day);
      expect(app.starts, [_zero, _s(200), _s(300), _s(360)]);
    });
  });

  test('disposed, it starts nothing: no waiting sync, no retry', () {
    _run((app) {
      app.scheduler.edited();
      app.scheduler.dispose();
      app.scheduler.requestSync();
      app.syncNow();

      expect(app.hasTimer, isFalse);
      expect(app.starts, isEmpty);
    });
  });

  test('disposed during a sync that then fails, it doesn\'t retry', () {
    _run((app) {
      app
        ..error = const _Offline()
        ..takes = _s(5);
      app.scheduler.requestSync();
      app.until(_s(2));
      app.scheduler.dispose();
      app.until(_s(5));

      expect(app.hasTimer, isFalse);
      expect(app.starts, [_zero]);
    });
  });
}

class _Offline implements Exception {
  const _Offline();
}

/// Runs [body] on a fake clock, with a scheduler and the syncs it starts.
void _run(
  void Function(_App app) body, {
  Duration limit = SyncScheduler.defaultLimit,
}) => fakeAsync((async) {
  final app = _App(async, limit);
  body(app);
  app.scheduler.dispose();
});

class _App {
  _App(this._async, Duration limit) {
    scheduler = SyncScheduler(
      sync: _sync,
      limit: limit,
      now: () => DateTime(2026, 12, 16).add(_async.elapsed + clockError),
    );
  }

  final FakeAsync _async;
  late final SyncScheduler scheduler;

  /// When each sync started.
  final starts = <Duration>[];

  /// What the next syncs meet: an error, or an outcome, after [takes].
  Object? error;
  SyncOutcome outcome = SyncOutcome.done;
  Duration takes = Duration.zero;

  /// How far this device's clock is from the true time.
  Duration clockError = Duration.zero;

  Future<SyncOutcome> _sync() async {
    starts.add(_async.elapsed);
    if (takes > Duration.zero) await Future<void>.delayed(takes);
    if (error case final error?) throw error;
    return outcome;
  }

  /// A sync or a retry is still waiting for its time.
  bool get hasTimer => _async.pendingTimers.isNotEmpty;

  /// Lets time pass, up to [time] from the start of the test.
  void until(Duration time) => _async.elapse(time - _async.elapsed);

  /// Taps *Sync now*; returns what it threw.
  Object? syncNow() {
    Object? thrown;
    scheduler.syncNow().catchError((Object e) {
      thrown = e;
    });
    _async.flushMicrotasks();
    return thrown;
  }
}
