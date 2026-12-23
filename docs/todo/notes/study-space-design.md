# Study space: bookmarks, read marks, highlights and notes — design

Started 2026-11-15 as the sync design. Rewritten 2026-11-17 to cover the whole
study space. The sync moved to its own doc, `sheet-sync-design.md`, on
2026-12-14. Built so far: the sync, and the parts of phase 1 that need no
Google account (*Handover*).

**Status: draft.** The user's decisions are under *Decided* (Part 2).
Everything else is proposed. Calls made without the user are marked
*(my call)*.

Sources:

- The requirements document (Google Doc), §3 *Personal Study Space*.
- ADR-003, the prestudy (2026-10-09). It is kept outside this repo.
- tipitaka.lk's bookmarks: `web/src/stores/bookmarks.ts` in the local
  `tipitaka.lk-readonly` mirror.

# Part 1 — Functional

## Why

A person studies the canon over months. They mark what matters, write what
they understood, link passages across the Tipiṭaka, and keep track of what
they have read.

- **The work is theirs.** It lives in a Google Sheet in their own Drive,
  readable without the app, and it outlives the app.
- **It follows them.** Phone and laptop show the same marks within a minute or
  so.
- **It shows the work.** A few months in, the sheet should make the person feel
  good about what they have done: how much they read, highlighted and wrote.
  Not just a pile of rows.

## Bookmarks

- **One place: a sutta, or one paragraph.** Never a run of paragraphs. Like
  tipitaka.lk's star: tap to add, tap again to remove.
- **In the reader's selection menu**, *Bookmark* shows only while the selection
  sits inside one paragraph. *(my call)*
- **One bookmark per place.** Bookmarking the same place on two devices makes
  one bookmark, not two.

## Read and Read later

- **One state per sutta:** *Read later*, *Read*, or neither. Not a log: reading
  a sutta again adds nothing.
- **Read later is a short-lived queue.** Marking a sutta *Read* takes it off.
- **The date the state was set is kept**, so the sheet can say "read this
  month".
- **Listed in the study area**, not marked in the tree.

## Highlights

- **One paragraph, or several in the same sutta.** Never across suttas. Select
  across the paragraphs and choose *Highlight*: every paragraph the selection
  touches is highlighted. *Highlight* shows only while the selection stays
  inside one sutta. *(my call)*
- **A paragraph is the Pali and its Sinhala together.** The mark shows in every
  reading layout, the way Bible apps mark a verse in every translation.
  *(my call)*
- **One colour:** the requirements' mint green, "you did this". More colours
  could come later.
- **A highlight can have a note.** *Add note* on a highlight starts a note that
  links that passage. Deleting the highlight keeps the note.
- **Later: any words inside a paragraph.** The data already holds it (see
  *A place in the text*). Flutter 3.44 reports which characters of each
  paragraph a selection covers, and the in-page search already paints part of
  a paragraph, so it is a smaller step than it looks.

## Notes

- **Text the person writes, with links into the canon.** A note can link
  nothing (a free note), a sutta, a passage, or any mix of suttas and passages
  across the Tipiṭaka. Each link is one sutta, or one passage: one paragraph or
  several in the same sutta.
- **`@` links a sutta.** Typing `@` opens a search of sutta names. Picking one
  puts a link in the text, drawn as a chip. Notion does the same with `@`,
  Obsidian with `[[`.
- **A note is never restricted; only where it starts from may be.** From the
  reader: select one or more paragraphs of a sutta, then *Add to note…*, then a
  new note or an existing one. The link goes at the end. Like *Highlight*, it
  shows only while the selection stays inside one sutta. From the note's own
  view, links to any number of suttas and passages can be added at any time.
- **The first line is the title**, as in Apple Notes. *(my call)*
- **Labels** (P3): a note can carry labels, picked from those already used or
  typed new.
- **In the reader**, a paragraph or sutta that a note links shows a small mark.
  Tapping it opens the note.
- Deleting a note doesn't touch highlights.

## In the app

- **The study area**, a tab of its own in the app (the user's plan): Notes,
  Highlights, Bookmarks, Read later and Read, and a sync line (last synced,
  changes not yet sent). Designed separately.
- **Settings:** connect and disconnect Google, and how often to sync
  (`sheet-sync-design.md`, *When it runs*).
- **Everything works before Google is connected.**

## The sheet

Made in the person's Drive when they connect Google, named
"Sammaditthi - Notes".

- **Readable tabs**, built by formulas from the data: Overview, Notes,
  Highlights, Bookmarks, Reading. Newest first, deleted items left out, headers
  in the app's language.
- **Data tabs**, hidden, one per kind of record. The app owns them. Editing one
  by hand shows a warning.
- **Every row shows** the date, the sutta's name, where it sits in the canon,
  the words, and two links: sammaditthi.net and tipitaka.lk. If both sites ever
  go away, the words are still there.
- **People can add their own tabs**, charts or colours. The app never touches a
  tab it didn't make. It may rebuild its readable tabs at any time, since they
  hold only formulas.

The Overview, roughly (numbers made up):

```
                    All time   This month
Suttas read            42           6
Highlights            118          14
Notes                  23           3
Bookmarks              31           2

Read by book:  දීඝනිකාය 9 · මජ්ඣිමනිකාය 21 · සංයුත්තනිකායො 12
```

The Highlights tab, roughly:

| Date | Sutta | Book | Words | Links |
|---|---|---|---|---|
| 2026-11-17 | බ්රහ්මජාලසුත්තං | දීඝනිකාය | එවං මෙ සුතං… | sammaditthi.net · tipitaka.lk |

## Phases

The requirements' priorities in brackets.

- **Before phase 1:** spike S2, passed 2026-12-23 (`sheet-sync-design.md`,
  *Sign-in and privacy*). S3, Windows sign-in, can wait (the user, 2026-12-13).
- **Phase 1, sync and bookmarks** (P1): `notes.db`, connecting Google, the
  sheet, the sync, sutta and paragraph bookmarks, and the study area with
  Bookmarks and the sync line. The reader's selection menu (today Copy and a
  placeholder More, `reader_selection_handler.dart`) gains *Bookmark*.
- **Phase 2, read marks and highlights** (P2): Read and Read later, highlights
  over one or more paragraphs, the study area's other lists, the Overview.
- **Phase 3, notes** (P3): notes, `@` links, *Add to note…*, the reader's note
  marks, labels.
- **Later:** highlights of any words, colours, goals and progress (P4), places
  in other editions.

# Part 2 — Technical

## Decided

The sync's own decisions are in `sheet-sync-design.md`, *Decided*: the sheet
is the database, each device keeps a full mirror, use first and connect later,
and the sync stays simple and generic.

By the user, 2026-11-17:

- **A bookmark marks one place:** a sutta, or one paragraph.
- **A highlight is one paragraph or several in the same sutta**, never across
  suttas. Any words later, if the data allows it cheaply.
- **A note is never restricted; only where it starts from may be.** A note
  started from a highlight, or from a selection, links that one passage. More
  suttas and passages can be added from the note's own view.
- **Deleting a highlight keeps its note.**
- **Read marks are a state, not a log.** Read later is short-lived. No ticks in
  the tree: the study area, a tab of its own, lists them.
- **The readable tabs are separate from the data**, and the data tabs are
  hidden.
- **A note's links live in its text**, not in rows of their own.
- **The device's database is `notes.db`.** An old local database is deleted
  only when nothing unsent is left.
- **The sheet is named "Sammaditthi - Notes".**

By the user, 2026-12-13:

- **Built on one branch, `feat/study-space`, behind a feature flag**, as Home
  is (`kEnableHome`). The flag is `kEnableStudySpace`, set by the
  `ENABLE_STUDY_SPACE` define, and on in the macOS app and the web dev
  deploy. *(my call: the name, and where it is on)*
- **`notes.db` uses Drift without generated code**, as `bjt.db` does
  (*`notes.db`*).

By the user, 2026-12-14:

- **Only the newest copy of `notes.db` from before a migration is kept**,
  inside the file, and an old web tab stops writing once a newer one has
  migrated (*A new app version changes `notes.db`'s tables*, *An old tab*).
- **`words` keeps the first 500 characters**, in `notes.db` and on the sheet.
  With the place and the links, that is enough to find the rest.
- **The tipitaka.lk link stays only while it is stitched from the row's own
  fields** (*Links*). Never a separate effort to build it.
- **The canon version is a constant** the canon sync writes (*A place in the
  text*).
- **"Use first, connect later" stays, with nothing built for a device that
  never connects.** Connecting Google is what keeps the data.

By the user, 2026-12-17 (*Data columns*):

- **`created` stays a number the app reads back, and people get a `date`
  column** in local time that is never read back. A sheet's dates have no time
  zone, so one that is read back would shift between devices in different
  zones. Dropped: one date column in UTC, which shows a bookmark made before
  5:30 am in Colombo on the day before.
- **The sheet's names are always Pali**, whatever the app's settings, so it
  stays in one language. Every node has a Pali name, while some have no Sinhala
  one. A Roman column can be added on the right once the app has Roman Pali,
  made from the same names. Rows already saved need writing again to get it.
- **Names are in plain letters**, not joined as the app draws them. Joined ones
  hide characters, so a name typed into the sheet's search may not match.
- **No `book` column.** `path` holds the book.
- **If the tree can't load, the sync fails and tries again.** A blank name or a
  wrong link would stay until the record is next edited.

## `notes.db`

- **Its own file**, with real tables and Drift migrations. The content
  databases (`bjt.db`, `dict.db`) are read-only copies that the installer
  replaces on every update. `notes.db` is never one of them.
- **Drift without generated code**, like `LocalDatabase` for `bjt.db`: a class
  on `GeneratedDatabase` with no generated tables. The app creates the tables
  itself with plain SQL on first open, and each migration is plain SQL in
  Drift's `MigrationStrategy`, still one transaction. No `drift_dev`, so no
  code generation step, and no clash with the `build_runner` version that
  mockito pins.
- **Native:** the app's support folder, on every platform. Never the cache
  folder the content databases use outside Android, which the OS may clear.
- **Web:** OPFS, named `notes`. The installer only deletes old versions of
  `bjt-…` and `dict-…`. It opens with the content databases' mode,
  `opfsLocks`, which holds a browser lock for each query and for each whole
  transaction, so two tabs never write at once (drift 2.35.0,
  `navigator_locks_interceptor.dart`; checked 2026-12-14).
- **In the OS backup** (iCloud device backup, Android Auto Backup), as the
  support folder is by default. The content databases stay out: they download
  again (ADR-003).
- **Layers as elsewhere:** Freezed entities (`Bookmark`, `ReadMark`,
  `Highlight`, `Note`, and `TextPlace` for a place in the text) and a
  repository interface in `domain/`. The database and its SQL in `data/`.
- **The sync sits apart from notes**, in `lib/data/sync/`, since it is generic
  (`sheet-sync-design.md`). It takes the feature's tabs, and reaches its Drift
  tables through one small interface, `SyncStore`.

## A place in the text

Bookmarks, highlights and note links all point at a place. One place is:

| Part | Holds | Example |
|---|---|---|
| `nodeKey` | The sutta (tree node). | `dn-1-1` |
| `from` | First paragraph, as `page.entry`: the page in the file and the paragraph on it, counted from 0. The same numbers as `?e=` and tipitaka.lk's links. Blank for the whole sutta. | `0.6` |
| `to` | Last paragraph. Same as `from` for one paragraph. | `0.8` |
| `lang` | The language of `words`, `pi` or `si`: the side the selection was made on. | `pi` |
| `words` | The passage's first 500 characters. | `එවං මෙ සුතං…` |
| `canon` | The canon text version the place was last checked against: the date of `synced_on` in `scripts/bjt-sync-regen/bjt-provenance.json`. | `2026-10-19` |

- **Why the words.** BJT has no fixed paragraph ids (ours, `segmentId`, are
  counted when a file loads), and a canon sync can shift `page.entry`.
  tipitaka.lk hit the same problem, and its bookmarks keep the paragraph's
  text. The words also make the sheet readable on its own.
- **Any words later**, with no new column: `from` and `to` take a character
  offset, as in `0.6:37`. Such a mark shows on the `lang` side only.
- **Other editions later.** A blank edition means BJT. A later edition adds an
  `edition` column, and its `from` and `to` hold its own ids (SuttaCentral's
  segment ids).
- **The canon version is a constant**, `canonVersion` in
  `lib/core/constants/canon_version.dart`. The canon sync writes it from its
  receipt's date in the same step (`bjt-sync-regen.md`, Step 8), so nothing
  extra ships and the receipt stays out of the app.
- **In the code, `canon` sits on the record**, not in `TextPlace`: the reader
  builds a place, and saving stamps this app's canon. The sheet's columns are
  as above.

### Finding a place again

After a canon update:

1. **Before showing a place**, check that the paragraph at `from` starts with
   the saved words, ignoring spaces, punctuation and joiners.
2. **If not**, look for the words in the same sutta, then in the same file.
   Found once: show it there, and move `to` by the same amount.
3. **Not found:** show the saved words with "this passage may have moved".
   Never a guessed paragraph.

Only a device whose canon is newer than the row's `canon` saves the fix, and
sets `canon` to its own. A device with older text only looks. So two devices
on different canon versions never undo each other's fixes.

A whole-sutta place has only its `nodeKey`. If a canon sync renames the key,
the saved sutta name finds it (see *Still open*).

### Ids

- **Highlights and notes:** a random id each, 12 characters
  (`sheet-sync-design.md`, *Decided*).
- **Bookmarks and read marks:** an id made from the place: `dn-1-1` for a
  sutta, `dn-1-1@0.6` for a paragraph. *(my call)* They are the state of a
  place, so two devices that bookmark the same place offline make the same
  record, and removing it on one removes it everywhere.
- A place that moves keeps its id. The app finds a bookmark by its place, not
  by its id.

## The sheet's tabs

| Tab | Written by | Holds |
|---|---|---|
| Overview | formulas | Totals, this month, by month, read by book |
| Notes, Highlights, Bookmarks, Reading | formulas | The readable lists |
| `_notes`, `_highlights`, `_bookmarks`, `_reading` | the app | One row per record. Hidden, with Google's edit warning |
| `_meta` | the app | The layout version |

### Data columns

Every data tab starts with the sync's four columns,
`id | updatedAt | writer | deleted` (`sheet-sync-design.md`,
*What each side keeps*). Then, per tab:

| Tab | The record | For people (written, never read back) |
|---|---|---|
| `_bookmarks` (built) | `created`, the place without `to` | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_reading` | `nodeKey`, `status` (`read` or `later`), `since`, `canon` | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_highlights` | `created`, the place | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_notes` | `created`, `body`, `labels` (one per line), `canon` | `date`, `title`, `suttas` (one per line), `links` |

- **`date`** is `created`, or `since`, as a sheet date on the clock of the
  device that wrote the row, so formulas can group by month. `created` and
  `since` are milliseconds.
- **`sutta`** is the Pali name in plain letters, as `tree.json` has it.
  **`path`** is the names above it, from the piṭaka down, joined by
  ` › `. "Read by book" takes the book from `path`: its second name or, when it
  has only one, `sutta` itself.
- **A sutta the app doesn't know** (a key from a newer canon) has blank names
  and links. **A delete** has every column blank after the sync's four.
- **The readable tabs** are `QUERY` or `FILTER` formulas over these columns
  that skip blank and deleted rows.
- **`notes.db` keeps only the record.** The people columns are worked out when
  a row is written to the sheet, and dropped when one is read. They need the
  tree and the site plan, and only the sheet shows them. *(my call)* Built:
  `NotesSheetApi` (`lib/data/database/notes/notes_sheet_api.dart`) wraps the
  `SheetApi` and does both, so the sync and the Google calls know nothing of
  them.
- **A row is read by column name, never by position.** A record column added
  later goes on the right, after the people columns (`sheet-sync-design.md`,
  *When the sheet's layout changes*). Each tab's columns are one list in sheet
  order, `NotesTable.sheetColumns`: it places a row's cells, finds them again,
  and will write the header row.
- **`NotesSyncStore.putFromSheet` reads by position**, which is safe only behind
  `NotesSheetApi`: that hands it the cells in the table's own order.

### Links

- **`link`:** `https://sammaditthi.net/tipitaka/<key>?e=<from>`, built with
  `SitePlan.servingLink`, which adds `#<leaf>` for a folded leaf. The public
  site opens the sutta. The app, once app links are live, opens the paragraph
  (`docs/todo/web-strategy/deep-linking-and-shareable-urls.md`).
- **`tipitaka.lk`:** `https://tipitaka.lk/<nodeKey>/<page>-<entry>/<pali|sinh>`,
  or `https://tipitaka.lk/<nodeKey>` for a sutta, stitched from the row's own
  `nodeKey`, `from` and `lang`. It doesn't depend on this project. If it ever
  needs more than the row holds, drop the column rather than build it.

### Limits

- **A cell holds at most 50,000 characters**, so a note's text stops at 45,000.
  *(my call)*
- **A spreadsheet holds at most 10 million cells**, blank ones included. Not a
  concern at this size.

## A note's text

Plain text. Line breaks are kept. A link is written the Markdown way:

```
Sīla first, then samādhi.
[බ්‍රහ්මජාල සූත්‍රය](https://sammaditthi.net/tipitaka/dn-1-1?e=0.6&to=0.8 "එවං මෙ සුතං…")
Compare [සාමඤ්ඤඵල සූත්‍රය](https://sammaditthi.net/tipitaka/dn-1-2)
```

- **The label** is what the chip shows: the sutta's name.
- **The URL** is the place, in the public link grammar. `to` is a new optional
  parameter for a range. *(my call)* Today's parser ignores it, so an older
  app opens the first paragraph.
- **The title in quotes** holds the first words, for *Finding a place again*.
  A sutta link has neither `?e=` nor a title.
- **The row's `canon`** covers every link in the note.
- **The people columns** `title`, `suttas` and `links` are worked out from the
  text each time the note is saved.
- **The reader's note marks** come from a table in `notes.db` (note id to
  place), rebuilt from the text whenever a note is saved or arrives from the
  sheet. It is never synced.
- **Pasted into Obsidian** or any Markdown editor, the note keeps working
  links.

## When something updates under unsent rows

The user's rule: **an old local database is deleted only when nothing unsent is
left.**

### New canon text

The installer replaces `bjt.db` and deletes the old copy. That never touches
`notes.db` (see *`notes.db`*). Unsent rows stay unsent and go up on the next
sync. Saved places are checked against their words (*Finding a place again*).

### A new app version changes `notes.db`'s tables

- **A Drift migration, in place, in one transaction.** A migration that fails
  leaves the old tables as they were. One with a slip can still succeed: say
  version 1.5 adds a colour to highlights, and its SQL wipes the text of every
  highlight on this device.
- **So the tables are copied before a migration runs**, inside the same file
  and the migration's own transaction: each table to `_before_v<N>_<table>`.
  One way on every platform (on web the file sits inside Drift's worker, so
  copying the file isn't simple), and a fix release can repair from the copy
  in plain SQL.
- **Only the newest copy is kept:** making one drops the older. The copy is
  dropped after the first sync that leaves nothing unsent.

### An old tab

On web, a tab opened before a release keeps running the old app. Once a newer
tab has migrated `notes.db`, the old tab would write with the old tables.

- **Before each save or sync, a tab reads `notes.db`'s version**
  (`user_version`). If it is newer than the tab knows, the tab stops writing
  and asks for a reload.
- **In the first release, not with the first migration.** An old tab runs the
  code it was opened with, so a check added later never reaches it. Built:
  `NotesDatabase.writeTransaction` throws `OldTabException`, and the scheduler
  stops at once. The reload message comes with the screens.
- **An old tab that first opens `notes.db` after the migration** fails while
  opening it. Drift runs `onUpgrade` then too, with `from` above `to`. Built:
  it throws, because if it returned, Drift would set the version back. It also
  remembers why, because on web the error crosses Drift's worker and loses its
  type. So `writeTransaction` throws `OldTabException` here too.
- **Reads in such a tab fail with Drift's own error**, and so does adding a
  bookmark, which looks its place up first. The screens must show the reload
  message for these too.
- **For the first migration** (drift 2.35.0, checked 2026-12-16):
  - Drift writes `user_version` only after the migration has committed. Set it
    inside the migration's own transaction too, or an old tab can save in
    between.
  - Keep `onUpgrade`'s check for a newer file (`from > to`).
- **`bjt.db` doesn't need it to stay correct**: each version has its own file,
  and an old tab keeps reading its own. Whether it should show the same
  message is a `TODO(study-space)` in `web_database_installer.dart`.

### A newer app on another device changes the sheet

See `sheet-sync-design.md`, *When the sheet's layout changes*.

## Ways considered

The sync's: `sheet-sync-design.md`, *Ways considered*.

- **A note's links as rows of their own** (a Connections tab). Structured, but
  under newest-wins a note and its links can drift apart: one device edits the
  note while another removes a link. And the note's text alone wouldn't say
  what it links.
- **Fixed paragraph ids.** BJT has none, and a hash of the paragraph's text
  breaks on any typo fix. The saved words replace them.
- **A log of reads.** Not wanted. One state per sutta.

## Still open

The sync's: `sheet-sync-design.md`, *Still open*.

- **When to delete the copy made before a migration.** The first sync with
  nothing unsent may come before anyone notices a slip in the migration.
  Keeping the copy until the next migration costs a second copy of the data
  in the file.
- **A new bookmark where a moved one's id points.** A bookmark that moves
  keeps its id (*Ids*), so a new bookmark on its old paragraph makes the same
  id and would overwrite it. Can't happen until *Finding a place again* is
  built; decide it then.
- **Renamed nodeKeys.** A rename list (old key to new) from the canon sync would
  fix shared links and saved places together
  (`docs/todo/canon-sources/bjt-sync-regen.md`, step 3). Until then a renamed
  sutta is found by its saved name.
- **The screens:** the study area, the reader's marks and menus, the note
  editor. A separate piece.
- **"How much of each book I've read"** on the Overview needs each book's sutta
  count. The app could keep it in a hidden tab.
- **The user's go-ahead** on the calls marked *(my call)*.

## Left to the builder

The sync's: `sheet-sync-design.md`, *Left to the builder*.

- **Which paragraphs a selection covers:** wrap each paragraph in a
  `SelectionListener` (Flutter 3.44). Its range also gives the character
  offsets for any-words highlights. Map those from the rendered text to the
  plain text.
- Part-paragraph marks: reuse the in-page search's painting.
- **Two parsers of `page.entry`:** `EntryRef.tryParse`
  (`lib/domain/entities/study/text_place.dart`) and `TipitakaLink`'s private
  `_parseEntry` (`packages/wisdom_shared/lib/src/links/tipitaka_link.dart`).
  The second also takes a page alone (`e=12`). Make them one when a note's
  links are read (*A note's text*).

## Handover

**2026-12-17 — phase 1's parts that need no Google account are built**, on
`feat/study-space`, and tested (`sheet-sync-tests.md`, *What is covered*).

- **The flag:** `kEnableStudySpace` (`lib/core/constants/feature_flags.dart`),
  on in the macOS app and the web dev deploy (`ENABLE_STUDY_SPACE` in
  `scripts/app/web/deploy.sh`). Nothing checks it yet: no screen.
- **`notes.db`:** `lib/data/database/notes/`: `notes_database.dart`, its
  tables in `notes_tables.dart` (bookmarks only, schema version 1) and the
  `SyncStore` in `notes_sync_store.dart`. `NotesDatabase.saveEdit` stamps and
  saves every local edit, and `edits` tells the scheduler.
- **The device id and new ids:** `lib/data/sync/device_id*.dart`,
  `record_id.dart`.
- **Bookmarks:** `TextPlace`, `EntryRef` and `Bookmark`
  (`lib/domain/entities/study/`), `BookmarkRepository` and its implementation,
  providers in `lib/presentation/providers/study_space_provider.dart`.
- **The canon version:** `canonVersion`
  (`lib/core/constants/canon_version.dart`), written by the canon sync.
- **The scheduler:** `lib/data/sync/sync_scheduler.dart`, with its fixed
  retries and stop (`sheet-sync-design.md`, *When it runs*). Nothing creates it
  yet.
- **The Google calls:** `lib/data/sync/google_sheet_api.dart`
  (`sheet-sync-design.md`, *The Google calls*), tested against a fake Google,
  and once by hand on a real sheet (2026-12-23). Nothing creates it yet: it
  needs a spreadsheet's id and a token function. `SyncNeedsPerson.step` says
  what the sync line must ask.
- **A bookmark as a sheet row:** `NotesSheetApi`
  (`lib/data/database/notes/notes_sheet_api.dart`), around `GoogleSheetApi`
  (*Data columns*). Nothing creates it yet. Give it
  `navigationTreeRepositoryProvider` and `linkBaseUrlProvider`. Not
  `tipitakaLinkUrlBuilderProvider`, which hides a tree that can't load behind
  a link that may be wrong, nor `sitePlanProvider`, which keeps its first
  error, so a retry could never work.

**Next:**

1. **The bookmark screens:** *Start here*, below.
2. **Connecting Google:** sign-in, finding or making the sheet, and the
   providers that wire `SheetSync`, the scheduler and the app's lifecycle
   together. Nothing blocks it since 2026-12-23: the Cloud project exists, with
   the Web and Desktop clients (`sheet-sync-design.md`, *Sign-in and privacy*).
   The Desktop client's secret stays in the password manager, never in chat.
3. **The copy made before a migration** (*A new app version changes
   `notes.db`'s tables*), with the first migration. Schema version 1 has none.

**Waiting on the user:** the calls marked *(my call)* in this doc and in
`sheet-sync-design.md`.

**Before the flag comes off:**

- Check the last guesses about Google against a real sheet. The list, and what
  to change when one is wrong: `sheet-sync-tests.md`, *What the fake takes on
  trust*.
- Publish the Cloud project, out of *Testing*. Google asks for a home page and
  a privacy policy link.

**Tests:** what is left is in `sheet-sync-tests.md`, *Left to test*.

### Start here: the bookmark screens

Written 2026-12-23. Nothing of the screens is designed or built. **Agree the
design with the user before writing code.** They need no Google.

**Settled** (*Bookmarks*, *In the app*):

- A bookmark is one sutta or one paragraph. Adding it again changes nothing.
- *Bookmark* sits in the reader's selection menu, only while the selection is
  inside one paragraph.
- The study area is a tab of its own. Phase 1 shows Bookmarks there. The sync
  line comes with *Connecting Google*.
- A paragraph is the Pali and its Sinhala together, so its mark shows in all
  four layouts.

**To settle with the user:**

1. **Bookmarking a whole sutta:** a button in the reader's toolbar, a row in
   its ⋮ menu, or both?
2. **The mark in the text:** an icon in the margin, or a tint? Mint is kept for
   highlights and amber is the selection
   (`docs/todo/theme/highlight-colour-meanings.md`).
3. **Star or bookmark icon, and the Sinhala words.** tipitaka.lk uses a star:
   තරුවක් යොදන්න to add, තරුව ඉවත් කරන්න to remove.
4. **The tab's name.** `navNotes` ("Notes", සටහන්) exists, but the tab will hold
   bookmarks first.
5. **What a row shows, and how one is removed:** name, path, words and date? An
   undo?
6. **Opening a bookmark** makes a new reader tab each time, as every open does
   today (`docs/todo/reader/open-in-existing-tab.md`). Good enough for now?

**Where it goes:**

- **The tab:** `AppSection.notes` and a blank `NotesScreen` exist, hidden. Add
  the section to `_navSections` in `app_shell.dart` behind
  `kEnableStudySpace`. Gate the screen itself too, as Home is: the shell builds
  every section, so an ungated one opens `notes.db` where the flag is off.
- **The menu:** `buildSelectionContextMenu` in `reader_selection_handler.dart`,
  shared by all four layouts. Its *Copy* and *More* are fixed English text.
- **Which paragraph:** the menu knows only the selected text. Wrap each
  paragraph in a `SelectionListener` (*Left to the builder*).
  `EntryKeyRegistry` already keys paragraphs by page and entry.
- **Which sutta:** not always the tab's, since a tab can show a whole vagga.
  `SliceIndex.keyAt(page, entry)` in `wisdom_shared` names the owner.
  `ReaderUnitResolver` holds those indexes, privately.
- **Opening one:** `openTipitakaLinkProvider` with the bookmark's `nodeKey`,
  page and entry. It also switches to the Reader.

**Traps:**

- **`words` is the paragraph from its start**, not the words selected. *Finding
  a place again* compares it with the start of the paragraph.
- **The repository only reads once.** The list and the marks need a stream.
  Watch Drift's `tableUpdates` on the bookmarks table: `NotesDatabase.edits`
  misses what the sync brings in.
- **Undo can't just add the bookmark again:** `addBookmark` sets a new
  `created`, so it would jump to the top of the list.
- **An old web tab:** a save fails with `OldTabException` inside the `Failure`,
  and a read with Drift's own error. Both must show the reload message
  (*An old tab*).

**Done when**, on macOS: a sutta and a paragraph can be bookmarked and removed,
the mark shows in all four layouts in light and dark, the list follows at once
and survives a restart, tapping a row opens the place, every string is in both
ARB files, and nothing shows with the flag off.
