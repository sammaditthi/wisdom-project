import 'uposatha_day.dart';

enum _Season { hemanta, gimhana, vassana }

/// The Sangha uposatha calendar, counted out by rule from one known full moon.
///
/// A year is three seasons of eight fortnights, each fortnight ending on an
/// uposatha: new moon first, then full moon, and so on. A fortnight has 15
/// days, except the 3rd and 7th of a season, which have 14. The rule, its
/// sources and the corrections are in the Vinaya times plan under `docs/`.
class UposathaCalendar {
  /// [corrections] are the user's own: `{27: -1}` puts the uposatha that ends
  /// fortnight 27 a day earlier, `1` a day later, and the later dates follow.
  UposathaCalendar([Map<int, int> corrections = const {}])
    : days = List.unmodifiable(_build(corrections));

  /// Every uposatha from the seed to [_lastDate], oldest first. A fortnight's
  /// number is its place here, from 1.
  final List<UposathaDay> days;

  /// The Kattika full moon that closes the year before [_firstYear].
  static final _seed = DateTime.utc(2025, 11, 5);

  /// A year is named after the calendar year its Gimhāna falls in; it begins
  /// the November before.
  static const _firstYear = 2026;

  static final _lastDate = DateTime.utc(2099, 12, 31);

  /// Years whose Gimhāna gets two more 15-day fortnights: seven in every 19.
  static bool _hasExtraMonth(int year) =>
      const {1, 4, 7, 9, 12, 15, 17}.contains(year % 19);

  /// Years whose 7th Gimhāna fortnight has 15 days instead of 14. A best guess
  /// after 2035.
  static const _extraDayYears = {
    2032, 2035, 2041, 2046, 2051, 2057, 2062, //
    2066, 2071, 2076, 2082, 2087, 2092, 2098,
  };

  /// The first [count] uposathas on or after [day], soonest first: fewer near
  /// the calendar's end, none past it.
  List<UposathaDay> upcoming(DateTime day, int count) => days
      .where((uposatha) => !uposatha.date.isBefore(day))
      .take(count)
      .toList();

  static List<UposathaDay> _build(Map<int, int> corrections) {
    final days = <UposathaDay>[];
    var date = _seed;
    for (final length in _fortnightLengths(corrections)) {
      date = date.add(Duration(days: length));
      if (date.isAfter(_lastDate)) break;
      days.add(
        UposathaDay(
          date: date,
          phase: days.length.isEven ? MoonPhase.newMoon : MoonPhase.fullMoon,
          fortnightDays: length,
        ),
      );
    }
    return days;
  }

  static List<int> _fortnightLengths(Map<int, int> corrections) {
    final lengths = <int>[];
    var ahead = 0; // days added by hand, less those taken out
    // The last year begins the November before, so it is one past _lastDate's.
    for (var year = _firstYear; year <= _lastDate.year + 1; year++) {
      for (final season in _Season.values) {
        final isGimhana = season == _Season.gimhana;
        final extraMonth = isGimhana && _hasExtraMonth(year);
        for (var n = 1; n <= (extraMonth ? 10 : 8); n++) {
          var length = n == 3 || n == 7 ? 14 : 15;
          if (isGimhana && n == 7 && _extraDayYears.contains(year)) {
            if (ahead > 0) {
              ahead--; // this day was already added by hand: stays 14
            } else {
              length = 15;
            }
          }
          lengths.add(length);

          final correction = corrections[lengths.length];
          if (correction != null && _correct(lengths, correction)) {
            ahead += correction;
          }
        }
      }
    }
    return lengths;
  }

  /// Puts [correction] into the last new-moon fortnight of [lengths] that
  /// stays 14 or 15 days with it, so a full moon stays on a 15th. False when
  /// there is none.
  static bool _correct(List<int> lengths, int correction) {
    final from = correction == 1 ? 14 : 15;
    // New moons end the odd-numbered fortnights: the even places in the list.
    var i = lengths.length - 1;
    if (i.isOdd) i--;
    while (i >= 0 && lengths[i] != from) {
      i -= 2;
    }
    if (i < 0) return false;
    lengths[i] += correction;
    return true;
  }
}
