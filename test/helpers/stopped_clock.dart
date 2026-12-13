import 'package:the_wisdom_project/presentation/providers/vinaya_times_provider.dart';

/// The minute clock, stopped at a given instant, so a test can stand either
/// side of aruṇa or midday, or between two minutes.
///
/// The timer it inherits is aimed at the real clock's next minute, which can be
/// a moment away, so the ticks it sends are ignored.
class StoppedClock extends MinuteClockNotifier {
  StoppedClock(this._at) {
    state = _at;
  }

  final DateTime _at;

  @override
  set state(DateTime _) => super.state = _at;
}
