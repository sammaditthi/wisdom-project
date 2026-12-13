import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/domain/entities/vinaya_times/uposatha_calendar.dart';
import 'package:the_wisdom_project/domain/entities/vinaya_times/uposatha_day.dart';

// The 2026 dates are the plan's (docs/todo/vinaya-times/) and the fortnights
// below follow its inputs. What they rest on is in its *What was checked* and
// *The start date*.
void main() {
  const full = MoonPhase.fullMoon;
  const newMoon = MoonPhase.newMoon;

  test('the 2026 uposathas are the reference dates', () {
    // 2026 is an extra-month year: its Gimhāna has ten fortnights, not eight.
    final expected = [
      (DateTime.utc(2026, 1, 3), full),
      (DateTime.utc(2026, 1, 18), newMoon),
      (DateTime.utc(2026, 2, 2), full),
      (DateTime.utc(2026, 2, 16), newMoon),
      (DateTime.utc(2026, 3, 3), full),
      (DateTime.utc(2026, 3, 18), newMoon),
      (DateTime.utc(2026, 4, 2), full),
      (DateTime.utc(2026, 4, 16), newMoon),
      (DateTime.utc(2026, 5, 1), full),
      (DateTime.utc(2026, 5, 16), newMoon),
      (DateTime.utc(2026, 5, 31), full),
      (DateTime.utc(2026, 6, 14), newMoon),
      (DateTime.utc(2026, 6, 29), full),
      (DateTime.utc(2026, 7, 14), newMoon),
      (DateTime.utc(2026, 7, 29), full),
      (DateTime.utc(2026, 8, 13), newMoon),
      (DateTime.utc(2026, 8, 28), full),
      (DateTime.utc(2026, 9, 11), newMoon),
      (DateTime.utc(2026, 9, 26), full),
      (DateTime.utc(2026, 10, 11), newMoon),
      (DateTime.utc(2026, 10, 26), full),
      (DateTime.utc(2026, 11, 9), newMoon),
      (DateTime.utc(2026, 11, 24), full),
      (DateTime.utc(2026, 12, 9), newMoon),
      (DateTime.utc(2026, 12, 24), full),
    ];

    final actual = UposathaCalendar().days
        .where((uposatha) => uposatha.date.year == 2026)
        .map((uposatha) => (uposatha.date, uposatha.phase))
        .toList();

    expect(actual, expected);
  });

  // Every fortnight to 2099: one line per Sangha year (named after its
  // Gimhāna, so it starts the November before), one group per season, in the
  // order Hemanta, Gimhāna, Vassāna. 4 is a 14-day fortnight, 5 a 15-day one.
  // A changed input moves dates, so it changes its year's line here too. All
  // years, not a sample: an extra month in the wrong year shifts the dates by
  // a whole moon, so most land on another uposatha's date.
  const fortnights = [
    '55455545 5545554555 55455545', // 2026, extra month
    '55455545 55455545 55455545', // 2027
    '55455545 55455545 55455545', // 2028
    '55455545 5545554555 55455545', // 2029, extra month
    '55455545 55455545 55455545', // 2030
    '55455545 5545554555 55455545', // 2031, extra month
    '55455545 55455555 55455545', // 2032, extra day
    '55455545 55455545 55455545', // 2033
    '55455545 5545554555 55455545', // 2034, extra month
    '55455545 55455555 55455545', // 2035, extra day
    '55455545 55455545 55455545', // 2036
    '55455545 5545554555 55455545', // 2037, extra month
    '55455545 55455545 55455545', // 2038
    '55455545 55455545 55455545', // 2039
    '55455545 5545554555 55455545', // 2040, extra month
    '55455545 55455555 55455545', // 2041, extra day
    '55455545 5545554555 55455545', // 2042, extra month
    '55455545 55455545 55455545', // 2043
    '55455545 55455545 55455545', // 2044
    '55455545 5545554555 55455545', // 2045, extra month
    '55455545 55455555 55455545', // 2046, extra day
    '55455545 55455545 55455545', // 2047
    '55455545 5545554555 55455545', // 2048, extra month
    '55455545 55455545 55455545', // 2049
    '55455545 5545554555 55455545', // 2050, extra month
    '55455545 55455555 55455545', // 2051, extra day
    '55455545 55455545 55455545', // 2052
    '55455545 5545554555 55455545', // 2053, extra month
    '55455545 55455545 55455545', // 2054
    '55455545 55455545 55455545', // 2055
    '55455545 5545554555 55455545', // 2056, extra month
    '55455545 55455555 55455545', // 2057, extra day
    '55455545 55455545 55455545', // 2058
    '55455545 5545554555 55455545', // 2059, extra month
    '55455545 55455545 55455545', // 2060
    '55455545 5545554555 55455545', // 2061, extra month
    '55455545 55455555 55455545', // 2062, extra day
    '55455545 55455545 55455545', // 2063
    '55455545 5545554555 55455545', // 2064, extra month
    '55455545 55455545 55455545', // 2065
    '55455545 55455555 55455545', // 2066, extra day
    '55455545 5545554555 55455545', // 2067, extra month
    '55455545 55455545 55455545', // 2068
    '55455545 5545554555 55455545', // 2069, extra month
    '55455545 55455545 55455545', // 2070
    '55455545 55455555 55455545', // 2071, extra day
    '55455545 5545554555 55455545', // 2072, extra month
    '55455545 55455545 55455545', // 2073
    '55455545 55455545 55455545', // 2074
    '55455545 5545554555 55455545', // 2075, extra month
    '55455545 55455555 55455545', // 2076, extra day
    '55455545 55455545 55455545', // 2077
    '55455545 5545554555 55455545', // 2078, extra month
    '55455545 55455545 55455545', // 2079
    '55455545 5545554555 55455545', // 2080, extra month
    '55455545 55455545 55455545', // 2081
    '55455545 55455555 55455545', // 2082, extra day
    '55455545 5545554555 55455545', // 2083, extra month
    '55455545 55455545 55455545', // 2084
    '55455545 55455545 55455545', // 2085
    '55455545 5545554555 55455545', // 2086, extra month
    '55455545 55455555 55455545', // 2087, extra day
    '55455545 5545554555 55455545', // 2088, extra month
    '55455545 55455545 55455545', // 2089
    '55455545 55455545 55455545', // 2090
    '55455545 5545554555 55455545', // 2091, extra month
    '55455545 55455555 55455545', // 2092, extra day
    '55455545 55455545 55455545', // 2093
    '55455545 5545554555 55455545', // 2094, extra month
    '55455545 55455545 55455545', // 2095
    '55455545 55455545 55455545', // 2096
    '55455545 5545554555 55455545', // 2097, extra month
    '55455545 55455555 55455545', // 2098, extra day
    '55455545 5545554555 55455545', // 2099, extra month
  ];

  test('every uposatha to 2099 follows from the fortnights above', () {
    // Counted on from the seed, the Kattika full moon of 5 Nov 2025.
    var date = DateTime.utc(2025, 11, 5);
    final expected = <(DateTime, MoonPhase, int)>[];
    for (final digit in fortnights.join().replaceAll(' ', '').split('')) {
      final length = digit == '4' ? 14 : 15;
      date = date.add(Duration(days: length));
      expected.add((date, expected.length.isEven ? newMoon : full, length));
    }

    final actual = UposathaCalendar().days
        .take(expected.length)
        .map((day) => (day.date, day.phase, day.fortnightDays))
        .toList();

    expect(actual, expected);
  });

  // The plan's control dates, by fortnight number. The daily planner must give
  // the uncorrected ones too.
  group('control dates', () {
    void expectDates(Map<int, int> corrections, Map<int, DateTime> expected) {
      final days = UposathaCalendar(corrections).days;
      expect({
        for (final number in expected.keys) number: days[number - 1].date,
      }, expected);
    }

    test('with no correction, to the end of 2099', () {
      expectDates(const {}, {
        1: DateTime.utc(2025, 11, 20),
        27: DateTime.utc(2026, 12, 9),
        28: DateTime.utc(2026, 12, 24),
        33: DateTime.utc(2027, 3, 7),
        164: DateTime.utc(2032, 6, 22),
        165: DateTime.utc(2032, 7, 7),
        1834: DateTime.utc(2099, 12, 27),
      });
      expect(UposathaCalendar().days, hasLength(1834));
    });

    test('the full moons the rains follow', () {
      final dates = {
        for (final day in UposathaCalendar().days)
          if (day.phase == full) day.date,
      };
      expect(
        dates,
        containsAll([
          DateTime.utc(2026, 7, 29),
          DateTime.utc(2027, 7, 18),
          DateTime.utc(2028, 7, 6),
          DateTime.utc(2029, 7, 25),
          DateTime.utc(2030, 7, 14),
          DateTime.utc(2031, 8, 2),
          DateTime.utc(2032, 7, 22),
          DateTime.utc(2035, 7, 20),
          DateTime.utc(2040, 7, 23),
          DateTime.utc(2050, 8, 2),
          DateTime.utc(2060, 7, 12),
          DateTime.utc(2070, 7, 22),
          DateTime.utc(2080, 7, 31),
          DateTime.utc(2090, 7, 11),
          DateTime.utc(2099, 8, 1),
        ]),
      );
    });

    test('a day earlier: the later dates move with it, to the end', () {
      expectDates(
        const {27: -1},
        {
          26: DateTime.utc(2026, 11, 24),
          27: DateTime.utc(2026, 12, 8),
          28: DateTime.utc(2026, 12, 23),
          165: DateTime.utc(2032, 7, 6),
          1834: DateTime.utc(2099, 12, 26),
        },
      );
    });

    test('a day later stands in for the next built-in extra day', () {
      // 27 already has 15 days, so the day goes into 25, the nearest of 14.
      expectDates(
        const {27: 1},
        {
          25: DateTime.utc(2026, 11, 10),
          27: DateTime.utc(2026, 12, 10),
          28: DateTime.utc(2026, 12, 25),
          164: DateTime.utc(2032, 6, 23),
          165: DateTime.utc(2032, 7, 7),
          1834: DateTime.utc(2099, 12, 27),
        },
      );
    });

    test('a later correction the other way gives the built-in dates back', () {
      expectDates(
        const {27: -1, 33: 1},
        {
          32: DateTime.utc(2027, 2, 20),
          33: DateTime.utc(2027, 3, 7),
          1834: DateTime.utc(2099, 12, 27),
        },
      );
    });

    test('corrections on two neighbouring uposathas add up', () {
      // A day later on 28 moves 27 too, which Settings can then offer next.
      expectDates(
        const {28: 1},
        {
          26: DateTime.utc(2026, 11, 25),
          27: DateTime.utc(2026, 12, 10),
          28: DateTime.utc(2026, 12, 25),
        },
      );
      // A day earlier on 27 takes that day out again: the built-in dates.
      expectDates(
        const {27: -1, 28: 1},
        {
          26: DateTime.utc(2026, 11, 24),
          27: DateTime.utc(2026, 12, 9),
          28: DateTime.utc(2026, 12, 24),
        },
      );
      // A day later on 27 as well: all three are two days late.
      expectDates(
        const {27: 1, 28: 1},
        {
          26: DateTime.utc(2026, 11, 26),
          27: DateTime.utc(2026, 12, 11),
          28: DateTime.utc(2026, 12, 26),
        },
      );
    });
  });

  test('any correction moves its own uposatha by a day, and every fortnight '
      'stays 14 or 15 days with the full moons on a 15th', () {
    final builtIn = UposathaCalendar().days;
    // Past the first 14-day fortnight, so there is always one to lengthen.
    for (var number = 3; number <= 240; number++) {
      for (final move in const [1, -1]) {
        final days = UposathaCalendar({number: move}).days;
        expect(
          days[number - 1].date.difference(builtIn[number - 1].date).inDays,
          move,
          reason: '{$number: $move}',
        );
        for (final day in days) {
          expect(
            day.fortnightDays,
            day.phase == full ? 15 : anyOf(14, 15),
            reason: '{$number: $move}, ${day.date}',
          );
        }
      }
    }
  });

  test('a correction with no fortnight to take it is ignored', () {
    // Fortnight 1 has 15 days already and none comes before it.
    expect(UposathaCalendar(const {1: 1}).days, UposathaCalendar().days);
  });
}
