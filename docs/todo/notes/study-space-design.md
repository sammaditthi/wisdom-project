# Study space: bookmarks, read marks, highlights and notes — design

Started 2026-11-15 as the sync design. Rewritten 2026-11-17 to cover the whole
study space. The sync moved to its own doc, `sheet-sync-design.md`, on
2026-12-14. The first screens were designed with the user on 2026-12-23. Built
so far: the sync, the data side of bookmarks and read marks, and the reader's
bookmark button (*Handover*).

**Status: draft.** *Who does what* and *Bookmarks, Read later and Read* are
agreed. The user's other decisions are under *Decided* (Part 2). Everything else
is proposed. Calls made without the user are marked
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

## Who does what

Settled with the user, 2026-12-23. Each tool has one job:

| Tool | Goes on | It says |
|---|---|---|
| Bookmark | A tree entry | "I want to come back to this text". Long-term: it stays until removed |
| Read later | A tree entry | "I want to get to this next". Marking it *Read* clears it |
| Read | A tree entry | "Done" |
| Highlight | One or more whole paragraphs in a sutta | "This passage matters" |
| Note | A highlight, a tree entry, or nothing | "This is what I think" |

**A tree entry** is anything the tree lists: a sutta, a vagga, a saṃyutta, a
commentary section. Its start and end are the text's own.

## Bookmarks, Read later and Read

- **They mark what the tab shows**, as *Copy link* does. In a tab showing a
  whole vagga, that is the vagga. To mark one sutta in it, open that sutta.
- **One bookmark per entry.** Bookmarking it on two devices makes one, not two.
- **One reading state per entry:** *Read later*, *Read*, or neither. Not a log:
  reading a text again adds nothing. The bookmark is separate, so a text can be
  bookmarked and read.
- **The date a mark was set is kept**, so the sheet can say "read this month".
- **Marks don't spread.** Marking a vagga *Read* lists the vagga, and leaves its
  suttas as they were. Marking both counts both.
- **Nothing in the text or the tree shows them.** The reader's bookmark button
  and the Notes page do.

### In the reader

One button in the floating toolbar, just before ⋮: the standard bookmark icon,
filled when the text is bookmarked. It opens a menu, as the Layout button does.

```
[Layout ▾] [Find] [Top] │ [Commentary] [⏮] [⏭] │ [Bookmark] [⋮]
                                                ┌──────────────┐
                                                │ Bookmark   ✓ │
                                                │ ──────────── │
                                                │ Read later   │
                                                │ Read       ✓ │
                                                └──────────────┘
```

Choosing a ticked row takes the mark off. *Read later* and *Read* replace each
other.

### On the Notes page

Three tabs: *Bookmarks*, *Read later*, *Read*, by name only, with no counts.
Highlights and Notes join them in later phases. Newest first. A row shows the
name, the path and the date. Tapping it opens the text in a new reader tab.

```
 Bookmarks    Read later    Read
 ─────────   ════════════   ────
 මෙත්ත සූත්‍රය                              ( Mark as read )  Remove
 සූත්‍ර පිටකය › කුදුගත් සඟිය › …
 2 hours ago
```

Each tab has its own actions, as text on a computer or tablet and as icons on a
phone:

| Tab | Computer, tablet | Phone |
|---|---|---|
| Bookmarks | *Remove bookmark* | ✕ |
| Read later | *Mark as read*, then *Remove* | the *Read* tick, then ✕ |
| Read | *Clear* | ✕ |

- **They look like what the app has.** *Mark as read* is an outlined button.
  *Remove* and *Clear* are quieter: grey text like *Clear all* in Recent
  searches, and on a phone its small grey ✕.
- ***Clear* resets that one text**, never the whole list.
- **Every action shows a message with *Undo***, which puts the mark back with
  its old date.

## Highlights

- **One or more whole paragraphs in the same sutta.** Never across suttas.
- **Two ways to make one.** A ⋮ menu on each paragraph highlights that
  paragraph. Or select across paragraphs and choose *Highlight*: every
  paragraph the selection touches is highlighted. *Highlight* shows only while
  the selection stays inside one sutta. *(my call)*
- **The ⋮ shows on hover**, so phones don't have it: there it is a long press
  and *Highlight*. *(my call)*
- **This is how a person saves a passage.** Bookmarks don't go on paragraphs.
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

- **The Notes page** (සටහන්), a section of its own in the app: the lists above,
  and a sync line (last synced, changes not yet sent). It keeps the name
  "Notes", as the sheet does.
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
- **Every row shows** the date, the text's name, where it sits in the canon,
  two links (sammaditthi.net and tipitaka.lk) and, for a highlight, the words. If
  both sites ever go away, the words are still there.
- **People can add their own tabs**, charts or colours. The app never touches a
  tab it didn't make. It may rebuild its readable tabs at any time, since they
  hold only formulas.

The Overview, roughly (numbers made up):

```
                    All time   This month
Texts read             42           6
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
- **Phase 1, sync, bookmarks and read marks** (P1, P2): `notes.db`, the
  reader's bookmark button and menu, the Notes page, connecting Google, the
  sheet and the sync with its line on the page. All three marks come together:
  they share the menu, and with bookmarks alone it would have one row.
- **Phase 2, highlights** (P2): the paragraph's ⋮ menu, *Highlight* in the
  selection menu, their tab on the Notes page, the Overview.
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

- **A highlight is one paragraph or several in the same sutta**, never across
  suttas. Any words later, if the data allows it cheaply.
- **A note is never restricted; only where it starts from may be.** A note
  started from a highlight, or from a selection, links that one passage. More
  suttas and passages can be added from the note's own view.
- **Deleting a highlight keeps its note.**
- **Read marks are a state, not a log.** Read later is short-lived. No ticks in
  the tree: the Notes page lists them.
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

By the user, 2026-12-23:

- **Who does what** (Part 1), with bookmarks on tree entries only. Highlights
  save passages.
- **Bookmark and Read later stay two things:** one long-term, one "next".
- **A vagga or saṃyutta can be marked *Read*.** Some are read in one sitting. If
  its suttas are marked too, they simply count again.
- **The marks live in the floating toolbar.** Sutta titles in the text stay
  untouched.
- **The standard bookmark icon**, not a star.
- **Bookmarks, Read later and Read are built together.**
- **The Notes page's actions**, their order and weight, and the wording
  (*Strings*).
- **No counts on the Notes page's tabs.**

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

Highlights and note links point at a place. Bookmarks and read marks need only
the `nodeKey`. One place is:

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

A mark, or a link to a whole sutta, has only its `nodeKey`. If a canon sync
renames the key, see *Still open*.

### Ids

- **Highlights and notes:** a random id each, 12 characters
  (`sheet-sync-design.md`, *Decided*).
- **Bookmarks and read marks:** the entry's `nodeKey`. *(my call)* They are the
  state of an entry, so two devices that mark the same one offline make the same
  record, and removing it on one removes it everywhere.
- A highlight that moves keeps its id.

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
| `_bookmarks` | `created`, `nodeKey`, `canon` | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_reading` | `nodeKey`, `status` (`read` or `later`), `since`, `canon` | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_highlights` | `created`, the place | `date`, `sutta`, `path`, `link`, `tipitaka.lk` |
| `_notes` | `created`, `body`, `labels` (one per line), `canon` | `date`, `title`, `suttas` (one per line), `links` |

- **`date`** is `created`, or `since`, as a sheet date on the clock of the
  device that wrote the row, so formulas can group by month. `created` and
  `since` are milliseconds.
- **`sutta`** is the entry's Pali name in plain letters, as `tree.json` has it.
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
- **Reads in an old tab** go on working while the tables they read still fit.
  Built: when one fails, `NotesDatabase.read` checks the version too, and throws
  `OldTabException` if the file is newer.
- **The screens get one failure for all of these:** `ReloadNeededFailure`, from
  a save and from a list. They show the reload message (*Strings*).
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
- **A log of reads.** Not wanted. One state per entry.
- **Bookmarks on paragraphs too**, as tipitaka.lk's star. Then one paragraph
  could be saved in two ways, as a bookmark or a highlight. tipitaka.lk has no
  highlights, so its star is the only way. Medium splits it as we do: save the
  story, highlight the passage. Lost: saving a passage without colouring it.
- **One mark for Bookmark and Read later**, as Medium's Save. They differ in how
  long they last.
- **Marks on each sutta's title.** The text stays clean instead, and in the
  Saṃyutta and Aṅguttara they would repeat every few lines.
- **The reader's menu on each row of the Notes page.** Each list has one obvious
  action, and a button says it.

## Still open

The sync's: `sheet-sync-design.md`, *Still open*.

- **When to delete the copy made before a migration.** The first sync with
  nothing unsent may come before anyone notices a slip in the migration.
  Keeping the copy until the next migration costs a second copy of the data
  in the file.
- **Renamed nodeKeys.** A rename list (old key to new) from the canon sync would
  fix shared links, marks and saved places together
  (`docs/todo/canon-sources/bjt-sync-regen.md`, step 3). Until then a mark on a
  renamed entry shows its old key: `notes.db` has no name for it, only the sheet
  does. A note's link still has its label.
- **How a highlight looks and is removed**, with phase 2. Mint already
  marks the current search match and the tapped word
  (`docs/todo/theme/highlight-colour-meanings.md`).
- **Where a note starts from**, with phase 3. The user wants a highlight, a tree
  entry, or nothing. Whether a plain selection can still start one (*Add to
  note…*) is not settled. The note editor is not designed either.
- **"How much of each book I've read"** on the Overview needs each book's sutta
  count, which the app could keep in a hidden tab. It also has to say what a
  vagga marked *Read* counts for.
- **The user's go-ahead** on the calls marked *(my call)*.

## Left to the builder

The sync's: `sheet-sync-design.md`, *Left to the builder*.

Highlights:

- **The menu:** `buildSelectionContextMenu` in `reader_selection_handler.dart`,
  shared by all four layouts. *Highlight* replaces its *More* placeholder. Its
  labels are fixed English text today.
- **Which sutta a paragraph is in** is not always the tab's:
  `ReaderUnitResolver.keyAt(contentFileId, page, entry)` names it.
- **`words` is the paragraph from its start**, not the words selected. *Finding
  a place again* compares it with the start of the paragraph.
- **Which paragraphs a selection covers:** wrap each paragraph in a
  `SelectionListener` (Flutter 3.44). Its range also gives the character
  offsets for any-words highlights. Map those from the rendered text to the
  plain text.
- Part-paragraph marks: reuse the in-page search's painting.

Notes:

- **Two parsers of `page.entry`:** `EntryRef.tryParse`
  (`lib/domain/entities/study/text_place.dart`) and `TipitakaLink`'s private
  `_parseEntry` (`packages/wisdom_shared/lib/src/links/tipitaka_link.dart`).
  The second also takes a page alone (`e=12`). Make them one when a note's
  links are read (*A note's text*).

## Handover

**2026-12-24 — the data behind the first screens and the reader's bookmark
button are built, and the Notes page is next.** The design is Part 1,
*Bookmarks, Read later and Read*. What to do is *Start here*, below.

**Built**, on `feat/study-space`, and tested (`sheet-sync-tests.md`, *What is
covered*):

- **The flag:** `kEnableStudySpace` (`lib/core/constants/feature_flags.dart`),
  on in the macOS app and the web dev deploy (`ENABLE_STUDY_SPACE` in
  `scripts/app/web/deploy.sh`). The reader's bookmark button checks it.
- **`notes.db`:** `lib/data/database/notes/`: `notes_database.dart`, its
  tables in `notes_tables.dart` (bookmarks and read marks, schema version 1)
  and the `SyncStore` in `notes_sync_store.dart`. `NotesDatabase.saveEdit`
  stamps and saves every local edit, and `edits` tells the scheduler. `watch`
  reads a list again after every change, the sync's too.
- **The device id and new ids:** `lib/data/sync/device_id*.dart`,
  `record_id.dart`.
- **Bookmarks and read marks:** `Bookmark` and `ReadMark`
  (`lib/domain/entities/study/`), a repository each, and providers in
  `lib/presentation/providers/study_space_provider.dart`. The repositories are
  thin: `NotesRecords` (`notes_records.dart`) holds what they share, and
  highlights can use it. `putBack` is *Undo*: the old date, with a new sync
  stamp.
- **For highlights, not used yet:** `TextPlace` and `EntryRef`, the paragraph
  links in `NotesSheetApi`, and `NotesTable.indexes`.
- **Shared pieces for the screens** (*Start here*): `CategoryTabBar`,
  `RemoveIconButton`, `relativeTime`, `nodePathProvider` and
  `MenuRow.exclusive`.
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
- **A record as a sheet row:** `NotesSheetApi`
  (`lib/data/database/notes/notes_sheet_api.dart`), around `GoogleSheetApi`
  (*Data columns*). Nothing creates it yet. Give it
  `navigationTreeRepositoryProvider` and `linkBaseUrlProvider`. Not
  `tipitakaLinkUrlBuilderProvider`, which hides a tree that can't load behind
  a link that may be wrong, nor `sitePlanProvider`, which keeps its first
  error, so a retry could never work.

**Next:**

1. **The marks and the Notes page:** *Start here*, below.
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

### Start here: the marks and the Notes page

The look and the behaviour are agreed (Part 1, *Bookmarks, Read later and
Read*), and so is the build plan. No Google needed. The data and the shared
pieces are built, and so is the reader's button (1). **Next step: the Notes
page (2).**

**1. The reader**

- **The button:** `ReaderActionToolbar` (`reader_action_buttons.dart`), with
  `DismissibleMenuAnchor` and `MenuRow` as the Layout button. It marks
  `activeNodeKeyProvider`. Icons: `bookmark` / `bookmark_border`, `schedule`,
  `check_circle_outline`. Left out when no text is open.
- **The rows are on or off**, so give `MenuRow` `exclusive: false`: a screen
  reader then says checkbox, not radio button.
- **No *Undo* message here**, since the menu itself undoes it. A failed save
  does show one.
- **On a 360px phone** the full toolbar shrinks to about 84%, by the `FittedBox`
  it already sits in.
- **Change the integration tests in the same step.** On macOS the flag is on, so
  once the reader draws the button they would open the real `notes.db`. Give
  them empty lists of marks wherever they draw the reader.
- **The first run creates the real `notes.db`** on that computer. Until then the
  tables can change in place, still as schema version 1. After it, a change
  needs a migration, or the file deleted by hand.

**2. The Notes page**

- **The section:** `AppSection.notes` and a blank `NotesScreen` exist, hidden.
  Add it to `_navSections` in `app_shell.dart` behind `kEnableStudySpace`. Gate
  the screen itself too, as Home is: the shell builds every section, so an
  ungated one opens `notes.db` where the flag is off.
- **The column** is Home's: centred, at most 720 wide.
- **Shared with the rest of the app:** `CategoryTabBar`, `RemoveIconButton` and
  `relativeTime`. *Remove* and *Clear* use `SearchLinkButton`: move it to
  `widgets/common/` then.
- **Names and paths** come from `nodePathProvider`, in the Content Language. It
  is empty until the tree loads, so the list waits for the tree.
- **A message with *Undo* needs `persist: false`**, or it stays up until tapped.
- **Text or icons:** `ResponsiveUtils.isMobile`.
- **Opening a row:** `openTipitakaLinkProvider`. It also switches to the Reader.
  Every open makes a new tab today
  (`docs/todo/reader/open-in-existing-tab.md`), which is fine for now.
- **A mark whose `nodeKey` this app's canon doesn't know** shows the key as its
  name and doesn't open. *(my call)*

**3. An old web tab:** show the reload message for a `ReloadNeededFailure`, from
a save or a list. Its own `message` is English and names `notes.db`: not for the
screen. A list that fails for any other reason shows *Error loading content*.

#### Strings

| Where | English | Sinhala |
|---|---|---|
| Section, page title | Notes | සටහන් (`navNotes`) |
| Menu row | Bookmark | පිටු සලකුණ |
| The button's tooltip when off | Bookmark | පිටු සලකුණු කරන්න |
| The button's tooltip when on | Bookmarked | පිටු සලකුණු කර ඇත |
| Tab | Bookmarks | පිටු සලකුණු |
| Menu row, tab | Read later | පසුව කියවීමට |
| Menu row, tab | Read | කියවා අවසන් |
| Bookmarks button | Remove bookmark | පිටු සලකුණ ඉවත් කරන්න |
| Read later buttons | Mark as read, Remove | කියවා අවසන්, ඉවත් කරන්න |
| Read button | Clear | ඉවත් කරන්න (`clear`) |
| Phone ✕, Bookmarks | Remove from bookmarks | පිටු සලකුණුවලින් ඉවත් කරන්න |
| Phone ✕, Read later | Remove from Read later | පසුව කියවීමට ලැයිස්තුවෙන් ඉවත් කරන්න |
| Phone ✕, Read | Remove from Read | කියවා අවසන් ලැයිස්තුවෙන් ඉවත් කරන්න |
| Every message's button | Undo | පෙර පරිදි |
| Message | Bookmark removed | පිටු සලකුණ ඉවත් විය |
| Message | Marked as read | කියවා අවසන් ලෙස සලකුණු විය |
| Message | Removed from Read later | පසුව කියවීමට ලැයිස්තුවෙන් ඉවත් විය |
| Message | Removed from Read | කියවා අවසන් ලැයිස්තුවෙන් ඉවත් විය |
| Empty Bookmarks | No bookmarks yet | තවම පිටු සලකුණු නොමැත |
| Empty Read later | Nothing to read later yet | පසුව කියවීමට තවම කිසිවක් නොමැත |
| Empty Read | Nothing marked as read yet | කියවා අවසන් ලෙස සලකුණු කළ කිසිවක් තවම නොමැත |
| Under each empty list | Use the bookmark button while reading | කියවන විට පිටු සලකුණු බොත්තම භාවිතා කරන්න |
| Failed save | Couldn't save. Try again. | සුරැකීමට නොහැකි විය. නැවත උත්සාහ කරන්න. |
| Failed list | Error loading content | අන්තර්ගතය පූරණය කිරීමේ දෝෂයකි (`errorLoadingContent`) |
| Old web tab | The app was updated in another tab. Reload this page to continue. | වෙනත් ටැබයක යෙදුම යාවත්කාලීන වී ඇත. ඉදිරියට යාමට මෙම පිටුව නැවත පූරණය කරන්න. |

- The phone's ✕ labels are for long press and screen readers, worded as
  `removeRecentSearch`. Shown to the user, who had no changes.
- **Always ඉවත් කරන්න, never මකන්න**, as in Recent searches.
- **Undo is the user's own word.** They agreed to the rest on 2026-12-23, and to
  the button's two tooltips and the failed list's text on 2026-12-24.

**Done when**, on macOS: a sutta and a vagga can be bookmarked, marked *Read
later* and *Read*, and cleared, from the reader and from the Notes page; *Undo*
puts a row back where it was; the button and the lists follow at once and
survive a restart; tapping a row opens the text; it holds in light and dark, at
phone width, and in both languages; and nothing shows with the flag off.
