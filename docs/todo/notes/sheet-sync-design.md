# Sheet sync — design

The generic sync between a feature's database on the device and its Google
Sheet. Split from the study space design (`study-space-design.md`) on
2026-12-14. The study space is its first user, the daily planner the next.

**Built**, in `lib/data/sync/`, with tests (`sheet-sync-tests.md`): the sync
pass, the scheduler, the device id and new ids, and the Google calls
(2026-12-17, *The Google calls*). **Not built:** sign-in, finding or making the
sheet, the Settings entry, and the providers that wire the pass, the scheduler
and the app's lifecycle together.

## Decided

By the user, 2026-11-15:

- **The Google Sheet in the person's own Drive is the database.** It is not a
  backup.
- **Each device keeps a full mirror** in its own Drift database. The app only
  ever reads and writes the mirror, so everything works offline.
- **Sync copies changes both ways the moment it can.** A delay of a minute or
  so is fine, because people rarely switch devices.
- **Use first, connect later.** Everything works before Google is connected.
  Connecting sends it up.
- **The sync stays super simple.** No conflict screen, no merging of two edits
  to one record, no special-case handling.

ADR-003 words it the other way round ("Drift is the source of truth, sync is
optional"). Its mechanics still apply. Only its wording needs updating.

By the user, 2026-12-02:

- **The sync is generic.** It knows data tabs, rows and the four columns,
  never what a record means. Each feature brings its own sheet and tabs. The
  daily planner gets its own sheet, synced by the same code.

By the user, 2026-12-13:

- **Way A, read the index**, is how a sync learns what changed
  (*Two ways to learn what changed*).
- **Deletes are never cleared.** A delete stays in the sheet as a short row
  (*Deletes stay*). Clearing them after 90 days, the answer of 2026-11-17, lost
  data in the simulation (*Ways considered*).
- **A record counts as sent once Google accepts the write.** The rare case
  where that is wrong: *The "sent" window*. Confirmed 2026-12-14, over waiting
  for a later sync to see it (*Ways considered*).
- **Packages: `google_sign_in` and plain `http`**, no `googleapis`
  (*Sign-in and privacy*).

By the user, 2026-12-14:

- **Short ids.** A new random id is 12 characters, `a`–`z` and `0`–`9`, the
  first a letter (about 62 bits), from `Random.secure()`. Used for highlights,
  notes and the device id. Ids made from a place (bookmarks, read marks) stay
  as they are. A UUID is 36 characters, and every sync reads every id
  (*Weight*). The code comes with its first user, the device id.
- **How often it syncs is a setting**, *Sync at most every …*
  (*When it runs*).
- **The device keeps no row numbers.** Each pass learns them from the index
  (*Ways considered*).
- **A failed sync retries at fixed times, then stops**, whatever the limit,
  with no randomness (*When it runs*).

## What each side keeps

**The sheet:** the feature's data tabs, and `_meta` with the layout version.
Every data tab starts with ADR-003's four columns:
`id | updatedAt | writer | deleted`. `updatedAt` is a whole number
(milliseconds), `writer` the device's id, `deleted` either `TRUE` or blank.
The feature's own columns follow.

**The device:** the same records, and per record `unsent`: this version hasn't
reached the sheet yet. Only the sync line reads it. Each pass works out what to
send from the index.

"Newer" means the higher `(updatedAt, writer)` pair, as in ADR-003.

## One sync pass

```mermaid
flowchart TD
    A([Sync starts]) --> B["Read the index: the meta tab, and the id,<br/>time and writer columns of every data tab"]
    B --> C{"Rows the device lacks,<br/>or holds older?"}
    C -- Yes --> D["Fetch just those rows<br/>and keep the newer copy"]
    C -- No --> E
    D --> E["Plan the write: what the sheet<br/>lacks or holds older"]
    E --> F{"Anything to write?"}
    F -- Yes --> G["Write it, then mark it sent"]
    F -- No --> H([Done])
    G --> H
```

1. **Read the index:** the `_meta` tab and the `id`, `updatedAt` and `writer`
   columns of every data tab, in one request. It says what the sheet holds, at
   which version, and on which row. A layout newer than this app knows stops
   the sync here (*When the sheet's layout changes*). So does a tab missing
   from the index: read as empty, the write would cover its rows.
2. **Fetch only the rows that are new here, or newer than the device's copy**,
   in one request, and keep the newer copy of each.
3. **Plan the write**, in one database transaction:
   - A record the sheet holds older goes onto that row.
   - A record the sheet lacks goes onto the first free row.
   - A record the sheet holds at this version is sent.
   - The same id on two rows: the older row is blanked (*Repair*).
4. **Write it:** one request, or several for a large one. Once Google accepts
   the write, each record in it is marked sent, unless it was edited in the
   meantime.

A first sync finds nothing on the sheet, so it sends everything. That is also
how "use first, connect later" works.

A sync that fails (offline, an error from Google, the app killed) leaves
nothing the next pass can't put right.

## Two ways to learn what changed

Way A is built (2026-12-13): it is the simpler of the two, and the simulation
proves it (*What it costs*). B stays here in case the index ever weighs too
much.

- **A: read the index**, as in *One sync pass*. Every sync reads the `id`,
  `updatedAt` and `writer` columns of every data tab, then fetches only the
  rows that changed.
- **B: a stamp per device.** `_meta` holds one stamp cell per device. A device
  writes only its own, with a new random value each time it writes. A sync
  first reads `_meta`, plus the `id` and `updatedAt` cells of the rows this
  device wrote last time (to confirm them) and of the rows it is about to
  write (to check they still hold what it expects). If another device's stamp
  moved, or a checked row holds something else, it downloads every tab and
  merges. Otherwise it goes straight to the write.

Both notice rows sorted by hand before writing to them. They differ in weight
(*Weight*): A reads more on every sync, B downloads far more whenever another
device has written.

## When it runs

- **Triggers:** app start, resume, an edit, going to the background, and
  *Sync now*. Also a retry after a failed sync.
- **One limit, a setting:** automatic syncs run at most once per *Sync at most
  every …*. The default is 1 minute, a constant; the person can pick from
  1 minute to 24 hours in Settings. A trigger inside the limit waits for its
  end. *Sync now* always runs. At 24 hours, an edit may wait up to a day before
  another device sees it.
- **After an edit:** a sync 5 seconds later, or at the limit's end if that is
  later. More edits in between go in the same sync.
- **No polling.** An open app doesn't sync on a timer. Another device's changes
  arrive on the next trigger.
- **One sync at a time per device.** A sync asked for while one runs runs once
  more after it, so an edit made during a sync isn't left waiting (built).
- **After a failure:** retry after 30 seconds, 2 minutes, 10 minutes and
  30 minutes, whatever the limit, then stop. The sync line says it couldn't
  sync. After the stop, each trigger and *Sync now* tries once, with no
  retries after it. A success starts it all over.
- **A failure only the person can fix stops at once:** access revoked, a web
  sign-in that needs a tap, Drive full. The `SheetApi` throws
  `SyncNeedsPerson`, whose `step` says what to ask: reconnect, or free Drive
  space. An old web tab stops the same way, with *reload*
  (`study-space-design.md`, *An old tab*).
- **A sheet changed by a newer app stops the automatic syncs** (*When the
  sheet's layout changes*). *Sync now* still tries. Updating the app restarts
  it, and syncing goes on.
- **Web tabs** each sync on their own, with no lock: two tabs syncing at once
  still agree (*What it costs*).
- **Built:** `SyncScheduler` (`lib/data/sync/sync_scheduler.dart`). While a
  retry waits, a trigger waits for it. *Sync now* runs at once, and its failure
  changes nothing: a waiting retry still runs. Restarting the app forgets the
  stop. *(my call)*
- **Riverpod's retry stays off** for the scheduler's provider. The scheduler
  retries a failed sync itself; Riverpod's retry only builds a provider again
  when its build throws, and building the scheduler syncs nothing. *(my call)*

## Two devices write at the same moment

```mermaid
sequenceDiagram
    participant P as Phone
    participant S as Sheet
    participant L as Laptop

    P->>S: Read the index
    L->>S: Read the index
    Note over P,L: Both see row 20 free
    P->>S: Write record X to row 20
    L->>S: Write record Y to row 20
    Note over S: Row 20 now holds Y. X is gone from the sheet.

    P->>S: Read the index, next sync
    Note over P: Row 20 holds Y, and X is missing.<br/>Fetch Y. Send X again.
    P->>S: Write X to row 21
    L->>S: Read the index, next sync
    Note over L: Row 21 holds X, new here. Fetch it.
```

No code handles this case. The next read shows X missing, and rule 2 sends it
again. An app killed in the middle of a sync heals the same way. With way B,
the phone's next sync sees the laptop's stamp moved, downloads everything, and
X heals the same way.

### The "sent" window

Between the laptop's write and the phone's next sync, the phone counts X as
sent while the sheet doesn't hold it. If the phone is lost or wiped in that
window, X is lost. In the stress runs it shows only when a device is lost: 166,
194 and 268 runs of 3,000 in the three scenarios that lose one (2026-12-14).
Real use needs two devices to sync within the same second or so, and then the
covered one to be lost before it syncs again.

Kept as it is (the user, 2026-12-14): *Ways considered*.

## Rules it can't drop

1. **A delete is a flag on the row** (`deleted`), with the content blanked. The
   row stays (*Deletes stay*).
2. **Missing from the sheet, or older there, means "not sent yet"**, never
   "deleted".
3. **Each edit is stamped later than the version it replaces**:
   `updatedAt = max(now, old + 1)`. A wrong device clock then can't make an
   edit lose to the version the person was looking at.
4. **Rows never move.** The app never sorts, inserts or removes rows. Repair
   blanks a row where it is.

Rule 1 is what makes rule 2 possible. Breaking rule 2 or 3 loses data in the
simulation (*What it costs*).

## Repair

If the index shows the same id on two rows, the app keeps the row with the
newer copy and blanks the other. Rows don't move, so no device's row numbers
go wrong.

## Deletes stay

A deleted record stays as a short row: its id, time, writer and the delete
flag. The readable tabs leave it out. A record with a random id leaves one such
row per delete. One whose id is made from what it marks (a bookmark's place)
reuses its row. Every row is read on every sync (*Weight*).

Clearing them was tried and dropped (*Ways considered*). A later clearing
would need its own design, and a layout version bump so that older apps stop
syncing instead of sending cleared rows back (*When the sheet's layout
changes*).

## Hand edits

The data tabs are hidden and warn before any edit, and the readable tabs are
where people look. Still, each of these heals on the next sync:

- **Sorting rows, inserting blank rows or deleting rows:** the next sync
  relearns where each record sits. A deleted row is written back by the next
  device that holds the record. If the row was a delete, a device that hasn't
  heard of the delete yet may write the live copy back first. It is deleted
  again when a device that knows of the delete syncs.
- **Copying a row and pasting it as a new row:** the same id on two rows,
  repaired (*Repair*).
- **Editing a cell** isn't seen, and is overwritten the next time the app
  writes that row. Except in the three columns the index reads: a changed `id`
  makes a second copy of the record under the new id, and the old id is sent
  again. A later `updatedAt` makes every device take the row as it stands.
- **Restoring an old version** (File → Version history) is no undo: the next
  sync writes the devices' newer records back over it.

## Left out on purpose

- **The same record edited on two devices before either syncs.** The later
  edit wins and the other is dropped. No merging, no prompt.
- **Realtime.** Changes arrive within the limit (*When it runs*).

## Weight

| | Whole-sheet sync (ADR-003) | Light sync, way A | Light sync, way B |
|---|---|---|---|
| App opens, nothing new | downloads the whole sheet | reads the index | reads a few cells |
| After adding a bookmark | downloads and uploads the whole sheet | reads the index, uploads one row | reads a few cells, uploads one row |
| Another device added something | downloads the whole sheet | reads the index, downloads those rows | reads a few cells, downloads the whole sheet |

Measured 2026-12-13, with 12-character ids and compressed responses:

- **The index** costs about 18 bytes a row on every sync, 30 with UUIDs.
  Deletes count, since they stay. After five years: about 93 KB a sync for 2
  highlights a day and a note every few days, 384 KB for 8 highlights and a
  note a day, 638 KB for the planner at 20 tasks a day.
- **A pass** on macOS, on a plain Drift store: 32 ms after one edit with 2,000
  records, 103 ms with 10,000, 386 ms with 30,000. A first connect: 0.5, 1.6
  and 4.2 seconds.
- **A pass makes at most three requests**, more only when a large write is
  split, plus one small read before the app's first write (*The Google
  calls*): about two on average in the simulation. Google allows 60 reads and 60
  writes a minute per user, and 300 of each a minute per Cloud project, shared
  by everyone. Free, with no daily cap (ADR-003).

## What it costs

- **More code** than the whole-sheet version.
- **The proof:** `test/data/sync/sheet_sync_simulation_test.dart`. Random runs
  of 2 to 6 devices that edit, sync, race each other, drop their connection
  (sometimes after a write landed), get killed, go offline for days, run on
  wrong clocks, join late, get restored from a backup or lost, and meet rows
  changed by hand: 17 scenarios, listed in the test. Then everything settles,
  and the sheet and every device must hold the same, newest version of every
  record, deletes included. On 2026-12-14: 3,000 runs a scenario, 51,000 in
  all, none failed, about two requests a sync. Fixed steps:
  `sheet_sync_test.dart`. How to run them, and what is left to test:
  `sheet-sync-tests.md`.
- **Each rule broken in turn**, in a scratch copy (2026-12-14), is caught:

  | Broken | Caught by |
  |---|---|
  | A record missing from the sheet isn't sent again (rule 2) | every scenario |
  | No stamp later than the version replaced (rule 3) | the wrong-clocks scenarios |
  | Duplicate rows not repaired | every scenario |
  | A new record written over a used row | every scenario |
  | A fetch keeps the older copy | every scenario |
  | A newer version on the sheet never fetched | every scenario |
  | A write that landed unheard never counted as sent | every scenario |
  | A tab missing from the index read as empty | its fixed-step test |
  | A newer layout ignored | its fixed-step test |
  | A sync asked for during a pass dropped | its fixed-step test |
  | An edit made during its write marked sent | its fixed-step test |

  An older copy written over a newer one is not caught (2026-12-13): the next
  pass puts it right.

## The Google calls

`GoogleSheetApi`, on the app's `ApiClient`. Checked against Google's reference
on 2026-12-17. On 2026-12-23 a throwaway script ran it against a real sheet,
and every answer was what the code expects. The guesses left are about
refusals: `sheet-sync-tests.md`, *What the fake takes on trust*. The choices are
*(my call)*.

- **Seen on the real sheet:** a blank row above a record comes back as an empty
  row, so row numbers hold, even when the header is blank too. A missing or
  renamed tab is a 400, and so is a read or a write past the last row. A
  `batchUpdate` with one bad request changes nothing. Text comes back exactly
  as sent: a leading `=`, `+` or `'`, CRLF, and Pali with its joiners. Once
  access is removed, calls still work for up to a minute or so, then get a 401.
  After reconnecting, the app finds the same sheet by its tag and can write to
  it.
- **Every write is a `spreadsheets.batchUpdate`.** Only that call can also add
  rows, and a cell sent as `stringValue` is text even when it starts with `=`.
- **Each row is written whole.** Its range names no columns, so Google clears
  every cell the record doesn't fill. A delete or a blanked row keeps no old
  text, and nothing has to know how wide a tab is.
- **Each tab's id and row count** come from one small read before the app's
  first write. A write that fails drops them, and the next one reads them
  again.
- **A large write** goes in parts of at most 2 MB, what Google recommends. It
  rejects 10 MB.
- **Reads** ask for `UNFORMATTED_VALUE`, so `updatedAt` stays a number. An
  empty cell is null, never `""`: a whole-sutta bookmark is found by
  `from_entry IS NULL`.
- **At most 100 ranges a read**, shared by its tabs, so the URL stays short:
  100 rows of `_highlights` make about 4,200 characters, and Google took 16,000
  (2026-12-23). A tab with more is read in one range, from its first wanted row
  to its last.
- **Responses come compressed** with no code of ours: Dart and the browser both
  ask for it. Google's guide also wants `gzip` in the User-Agent, but it
  compressed for Dart's own (checked 2026-12-17, on the API's public schema).
- **On web a 401 can be read**, so an expired token doesn't look like being
  offline: Google sends it with CORS headers (checked 2026-12-17).
- **`_meta` holds one setting a row**, its name in column A and its value in B.
  The layout version is the row named `layout`. Without it the pass fails.
- **A row whose `updatedAt` isn't a whole number** counts as the oldest. It
  keeps its place, and a device that holds the record writes over it.
- **The header, sorted into the data by hand,** is no record, so a new record
  may take its row.
- **Errors:**

  | Google says | The sync |
  |---|---|
  | 401, also when access was removed in the Google account | Asks for a new token and tries once more. Refused again: *reconnect* |
  | 403, storage quota | *Free Drive space* |
  | 403, `PERMISSION_DENIED` | *Reconnect* |
  | 404: no such sheet, or one this app can't open (seen 2026-12-23) | As anything else, for now. It needs its own message (*Still open*, the trashed sheet) |
  | Anything else, 429 included | Fails the pass, and the scheduler retries |

## When the sheet's layout changes

- **`_meta` holds the layout version.** A layout change only adds tabs, or
  columns on the right. Nothing is renamed, moved or removed.
- **An app that finds a newer layout than it knows stops syncing** and asks to
  be updated. It keeps working offline, and its unsent records wait.
- **The first updated app to sync** adds the new columns and raises the version
  in one request, before it writes any record.

## Sign-in and privacy

- **Sign-in asks only for `drive.file`.** The app can open only files it
  created, and sees nothing else in the person's Drive. Google rates this scope
  non-sensitive and recommends it.
- **One sign-in covers every sheet this app makes.** For now that is only the
  notes sheet.
- **The button says "Connect Google Sheets"**, never "Sign in with Google".
  The app creates no account, and every feature works without Google, so
  Apple's guideline 4.8 (offer Sign in with Apple) doesn't apply (ADR-003).
- **A device finds a sheet by a tag**, a Drive `appProperties` marker the app
  sets when it makes the sheet, not by its name, which the person may change
  (ADR-003).
- **Another platform's build sees that sheet too** (spike S2, passed
  2026-12-23). The Web client in Chrome made a sheet. The Desktop client on
  macOS found it by its tag, read it and wrote to it, with `drive.file` only.
  Both clients were in one Cloud project, on one Google account. The iOS and
  Android clients aren't checked yet (*Still open*).
- **The Cloud project is `wisdom-app`**, in the Ops account, for this app only.
  The consent screen says "Sammaditthi", its audience is External, and the
  Sheets and Drive APIs are on. While it is in *Testing*, only the test users
  listed there can connect, and their access ends after 7 days.
- **One client per platform**, all in that project:

  | Client | Type | For |
  |---|---|---|
  | `wisdom-app-web` (made) | Web | The web app. Android also needs its id |
  | `wisdom-app-desktop` (made) | Desktop | Windows |
  | `wisdom-app-ios` | iOS | iOS, and macOS with `google_sign_in` |
  | `wisdom-app-android-debug`, `-release` | Android | One per signing key |

  Google deletes a client unused for six months, so make the others when
  sign-in needs them, and after the App ID changes
  (`docs/todo/mobile-release/first-ios-release.md`, **App ID**): the iOS and
  Android clients are tied to it.
- **On web, Google's access lasts an hour**, and a new one needs a tap
  (ADR-003).
- **No server of ours sees the data.** Devices talk to Google directly.
- **Not encrypted.** It is the person's own Drive, and an encrypted sheet would
  be unreadable, which defeats it.
- **Google's version history is no undo for the data** (*Hand edits*). It still
  helps with the readable tabs and the person's own tabs.
- **Disconnecting** keeps this device's copy and its unsent marks.
- **The device id** is kept outside the feature's database and out of every
  backup, so a phone restored from a backup is a new device. Two devices
  sharing an id can make two different edits with the same version, and then
  neither ever fetches the other's. It sits in the app's cache folder, which
  iOS and Android leave out of their backups, and Time Machine too
  (`tmutil isexcluded` on the macOS app's cache folder, checked 2026-12-14),
  and in `localStorage` on web. If the OS clears it, a new id is made: a new
  id is always safe.
- **Packages:** `google_sign_in` signs in on Android, iOS, macOS and web, and
  hands over the access header. The Sheets and Drive calls, about six, are
  plain requests on the `http` package the app already uses. No `googleapis`:
  it adds about 34 KB to the web app and 574 KB to a native build, and ships a
  new major version every few months (checked 2026-12-13).
- **Windows**, which `google_sign_in` doesn't cover, gets a small hand-written
  sign-in in the system browser (loopback with PKCE), on `url_launcher` and
  `crypto`. `crypto` is already in the build through other packages, so it
  only needs its own line in `pubspec.yaml`. Fallback: `googleapis_auth`.

## Ways considered

- **Whole copy, newest wins.** The last device to sync overwrites the sheet.
  Least code, but it loses data in ordinary use: bookmark on the phone offline,
  bookmark something else on the laptop, and one of the two disappears.
- **Whole-sheet merge** (ADR-003, as tested). Read everything, merge record by
  record, write everything. Simple and proven, but every sync moves the whole
  sheet: megabytes for one bookmark on a phone.
- **Write only today's rows.** A date is the wrong test: a device that was
  offline yesterday would never send yesterday's rows. `unsent` replaces it.
- **One stamp cell** (the first light-sync draft). A device read one cell to
  learn whether anyone had written. Two devices writing at once could leave one
  of them never learning of the other's write. Both ways in
  *Two ways to learn what changed* fix it.
- **Clearing deletes after 90 days** (2026-11-17, dropped 2026-12-13). Any
  device blanked deletes older than 90 days, and a device that found a record
  missing dropped it if it was older than that. But a record overwritten by
  another device's write in a race looks the same as a cleared delete, so the
  simulation lost records that way. Some deletes also came back on only some
  devices. *Deletes stay* replaces it.
- **Clearing a delete once every device has seen it.** Exact, but a lost phone
  blocks clearing forever.
- **Each record's row kept on the device** (built 2026-12-13, dropped
  2026-12-14). Every pass reads every row from the index anyway. Without it the
  simulation gave the same results, requests and rows written.
- **Adding new records with `values.append`**, instead of the first free row.
  Google warns that two appends at once can overwrite each other, and
  `INSERT_ROWS`, which avoids that, moves rows (rule 4).
- **A follow-up sync after every write**, to confirm it landed. It closes most
  of *The "sent" window*, but adds an index read to every write, for a case
  that needs a lost device.
- **Counting a record as sent only once a later sync sees it** (dropped
  2026-12-14). No extra request, and in the stress runs about 8 times fewer
  records shown as sent and then lost with their device. But it loses no less:
  the sync sends the same either way, so only the sync line changes. And with
  no polling, the line would show the last change as waiting until the next
  sync, while the sheet nearly always holds it.

## Still open

- **The iOS and Android clients:** do they find a sheet another client made, as
  the Web and Desktop ones do (*Sign-in and privacy*)? Check each one when it
  is made. Fallback: on the first connect from that platform, the person picks
  the existing sheet once in the Google Picker, which grants that build access
  (ADR-003).
- **Spike S3:** Windows sign-in (*Sign-in and privacy*). Not urgent.
- **Two devices connecting for the first time in the same minute** may each
  make a sheet. Find the other's by its tag and keep one.
- **The sheet trashed in Drive.** Drive deletes it for good after 30 days. Until
  then reads and writes still work (checked 2026-12-23), so the sync can't
  tell: the app has to ask Drive whether the sheet is `trashed`. When does it
  ask? And then: make a new one from this device's copy, or disconnect? Ask the
  person.
- **A data tab deleted or renamed by hand** fails the index read, so the sync
  stops. Make the tab again, empty, and let the devices fill it (rule 2)?
- **Switching Google accounts** with data on the device.
- **Web storage.** The content installer already asks the browser to keep the
  site's storage (`navigator.storage.persist`), and that covers every database
  the site keeps. But the browser may say no, and Safari may delete a site's
  storage after 7 days without a visit, unsent changes included.
- **ADR-003's wording**, see *Decided*.

## Left to the builder

**Sign-in**

- Hand `GoogleSheetApi` its token function. When it gets a `rejected` token,
  drop that one (`clearAuthorizationToken`) and ask for a new one. On web that
  needs a tap: throw `SyncNeedsPerson(PersonStep.reconnect)`, never a loop of
  prompts.
- Access revoked in the Google account: keep what is unsent. Reconnecting finds
  the same sheet.
- On Android, set the Web client's id as the server client id (ADR-003).
- On macOS, `google_sign_in` needs the `keychain-access-groups` entitlement.
  Our macOS build is signed ad hoc, with no team (checked 2026-12-23), so it
  probably needs real signing first. The other way is the browser sign-in
  planned for Windows, which the S2 spike used on macOS.
- Connecting and disconnecting Google.

**Making the sheet**

- Write `_meta`'s `layout` row and each data tab's header: the sync's four
  columns, then the feature's own list (`NotesTable.sheetColumns`).
- Give each data tab at least that many columns. `FakeGoogle` doesn't check a
  write past the last one.
- Format each `date` column as a date. Until then it shows as a number, such as
  `46343.75`. Rows the sync adds later (`appendDimension`) keep that format
  (checked 2026-12-23).
- `updateSheetProperties` needs a `fields` value, or Google rejects it (checked
  2026-12-13).
- Over the limit, Drive answers 403 `userRateLimitExceeded`, not 429.
- Put a header back that a hand sort moved into the data (*The Google calls*).

**A cell holds at most 50,000 characters**, and one too long fails its whole
request. The feature keeps its text below that. Bookmarks do; notes must.

**The device**

- Check that desktop and web report *resume* when the window comes back to the
  front. If not, sync on window focus.
- A sync started on going to the background may be cut off. That is safe: the
  next one sends what it didn't.
