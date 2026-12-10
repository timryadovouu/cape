# Changelog

All notable changes to Cape are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and the project aims to follow
[Semantic Versioning](https://semver.org/).

## [0.7.0] — 2026-12-11

### Added
- **Secure Mode** — while it's on, copies work as usual, but the buffer doesn't
  keep them. Turn it on and off with its shortcut (record one in Settings ›
  Tools › Shortcuts) or the padlock in the Buffer tab, between Finder and *Clear
  day*. As it switches, a coral padlock slides out left of the brow — its
  shackle drops in and snaps shut, or lifts and swings open, like Face ID's —
  and a strip below says *Secure Mode* with **enabled** on a green tag or
  **disabled** on a red one. Nothing stays on the brow: the first copy from
  another app after you turn it on (or after a launch) brings the same padlock
  and strip once, and a click on the strip turns it off. Cape's own copies —
  dictation, the eyedropper, Get my IP, a task's title — go by quietly. It stays
  on across launches, and turning it off doesn't save what's on the clipboard
  at that moment.
- **Settings › Media** — music on one page, named like the tab (*Музыка* in
  Russian). **Media in Cape** is the tab's own switch: off, Cape doesn't ask
  Spotify or cmus anything — no island on the brow, no tab — while F7–F9 still
  reach cmus when it runs (play / pause, next, previous; Control Center then
  shows just "cmus"). **Click the island to play or pause** is on by default;
  off, a click on the island opens Media. The island's *Equalizer / Album
  cover* and *Open Media when hovering* moved here from Settings › Notch.
- **The name of a new track** — on by default (Settings › Media). When the
  next track starts, its cover, title and artist drop down under the brow for
  3 seconds; the strip stays while the cursor is on it, and a click opens
  Media. Pausing, resuming and launching Cape don't show it.
- **Cape in ⌘Tab while Settings is open** — the Settings window makes Cape a
  regular app, with the icon picked in Settings › General, in ⌘Tab and the
  Dock; close it (⌘W or the red button) and Cape is back in the notch only.

### Changed
- **Resting on the music island no longer opens Media** — a click still plays
  or pauses. Hovering to open is now off by default; turn it back on in
  Settings › Media.
- **Dictation always flashes the coral clip** — the text is on the clipboard,
  ready to paste. The flash used to come from the buffer saving the text, so
  there was none in Secure Mode or when the same text was dictated twice.
- The *Music island* tip says *Media*, like the tab, and points to Settings ›
  Media. The *Buffer* tip and the tour's Buffer step mention Secure Mode.

### Fixed
- **Switching the Media tab off turns the music off** — the island used to stay
  on the brow (without answering clicks), and Cape kept asking Spotify and cmus
  what was playing.
- **Spotify shows up as soon as it opens** — since 0.6.1 its island could take
  30–40 seconds to appear: Spotify answers nothing while it loads, and the
  "paused" notice for the track it brings back no longer sent a query, so Cape
  waited for its slow paused-time check. For 20 seconds after Spotify opens,
  Cape now asks every 2 seconds until it shows.
- **A seek in Spotify shows in the Media tab** — Spotify announces play, pause
  and a new track, but not a jump within the track (dragging its bar, or ⏮ back
  to the start), so Cape's progress bar kept running from the old spot until the
  next check, 15 seconds later or at a pause. Now the Media tab asks Spotify as
  it opens and every 10 seconds while it's on screen.

## [0.6.1] — 2026-11-19

### Changed
- **Settings › Tools is one table** — each tool once, with two checkboxes:
  **On / off** (does it work at all — off, it never runs and its shortcut does
  nothing) and **In the notch** (does it have a tile on the Tools page). It
  replaces the two lists of the same six names one under the other. *In the
  notch* is greyed while a tool is off; the mouse wheel and QR keep it, since
  their tile is how you turn them back on.

### Fixed
- **Quitting Spotify no longer brings it back** — with cmus playing, ⌘Q in
  Spotify could reopen it, sometimes twice. Spotify announces a change as it
  quits, and Cape asked it what was playing; the question arrived after it had
  gone, and macOS relaunched it to answer. Now a pause is read from Spotify's own
  notice, and after it stops Cape leaves it alone for a few seconds.

## [0.6.0] — 2026-11-19

### Added
- **Get my IP** — a new tool: the flag, the country (in the app's language) and
  your public IP. From its shortcut it drops a strip under the notch for 4
  seconds; on the Tools page the answer shows in the tile. A click copies the IP
  (the coral clip flashes). It asks **2ip.io** — one HTTPS request, no cookies,
  only when you use it — and it's **off until you turn it on** (the tour's last
  step, or Settings › Tools). Settings › Tools shows the exact address and has a
  **▶ Test** button that sends the request and shows where it went and the
  answer as it came.
- **Rearrange the Tools page in the notch** — hold a tile, like widgets on an
  iPhone: they rock slightly, drag one to its place, click anywhere or *Done*
  to finish. Two to a row, three rows at most; a tile alone in its row spans it.
- **Done keeps to the last three days** — Cape now remembers when a task was
  ticked off. *Done* lists today, yesterday and the day before, newest first;
  the rest folds under *Earlier · N* at the end of the list (tasks done before
  this version have no date, so they start there).
- **Empty the trash by holding it** — in the trash, hold the 🗑 and it fills
  with red, like ⏻; once full, everything in it is deleted for good. A click
  still goes back to the tasks.
- **More times in words** — seconds (*"in 30 seconds"*, *"через 10 сек"*), halves
  (*"через полторы минуты"*, *"полминуты"*, *"полтора часа"*) and fractions as
  dictation writes them (*"1,5 hours"*, *"через 2.5 минуты"*).
- **Reminder settings** — how long ⏰ snoozes (5 minutes by default) and
  *Hide it and bring it back*, in Settings › Tasks.

### Changed
- **A due task drops a strip under the notch** — like `cape done`: the ringing
  bell, the task and its time. It used to stick out as a pill at the far right
  of the brow, widening it, and just passing the cursor over it silenced it and
  opened Tasks. Now the music and Claude islands stay put; hovering the strip
  shows **✓** (done) and **⏰** (ring again later), and a click puts it away —
  the task waits under Overdue. Several due at once: the first one and “+2”, the
  next slides in after you answer. The strip stays until you answer — or, with
  *Hide it and bring it back*, slides away after 15 seconds and comes back with
  the sound every 5 minutes (adjustable).
- **The Tasks row lines up with the rail** — the field runs to the Tools
  button, **Add** sits under the gear in its coral, and the trash is a button
  under ⏻ instead of a row of its own, so the list gets that height back. The
  trash button is grey like Tools (it's a place, not an action) with a count of
  what's in it (up to 999, then “1K”). In the trash, rows match the task list:
  ↩ to put back, a red 🗑 to delete for good.
- **Tools is laid out like the rest** — Ports is a tile like the others instead
  of a bar, next to Get my IP; the two switches sit below.
- **Settings › Tools, in four blocks** — *On the Tools page* (which tiles show;
  a hidden tool still runs by its shortcut), *Tools* (which work at all: off, a
  tool has no tile, its shortcut does nothing and its code never runs — Ports
  isn't checked, Get my IP never asks 2ip.io), *Shortcuts* (a tool that's off
  keeps its combination, greyed) and *Get my IP*. The mouse wheel and QR
  switches moved into *Tools*.
- **The tour** — the Tasks and Tools steps say what's new, and the last step
  offers Get my IP.

## [0.5.3] — 2026-11-01

### Changed
- **`cape done` drops a strip under the notch** — like the dictation one: ✓ or
  ✗, the command (long ones shortened in the middle) and how long it took. It
  used to flash in the left island, where a long command like
  `poetry add …` ran past the window's edge and showed with a cut-off, square
  corner. The strip leaves after 3 seconds, stays while hovered, and a click
  brings back the terminal it came from (Terminal, iTerm2, Warp, VS Code…);
  opening the notch puts it away. The music and Claude islands stay where they are.
- **The buffer lists all of today and yesterday** — it showed only the 20
  latest copies, so on a busy day the morning's were in Finder only. Now every
  copy since yesterday is there (older days still fill in up to 20), and the
  list loads its rows as you scroll. Each day's title sits centered on a coral
  line, so you see where yesterday begins.
- **A new timer dial** — a ring of 60 ticks on a dark glass disc, like a
  kitchen timer, going dark clockwise as the time runs; the countdown in
  monospaced digits. The presets, Start, Reset and Skip beside it are a compact
  column in the rail's rounded-square shape (the presets were capsules).
- **Quit is a ⏻ you hold** — the bright red Quit button was the loudest thing in
  the panel. Now it's a quiet tile beside the gear: hold it and a red ring
  closes around the symbol, then Cape quits. A stray click does nothing.
- **One Clawd** — however many sessions finish while you're away, one Clawd
  sits in the island (it used to be one per session, up to four side by side).
  He stays while any of them is unseen.
- **Clawd waits until you open each session** — with two or more sessions
  finished in one app, opening one from the list (or switching to the app) sent
  Clawd home, and with him the island, so the other sessions were out of reach.
  Now opening one from the list counts only for that one, and switching to the
  app counts only when it has a single finished session. On by default;
  *Settings › Claude* has the switch for the old way.
- **The "Claude finished" sound plays for each session** — it rang only when
  the last running session stopped, so with two at once you never heard the
  first one finish. Now each finished session rings (two at the same moment ring
  once), quiet while you're in that session's app — the terminal or the Claude
  app — and, as before, during Focus unless you allow it.
- **English examples in the English interface** — the new-task field, the tour,
  Tips and Settings › Tasks suggested Russian phrases (“через 20 минут”) in
  English; now “at 3pm”, “in 20 minutes”. The Russian interface keeps its own.
- **A short README** — what Cape does, screenshots and how to install, on one
  screen; everything else moved to a guide ([English](https://github.com/timryadovouu/cape/blob/main/docs/guide.md) ·
  [Русский](https://github.com/timryadovouu/cape/blob/main/docs/guide.ru.md)).

## [0.5.2] — 2026-10-02

### Added
- **Pick what you need on the first launch** — the welcome tour's last step
  lists the extras as switches: the Pomodoro timer and Screen Time (with battery
  use), and for developers Claude Code sessions, Ports and the terminal's
  `cape done`. Everything starts on; turn off what you don't need, or skip the
  tour to keep it all. The developer extras switch on only where they fit —
  Claude when Claude Code is installed, `cape done` when there's a `~/.zshrc`.
  People updating keep their settings.
- **A switch for Ports** — *Settings › Tools*.

### Changed
- **Switched off means not running.** A hidden Screen Time tab no longer
  counts time or battery in the background; with Claude tracking off its log
  isn't read at all; CPU / RAM are measured only while the notch is open; and
  turning the Pomodoro tab off stops a running timer. With Screen Time and
  Claude off, Cape sits idle with almost no wake-ups.
- **Dictation without a model says so** — the dictation keys used to start
  recording and then quietly download the model (~626 MB). Now a strip drops
  down from the brow — “Dictation needs a model” with a ⬇ button — and shows the
  download, then “Preparing the model…” (the first load compiles it for the
  Neural Engine, which took a silent while before), then “Ready”. A red ✕ in
  the island beside it puts it away for later — and while the model downloads,
  cancels the download (half-downloaded files are removed).
- **Cancel a model download** in *Settings › Voice* too.

## [0.5.1] — 2026-09-29

### Added
- **Pick the app icon** — *Settings › General › App icon*: *Monet* (the new
  default — willows and water lilies, with “cape” in coral), the *Classic* one,
  *Sunrise* or *Water Lilies*. It changes in Finder, Launchpad and Spotlight
  too, and comes back after an update.

### Changed
- **A new app icon, painted after Claude Monet** — and none of the icons has
  the notch cut out of the top any more.

## [0.5.0] — 2026-09-29

### Added
- **Battery use per app** — the ⚡ button in Screen Time shows how much of a full
  charge (today's, worn battery included) each app used that day (“Safari · 46m
  · 6.2%”), sorted by it, with the day's total, the category ring and the week
  chart in battery terms too. Every row shows both time and battery. **It adds
  up to what the battery really lost:** an app gets its own work — measured by
  macOS for every process once a minute, helpers counted for their app
  (Chrome's, VS Code's…) — plus the screen and the rest of the Mac while it was
  in front, as the iPhone does; time away (no input, the display or the Mac
  asleep) goes to “macOS”. Hover a figure for the split. Counts only time on
  battery by default, or all the time (*Settings › Screen Time*). Nothing like
  it in macOS itself.
- **Clawd waits for you** — when a Claude session finishes while you're in
  another app, Claude Code's little pixel critter takes the island's place and
  stays until you look: click him (straight to that session), pick it in the
  list, or switch to the app it runs in — then he leaves with a happy hop. He
  hops in with a wave, then every few seconds waves, stomps, blinks or hops;
  looks toward the cursor; stretches during a Pomodoro break. Waiting long, he
  dozes off (z z Z — hover to wake him); in the end he waves and walks home
  behind the camera — as he does when you quit that app. One Clawd per session,
  up to four side by side. In *Settings › Claude*: how long he waits (1 hour by
  default) and when he falls asleep (5 min) — or turn him off.
- **Russian interface** — the notch, Settings, flashes, dates and even the
  permission prompts. English stays the default; switch in *Settings › General ›
  Language* (Cape relaunches to change it).
- **Album cover in the music island** — while music plays, the island left of
  the camera can show the cover instead of the equalizer (*Settings › Notch*);
  ⏸ stays as it is, and without a cover it falls back to the equalizer.
- **Tips** in Settings — how to use the notch, the islands and the extras, on
  one page.
- **Welcome tour** — on the first launch the notch opens and walks through the
  real tabs one by one (each explained in a strip below — including that
  dictation starting with “note” / “заметка” goes to Tasks, time and all), then
  the islands around the camera (drawn) and a few switches for what to turn on.
  Run it again from *Settings › Tips*. People updating from an earlier Cape
  don't get it unasked.

### Changed
- **One red instead of four** — Quit, the CPU bar, the Pomodoro focus time,
  delete / stop buttons, an overdue task and a failed command now share the same
  red, beside the coral accent; they used to be four slightly different reds.
- **The app icon has a transparent background** — no more white square around
  it in Finder, in the welcome tour, or on GitHub's dark theme.
- **Lighter on the battery:**
  - the notch reacts to the mouse moving instead of checking the cursor 50
    times a second;
  - the music player is asked only when something can have changed — Spotify
    announces its changes itself, cmus is queried only while it runs (every 2 s
    playing, 6 s paused) — so with no player open, no process is launched at all
    (it used to be one every 1.5 s);
  - the pulsing Claude blob, the music equalizer, the ringing bell and the paused
    timer are plain repeating animations now — they used to redraw the whole
    notch every frame, about 15–20 % of a CPU core while one was showing (now
    ~3 %).
- **Ports** shows one row per process with all its ports (`9000–9004, 52055`)
  instead of a row per port, and recognizes **Jupyter kernels** — a notebook open
  in VS Code or Jupyter used to fill the list with six anonymous Python ports
  each. Kernels get no browser button, and stopping one warns that the notebook
  loses its variables.

### Fixed
- **The Claude island no longer keeps "thinking" after Claude finished.** The
  hook writes each event in pieces; when Cape read the log mid-line, that event
  was lost — a lost "finished" left the coral blob on for ten minutes, and no
  Clawd. Cape now reads whole lines only.

## [0.4.0] — 2026-09-25

### Added
- **Claude Code sessions in the notch** — hover the Claude island (right of the
  camera) and a list of your sessions drops down from the brow: what each is
  doing (working · waiting for you · asked a question · done), its title and
  your last prompt. **Click one to jump into it** — in the Claude app, straight
  into that session's conversation. Finished sessions leave the list once opened,
  or after 15 minutes; slide left from the island along the brow to open the
  full panel. The island is coral while Claude works and
  turns **amber** when a session waits for you.
- **Allow / Deny from the notch** — when Claude asks to run a tool, the request
  shows up in that list (`Bash  npm run db:migrate`) with Allow and Deny.
  Unanswered, it goes back to the terminal / app after a timeout you choose
  (1 minute by default, *Settings › Claude*). Works in the terminal and in the
  Claude app's Code tab.
- **`cape done`** — add `; cape done` to any command (`npm run build; cape done`)
  and the notch flashes ✓ or ✗ with the command and how long it took, with a
  sound. Optionally, the same after **any command longer than N seconds** while
  you're in another window (off by default, 30 s). One click installs it into
  zsh — *Settings › Terminal*.
- **Ports** (Tools) — the dev servers listening on this Mac: port, process,
  project folder, uptime, reachable from the LAN or not. Open one in the browser
  or stop it; *Show all* adds system services.
- **QR codes in copied images** — copy a screenshot (⌃⇧⌘4) or an image with a QR
  code and its link lands in the buffer as its own entry, right under the image.
  No screen-recording permission. Toggle in Tools and *Settings › Buffer*.
- **Reverse mouse wheel** (Tools) — flips a mouse wheel's scroll direction while
  the trackpad keeps natural scrolling (what Scroll Reverser does).
- **Screen Time by category** — a ring and a legend split the day into Work,
  Browsing, Social, Entertainment, Learning and Other, sorted automatically;
  click a category to list only its apps. App bars take the category's color.
- **Task card** — the 🔔 on a task opens a card over the list: edit the text,
  quick picks (in 1 h, 18:00, tomorrow 9:00, Monday 9:00), a calendar and a
  24-hour time. Enter saves, Esc closes.
- **Click the music island** to pause / play; rest on it a moment to open Media.

### Changed
- **Settings** has a sidebar of pages, like System Settings, in a resizable
  window that remembers its size and the last page. The hint on the Tools page
  opens *Settings › Tools* directly.
- The music, copy and Claude islands share one width, so the brow grows evenly
  on both sides — and the Claude island is easier to hover. With the Claude list
  open and nothing on the left, an empty island mirrors it, so the list stays
  centered on the camera.
- The Claude island stays lit through long turns, and comes back after Cape
  restarts mid-turn.

### Fixed
- **cmus covers** for albums ripped as one file with a cue sheet, for tracks in
  `Disc 1` / `CD2` folders, and for covers with an unusual file name.

## [0.3.3] — 2026-09-24

### Changed
- **Smoother open & close** — only the black shape morphs now; the content
  appears already in place instead of riding along, so nothing slides sideways
  when a side island (music, timer, Claude…) is showing, and the paused ⏸ is back
  the moment the panel closes.

### Fixed
- The brow is centered on the physical notch (not the screen's middle, which can
  be half a point off) and no longer pokes past the cutout's edge.
- **Check for Updates** no longer fails with *"Couldn't read the latest release
  from GitHub"* once GitHub's API limit (60 requests an hour per IP — easy to hit
  on a VPN) is used up: the check now follows the plain release links, and the
  release notes load when available.

## [0.3.2] — 2026-09-24

### Added
- A short **Russian README** (`README.ru.md`) — the highlights, install, updates
  and what the signing means — with an English · Русский switch on both READMEs.

### Fixed
- The updater now removes the downloaded archive before relaunching (it used to
  leave a ~3 MB zip behind in the temporary folder).

## [0.3.1] — 2026-09-24

The first update delivered through the in-app updater — install it from
*Settings › Updates* in 0.3.0.

### Changed
- The README badges now link to what they describe (macOS, Swift, SwiftUI,
  WhisperKit, the license).

## [0.3.0] — 2026-09-24

The first release under the **Cape** name, and the first that updates itself.

### Added
- **In-app updates** — *Settings › Updates* checks GitHub Releases (at launch,
  every few hours, or on demand), and *Install & Relaunch* downloads the new
  version, verifies its signature, swaps it in and restarts. A coral dot on the
  gear and a brief flash in the notch announce a new version.
- **Task reminders** — put a time in the task (*"в 15:00"*, *"через 20 минут"*,
  *"завтра в 9"*, *"at 3pm"*; 24-hour clock) or set a date & time with the 🔔
  button (quick picks: +1 h, 18:00, tomorrow 9:00). When due, a ringing bell
  slides out to the right of the notch with a sound; hover it to open Tasks.
  Tasks are grouped into Overdue / Today / Upcoming / No date / Done.
- **Tools** — a new ▦ page on the right of the rail, with a global shortcut for
  each tool (*Settings › Tools*, no extra permission):
  - **Pick color** — the system loupe; the hex goes to the clipboard and buffer.
  - **Clean keyboard** — locks all keys behind an overlay while you wipe it
    (Done button, auto-unlocks after 2 min, on sleep or screen lock).
- **Media** — cover art (Spotify; for cmus a `cover`/`folder` image in the album
  folder or art embedded in MP3/M4A), a coral progress bar with click/drag to
  seek, and a click on the right-hand time toggles *time left* ↔ *track length*.
- **Media keys for cmus** — F7 / F8 / F9 now control cmus, and its track appears
  in Control Center.
- **Hover the music island** (left of the notch) to open straight to Media —
  can be turned off in *Settings › Notch*.
- **Charging flash** — plug in the charger and a springing ⚡ fills a coral
  battery up to the current percent.
- **Dictation keys** — hold **🌐 Fn** or **right ⌥** to talk (walkie-talkie
  style), and choose the double-tap key: ⌥ (either side), right ⌥ or ⌃.
- **Buffer day headers** — Pinned / Today / Yesterday / date, and the copy time
  on every entry.

### Changed
- **Renamed to Cape** — app, bundle id (`io.cape.app`), data folder
  (`~/Library/Application Support/Cape`), Claude folder (`~/.claude/cape`) and the
  release asset (`Cape.zip`). Nothing is imported from mac-notch.
- **Signed with the project's own certificate** ("Cape Signing") instead of
  ad-hoc, so macOS permissions survive updates. Grant them once more after
  installing 0.3.0.
- The rail keeps tabs on the left and puts Tools, Settings and Quit on the right.

### Fixed
- Copied **files** now appear at the top of the buffer (ordered by copy time, not
  by the file's own modification date).
- Dictation no longer **crashes** when the audio device changes (HDMI/TV,
  headphones, Bluetooth) — or when there's no input device.
- Quitting **Spotify** (⌘Q) no longer relaunches it.
- The dictation keys kept working only until you clicked into the notch — they now
  work whichever app is focused.
- The media progress bar moves smoothly (no more small jumps back).

### Upgrading
From 0.2.0 or earlier (*mac-notch*), download `Cape.zip` once by hand. Every
update after this one is a click in Settings.

## [0.2.0] — 2026-09-13

### Added
- **Voice dictation** — a mic button in the Buffer tab transcribes speech to text
  fully on-device via [WhisperKit](https://github.com/argmaxinc/WhisperKit) (Neural
  Engine). Selectable model (Tiny → Large v3 Turbo, downloaded once and preloaded
  at launch) and spoken language, an optional translate-to-English, a
  *"note …"* / *"заметка …"* prefix that files the text as a task instead of the
  clipboard, and a global **double-⌥ Option** shortcut (needs Accessibility). The
  mic button shows recording / loading / transcribing state and stays disabled
  until a model is downloaded; models can be deleted from Settings.

### Fixed
- **Notch on external displays** — the brow is now pinned to the built-in (notch)
  screen and re-anchors whenever the display arrangement changes, so connecting an
  HDMI/TV or an extended monitor no longer strands it in the middle of the other
  screen.

### Changed
- Adds a single dependency, WhisperKit, for the on-device dictation.
- The sound picker (Timer / Claude) now matches the native menu pickers, with a ▶
  button to preview the selected sound.

## [0.1.3] — 2026-09-12

### Added
- **Buffer favorites** — ⭐ an entry (star / copy / delete on hover) to pin it to
  the top and keep it out of the day-rollover, retention, and *Clear day* cleanups
  (favorites live in a `_favorites` folder).
- **Pomodoro controls in the collapsed notch** — hover the running countdown to
  reveal inline **pause / next / cancel** without opening the panel; click the time
  itself to pause/resume, and a paused timer blinks. **Next** now chimes and slides
  in the *Focus / Break* alert; **Cancel** clears back to a fresh focus session.
- **Screen Time — "Apps shown"** — choose how many apps the list shows (top 5–20
  or all) instead of a fixed eight.
- **Claude finish sound** (opt-in) — play a system sound when the "thinking" blob
  clears, with its own sound picker, a Focus/DND toggle, a *mute while the Claude
  app is in front* toggle, and a note if it matches the Pomodoro sound.

### Fixed
- **Screen Time** no longer credits time spent at the lock screen or screensaver
  (`loginwindow`) as app usage.

## [0.1.2] — 2026-09-08

### Fixed
- Screen Time week chart: paging to a day in another week now moves the chart to
  that day's Monday–Sunday week (and loads its totals), instead of always showing
  the current week regardless of the selected day.

## [0.1.1] — 2026-09-06

### Fixed
- Claude limit line: a stale terminal `statusLine` snapshot no longer shadows the
  live desktop reset time. Once the terminal data goes stale (its session isn't
  actively rendering), Cape falls back to the desktop app's current value —
  which matters when you use both terminal Claude Code and the desktop app.

## [0.1.0] — 2026-09-06

First stable release. Cape is a Dynamic-Island-style hub that lives over the
MacBook notch — hover to reveal, no Dock or menu-bar icon, zero dependencies.

### Features
- **Timer** — Pomodoro with focus presets and phase alerts, a collapsed-brow
  countdown, and a chime you can pick from any system sound (hover to preview),
  with an option to keep it during a Focus.
- **Buffer** — a file-backed clipboard: everything you copy is saved as a real
  file in per-day folders, draggable straight out to Finder or any app.
- **Tasks** — a local to-do list with undone-on-top ordering and a trash.
- **Screen Time** — on-device, per-day usage snapshots with a Mon–Sun week chart.
- **Media** — now-playing and transport for Spotify and cmus, with collapsed-brow
  islands (an equalizer while playing, a coral pause when paused).
- **System metrics** — live CPU and RAM beside the camera; RAM "used" matches
  `htop`/`btop`.
- **Claude Code integration** (opt-in) — a pulsing coral blob while a session is
  thinking, and a Timer-tab line showing when your 5-hour usage window resets,
  read from the terminal `statusLine` or the desktop app's local storage.
- A standalone Settings window, Launch at login, and an MIT license.

### Notes
- Unsigned build — the first launch needs **right-click → Open** (Gatekeeper).
- The prebuilt download is **Apple Silicon only**; Intel Macs build from source.

## [0.1.0-beta.2] — 2026-09-06

### Added
- **System metrics beside the camera** — live CPU (left) and RAM (right) in the
  black areas next to the lens, shown while the panel is open.
- **Claude Code integration** (opt-in via *Track Claude Code*):
  - a pulsing coral blob on the notch while a session is actively thinking;
  - a Timer-tab line showing when a usage limit resets — read from the terminal
    `statusLine`, or, in the desktop app, from its local storage — plus
    *"Claude is ready!"* once the window frees up, and a configurable usage-%
    threshold for when the line appears.
- **Media islands** in the collapsed brow — an equalizer while music plays, a
  coral pause glyph when paused — with instant play/pause response.
- **Selectable end-of-session sound** — pick any system sound from a dropdown
  (hover to preview), and choose whether it still plays during Do Not Disturb.
- **MIT license** and expanded install instructions.

### Changed
- RAM "used" now reports resident active + wired memory, matching `htop` / `btop`
  instead of Activity Monitor's higher, compression-inclusive figure.
- The Screen Time week chart starts on Monday.
- Thicker CPU/RAM meters; the on-copy flash icon is coral.

### Removed
- The separate **System** tab — its metrics moved beside the camera.

## [0.1.0-beta.1] — 2026-09-05

Initial public beta.

### Added
- The notch hub itself: hover to reveal, Dynamic-Island-style morph, running as
  an accessory app with no Dock or menu-bar icon.
- **Timer** — Pomodoro with focus presets, phase alerts, and a collapsed-brow
  countdown.
- **Buffer** — a file-backed clipboard with per-day folders, drag-out, and a jump
  to Finder.
- **Tasks** — a local to-do list with undone-on-top ordering.
- **Screen Time** — on-device per-day usage snapshots with a week chart.
- A standalone **Settings** window, Launch at login, and GitHub Actions CI +
  releases.

[0.7.0]: https://github.com/timryadovouu/cape/releases/tag/v0.7.0
[0.5.3]: https://github.com/timryadovouu/cape/releases/tag/v0.5.3
[0.5.2]: https://github.com/timryadovouu/cape/releases/tag/v0.5.2
[0.5.1]: https://github.com/timryadovouu/cape/releases/tag/v0.5.1
[0.5.0]: https://github.com/timryadovouu/cape/releases/tag/v0.5.0
[0.4.0]: https://github.com/timryadovouu/cape/releases/tag/v0.4.0
[0.3.3]: https://github.com/timryadovouu/cape/releases/tag/v0.3.3
[0.3.2]: https://github.com/timryadovouu/cape/releases/tag/v0.3.2
[0.3.1]: https://github.com/timryadovouu/cape/releases/tag/v0.3.1
[0.3.0]: https://github.com/timryadovouu/cape/releases/tag/v0.3.0
[0.2.0]: https://github.com/timryadovouu/cape/releases/tag/v0.2.0
[0.1.3]: https://github.com/timryadovouu/cape/releases/tag/v0.1.3
[0.1.2]: https://github.com/timryadovouu/cape/releases/tag/v0.1.2
[0.1.1]: https://github.com/timryadovouu/cape/releases/tag/v0.1.1
[0.1.0]: https://github.com/timryadovouu/cape/releases/tag/v0.1.0
[0.1.0-beta.2]: https://github.com/timryadovouu/cape/releases/tag/v0.1.0-beta.2
[0.1.0-beta.1]: https://github.com/timryadovouu/cape/releases/tag/v0.1.0-beta.1
