# Vinaya times: the Today card on Home — plan

Started 2026-11-14 as a footer under the Tipiṭaka tree. On 2026-11-15 the user
dropped the footer, which made the reader busy, and moved straight to the
Today card on a Home section, hidden behind a toggle.
Merged to main 2026-11-22.
Design: [Vinaya times canvas](https://claude.ai/artifact/LrBxRfjRcrCqE5nPcVJKfn),
the row titled *Phase 2 · Today card on Home*. The card's layout is *A · One
sky* on the [Today card surface canvas](https://claude.ai/artifact/SeTDHs2h6igsuBsJ32Mzj2),
chosen 2026-11-17. Its moon treatments and its 88 px moon are not taken yet.

**Goal:** a Home section with one card for today: the sun's day with midday
and vikāla, the moon's fortnight, and the next uposathas. A Settings tab picks
the city and the dawn method.

**Not in this plan:** the BE year, month names, special days (vassa entry,
Pavāraṇā), the Continue reading card, other Home elements, cities outside Sri
Lanka, GPS, a custom dawn angle, Nautical twilight, safety margins,
notifications, merging the daily planner into this app.

## Handover

**2026-11-15 — the card is built, with the moon as a NASA photo.**

- **`kEnableHome` is on in the macOS app and the web dev deploy**, off on
  prod web and mobile. Dev added 2026-11-22 so testers can check it (user).
  Prod still has no Home.
- **Done:** sun times with sunset, the calendar, the providers, the Settings
  tab, the Today card, the Home screen, the toggle, the moon photos with
  their credit, web preload and script. The analyzer is clean.
- **Removed:** the tree footer and its ochre theme extension. The tree is as it
  was before this branch.
- **The `CHANGELOG.md` note is out.** A new one is owed when the toggle goes on.
- **Tests:** written and run, 2026-11-19. See *Tests*.
- **Still owed:** one offline check of the photos on dev.
- **The calendar runs to 2099 and can be corrected in Settings**
  (2026-12-08). See *Built 2026-12-08*.
- **2026's extra month needed no change** (checked 2026-12-12). Its three
  follow-ups were settled on 2026-12-13: see *Extra (Adhi) months*.
- **Next to build:** decisions 24, 26 and 27; 28 once its colour is chosen.
- **Do not** copy code or calendar files from Buddhist Sun (GPL-3.0), and do
  not take dawn logic from the canvas.

### Moon photos

The moon panel shows a NASA image at 72 (56 on a narrow card), not the 44
drawing.

- **Files:** `assets/moon/00.webp` to `29.webp`, 00 the new moon and 15 the
  full moon, 256 px: sharp at 72 on screens up to 3.5×. Re-cut from 384 px on
  2026-11-17, which took all thirty from 473 KiB to 263 KiB.
- **Script:** `assets/make_moon.sh` fetches NASA's frames and cuts the
  photos. A run on 2026-11-17 matches all thirty byte for byte. It sits
  outside `assets/moon/` because `pubspec.yaml` ships that whole folder.
- **Credit:** an Images section on Anumodanā, shown only with the toggle.
  See *Licences*.
- **Web, offline:** the offline worker stores a file only once it has
  loaded, so on an install (a first visit or a database update) the
  installer loads all thirty, once the app shows, with the toggle on or
  off. Other starts load none. Decided 2026-11-17: no requests for the
  photos on every start, and the user times the toggle against database
  updates.
  - A browser that installed before Home stores each photo the first time
    its day is opened online, and shows the drawn moon offline until then.
    The next database update loads all thirty.
  - A re-cut photo: the old copy offline until that day is opened online.
  - **Not checked on dev.**
- **If the photos go:** delete `assets/moon/`, `assets/make_moon.sh` and
  `moon_photos.dart`; take out the folder in `pubspec.yaml`, the photo
  loading in the installer, the Images section and its two strings;
  `_MoonSky` goes back to `_MoonPainter` alone.

### Checked

- Sun times and calendar on 14 Nov 2026: a throwaway script against the two
  tables in *Reference values*.
- The card's numbers for 14 Nov 2026 in Colombo, by script: sunset 17:49, day
  5 of 15, uposatha in 10 days, then 24 Nov, 9 Dec, 24 Dec. All as the canvas
  draws them. Day 15 of 15 on an uposatha, day 1 the day after.
- **Seen running** by the user on desktop and on a phone, with the colours
  and the Sinhala checked. *(2026-11-30)*

### Sinhala

Checked by the user, 2026-11-30. The strings are in `app_si.arb`.

**Not checked:** the four of the correction (2026-12-08):
`vinayaTimesNextUposatha`, `vinayaTimesCorrectionHint`,
`vinayaTimesDayEarlier` and `vinayaTimesDayLater`.

## The toggle

`kEnableHome` in `lib/core/constants/feature_flags.dart`, a getter that is on
in the macOS app and in any build made with `--dart-define=ENABLE_HOME=true`.
`scripts/app/web/deploy.sh` passes `true` for dev and `false` for prod. Off:

- Home is not in the rail or the bottom bar, and is not built at all.
- Settings has no Time tab, and Anumodanā no Images or Inspiration section.

Web still loads the moon photos on an install (see *Moon photos*), so a
database update made while the toggle is off still counts.

Turning it on everywhere is that one line, plus a `CHANGELOG.md` note under
*Unreleased*. The app still opens on the Reader either way.

## What the user sees

### Home

A heading and the Today card, in one column no wider than a reading page.
Later: a greeting at the top (from the old requirements doc).

### Today card

| Part | Shows |
|---|---|
| Header | `TODAY` on the left; on the right the date, weekday in bold, with the city under it, as one small button |
| Arc | A half circle: the sun's by day, the moon's by night |
| Headline | One of the two states below |
| Moon panel | The moon, its line, and the next uposatha |

The moon panel has no box of its own. One dashed horizon runs under the arc
and the moon. The moon's line sits under it, level with the arc's end labels,
and the next uposatha sits level with the arc's headline. On a narrow card the
moon panel drops under the arc, below a solid rule: a smaller photo with its
two lines beside it, and no horizon.

Arc:

| When | Runs | Coloured stretch | Marker |
|---|---|---|---|
| Aruṇa until sunset | Aruṇa to sunset, midday marked | Aruṇa to midday, kāla, in sky blue; the afternoon in slate grey | An orange disc, the sun; red while low |
| Sunset until aruṇa | Sunset to the next aruṇa | All of it, in midnight blue | An amber disc, the moon |

The sun is red while the real sun is low. It is red from aruṇa to sunrise,
then fades to orange by 25 min after sunrise. From 25 min before sunset it
fades back to red. The fades are timed from the city's real sunrise and
sunset, eased like the sky. Both themes.

`Now 08:30` keeps a fixed spot outside the arc, centred on the line 45 degrees
up, halfway between the arc's end and its top: on the left in the arc's first
half, on the right in its second, mirrored. It sits as near the arc as it can
while its nearest corner stays past the marker's reach, so the marker never
touches it. On a narrow card the arc stands in a little to make room. At a
system text size where it still cannot fit, or would meet the midday label,
it is left out.

Headline:

| When | Headline |
|---|---|
| Aruṇa until midday | `Midday in 3 h 24 min`, bold; orange inside the hour, red inside the half hour |
| Midday until the next aruṇa | `Vikāla until aruṇa 05:31`, small and muted, the same style as the next uposatha's date |

Moon panel:

| Line | Shows |
|---|---|
| Moon photo | The moon on this day of its cycle; a drawing if the photo cannot load |
| Moon's line | `Waxing · day 5 of 15`, or `Waning` before a new moon. From five days out the countdown instead: `Uposatha in 3 days`, `Uposatha tomorrow`, `Uposatha today`, bold from two days out |
| Next uposatha | `Tue 24 Nov · Full moon uposatha` |

The day runs aruṇa to aruṇa, so the fortnight's day and "today" and
"tomorrow" switch at aruṇa, not at midnight. In Sinhala the word is උපෝසථ.

The date-and-city button opens Settings → Time. It is the card's only way
in; the dawn method is named there and not on the card.

### Settings → Time

A tab after General.

- **Intro line:** "Dawn, midday and uposatha days." The tab name alone
  could read as a clock setting.
- **Location:** eight Sri Lankan cities, each with today's midday. Anuradhapura
  until the user picks.
- **Aruṇa (dawn):** the four methods, each with tomorrow's time for the chosen
  city.
- **Summary box:** today's midday and "vikāla until" for the chosen city.
- **Next uposatha:** its date, and buttons for when the user's monastery
  keeps another day. See *The correction*.

  ```
  Next uposatha: Wed 9 Dec
  If your monastery keeps another day, move it here. The later dates …
  [ A day earlier ]  [ A day later ]  [ Reset ]
  ```

  A button that can do nothing is greyed out: the one already pressed, and
  *Reset* with nothing to take out.

- **Footnote:** uposatha dates follow the Sangha calendar.

## Decisions

By the user on 2026-11-14 unless marked.

1. **Sangha calendar, not the government Poya day.** The two differ on 7 of
   the 13 full moons of 2026. Each time the Sangha's day is the later one.
2. **We build the calendar ourselves from the counting rule.** No file from
   another project is shipped. See *The uposatha calendar*.
3. **Sun maths comes from the `nrel_spa` package** (MIT), the one Buddhist Sun
   uses. We do not write our own.
4. **Four dawn methods**, taken from Buddhist Sun and not from the canvas:

   | Method | Rule |
   |---|---|
   | Pa-Auk | sunrise − 40 min |
   | Na-Uyana (default) | sunrise − 30 min |
   | Civil twilight | sun 6° below the horizon |
   | Sunrise | sunrise itself |

   Sunrise is the almanac one: the sun's top edge on a flat sea-level horizon,
   with standard refraction (centre 0.833° below).
5. **Eight Sri Lankan cities with fixed coordinates.** No GPS, no cities
   abroad. The list is in *Reference values*.
6. **Anuradhapura is the default city.** The card names the city on its
   button, so a user elsewhere can see the times are not theirs.
   *(user, 2026-11-18)*
7. **No safety margin.** Rounding only: midday rounds down to the minute and
   dawn rounds up, so the shown time is never on the unsafe side. The
   countdown and the state changes use the shown times. Sunset times nothing,
   so it rounds to the nearest minute. *(sunset: my call)*
8. **Times are on the device clock.** A device set to another time zone shows
   the same moments as its own clock reads them. The card's date is the
   device's too. No time-zone package. *(my call)*
9. **The day switches at aruṇa**, by the chosen dawn method, so "tomorrow"
   starts at aruṇa, not at midnight. *(my call; the user, 2026-11-30)*
10. **The Sinhala label is උපෝසථ**, never පොහොය, which reads as the public
    Poya day.
11. **No BE year, no month names, no special days.** The canvas draws all
    three; they need calendar rules this plan does not have. *(user,
    2026-11-15)*
12. **The dates run to the end of 2099.** The far ones are a best guess, and
    the user can correct them (decision 30). After 2099 the moon panel is
    hidden. *(user, 2026-12-08)*
13. **No tree footer.** It made the reader busy. *(user, 2026-11-15)*
14. **Home sits behind a toggle in code, on in the macOS app and the web dev
    deploy.** *(user, 2026-11-15; macOS: user, 2026-11-18; web dev: user,
    2026-11-22; in code and not a Settings switch: my call)*
15. **No Continue reading card for now.** *(user, 2026-11-15)*
16. **Colour-scheme roles only.** No theme extension. The card's accents
    are the scheme's "fixed" roles, the same in every theme. The arc is the
    sky and darkens through the day: sky blue for kāla, slate grey for the
    afternoon, midnight blue for the night, so light means kāla and dark
    vikāla. Sun and moon are both filled discs, the sun bright orange and the
    moon light amber. The drawn fallback moon keeps its own pale blue: the
    sky blue would make its lit side darker than its shadow. *(user,
    2026-11-15; the midnight-blue night and the amber moon: user,
    2026-11-17; the day's sky blue, slate afternoon and orange sun: user,
    2026-11-18; the fixed roles: my call)*
17. **One arc, swapped at sunset and at aruṇa**, and not two arcs side by
    side. *(user, 2026-11-15)*
18. **No small print and no Settings link on the card.** The date-and-city
    button is enough. *(user, 2026-11-15; which of the two buttons stays: my call)*
19. **The moon is a NASA image, thirty to a cycle.** The drawing stays only
    as the fallback. *(user, 2026-11-15, by committing it; the credit's
    section and wording: my call)*
20. **The tab is "Time" / කාලය**, the Pali *kāla*, with one intro line under
    it. Code and files say `VinayaTimes`. "Buddhist times" is dropped; the
    branch keeps its name. *(user, 2026-11-17)*
21. **A low sun is red.** The arc is a clock, so its horizon is aruṇa and
    sunset, not the real one. The colour follows the real sun: red from
    aruṇa to sunrise, not a dim "not yet risen" disc, which would argue with
    where the disc is drawn. Every city is in Sri Lanka, where the sun climbs
    fast, so fixed minutes match the sun's angle. A custom location would
    move both the sky and the sun onto the sun's angle. *(user, 2026-11-22;
    25 min and the roles: my call)*
22. **The sun's colours are the real sun's.** Red `#FF4D00` is the sun 1° up,
    orange `#FFA700` 5° up, through haze. A sunlight-through-air model and
    the user's color-hex palette agree on both. The red stays well clear of
    the error reds. *(user, 2026-11-22)*
23. **The midday countdown has its own orange.** It no longer borrows the
    sun's, so the sun can change without moving it. On a dark card it is a
    deep orange, `#FF6D00`, redder than the sun so the two never look alike.
    Its last half hour keeps the error red: it is a warning. *(detaching and
    the deep orange: user, 2026-11-22; the error red: my call)*
24. **On the uposatha day, the next-uposatha line names the day.** Its date
    would repeat the header's, so it gives way to cātuddasī or paṇṇarasī:
    `Paṇṇarasī · Full moon uposatha`, `Paṇṇarasī · New moon uposatha`,
    `Cātuddasī · New moon uposatha`. Other days keep the date. The name comes
    from `fortnightDays` (15 or 14), not from the moon: a new moon can fall
    on either day, a full moon only on a 15th. The Sinhala full-moon label,
    පුර පසළොස්වක, already says "fifteenth": settle the Sinhala when it is
    built. *Not built.* *(user, 2026-11-30, from the design board)*
25. **The vikāla line never says "tomorrow".** In the afternoon it shows the
    same aruṇa time as the arc's left label, and stays that way. "Tomorrow"
    on the card is for the aruṇa rule (decision 9) to define first. *(user,
    2026-11-30)*
26. **Screen readers hear the Now time.** The arc's label ends with it:
    `Sun path today: aruṇa 05:32, midday 11:53, sunset 17:45, now 16:18`,
    and the night's label too. *Not built.* *(user, 2026-11-30)*
27. **Before aruṇa on the uposatha's date, the moon's line says when it
    starts.** From midnight to aruṇa the header already shows the
    uposatha's date (decision 8) while the Buddhist day has not turned, so
    "Uposatha tomorrow" would contradict it. The line reads
    `Uposatha from aruṇa 05:34` instead, bold as it is near. Part of the
    aruṇa rule (decision 9). *Not built.* *(user, 2026-11-30)*
28. **On the uposatha day the card itself looks a little different**, aruṇa
    to aruṇa: a slight change in its colour, purely cosmetic, since the
    words already say it. The colour is not chosen. The muted text must
    keep 4.5:1, and on the light sky it is already at 4.58:1. *Not built.*
    *(user, 2026-11-30)*
29. **One calendar in this app and the daily planner: this count.** The
    planner will be merged into this app, so the two have the same built-in
    dates. The count is the Vinaya commentary's rule, it fits real
    monastery lists better than the real moon does, and it needs no moon
    formula. Right about 95 % of the time is enough. *(user, 2026-12-08)*
30. **The user corrects a wrong date in Settings.** It needs no new version
    of the app, and nobody has to check a monastery's list every year. In
    this app only: the planner will be merged into it in the coming months.
    *(user, 2026-12-08; the buttons and how they work: my call)*

## The uposatha calendar

### Shared with the daily planner

The daily planner (`~/Desktop/Dev/daily-planner`) has the same built-in dates
(decision 29). Three parts are shared, and each app's doc has them in full:
*The rule*, *The inputs* and the uncorrected *Control dates*. A change to one
of them goes into both apps and both docs.

The rest of this doc, *The correction* too, is this app's alone. The planner's
side is in its own docs: the
[design, §1](../../../../daily-planner/docs/done/goals-week-someday-design.md#1-the-calendar-appmoonjs),
and the [build plan, Task 15](../../../../daily-planner/docs/done/goals-week-someday-plan.md#task-15-the-count).

### The rule

- A year is three seasons: Hemanta, Gimhāna, Vassāna. Each has eight
  fortnights, ending new moon, full moon, new moon, and so on.
- Every fortnight is 15 days, except the 3rd and 7th of a season: 14 days. So
  a full moon is always on a 15th. The Vinaya commentary calls this the
  normal custom (`atta-vp-mv`, page 129).
- **Extra-month year:** Gimhāna gets two more 15-day fortnights. Seven years
  in every 19.
- **Extra-day year:** Gimhāna's 7th fortnight has 15 days, not 14.
- A year is named after the calendar year its Gimhāna falls in.
- The city plays no part. It moves aruṇa and midday, never the date.

### The inputs

| Input | Value | Standing |
|---|---|---|
| Start date | 2025-11-05, the Kattika full moon | from the Buddhist Sun table; see *The start date* |
| Extra-month years | 2026, 2029, 2031, 2034, 2037, 2040 …: `year % 19` is 1, 4, 7, 9, 12, 15 or 17 | the 19-year cycle |
| Extra-day years | 2032, 2035 | from the Buddhist Sun table |
| Extra-day years, later | 2041, 2046, 2051, 2057, 2062, 2066, 2071, 2076, 2082, 2087, 2092, 2098 | a best guess, from Splendid Moons |
| Last date | 31 Dec 2099 | |

**2030 or 2032?** Splendid Moons has the extra day in 2030, and so does the
100-year Thai calendar in Buddhist Sun's repo. Buddhist Sun's date table has
2032. The sky does not settle it: 2030 leaves fewer dates far from the moon
(15, not 22), but puts five full-moon uposathas a day after the full moon.
We keep 2032, to match the table. If a monastery adds its day in 2030, one
press moves the dates, and 2032's day is then left out.

### The correction

In this app only (decision 30).

- The row shows the next uposatha, and stays on it until Settings closes. One
  press moves it by a day, and the later dates with it. The opposite press
  undoes it. One uposatha moves by one day at most.
- *Reset* takes out every correction. With nothing left to undo, the row
  moves on to the next uposatha.
- It is saved on the device as a small map, such as `{27: -1}`: the
  fortnight's number, then `1` for a day later or `-1` for a day earlier.
  Fortnight 1 ends on 2025-11-20, fortnight 27 on 2026-12-09.
- Every fortnight stays 14 or 15 days, and a full moon stays on a 15th. So
  the day goes into, or comes out of, the nearest new-moon fortnight that
  allows it: this one, or one before it. Past dates in between move too.
- A day added by hand stands in for the next built-in extra day, so it is
  never added twice.
- The buttons cannot move an extra month.

```
ahead = 0    // days added by hand, less those taken out
for each fortnight i, in order:
  length[i] = 14 for the 3rd and 7th of a season, else 15
  if i is Gimhāna's 7th in an extra-day year:
    if ahead > 0: ahead -= 1       // already added by hand: stays 14
    else: length[i] = 15
  if i has a correction c:
    j = the nearest new-moon fortnight, i or before it,
        with 14 days (c = 1) or 15 days (c = -1); none: ignore c
    length[j] += c
    ahead += c
date of i = the start date + length[1] + … + length[i]
```

### Control dates

By fortnight number.

| Corrections | Dates |
|---|---|
| none | 1: 2025-11-20 · 27: 2026-12-09 · 28: 2026-12-24 · 33: 2027-03-07 · 164: 2032-06-22 · 165: 2032-07-07 · 1834, the last: 2099-12-27 |
| `{27: -1}` | 26: 2026-11-24 · 27: 2026-12-08 · 28: 2026-12-23 · 165: 2032-07-06 · 1834: 2099-12-26 |
| `{27: 1}` | 25: 2026-11-10 · 27: 2026-12-10 · 28: 2026-12-25 · 164: 2032-06-23 · 165: 2032-07-07, and the built-in dates from there |
| `{27: -1, 33: 1}` | 32: 2027-02-20 · 33: 2027-03-07, and the built-in dates from there |

With no correction, Gimhāna ends on these full moons, and Vassāna starts the
day after: 2026-07-29, 2027-07-18, 2028-07-06, 2029-07-25, 2030-07-14,
2031-08-02, 2032-07-22, 2035-07-20, 2040-07-23, 2050-08-02, 2060-07-12,
2070-07-22, 2080-07-31, 2090-07-11, 2099-08-01.

### What was checked

**Real monastery lists** (2026-12-08): the 155 uposathas on the Galduwa and
Na-Uyana lists for
[2011](https://dharma-records.buddhasasana.net/notices/uposatha-calendar-2011),
[2013](https://dharma-records.buddhasasana.net/texts/uposatha-calendar-2013-2557),
[2014](https://dharma-records.buddhasasana.net/notices/uposatha-calendar-2014),
[2015](https://dharma-records.buddhasasana.net/texts/uposatha-calendar-2015),
[2017](https://dharma-records.buddhasasana.net/texts/uposatha-calendars-2017) and
[2018](https://dharma-records.buddhasasana.net/notices/uposatha-calendars-2018).

- One unbroken count by this rule gives all 155. It needs the extra months of
  2012, 2015 and 2018, as in our cycle, and two extra days, in May 2013 and
  February 2017.
- Our dates are the Thai calendar's until June 2030, and it adds its extra
  days at other times. Its dates match 112 of the 155 and are a day late on
  the other 43. So ours can be a day off for months or years: that is what
  the correction is for. Four presses in those eight years would have given
  every date.
- Following the real moon instead, with every fortnight kept at 14 or 15 days,
  gives 51 of the 155.
- The [2012 sheet](https://dharma-records.buddhasasana.net/notices/uposatha-calendar-2012)
  says Sri Lanka entered the rains on 2 Aug, so the extra month came before
  the rains, as in the count. 2031 is at the same place in the 19-year cycle.

**Buddhist Sun's Sri Lanka table:**

- The rule gives all 248 of its dates (2026–2035) and 39 of its 40 special
  days. The 40th is a typo in the table: a 2032 row dated 2030.
- The extra day of 2035 is in its dates. Only a label is wrong: 2035-07-05
  says 14 days, and the gap is 15.
- It is date-for-date the same as its Thai table. So it is not independent
  evidence for Sri Lanka.

**[Splendid Moons](https://splendidmoons.github.io/)**, a computed Thai
calendar: the same as ours on every date to 2099, except the 50 from
2030-06-29 to 2032-06-22, where ours is a day earlier.

**The sky**, as Sri Lanka dates:

- To June 2035, against the US Naval Observatory: 216 of our 238 uposathas
  are on the moon's date or the day before, two are the day after, and 20 are
  two days before.
- To 2099, by Meeus's moon formulas: within a day on 95 % of the dates, and
  never more than two days off.
- "Uposatha is the day, aruṇa to aruṇa, that holds the real moon" matches 120
  of the 248 table dates. The best of the six day-starts tried, 18:00,
  matches 148.
- The government Poya is on the full moon's date (49) or the day before (112)
  for all 161 official full moons of 2015–2027.

**[Ancient Buddhist Texts](https://ancient-buddhist-texts.net/Reference/Days-Months-Seasons.htm)**
agrees with the rule: 15-day fortnights with six of 14, seven extra months in
19 years, an extra day in Jeṭṭha, and the day beginning at dawn.

**The correction** (2026-12-08), in a throwaway script: 7,926 random presses.
Each moved its uposatha by one day, the opposite press always undid it, and
every fortnight stayed 14 or 15 days.

### Built 2026-12-08

On the branch `feat/uposatha-calendar-2099`.

**The dates run to 2099.**

- `uposatha_calendar.dart` takes *The inputs*: the extra months by the
  19-year cycle, the whole list of extra days, and the last date.
- The yearly reminder in `scripts/deploy.sh` is gone: the correction replaces
  the check it asked for. *(my call)*

**The correction.**

- `uposatha_calendar.dart`: `UposathaCalendar(corrections)` replaces the
  static calendar. An empty map gives the built-in dates. A fortnight's number
  is its place in `days`, from 1.
- `vinaya_times_provider.dart`: `uposathaCorrectionsProvider` keeps the map
  under `StorageKeys.vinayaTimesUposathaCorrections`, and drops a saved entry
  that is not a number with 1 or -1. `uposathaCalendarProvider` builds the
  calendar from it. `vinayaTimesProvider` watches that, so the card changes at
  once.
- `vinaya_times_settings_page.dart`: the row, between the summary box and the
  footnote. Its buttons sit under the label, not at the row's end, because
  three do not fit beside it on a phone. The uposatha it shows is kept in the
  dialog's `PageStorage`, so a scroll or another tab does not move it on.
- Four new strings in both ARB files. No `CHANGELOG.md` note: Home is still
  behind the toggle.

**Checked:**

- The analyzer is clean, and the tests pass (see *Tests*). Each of 14 mistakes
  put into a scratch copy of the code made a test fail.
- The built-in dates are the planner's on every date to 2099, by a throwaway
  script.
- The row was looked at in pictures drawn by the test renderer: English and
  Sinhala, light and dark, desktop and phone. Not in the running app yet.

### Known limits

- **The card's moon follows the count, not the sky.** `_moonAge` in
  `today_card.dart` works from the fortnight's day, so in 2031–32 the card
  can show a full moon two days early.
- **A correction does not reach the planner.** Until the planner is merged, it
  keeps showing the built-in dates.
- **A saved correction counts from the built-in dates.** If a new version
  changes the start date or an extra day, a user who had already corrected for
  it can be a day off the other way, until they press *Reset*.
- **Two words differ between the apps.** This app says Gimhāna and uposatha
  (decision 10), the planner Gimha and Poya. One wording for both, if the user
  wants.

### The start date

**2025-11-05 stays, in both apps.** *(user, 2026-12-09)* The newest monastery
list found online is from 2018, so this rests on a later one:

- Buddhist Sun's git history has an older "Sinhala" list, for August 2024 to
  December 2025 (`assets/uposatha.json`, August 2024). It adds a day in
  February 2025. The Thai list there adds one in June 2025 and the Myanmar
  list none, so it is not a copy of either.
- The count that gives the real lists of 2011–2017, carried on with that day
  and one more between 2018 and 2024, gives all 35 of its dates and reaches
  2025-11-05. One stray entry, 2024-03-15, is left out.
- The list does not name its source, so this is strong evidence, not proof. If
  it is wrong, one press of *A day earlier* puts this app right. The planner
  needs its start date changed.

**8 and 23 December 2026 are no reason to move it.** Mahamevnawa's calendar has
them where we have the 9th and the 24th. They are almanac (litha) days, set by
when the moon's phase begins and ends: it ends the phase at 06:21 on
9 December, the minute of the real new moon. Ours are counted.

### Extra (Adhi) months

Checked 2026-12-12. The 2026 gazette had Vesak on 1 May and Adhi Poson on
30 May. At the Mahanayakes' request, by the visā nakata, Vesak moved to
30 May ([decided 24 Jan 2026](https://www.adaderana.lk/news/117551/state-vesak-festival-to-be-held-on-may-30-minister)),
which leaves 1 May as the extra month. No official notice found names it
Adhi Vesak. Nothing in the app needed changing.

- **The extra month's name moves no uposatha.** The rule sets the 14-day
  fortnights by their place in the season, never by month names, and the card
  shows no month names (decision 11).
- **[2018](https://dharma-records.buddhasasana.net/notices/uposatha-calendars-2018)
  shows it.** Na-Uyana / Galduwa put the extra month between Vesak (29 Apr)
  and Poson (27 Jun), Thailand's Mahā Nikāya before Vesak (29 May), and both
  kept the same uposathas. The 14-day ones were 14 Feb, 14 Apr, 12 Jun, 9 Sep
  and 7 Nov, with the rains from 28 Jul: the rule gives all 25 dates. Had the
  14-day fortnights followed the month names, 12 and 27 Jun would be a day
  later.
- **The year is what counts.** An extra month at Gimhāna's end changes no
  date until the next season (from 13 Aug in 2026). 2026 has one in our cycle
  and in the gazette.
- **Another year or season can still be followed**, as when the gazette had
  Adhi Vap in 2020 and our cycle 2021: about one press a month (12 for a year
  early), each on the next uposatha only.
- The card's Vesak uposatha is 31 May, a day after State Vesak: decision 1.
- Checked by a throwaway run of the real code: the card on every day of 2026
  from a fresh install, the Settings buttons, and every extra-month year to
  2099. The check fails with 2026's extra month taken out.
- Without 2026's extra month, our dates would match the gazette's Poya days
  for Aug–Dec 2026 and Mahamevnawa's 8 and 23 Dec. Those are almanac days,
  mostly a day before the full moon (see *What was checked*), so this is no
  evidence against it: the gazette and the Thai table both have a 2026
  extra month.

**Followed up 2026-12-13.**

1. **The extra-month years are tested to 2099.** The tests had checked
   every fortnight only to 2035. In a scratch run of 162 slips in the inputs
   after 2035 they missed most, such as 47 of 48 extra months moved a year:
   that shifts the dates by a whole moon, so most land on another uposatha's
   date and a few sample dates cannot tell. The per-year lines now run to
   2099 and catch all 162. *(user)*
2. **Correcting ahead stays as it is.** The row reaches only the next
   uposatha. Stepping ahead costs buttons, strings and tests, and a press
   also moves up to seven uposathas just before it, back to the last 14-day
   new moon, which ahead of time would still be to come. A list of
   uposathas, if one comes, can give each row its own buttons. *(user)*
3. **Naming the extra month waits for month names** (decision 11). *(user;
   the proposal: my call)*
   - **Who decides:** the government's
     [Poya Committee](https://archives.sundayobserver.lk/2007/06/03/spe01.asp),
     astrologers and monks, sets each year's Poya days and names a year
     ahead, and they are gazetted. The Mahanayakes can have them changed,
     as in 2026.
   - **Its usual rule** is the almanac's: the lunar month in which the sun
     enters no new sign is the extra one, named after the next month. It
     gives the gazette's name for 7 of the 8 extra months since 2007. In
     2023 the gazette had Adhi Esala (3 Jul) where the rule gives Adhi
     Nikini (1 Aug).
   - **The Sangha keeps Āsāḷha before the rains.** In 2012 the gazette had
     Esala on 3 Jul and Adhi Binara inside the rains; the
     [Sri Lankan list](https://dharma-records.buddhasasana.net/notices/uposatha-calendar-2012)
     kept Āsāḷha on 1 Aug. Galduwa's
     [2015 list](https://dharma-records.buddhasasana.net/texts/uposatha-calendar-2015)
     has two Āsāḷhas at Gimhāna's end, where the count puts the extra month.
   - **2029**, the count's next extra month, is a knife-edge for the rule:
     the sun changes sign about 30 minutes from the new moon of 14 Apr, so
     it can give Adhi Bak or Adhi Vesak.
   - **Proposal**, since no rule fits every year: the full moon before the
     rains is always Esala; one entry per extra-month year names its Adhi
     month, from the gazette or the Mahanayakes (2026: Vesak); a year with
     no entry shows no month names before Esala, rather than a guess that
     could put Vesak a month early. Dates never change. Where the gazette
     puts its extra month outside Gimhāna (2012, 2020), our names differ
     from it for some months. The planner's side goes in its own docs.

## Licences

- **Buddhist Sun** is GPL-3.0. We take ideas only: which settings exist, the
  dawn methods, a rule-built calendar. No code and no data file is copied.
  Permission was not asked (user not in a position to, 2026-11-14).
  Checked against its repo on 2026-11-19: nothing of ours matches its code.
  Anumodanā credits it under *Inspiration*, with a link, as a courtesy
  (user, 2026-11-19).
- **SunCalc** (BSD-2-Clause): `moon_position.dart` follows its moon
  formulas, so `main.dart` registers its notice under Open-source licences.
- **`nrel_spa`** is MIT. Flutter lists it under Open-source licences without
  any work from us.
- **Splendid Moons** is MIT. We take only the years it adds a day, no code and
  no file.
- **The moon images** are from NASA's Scientific Visualization Studio, "Moon
  Phase and Libration, 2026" (svs.gsfc.nasa.gov/5587). NASA asks for that
  credit line. Anumodanā carries it as text with a link. No NASA logo, which
  is protected, and no wording that reads as NASA endorsing the app. They
  are rendered from spacecraft data, so the English says "images", not
  "photographs". The Sinhala says ඡායාරූප: රූප alone reads as the Dhamma
  term (user, 2026-11-19).

## How it is built

Pure Dart for the maths, so it works on every platform. Nothing in
`static_site_generator/` changes.

### Core — `lib/core/`

- `constants/feature_flags.dart`: `kEnableHome`.
- `constants/moon_photos.dart`: how many moon photos there are and the path
  of each, for the card and the web installer.

### Domain — `lib/domain/`

- `entities/vinaya_times/city.dart`: an enum of the eight cities with their
  coordinates. The enum name is the saved key.
- `entities/vinaya_times/dawn_method.dart`: the four-value enum.
- `entities/vinaya_times/uposatha_day.dart`: date, full or new moon, and the
  fortnight's length (14 or 15).
- `entities/vinaya_times/uposatha_calendar.dart`: the rule, its inputs and
  the user's corrections; `upcoming` returns the next few days.
- `repositories/sun_times_repository.dart`: midday, dawn and sunset for a
  date and city. Plain return values, no `Either`: it is maths on a fixed city
  list and cannot fail. *(my call)*

### Data — `lib/data/`

- `repositories/sun_times_repository_impl.dart`: the only file that imports
  `nrel_spa`. Applies the rounding in Decision 7.
- `database/web_database_installer.dart`: on an install, web loads the thirty
  moon photos so the offline worker stores them. It cannot fail the install.

### Presentation — `lib/presentation/`

- `providers/vinaya_times_provider.dart`:
  - a clock that ticks on the minute;
  - the saved city and dawn method, through `KeyValueStore` and two
    `StorageKeys`, sharing one `SavedChoiceNotifier`;
  - the saved corrections, and the uposatha calendar built from them;
  - the card's state, derived from all of those.
- `providers/vinaya_times_state.dart`: the card's state, in its own file
  like `search_state.dart`.
- `widgets/home/today_card.dart`: the card. The arc is a `CustomPainter`;
  its labels are ordinary text placed over it. The moon is an `Image.asset`,
  with a `CustomPainter` as its fallback.
- `widgets/settings/anumodana_page.dart`: the Images section, only with the
  toggle.
- `screens/home_screen.dart`: the heading and the card.
- `screens/app_shell.dart`: Home joins the navigation, and is built, only
  when the toggle is on.
- `widgets/common/vinaya_times_labels.dart`: the ARB string of each city,
  dawn method and moon phase, and `clockTime`, for the card and the Settings
  tab.
- `widgets/settings/vinaya_times_settings_page.dart`: the tab, rows with a
  tick and not the canvas's dropdowns, so every time stays in view.
- `widgets/settings/settings_tab.dart`: the tab shows only with the toggle.

### Colours and text

Colour-scheme roles and `AppTypography` only. The fixed roles pair up:
primary for the bodies (`primaryFixed` the moon marker, `primaryFixedDim` the
sun, `onPrimaryFixed` the low sun's red), secondary for the day's sky
(`secondaryFixed` kāla, `secondaryFixedDim` the afternoon), tertiary for the
night's (`tertiaryFixedDim` the night arc, `tertiaryFixed` the drawn fallback
moon). The countdown's last hour is `onPrimaryFixedVariant` on a light card
and `onSecondaryFixed` on a dark one; its last half hour is `error`.
`surface` for the card,
`outlineVariant` for the borders and the horizon. The fixed colours are
`FixedAccentColors` in `app_colors.dart`.

**Open:** the midnight blue almost vanishes on the dark and warm themes'
cards. Both are off today. When one comes back, its night arc needs a
lighter blue of its own.

### Strings

In `app_en.arb` and `app_si.arb`. The two date orders are ARB strings, so
Sinhala can order a date its own way.

### Dependency

`nrel_spa: ^1.2.0` in the root `pubspec.yaml`. It needs Dart 3.7; the lock is
already at 3.12. The SDK floor in `pubspec.yaml` is **not** raised.

## Reference values

Measured 2026-11-14 with an independent calculation (NOAA formulas). Colombo
also agrees with a public sunrise API to within 10 seconds. Midday is for
14 Nov 2026 and the dawn columns for 15 Nov 2026, in Sri Lanka time.
`nrel_spa` came within 3 seconds of every value here.

| City | Lat | Lng | Midday | Sunrise | Pa-Auk | Na-Uyana | Civil |
|---|---|---|---|---|---|---|---|
| Colombo | 6.9271 | 79.8612 | 11:54:54 | 06:00:46 | 05:21 | 05:31 | 05:39 |
| Kandy | 7.2906 | 80.6337 | 11:51:49 | 05:58:10 | 05:19 | 05:29 | 05:37 |
| Galle | 6.0535 | 80.2210 | 11:53:28 | 05:58:09 | 05:19 | 05:29 | 05:37 |
| Kurunegala | 7.4863 | 80.3623 | 11:52:54 | 05:59:31 | 05:20 | 05:30 | 05:38 |
| Anuradhapura | 8.3114 | 80.4037 | 11:52:44 | 06:00:28 | 05:21 | 05:31 | 05:39 |
| Jaffna | 9.6615 | 80.0255 | 11:54:15 | 06:03:49 | 05:24 | 05:34 | 05:42 |
| Trincomalee | 8.5874 | 81.2152 | 11:49:29 | 05:57:36 | 05:18 | 05:28 | 05:36 |
| Batticaloa | 7.7310 | 81.6747 | 11:47:39 | 05:54:36 | 05:15 | 05:25 | 05:33 |

Sunset is not in the table. `nrel_spa` gives Colombo 17:49 for 14 Nov 2026,
the figure the canvas draws; it has no independent check.

Uposatha dates the rule must give for 2026:

| Full moon | New moon |
|---|---|
| 3 Jan | 18 Jan |
| 2 Feb | 16 Feb |
| 3 Mar | 18 Mar |
| 2 Apr | 16 Apr |
| 1 May | 16 May |
| 31 May | 14 Jun |
| 29 Jun | 14 Jul |
| 29 Jul | 13 Aug |
| 28 Aug | 11 Sep |
| 26 Sep | 11 Oct |
| 26 Oct | 9 Nov |
| 24 Nov | 9 Dec |
| 24 Dec | |

## Tests

What can break a Vinaya rule: aruṇa, midday, kāla against vikāla, and which
day is the uposatha. Plus the card's midday countdown, the one set of words
the card works out itself. No integration test.

- `test/domain/entities/vinaya_times/uposatha_calendar_test.dart`: the 2026
  dates above; every fortnight to 2099, one line per year (a changed input
  means changing its year's line too); the *Control dates*, with and without
  corrections; corrections on two neighbouring uposathas, 27 and 28, adding
  up; and that any correction moves its uposatha by one day, with every
  fortnight still 14 or 15 days and the full moons on a 15th.
- `test/data/repositories/sun_times_repository_impl_test.dart`: every city
  against *Reference values*, aruṇa by all four methods. Every time must be a
  whole minute, and the seconds check that aruṇa rounds up and midday down.
- `test/presentation/providers/vinaya_times_provider_test.dart`: kāla from
  aruṇa to midday; the uposatha running aruṇa to aruṇa, as day 15 of 15 or 14
  of 14; Anuradhapura and Na-Uyana until chosen; each choice, and each
  correction, changing the open card at once, and kept after a restart; a
  correction undone, reset, and stopped at one day; a broken saved entry.
- `test/presentation/widgets/settings/vinaya_times_settings_page_test.dart`,
  run as macOS: the correction's buttons; a screen reader told the new date
  after a press; the row staying on its uposatha until Settings closes, and
  moving on after *Reset*; *Reset* giving back every built-in date, on the
  card too and after a restart; no row past 2099; no overflow on a phone.
- `test/presentation/widgets/home/today_card_test.dart`: the midday countdown
  rounds up (40 s reads "1 min") and says "1 h", not "1 h 0 min".
- `anumodana_page_test.dart`, run as macOS, where Home is on: eight links,
  and the Images section with its NASA link.

Left out on purpose: the sky, the moon photo, sunset, the arc, the card's
other words (they read the tested state as is), and the calendar's end on
the card.

`kEnableHome` is off under `flutter test`, where the platform is Android, so
only the Anumodanā and Settings → Time checks above, run as macOS, see Home.
When Home ships,
`app_shell_test.dart` (Home reads `keyValueStoreProvider`, the rail gains a
destination) and `settings_dialog_test.dart` ("three tabs" becomes four) need
work, and in `anumodana_page_test.dart` the NASA test and "DPD alone carries
its citation and its link" drop their macOS-only `variant:` and the "macOS
app" wording. So does `vinaya_times_settings_page_test.dart` its `variant:`.

## Done when

- [x] The card is seen running on desktop and on a phone, in kāla and in
      vikāla, in English and Sinhala.
- [ ] City and dawn method are saved and change the card at once.
- [x] The sun and calendar numbers agree with *Reference values*.
- [x] Every colour from the theme; every string in both ARB files.
- [x] The user has checked the colours and the Sinhala.
- [ ] The moon photos show with no connection, checked once on dev.
- [x] The open question is answered and moved into *Decisions*.
- [x] No yearly check against a monastery's list: the correction replaces it
      (user, 2026-12-08).
- [x] The dates run to 2099 and give the *Control dates*.
- [x] A wrong date can be corrected in Settings, with tests.
- [ ] The correction is seen in the running app, and the user has checked its
      Sinhala.
- [ ] The toggle is on, with a `CHANGELOG.md` note.
