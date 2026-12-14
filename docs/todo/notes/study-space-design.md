# Study space: bookmarks, read marks, highlights and notes — design

Started 2026-11-15 as the sync design. Rewritten 2026-11-17 to cover the whole
study space. The sync moved to its own doc, `sheet-sync-design.md`, on
2026-12-14. Built so far: the generic sync pass only.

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

Read by book:  දික් සඟිය 9 · මැදුම් සඟිය 21 · සංයුත්ත නිකාය 12
```

The Highlights tab, roughly:

| Date | Sutta | Book | Words | Links |
|---|---|---|---|---|
| 2026-11-17 | බ්‍රහ්මජාල සූත්‍රය | දික් සඟිය | එවං මෙ සුතං… | sammaditthi.net · tipitaka.lk |

## Phases

The requirements' priorities in brackets.

- **Before phase 1:** spike S2, once the Google Cloud project exists. Not a
  hard stop: it has a fallback. S3, Windows sign-in, can wait (the user,
  2026-12-13; `sheet-sync-design.md`, *Still open*).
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

- **Only the newest copy of `notes.db` from before a migration is kept**
  (*A new app version changes `notes.db`'s tables*).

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
  `bjt-…` and `dict-…`.
- **In the OS backup** (iCloud device backup, Android Auto Backup), so a lost
  phone is survivable even without Google. The content databases stay out:
  they download again (ADR-003).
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
| `words` | The passage's words, cut at 500 characters. *(my call)* | `එවං මෙ සුතං…` |
| `canon` | The canon text version the place was last checked against: `synced_on` from `scripts/bjt-sync-regen/bjt-provenance.json`. | `2026-10-19` |

- **Why the words.** BJT has no fixed paragraph ids (ours, `segmentId`, are
  counted when a file loads), and a canon sync can shift `page.entry`.
  tipitaka.lk hit the same problem, and its bookmarks keep the paragraph's
  text. The words also make the sheet readable on its own.
- **Any words later**, with no new column: `from` and `to` take a character
  offset, as in `0.6:37`. Such a mark shows on the `lang` side only.
- **Other editions later.** A blank edition means BJT. A later edition adds an
  `edition` column, and its `from` and `to` hold its own ids (SuttaCentral's
  segment ids).
- **The app has to ship the canon version.** Today `bjt-provenance.json` only
  sits next to the sync script.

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
| `_bookmarks` | `created`, the place without `to` | `sutta`, `path`, `book`, `link`, `tipitaka.lk` |
| `_reading` | `nodeKey`, `status` (`read` or `later`), `since`, `canon` | `sutta`, `path`, `book`, `link`, `tipitaka.lk` |
| `_highlights` | `created`, the place | `sutta`, `path`, `book`, `link`, `tipitaka.lk` |
| `_notes` | `created`, `body`, `labels` (one per line), `canon` | `title`, `suttas` (one per line), `links` |

- **Dates people read** (`created`, `since`) are real sheet dates, so formulas
  can group them by month.
- **`book`** is the nikāya or book the sutta belongs to, for "read by book".
  **`path`** is the tree path above the sutta.
- **The readable tabs** are `QUERY` or `FILTER` formulas over these columns
  that skip blank and deleted rows.

### Links

- **`link`:** `https://sammaditthi.net/tipitaka/<key>?e=<from>`, built with
  `SitePlan.servingLink`, which adds `#<leaf>` for a folded leaf. The public
  site opens the sutta. The app, once app links are live, opens the paragraph
  (`docs/todo/web-strategy/deep-linking-and-shareable-urls.md`).
- **`tipitaka.lk`:** `https://tipitaka.lk/<nodeKey>/<page>-<entry>/<pali|sinh>`,
  or `https://tipitaka.lk/<nodeKey>` for a sutta. It doesn't depend on this
  project.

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
- **So the file is copied aside before a migration runs.** The copy is deleted
  after the first sync that leaves nothing unsent. Only the newest copy is
  kept: making one deletes the older, so a device that never connects Google
  keeps one copy, not one per update.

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

- **Web, two tabs writing `notes.db`.** The content databases open with drift's
  `opfsLocks` mode. Check that it is safe for writes from two tabs; if not,
  pick another mode or let one tab own the writes.
- **When to delete the copy made before a migration.** The first sync with
  nothing unsent may come before anyone notices a slip in the migration.
  Keeping the copy until the next migration costs one file.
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
