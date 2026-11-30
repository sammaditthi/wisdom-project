# Pali chanting audio

**Status (2026-11-30):** DesignReady. Nothing built or downloaded yet. Stage 1
(put the recordings on our own R2) starts with a check for new recordings and
the download; its upload waits for tipitaka.lk's answer to the permission
email. Stage 2 (play them in the app) gets its own design. This replaces
Phase 1 of the [TTS plan](tipitaka-tts-implementation-plan.md).

## What and why

Readers listen to the Pali being chanted, paragraph by paragraph, and the
reader follows along. The recordings are tipitaka.lk's: a thero chanting the
Buddha Jayanti text. They are human recordings, not TTS.

We host our own copy. tipitaka.lk's server is theirs, so the app never streams
from it.

Listening needs the Internet at first. Later, a reader may download a
recording to listen offline.

## Goals

- Every recording we host plays from its URL on our own Cloudflare R2, seeks
  quickly, and works in the web app too.
- Stay inside R2's free tier. Nothing paid.

**Not now:** the Abhidhamma (no room, see *Approaches*), offline downloads,
Sinhala audio (TTS plan), audio on the static site.

**Never:** paying for storage, changing the recordings (no re-encoding),
streaming from tipitaka.lk's server.

## How tipitaka.lk's audio works (2026-11)

Moved here from `how-audio-works.txt` in the tipitaka.lk-ios folder, which
describes their 2024 code. Today's code is `web/src/stores/audio.ts` in
tipitaka.lk.

- **Recordings:** `<label>.m4a`, one long file per stretch of a book
  (`sn-1-8` runs 1 h 48 min). AAC, mono, 22 kHz, about 24 kbps. The 490 on
  the SSD all have their index at the front, so a player can start mid-file
  with byte-range requests.
- **File map:** `file-map.json` (ours: `assets/data/file-map.json`, synced
  from tipitaka.lk) lists each text file's recordings in order, e.g.
  `"sn-1-7": ["sn-1-7", "sn-1-8", "sn-1-11"]`. Each recording belongs to one
  text file.
- **Chanted paragraphs:** a text file's Pali entries, all pages in order,
  minus those with `noAudio: true` (titles and notes the thero doesn't chant).
  tipitaka.lk keeps these flags in step with the recordings; they reach us
  with the canon sync.
- **Timing file** `<label>.json`, since 2026-10:

  ```json
  {"v": 2, "tok": "v1", "audio": "sn-1-8.m4a", "dur": 6472.74,
   "entries": [{"ph": "589f378d041f", "s": 414801, "e": 417341,
                "t": "1:14-68,2:82-92,3:118-172,…"}]}
  ```

  One entry per chanted paragraph, in recording order. `ph` is the first 12
  hex digits of the SHA-1 of the paragraph's Pali `text`, exactly as stored.
  `s` and `e` are start and end, in hundredths of a second. `t`, on most
  paragraphs, holds word timings `<word>:<start>-<end>`, in hundredths of a
  second from `s`; word numbers follow their `shared/tokenize.ts` (v1). An
  entry with `e <= s` has no audio.
- **Matching:** walk the chanted paragraphs and the recordings' entries side
  by side, comparing `ph`. Equal: a pair. Different: look up to 20 ahead on
  each side and skip to the nearer match. No match either way: one changed
  paragraph, still a pair, but without word timings (their `matchEntries`).
  Never look `ph` up in a table: a repeated refrain has the same `ph` every
  time.
- **Old timing file** `<label>.txt`: `start⇥end⇥n`, where `n` is the n-th
  chanted paragraph of the text file (whole numbers only). Every later
  paragraph shifts when one is added or a flag changes; the 2023 copies
  already miss in 3 of 113 text files (by paragraph count, 2026-11-29). Used
  only when a recording has no `.json`.
- **Playback:** set the source to the paragraph's recording, seek to `s`,
  play. As it plays, the highlighted paragraph is the first one whose end
  hasn't passed. Silence between paragraphs is cut to 0.2 s. Previous and next
  move by paragraph, and the speed can change.

**Worked example (checked 2026-11-30):** SN 1.9.1.14, Padumapuppha. Text file
`sn-1-7`, page 364, entry 6, "234. එවං මෙ සුතං…", `ph 589f378d041f` →
recording `sn-1-8`, 4148.01–4173.41 s (1:09:08), with word timings.

## What there is (measured 2026-11-29)

tipitaka.lk's latest file map lists 833 recordings, about 10.8 GB.

| Part | Recordings | Size |
|---|---|---|
| DN, MN, SN, AN | 294 | 4.0 GB |
| Vinaya | 141 | 1.5 GB |
| Khuddaka | 191 | ~2.5 GB |
| Abhidhamma | 207 | ~2.9 GB |

`~` = estimated from a sample. 490 of them, from 2023, are on the user's SSD
in `/Volumes/Anigha_SSD/Dev-Ext/tipitaka-audio-files` with their 2023 `.txt`
files: the same sizes as tipitaka.lk's (10 checked). The other 343 and every
`.json` are only on tipitaka.lk's server, `https://cdn.tipitaka.lk/bjt-audio/`.
They are still adding: all 343 came between 2026-11-04 and 2026-11-29, and
part of the Dhammasaṅgaṇī isn't recorded yet.

**Permission:** the Foundation's December 2025 email covers "the audio and its
metadata" (ROADMAP, *Permissions in hand*). The new recordings and the timing
files came later, so the user is asking them again. Their licence covers the
text, not the audio.

**Their audio commits:**
[word timings](https://github.com/pathnirvana/tipitaka.lk/commit/9867160575f459047a1e1d40027920eb41176be6) (10-17),
[Khuddaka](https://github.com/pathnirvana/tipitaka.lk/commit/5141fd882a027dbc6ca23dd302074a7d9426ba6d) (11-04),
[moved to cdn.tipitaka.lk](https://github.com/pathnirvana/tipitaka.lk/commit/7a69bb839702408032c69177202986b782115b7e) (11-22),
[Abhidhamma 1](https://github.com/pathnirvana/tipitaka.lk/commit/9af13929a07ba9e610b6201769538eee9e24c4e6) (11-24),
[Abhidhamma 2](https://github.com/pathnirvana/tipitaka.lk/commit/4b694e35ce78d1e0b8217487fd7b78245a00ee23) (11-25),
[Khuddaka flags](https://github.com/pathnirvana/tipitaka.lk/commit/877043ab9097da786db8985427d5b2d9b24342fa) (11-27),
[re-chants](https://github.com/pathnirvana/tipitaka.lk/commit/c6c7fa83c159564e091e8913dd16f8297582563e) (11-29).

## Approaches

R2 is free up to 10 GB per account. The 833 recordings alone are about
10.8 GB, and the prod account also holds the databases.

- **A. Everything but the Abhidhamma, on prod. Picked (user, 2026-11-30).**
  About 7.9 GB, leaving about 2 GB for database versions. The files stay as
  they are. The Abhidhamma waits for room.
- **B. Smaller files for everything.** All 833 fit in about 7 GB, but they
  sound worse and it changes their recordings.
- **C. The Abhidhamma on the dev account's R2.** Fine to do later (user,
  2026-11-30; billing is on there).
- **D. Stream from tipitaka.lk's server.** Ruled out: it's theirs.

A new bucket rather than a folder in `wisdom-databases` *(my call)*: a database
file is never replaced and is cached for a year, while a timing file is
replaced whenever tipitaka.lk re-aligns. Separate rules, and `db.` is the
wrong name for audio.

## Stage 1: host the recordings

### What goes up

- Every recording in tipitaka.lk's latest file map (step 1) whose label
  doesn't start with `ap-`
  (the Abhidhamma; `kn-ap-…` is the Apadāna and stays): 626 on 2026-11-29,
  435 from the SSD and 191 to download.
- Each one's `<label>.json`. A recording without one gets tipitaka.lk's
  current `<label>.txt` instead, not the 2023 copy (every one checked so far
  has a `.json`).
- Bucket `wisdom-audio`, prod account, served at
  `https://audio.sammaditthi.net/`. Keys `pali/<label>.m4a`,
  `pali/<label>.json`: their labels unchanged, so the file map names them.
- `.m4a`: `Content-Type: audio/mp4`, `Cache-Control: public, max-age=2592000`
  (30 days). `.json`: `application/json`, `public, max-age=86400` (a day: a
  re-alignment replaces it). `.txt`: `text/plain; charset=utf-8`, a day.
  *(My calls.)*

**Order:** steps 1 and 2 can run any time. Steps 3 and 4 wait for
tipitaka.lk's answer, because uploading publishes the files.

### 1. Check for new recordings

When the work actually starts: `git pull --ff-only` the read-only mirror
(`~/Desktop/Dev/tipitaka.lk-readonly`, unsandboxed), note its commit, and take
its `public/static/data/file-map.json` as the list. Compare it with *What goes
up*, take any new recordings too, and redo the storage sums.

### 2. Download (shell, once)

A throwaway loop, one file at a time, into the SSD folder beside the 2023
files, overwriting no `.m4a` or `.txt`:

- each listed recording not already there, from
  `https://cdn.tipitaka.lk/bjt-audio/<label>.m4a`;
- every listed recording's `<label>.json`, fresh on every run: a
  re-alignment replaces it.

Check each file's size against the server's `Content-Length`, and that
`afinfo` opens each new `.m4a` and says `optimized` (index at the front). If
one isn't, stop and ask: the fix (`ffmpeg -i in.m4a -c copy -movflags
+faststart out.m4a`) moves the index without re-encoding, but it still
changes their file. It writes to the external drive, so it runs outside the
sandbox.

### 3. Dashboard (user, once, ops account)

1. R2 → Create bucket `wisdom-audio`, location hint *Asia-Pacific* (most
   listeners are in Sri Lanka).
2. wisdom-audio → Settings → Custom Domains → Add → `audio.sammaditthi.net`.
   Wait for *Active*. Not `r2.dev`: it is rate-limited.
3. wisdom-audio → Settings → CORS Policy → Add:

   ```json
   [
     {
       "AllowedOrigins": ["*"],
       "AllowedMethods": ["GET", "HEAD"],
       "AllowedHeaders": ["Range"],
       "MaxAgeSeconds": 86400
     }
   ]
   ```

4. sammaditthi.net → Rules → Create rule → **Response** Header Transform
   Rule: `(http.host eq "audio.sammaditthi.net")`, set static
   `Access-Control-Allow-Origin` = `*` and `Cross-Origin-Resource-Policy` =
   `cross-origin`. The first is the same fix as on `db.`
   (`scripts/app/web/README.md`, step 5). The second is for the web app: it is
   cross-origin isolated (`web/_headers`), and then audio from another site
   plays only if its response allows it.
5. sammaditthi.net → Caching → Cache Rules → Create rule:
   `(http.host eq "audio.sammaditthi.net")`, *Eligible for cache*, Edge TTL
   left as is so each file's own `Cache-Control` rules. Cloudflare caches by
   file extension, and `.m4a` and `.json` aren't on its list (`db.`'s `.gz`
   is); without this rule every request goes to R2.

The ops token already writes to every R2 bucket in the account.

### 4. Upload (shell, once)

`source scripts/lib/common.sh && use_cloudflare prod`, then for each file:

```bash
"$WRANGLER" r2 object put "wisdom-audio/pali/$NAME" --remote \
  --file="$DIR/$NAME" --content-type="$TYPE" --cache-control="$CACHE"
```

Skip a file whose public URL already answers 200 with the same size, so a
broken run can just run again. No script in the repo: this runs once, and
again only when tipitaka.lk adds recordings.

### Done when

- Every listed file answers 200 at `https://audio.sammaditthi.net/pali/…`,
  with the right size.
- `Range: bytes=0-1023` on a recording answers 206, with
  `Accept-Ranges: bytes`, `Content-Type: audio/mp4`,
  `Access-Control-Allow-Origin: *` and
  `Cross-Origin-Resource-Policy: cross-origin`.
- A second request for the same recording answers `cf-cache-status: HIT`.
- `https://audio.sammaditthi.net/pali/sn-1-8.m4a#t=4148` starts at
  "234. එවං මෙ සුතං…" in Safari and in Chrome.
- The R2 dashboard shows the account under 10 GB.

### Handover

- [ ] 1. New recordings checked (mirror commit: …)
- [ ] 2. Downloaded
- [ ] Permission answer in hand
- [ ] 3. Dashboard steps done
- [ ] 4. Uploaded, checks pass

## Stage 2: play in the app (outline)

Its own design, later. What it must respect:

- **Sync the canon first** (`scripts/bjt-sync-regen/sync-regen.sh`), so our
  text, `file-map.json` and `noAudio` flags match the recordings. Ours date
  from 2026-10-17 and list only the 490 old recordings.
- **Offer only what we host.** The file map lists the Abhidhamma too.
- **Match by `ph`**, as above. `noAudio` is already in `bjt.db`'s page text
  (`tools/bjt-populate.js` stores each page side whole), but the app's entry
  model drops it.
- **Internet only.** Offline, say so plainly.
- **All six platforms**, and the web app's cross-origin isolation (step 3.4
  covers it).
- **Credit** the recordings in Anumodanā, the way tipitaka.lk asks.
- tipitaka.lk's player is a good model: play from a paragraph, follow the
  chanted paragraph, previous and next, pause, speed.

## Later

- The Abhidhamma: when there's room, or on the dev account's R2.
- Download a recording to listen offline, at the reader's choice.
- Word-by-word highlighting from `t`.
- Sinhala audio: the [TTS plan](tipitaka-tts-implementation-plan.md); the dev
  account's R2 if prod is full.
- `t` might also give "hear a Pali word" (the TTS plan assumed a word can't be
  cut from chanting).
