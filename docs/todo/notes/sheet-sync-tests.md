# Sheet sync — tests

What the sync's tests cover, how to run them, and what is left to test. The
design: `sheet-sync-design.md`. Written 2026-12-14. Ids (C, R, W) come from the
review of 2026-12-13, where W was S. Spikes S2 and S3 are the design's.

## Run them

- **Every time:** `flutter test test/data/sync/ test/data/database/notes/`,
  about 20 seconds. The simulation does 100 runs a scenario.
- **After any big change to the sync**, the deep run:
  `flutter test test/data/sync/sheet_sync_simulation_test.dart --dart-define=SYNC_SIM_RUNS=3000`,
  about 7 minutes (`1000`: about 2½). Every scenario must pass.
- **"sent, then lost with its device"** is printed, not failed: the design's
  known window (`sheet-sync-design.md`, *The "sent" window*). It shows only in
  the scenarios that lose a device: 166, 194 and 268 runs of 3,000 on
  2026-12-14. A big jump there is worth a look.
- **To prove a new test bites,** break the code in a scratch copy of the repo,
  never the repo itself, and check that the test fails.

## What is covered

`sheet_sync_simulation_test.dart`: random runs of devices that edit, sync,
race, drop their connection and get killed. Then everything settles, and it
checks: one row per id, deletes hold no text, nothing left unsent, every device
holds the sheet's version with the same cells, no edit lost to the version it
was made from, and the newest version of every record on the sheet. The
scenarios:

- two or three devices; six devices
- one device offline for days, still editing; every device offline for days,
  back at the same moment
- clocks up to a day wrong, and jumping
- writes split, and cut off partway
- a device joins late with old data; a fresh install joins
- a phone restored from an OS backup; a device lost for good
- two web tabs on one store, with no lock
- by hand: rows sorted, rows deleted, blank rows inserted, a row copied and
  pasted
- an old version of the sheet restored
- all of it at once

`sheet_sync_test.dart`, fixed steps, on the tests' own database and on
`notes.db`:

- a new record costs the index and a write; an idle sync the index alone
- a fresh install fetches what the sheet holds and writes nothing
- a tab missing from the index stops the pass before it writes
- a sheet from a newer app is left alone, and the edits wait
- a sync asked for during a pass sends the edit made meanwhile
- an edit made while its write is in flight stays unsent
- a version restored from the sheet's history is written over
- two devices that first connect at once, 200 records each, both end up whole

`sync_scheduler_test.dart`, on a fake clock: the limit and its setting, an
edit's 5 seconds, and what follows a failure (W6):

- automatic syncs never closer than the limit; *Sync now* always runs
- a failure retries after 30 s, 2, 10 and 30 min whatever the limit, then
  stops; after the stop each trigger tries once; a success starts over
- `SyncNeedsPerson` stops at once
- a clock set back holds no sync off past the limit
- a newer layout stops the automatic syncs; *Sync now* still tries, and a
  success brings them back

`device_id_native_test.dart`: the id sits in the cache folder alone, outside
every backup, and a device without it gets a new one (C4). Not the web's, in
`localStorage`.

`test/data/database/notes/`: an edit stamped later than a version from a clock
far ahead, a delete that keeps no text, a row from the sheet with its last
cells left out, and an old web tab that saves and syncs nothing.

`test/data/repositories/bookmark_repository_impl_test.dart`: one bookmark per
place across devices, a run of paragraphs refused, and a removed bookmark
blanked, then revived under the same id.

The fakes: `fake_sheet.dart`, the sheet, which holds each request until the
test lands it; `memory_sync_store.dart`, a device's database.

## Left to test

Most of it needs code that isn't built yet. The web's device id
(`lib/data/sync/device_id_web.dart`) needs a test in a browser.

### The Google calls (`SheetApi`)

Against recorded responses, or a test sheet in the dev account.

| Id | Case | Expected |
|---|---|---|
| R1 | An index with blank rows at the top, short rows, the header | Exact row numbers |
| R2 | `updatedAt` 1765432101234; ids and writers like `0123`, `TRUE`, `1e5` | The same values back, native and web |
| R3 | `deleted` as a boolean; `TRUE` or `true` typed by hand | Read as deleted |
| R4 | A row holding a long note deleted, or blanked as a duplicate | Every cell empty, no old text |
| R5 | A new record past the tab's last row | Rows added and the record written, in one request |
| R6 | A first connect with 2,000 highlights and long Sinhala notes | Parts of 2 MB or less |
| R7 | One cell over 50,000 characters | The rest still syncs; the person is told which |
| R8 | 1,500 scattered rows to fetch | No over-long URL: ranges merged, or the whole tab |
| R9 | 429 on a write | The pass fails; the scheduler's retries start it over (W6) |
| R10 | 401 mid-pass; web after an hour | Native renews once; web shows Reconnect, no loop |
| R11 | Access revoked in the Google account | Stops, keeps what is unsent; reconnecting finds the same sheet |
| R12 | Another platform's build connects (spike S2) | Finds the sheet, or the Picker; never a silent second sheet |
| R13 | Two devices connect in the same minute, no sheet yet | One sheet in the end |
| R14 | The sheet trashed, then deleted for good | The person is told; one new sheet, not one per device |
| R15 | A data tab renamed; the header sorted into the data; text in `updatedAt` | No crash, no mass overwrite |
| R16 | `created` and `since` written RAW | Real dates; grouping by month works |
| R17 | Text with ZWJ, emoji, CRLF, a leading `=`, `+` or `'` | The same text back |
| R18 | Another Google account, with data on the device | Asks before sending it into the other sheet |
| R19 | Drive storage full; the sheet copied or renamed | A clear message; keeps the tagged original |
| R20 | A blank cell inside a row, such as a whole-sutta bookmark's `from` | Read back as null, never `""` |

### The scheduler and the sync line

| Id | Case | Expected |
|---|---|---|
| W1 | Edit, then lock the phone | A sync starts on going to the background, if the limit allows |
| W2 | Typing a long note for 20 minutes | Synced once per limit while typing, not only at the end |
| W3 | The sync line | Shows changes waiting, offline, couldn't sync, update the app, reconnect, Drive full, sheet trashed |
| W4 | Web: a tab closed right after an edit; Safari not visited for 7 days | A sync when hidden; storage kept |
| W5 | Disconnect, then reconnect the same account | Nothing lost or doubled |

### The rest

| Id | Case | Expected |
|---|---|---|
| C8 | One clock a year ahead | Its edits win while it is ahead; an edit on top of one still wins |
| C21 | An `id` cell edited by hand | A second copy under the new id; the old id sent again |
| C22 | A delete's row removed by hand while the deleting device is lost | The record comes back (known; worth pinning) |
| C25 | 20,000 rows, half of them deletes, on a real Drift store | Index bytes, pass time and memory, on a phone. macOS is measured (`sheet-sync-design.md`, *Weight*) |

## Sources

Found by the review's test-design agent, 2026-12-13.

1. Quotas, and 429 with backoff:
   https://developers.google.com/workspace/sheets/api/limits
2. About 10 MB rejected:
   https://forum.knime.com/t/google-sheets-payload-exceeds-limit-of-10485760-bytes/12329
3. A cell over 50,000 characters is an error:
   https://community.n8n.io/t/wordpress-posts-to-google-sheets-and-the-maximum-of-50000-characters-in-a-single-cell-saga/110646
4. Writing past the grid fails; add rows:
   https://developers.google.com/sheets/api/samples/rowcolumn
5. Short writes leave old cells; reads drop trailing empty rows and cells:
   https://developers.google.com/workspace/sheets/api/reference/rest/v4/spreadsheets.values
6. RAW and UNFORMATTED_VALUE:
   https://developers.google.com/workspace/sheets/api/reference/rest/v4/ValueInputOption,
   https://developers.google.com/workspace/sheets/api/reference/rest/v4/ValueRenderOption
7. `batchUpdate` is all or nothing:
   https://developers.google.com/workspace/sheets/api/guides/batch
8. Two appends at once can overwrite each other:
   https://mail-archive.com/google-spreadsheets-api@googlegroups.com/msg02682.html,
   https://mail-archive.com/google-spreadsheets-api@googlegroups.com/msg02683.html
9. Trash is emptied after 30 days:
   https://developers.google.com/workspace/drive/api/guides/delete
10. `drive.file` access per Cloud project (spike S2):
    https://developers.google.com/workspace/drive/picker/guides/sample
11. The web token lasts an hour:
    https://developers.google.com/identity/oauth2/web/guides/use-token-model
12. Restoring a version replaces the whole file:
    https://support.google.com/docs/answer/190843
13. Drive storage full blocks edits:
    https://support.google.com/drive/answer/9312312
14. Safari deletes storage after 7 days without a visit:
    https://www.itnews.com.au/news/apple-cops-flak-for-deleting-local-browser-storage-after-7-days-539833
15. Android Auto Backup is on by default:
    https://developer.android.com/identity/data/autobackup
16. How others test a sync:
    https://dropbox.tech/infrastructure/-testing-our-new-sync-engine,
    https://aphyr.com/posts/299-the-trouble-with-timestamps,
    https://martinfowler.com/articles/deterministic-simulation-testing.html
