# Roadmap

Last reviewed: 2026-11-29

The direction of The Wisdom Project: the Sammaditthi app, the sammaditthi.net
static site and Research. Past releases are in [CHANGELOG.md](CHANGELOG.md).
This file replaces the Google Doc "The Wisdom Project – Requirements Document",
which is frozen.

**Goal:** one calm, trustworthy place to read, study and come back to every
day: the Pali Canon, its commentaries and later texts, in Pali and Sinhala, on
every device, online or off.

## How this doc works

- One row per feature, each a few weeks to a few months of work. Small fixes,
  refactors and backlogs live only in [`docs/todo/`](docs/todo/).
- Each row moves through three stages:
  - **Idea**: wanted, not designed yet. A doc link means design has started.
  - **DesignReady**: the design is done, and its doc in `docs/todo/<area>/` is
    ready to build or being built.
  - **Shipped**: released. The row moves to its area's *Shipped* line and the
    doc to `docs/done/`. A feature still behind a flag goes on the line with
    a *(flag: who has it)* tag, and its doc stays in `docs/todo/` until the
    tag drops.
- *Now* names the few big things that matter most. Change it at a review,
  not with each commit.
- How far a row has got: the status line at the top of its todo doc. Built
  but not released yet: `## Unreleased` in [CHANGELOG.md](CHANGELOG.md).
- A new idea, yours or a user's, gets a row here as **Idea**. A small one can
  skip the row and go straight to a todo doc.
- Within an area, higher rows come sooner.
- Review this file at each release and update *Last reviewed*.

## Now

1. First phone releases: Android, then iOS
2. Study space, bookmarks first
3. Dark theme

## Who it's for

- **reader**: lay readers and practitioners. Daily inspiration, easy reading,
  simple tools, an app that's a joy to use.
- **scholar**: monks, scholars and translators. Deep search, commentaries,
  dictionaries, comparing editions, offline study.

## Principles

- **Offline first.** Everything works offline except what clearly needs the
  network (Research, sync). Mobile ships with the canon bundled.
- **Your data is yours.** Nothing is collected without need. Notes live on the
  device and in the user's own Google Sheet.
- **Every platform, one codebase.** iOS, Android, web, macOS and Windows behave
  the same, and Sinhala text renders the same everywhere.
- **Fast.** Search and moving around the canon feel instant.
- **Room to grow.** New editions and translations fit without restructuring
  ([multi-edition decision](docs/decisions/multi_edition_architecture.md)).
- **Calm.** A minimal look, light animation, Google's Material icons, a light
  and a dark theme.
- **Easy to read.** Clear fonts, adjustable text size, strong contrast, and
  screen readers work.
- **Sinhala and English** UI from the start, with room for more languages.
- **Licences respected.** Sources credited on the Anumodanā page.
- **Tested.** Each product has its own tests, and the full suite runs before
  every release. From time to time: performance and security checks, and a
  cleanup and refactor of the code.

How it's built: [CLAUDE.md](CLAUDE.md) and [`docs/decisions/`](docs/decisions/).

---

## Platforms

Shipped: web app at app.sammaditthi.net · static site at sammaditthi.net ·
web app starts with no connection after one visit · a two-command release
([how-to-release](docs/general/how-to-release.md))

Hosting is on Cloudflare. If that ever stops suiting us (a price rise, say),
GitHub Pages is the fallback: `sammaditthi` is already our GitHub org.

| What | For | Stage | Doc |
|---|---|---|---|
| First Android release | both | DesignReady | [plan](docs/todo/mobile-release/first-android-release.md) |
| First iOS release | both | DesignReady | [plan](docs/todo/mobile-release/first-ios-release.md) |

## Search

Shipped: find a sutta by name, by a word in its text, or by a reference like
SN 15:3 · type in Sinhala or Singlish · Pitaka chips and Refine by section or
language ·
several words near each other, exact or prefix · find in page · recent searches ·
counts per result type

| What | For | Stage | Doc |
|---|---|---|---|
| Hits grouped and ranked by sutta, then Show more | both | DesignReady | [plan](docs/todo/search/search-hits-by-sutta-and-in-page-search-plan.md), [show more](docs/todo/search/search-results-show-more-plan.md) |
| Search by printed page or book number | scholar | Idea | |
| Search operators such as `"exact" -dn` ([like SuttaCentral](https://suttacentral.net/search-filter?lang=en)) | scholar | Idea | |
| Suggestions before typing: related suttas for the next read | reader | Idea | |
| Browse suttas by topic | reader | Idea | |

## Reader

Shipped: browse the canon in a tree · tabs that keep their place · four
layouts (side by side, stacked, Pali only, Sinhala only) · previous and next
text · jump to the commentary and back · breadcrumb and Copy path · copy the
Pali or the Sinhala on its own · printed page numbers · text size · the
toolbar hides while reading · hide the navigation rail · resizable panes ·
keyboard shortcuts

| What | For | Stage | Doc |
|---|---|---|---|
| Drag tabs to reorder them | both | DesignReady | [plan](docs/todo/reader/tab-ids-and-drag-to-reorder.md) |
| Pinch to zoom | reader | DesignReady | [plan](docs/todo/reader/pinch-to-zoom.md) |
| On phones, all the chrome hides while reading | reader | DesignReady | [plan](docs/todo/reader/phone-chrome-auto-hide.md) |
| True full screen: the system and browser bars hide too | reader | Idea | [notes](docs/done/reader/focus-mode.md) |
| Opening a sutta that's already open goes to its tab | both | Idea | [stub](docs/todo/reader/open-in-existing-tab.md) |
| Expand or collapse පෙය්‍යාල repetitions (needs research) | both | Idea | |
| A short summary of each sutta | reader | Idea | |
| Scanned BJT pages beside the Tipiṭaka text (later: scans of the commentaries and ṭīkā too) | scholar | Idea | |

## Editions and sources

Shipped: the Buddha Jayanti Tipiṭaka in Pali and Sinhala, and its commentaries · the
Visuddhimagga in Pali and Sinhala · Open on SuttaCentral · the canon text
synced from tipitaka.lk by one script

| What | For | Stage | Doc |
|---|---|---|---|
| Open the simple-Sinhala sutta on Mahamevnawa | reader | DesignReady | [plan](docs/todo/canon-sources/mahamevnawa-link-mapping.md) |
| SuttaCentral text in the second pane, or as the main edition | scholar | Idea | |
| Pali in other scripts (Roman and others) | scholar | Idea | [language axes](docs/done/language/app_language_and_content_language_plan.md) |
| Ṭīkā (sub-commentaries) in Pali and Sinhala (a Sinhala translation exists) | scholar | Idea | |
| More editions: PTS, Pitaka.lk | scholar | Idea | |
| Grammar texts: කච්චායනබ්‍යාකරණං, මොග්ගල්ලාන පඤ්චිකා ටීකා | scholar | Idea | |

## Dictionary

Shipped: DPD and other Pali dictionaries in English and Sinhala · tap a word
or search on its own · filter dictionaries · exact and prefix · Read more

| What | For | Stage | Doc |
|---|---|---|---|
| Know which dictionary version is in use, and refresh it | both | DesignReady | [plan](docs/todo/dictionary/dpd-provenance-and-refresh.md) |
| A Sinhala dictionary for Sinhala words (Arutha.lk) | reader | Idea | |

## Study space

All of it lives on the device and in the user's own Google Sheet, in one
study screen. The rows are the [design](docs/todo/notes/study-space-design.md)'s
phases.

| What | For | Stage | Doc |
|---|---|---|---|
| Bookmarks on a sutta or a paragraph, with the sync | both | Idea | [design](docs/todo/notes/study-space-design.md) |
| Read / Read later, and highlights | both | Idea | same design, [highlight colours](docs/todo/theme/highlight-colour-meanings.md) |
| Notes and labels | both | Idea | same design |
| Filter search by your own labels | both | Idea | |
| Reading goals and progress | reader | Idea | |

## Daily and Home

Shipped: Home with a Today card showing dawn, midday and the next uposatha
*(flag: testers only, `kEnableHome`; open items in the
[plan](docs/todo/vinaya-times/vinaya-times-today-card-on-home.md))*

| What | For | Stage | Doc |
|---|---|---|---|
| Today card: weather and city search | reader | DesignReady | [plan](docs/todo/home/today-card-weather-and-city-search.md) |
| Daily passage: on Home, as a morning notification, as a widget | reader | Idea | |
| Home: pick up where you left off, reading progress | reader | Idea | |
| A daily Dhamma talk (YouTube) in the user's language | reader | Idea | |
| Vinaya extras: the vassāna season, reminders with a note | scholar | Idea | |

## Audio

| What | For | Stage | Doc |
|---|---|---|---|
| Pali chanting (tipitaka.lk recordings) by section or whole sutta, with a timer (the timer isn't in the plan yet) | reader | DesignReady | [plan](docs/todo/audio/tipitaka-tts-implementation-plan.md) |
| Hear a Pali word in the dictionary | scholar | DesignReady | same plan |
| Sinhala audio: the translation read aloud, from files built once with a TTS model | reader | DesignReady | same plan |
| A standard Pirith playlist | reader | Idea | |

## Sharing

Shipped: copy paragraphs · Copy link · Copy path · links like
`/tipitaka/<nodeKey>` open the text · on the web, Open as HTML page opens the
static site's page

| What | For | Stage | Doc |
|---|---|---|---|
| Share… with the system share sheet, and links to a paragraph or a layout | both | DesignReady | [plan](docs/todo/web-strategy/deep-linking-and-shareable-urls.md) |
| Share the daily passage | reader | Idea | |
| Quote images for posts | reader | Idea | |

## Research

Shipped: ask a question, get an answer cited to SuttaCentral · several chats ·
fast or thinking · tap a citation to open the text

| What | For | Stage | Doc |
|---|---|---|---|
| Stop a question mid-answer | both | DesignReady | [plan](docs/todo/research/stop-in-flight-research-question-plan.md) |
| Answers from BJT too, the user picks | both | Idea | [open items](docs/todo/research/next_gen_research_server.md) |

## App and settings

Shipped: a Settings dialog, with quick reader settings a click away · a light
theme · Sinhala and English UI · titles in Pali or Sinhala (Content language) ·
three Pali letter switches: standard ligatures, special letters, touching ·
Anumodanā credits

| What | For | Stage | Doc |
|---|---|---|---|
| Feedback form | both | DesignReady | [plan](docs/todo/settings/feedback-form.md) |
| Dark theme (warm near-black) | both | DesignReady | [spec](docs/todo/theme/warm-dark-theme.md) |
| New emblem | both | Idea | [notes](docs/todo/brand/new-emblem.md) |
| First-run welcome | reader | Idea | |
| Help: tips and tricks | reader | Idea | |
| A list of abbreviations | scholar | Idea | |
| Show when offline; tell the user a new version is out | both | Idea | |

## Static site

Shipped: a light page per sutta for search engines, AI and slow connections ·
four layouts · works with JavaScript off · search by sutta name · printed page
numbers · a Read in the app link

| What | For | Stage | Doc |
|---|---|---|---|
| Footnotes | reader | DesignReady | [backlog, C6](docs/todo/web-strategy/static-site-backlog.md) |
| Singlish typing in the site's search | reader | DesignReady | [plan](docs/todo/search/singlish-typing-on-the-static-site.md) |

---

## Someday

Not planned. Kept so the ideas aren't lost.

- Diagrams for the Abhidhamma, the commentaries and the Visuddhimagga
- Desktop apps (macOS, Windows) in the stores. The web app covers desktop for
  now.
- A kids' app ("Tipitaka Kids"): illustrated Jātaka stories, narration, simple
  summaries
- A Chrome extension for quick lookups while browsing
- A light Dhammapada app in many languages
- A Pali learning app for monastics
- A meditation timer
- A list of Dhamma books and publications

## Undecided

Wanted, but waiting on a decision.

- "Most read" suggestions in search. They need usage data, which pulls
  against *Your data is yours*.

## Open questions and tasks

- Licences for showing SuttaCentral or Mahamevnawa text inside the app.
- Tell DPD the app uses their dictionary.

## Permissions in hand

From the Path to Nirvana Foundation (tipitaka.lk), by email, December 2025:
the dictionary and search databases, the audio and its metadata, the BJT
scans, the Dhammapada pictures without watermark (link received), the rest of
the Arutha.lk dictionary data if needed, and the Sinhala TTS dataset.
