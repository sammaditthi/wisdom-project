import 'dart:async';
import 'dart:developer' as developer;

import 'sheet_api.dart';
import 'sheet_sync.dart';

/// When a feature's sync runs (`sheet-sync-design.md`, *When it runs*). App
/// start, resume, going to the background and an edit ask for one; automatic
/// syncs start at least [limit] apart, and only *Sync now* ignores the limit.
/// A failed sync is retried after each of [retryPauses], then it stops: from
/// there each request tries once, until a sync succeeds. A sheet changed by a
/// newer app stops the automatic syncs: only *Sync now* tries, until one
/// succeeds or the app restarts (an update restarts it). No polling.
class SyncScheduler {
  SyncScheduler({
    required this._sync,
    Duration limit = defaultLimit,
    this._now = DateTime.now,
  }) : _limit = _clampLimit(limit);

  /// *Sync at most every …*: the default, and the range Settings offers.
  static const defaultLimit = Duration(minutes: 1);
  static const shortestLimit = Duration(minutes: 1);
  static const longestLimit = Duration(hours: 24);

  /// How long a sync waits after an edit, so the edits around it go together.
  static const editDelay = Duration(seconds: 5);

  /// The pause before each retry of a failed automatic sync, whatever the
  /// limit. When the last retry fails, it stops.
  static const retryPauses = [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
    Duration(minutes: 30),
  ];

  /// One pass, as [SheetSync.syncOnce]. Throws when it fails.
  final Future<SyncOutcome> Function() _sync;
  final DateTime Function() _now;

  Duration _limit;
  DateTime? _lastStart;
  Timer? _timer;
  DateTime? _due;

  /// Retries used since the last success.
  int _retries = 0;

  /// The retries ran out, or a failure needs the person. A success clears it.
  bool _stopped = false;

  /// The sheet was changed by a newer app. A success clears it.
  bool _outdated = false;
  bool _disposed = false;

  Duration get limit => _limit;

  /// A longer limit also holds back the sync already waiting; a shorter one
  /// applies from the next request. A waiting retry keeps its time.
  set limit(Duration value) {
    _limit = _clampLimit(value);
    if (!_retrying) _reschedule();
  }

  /// App start, resume, or going to the background: a sync now, or at the
  /// limit's end.
  void requestSync() => _schedule(_now());

  /// An edit: a sync [editDelay] later, or at the limit's end if that is
  /// later. An edit while one waits joins it.
  void edited() => _schedule(_now().add(editDelay));

  /// *Sync now*: one try at once, whatever the limit, and throws if it fails.
  /// A failure changes nothing: a waiting retry still runs, a stop stays.
  Future<void> syncNow() async {
    if (_disposed) return;
    _lastStart = _now();
    _ended(await _sync());
  }

  void dispose() {
    _disposed = true;
    _cancelTimer();
  }

  bool get _retrying => _retries > 0 && !_stopped;

  /// Asks for a sync at [earliest] or after, never before the limit's end. A
  /// waiting retry covers it, and so does a sync waiting for an earlier time.
  void _schedule(DateTime earliest) {
    if (_disposed || _outdated) return;
    final now = _now();
    // A clock set back would hold syncs off until it caught up again.
    if (_lastStart case final last? when last.isAfter(now)) _lastStart = now;
    var due = earliest;
    if (_lastStart?.add(_limit) case final limitEnd?
        when limitEnd.isAfter(due)) {
      due = limitEnd;
    }
    if (_due case final waiting? when _retrying || !waiting.isAfter(due)) {
      return;
    }
    _startTimer(due);
  }

  /// Moves the sync already waiting, if any, to obey the limit.
  void _reschedule() {
    if (_due case final due?) {
      _cancelTimer();
      _schedule(due);
    }
  }

  void _startTimer(DateTime due) {
    if (_disposed) return;
    _cancelTimer();
    _due = due;
    _timer = Timer(due.difference(_now()), () {
      _timer = null;
      _due = null;
      unawaited(_run());
    });
  }

  /// One automatic sync.
  Future<void> _run() async {
    if (_disposed) return;
    _lastStart = _now();
    final SyncOutcome outcome;
    try {
      outcome = await _sync();
    } catch (error, stack) {
      developer.log(
        'Sync failed',
        name: 'SyncScheduler',
        error: error,
        stackTrace: stack,
      );
      _failed(error);
      return;
    }
    _ended(outcome);
  }

  /// A pass that ran to its end.
  void _ended(SyncOutcome outcome) {
    if (outcome == SyncOutcome.newerLayout) {
      _outdated = true;
      _cancelTimer();
    } else {
      _succeeded();
    }
  }

  /// The next retry, or the stop. After the stop, a failure schedules nothing.
  void _failed(Object error) {
    if (_stopped) return;
    if (error is SyncNeedsPerson || _retries == retryPauses.length) {
      _stopped = true;
      return;
    }
    _startTimer(_now().add(retryPauses[_retries++]));
  }

  /// Back to normal. A retry still waiting (after *Sync now*) becomes an
  /// ordinary sync, so an edit it was holding still goes.
  void _succeeded() {
    _retries = 0;
    _stopped = false;
    _outdated = false;
    _reschedule();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
    _due = null;
  }

  static Duration _clampLimit(Duration limit) => limit < shortestLimit
      ? shortestLimit
      : limit > longestLimit
      ? longestLimit
      : limit;
}
