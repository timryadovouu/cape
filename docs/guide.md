# Cape guide

Everything Cape does, in detail. For the short version, see the [README](../README.md).
По-русски: [guide.ru.md](guide.ru.md).

- [The notch](#the-notch)
- [Tabs](#tabs): [Media](#media) · [Timer](#timer) · [Tasks](#tasks) · [Buffer](#buffer) · [Screen Time](#screen-time)
- [Tools](#tools)
- [Voice dictation](#voice-dictation)
- [Claude Code](#claude-code)
- [Terminal: `cape done`](#terminal-cape-done)
- [Settings](#settings)
- [Install](#install)
- [Updating](#updating)
- [Signing & security](#signing--security)
- [Where data lives](#where-data-lives)
- [Permissions](#permissions)

## The notch

Hover the notch and Cape opens; move away and it closes. Tabs sit on the left of
the icon rail; on the right are **Tools**, the coral **Settings** gear and
**⏻ Quit** (hold it until the ring closes). There's no Dock or menu bar icon (Cape runs as an `LSUIElement` app),
except while Settings is open: then Cape is in ⌘Tab and the Dock, so you can switch back to it.

- It stays on the built-in screen, so plugging in a TV or a second display
  doesn't move it. On a Mac without a notch it draws one at the top center.
- English and Russian: Settings › General › Language.
- The app icon is yours to pick in Settings › General: Monet (the default), the
  classic one, Sunrise or Water Lilies. Finder, Launchpad and Spotlight show it too.
- On the first launch a **welcome tour** walks you through the real tabs and
  islands (again any time from Settings › Tips). Its last step lets you switch off
  Pomodoro, Screen Time or the developer extras (Claude Code, Ports, `cape done`),
  and turn on Get my IP. Whatever is off doesn't run at all.

**Beside the camera.** While the panel is open, the black areas either side of the
lens show **CPU** on the left (red bar and %) and **RAM** on the right (used / total
GB). RAM "used" is active plus wired memory, the way `htop` and `btop` count it,
not Activity Monitor's higher figure. It's measured only while the panel is open.

**The closed notch** still shows a few things:

- **Left**: an equalizer while music plays (or the album cover, Settings › Media)
  and a coral ⏸ when paused. Click it to pause or play (Settings › Media can make a
  click, or resting on it, open Media instead). Short flashes appear here too: a
  coral clip on copy, a coral padlock when Secure Mode switches, Focus / Break when
  the timer changes phase, the picked color, a QR link, a new Cape version, and a ⚡
  with the battery level when you plug in the charger.
- **Right**: the Claude Code island (see [Claude Code](#claude-code)) and the
  Pomodoro countdown (hover it for pause / next / cancel).
- **Below**: strips that need more room drop down from the brow: the Claude
  sessions list, the dictation model download, Secure Mode on / off, Get my IP,
  `cape done`, the name of a new track (if that's on) and a task that's due. The
  islands above stay where they are.

The islands either side of the camera are the same width, so the brow grows evenly.

## Tabs

The Tasks, Buffer and Screen Time panels have a small grabber at the bottom: tap it
to make the panel taller, tap again to shrink it.

<p align="center">
  <img src="screenshots/media.png" width="49%" alt="Media" />
  <img src="screenshots/timer.png" width="49%" alt="Timer" />
</p>
<p align="center">
  <img src="screenshots/tasks.png" width="49%" alt="Tasks" />
  <img src="screenshots/buffer.png" width="49%" alt="Buffer" />
</p>

### Media

Now playing for **Spotify** (AppleScript) and **cmus** (`cmus-remote`): cover art,
title and artist, and a coral progress bar you can click or drag to seek. Click the
time on the right to switch between time left and track length.

Covers come from Spotify, or for cmus from a `cover` / `folder` / `front` / `album`
`.jpg` or `.png` in the album folder, or art embedded in MP3/M4A files. Albums
ripped as one file with a cue sheet and tracks in `Disc 1` / `CD2` folders work too.

**Media keys (F7 / F8 / F9) work for cmus.** Cape forwards them, and the track shows
up in Control Center.

Spotify says when it plays, pauses or moves to a new track, but not when you jump
within a track, so the tab asks it where it is as it opens and every 10 seconds
while it's on screen. cmus says nothing, so Cape asks it every 2 seconds while it
plays.

**Settings › Media** has one switch for all of it: off, Cape doesn't ask Spotify or
cmus anything — no island, no tab — while F7–F9 still reach cmus. There too: the
equalizer or the cover in the island, whether a click on the island plays / pauses
or opens Media, opening Media on hover (off by default), and **the name of a new
track** (on by default): when the next track starts, its cover, title and artist
drop down under the brow for 3 seconds. A click on it opens Media.

### Timer

Pomodoro with focus presets (5 / 10 / 15 / 25 / 30 / 60 min) and a long break every
4 sessions. Break lengths and the completion sound are configurable (any system
sound, ▶ to preview, and whether it plays during a Focus). The countdown shows to
the right of the notch; hover it for pause / next / cancel, or click the time to
pause. A paused timer blinks.

### Tasks

A local to-do list with **reminders**. Write the time into the task: "call mom at
3pm", "in 20 minutes", "tomorrow 9am" (Russian phrases work too). Or click the 🔔 on
a task to open its card: edit the text, pick a quick time (in 1 h, 18:00, tomorrow
9:00, Monday 9:00) or a date and time on the calendar. Enter saves, Esc closes.

Times can be in seconds too ("in 30 seconds"), in halves ("через полторы минуты",
"полминуты") or with a fraction ("in 1.5 hours").

When a task is due, a strip with a ringing bell drops down from the notch with a
sound; the music and Claude islands stay where they are. Hover it for **✓** (done)
and **⏰** (ring again in 5 minutes, set in Settings › Tasks); a click elsewhere on
it puts it away, and the task waits under Overdue. Several due at once show the
first and “+2”; the next slides in once you answer. The strip stays until you do —
or turn on *Hide it and bring it back*: it slides away after 15 seconds and comes
back with the sound every few minutes.

<p align="center">
  <img src="screenshots/remind.png" width="49%" alt="A due task under the notch" />
  <img src="screenshots/remindHover.png" width="49%" alt="Hovered: done and later" />
</p>

With reminders around, tasks are grouped into Overdue / Today / Upcoming / No date /
Done. **Done** lists what you ticked off today, yesterday and the day before; older
ones fold under **Earlier · N** at the end, a click opens them.

The row at the top lines up with the rail: the field, **Add** under the gear, and
the **🗑 trash** under ⏻ with a count of what's in it. Deleted tasks stay there for
7 days: ↩ puts one back, the red 🗑 deletes it for good, and holding the trash
button (it fills with red) empties it all at once; a click on it opens the trash
and takes you back.

### Buffer

A clipboard history kept as **real files**: everything you copy is saved under the
buffer folder in a `YYYY-MM-DD` subfolder per day: text, images and copied files.

- Everything from today and yesterday is listed, under a header per day, with the
  copy time on each entry. Older days fill in up to 20 entries; the rest are in
  the folder (the **Finder** button opens it).
- Click an entry to copy it back, or **drag it out** to Finder or any app.
- Hover for star / copy / delete. **Starred entries pin to the top** and survive
  every cleanup.
- **Clear day** deletes today. Old days are deleted after a set number of days, or
  at the end of each day (Settings › Buffer).
- **Copy an image with a QR code** (a screenshot to the clipboard with ⌃⇧⌘4, say)
  and the code's link appears as its own entry right under it. Can be turned off.
- The **mic** button dictates straight into the buffer (see [Voice dictation](#voice-dictation)).
- **Secure Mode** — for passwords and other secrets: while it's on, copying works as
  usual, but nothing is saved here. Turn it on and off with the **padlock** (between
  Finder and Clear day) or its shortcut (Settings › Tools). A coral padlock snaps
  shut left of the brow, with *Secure Mode enabled* on a green tag below it — or
  swings open, with *disabled* on a red one. Nothing stays on the brow: the first copy
  from another app after you turn it on (or after a launch) shows the same padlock
  once, and a click on its strip turns it off. Cape's own copies — dictation, the
  color picker, Get my IP, a task's title — go by quietly. It stays on across
  launches, and what's on the clipboard when you turn it off isn't saved either.

<p align="center">
  <img src="screenshots/secureOn.png" width="49%" alt="Secure Mode enabled" />
  <img src="screenshots/secureOff.png" width="49%" alt="Secure Mode disabled" />
</p>

### Screen Time

Usage tracking on your Mac only. It credits the frontmost app every second and
lists apps with total time and the number of switches; how many apps to show is up
to you (top 5–20 or all).

- A **ring splits the day by category**: Work, Browsing, Social, Entertainment,
  Learning, Other. Click a category to see only its apps.
- **Each day is saved**: browse past days with ◀ / ▶, or see the week as a bar chart.
- **⚡ Battery use**: the same list by how much of a full charge each app used
  ("46m · 6.2%"), with the day's total, the ring and the week chart. It adds up to
  what the battery really lost: an app gets its own work (measured by macOS per
  process, helpers included) plus the screen and the rest of the Mac while it was
  in front, the way the iPhone does it. Time away goes to macOS. Hover a figure for
  the split. Counted on battery only by default.

<p align="center">
  <img src="screenshots/screenTimeEnergy.png" width="49%" alt="Screen Time, battery use" />
  <img src="screenshots/tools.png" width="49%" alt="Tools" />
</p>

## Tools

On the **▦ Tools** page at the right of the rail: tiles, two to a row. **Hold a
tile** to rearrange them, like widgets on an iPhone: they rock slightly, drag one
to its place, click anywhere or *Done* to finish. The one-shot tools can each get
a global shortcut in Settings › Tools (any combination with ⌘, ⌥ or ⌃, no
permission needed). There a table has each tool with two checkboxes: **On / off**
(off, it doesn't run at all and its shortcut does nothing) and **In the notch**
(whether it has a tile here — a tool without one still runs by its shortcut).
Secure Mode's shortcut is set there too; it has no tile — its switch is the padlock
in the Buffer tab.

- **Pick color**: the system magnifier; click any pixel and its hex (`#FA834D`) is
  copied to the clipboard and the buffer, with a swatch flashing in the notch. Esc
  cancels.
- **Clean keyboard**: locks every key (media, volume and brightness included)
  behind a full-screen overlay so you can wipe the keyboard. The trackpad still
  works for the **Done** button; it also unlocks after 2 minutes, on sleep, or when
  the screen locks.
- **Get my IP** (off until you turn it on): the flag, the country and your public
  IP. From its shortcut it drops a strip under the notch for a few seconds; on the
  page the answer shows in the tile. A click copies the IP. It asks
  **2ip.io** (`https://api.2ip.io/`) — one HTTPS request, no cookies, only when you
  use it. Settings › Tools shows the address and has **▶ Test**, which sends the
  request and shows where it went and the answer as it came.
- **Reverse wheel** (a switch): flips a mouse wheel's scroll direction while the
  trackpad keeps natural scrolling, like Scroll Reverser (don't run both). A Magic
  Mouse counts as a trackpad here.
- **QR in images** (a switch): links from QR codes in copied images go to the buffer.
- **Ports**: what's listening on this Mac's TCP ports, one row per process: ports,
  project folder, uptime, and **LAN** when it's reachable from your network. Open
  one in the browser or stop it (click ✕ twice). Dev servers are shown; *Show all*
  adds system services. **Jupyter kernels** are shown as one row with their ports,
  and stopping one warns that the notebook loses its variables. Read with `lsof`,
  only while the page is open. Switch it off in Settings › Tools if you don't need it.

<p align="center">
  <img src="screenshots/ports.png" width="70%" alt="Ports" />
</p>

## Voice dictation

The **mic** button in the Buffer tab turns speech into text **on your Mac**: no audio
leaves it. The text lands on the clipboard and in the buffer (in Secure Mode, only
on the clipboard); the coral clip flashes either way.

- **Local Whisper** via [WhisperKit](https://github.com/argmaxinc/WhisperKit), on the
  Neural Engine. Pick the model in Settings › Voice (Tiny to Large v3 Turbo; bigger
  is more accurate and uses more memory). It's downloaded once and warmed up at
  launch, so the first dictation is instant.
- **Language and translation**: choose the spoken language (auto-detect can get
  some wrong, Russian for one, so set it) and optionally translate to English.
- **"note …" goes to Tasks**: a transcript starting with *note* / *заметка* becomes
  a task instead (and a time in it becomes a reminder).
- **Global keys** (need Accessibility):
  - **Double-tap** to start / stop: ⌥ Option (either side), right ⌥ only, or ⌃ Control.
  - **Hold to talk**: hold 🌐 Fn and/or right ⌥, release to transcribe. A quick
    press keeps its usual job (the emoji picker, say), and using the key in a chord
    (⌥+letter, Fn+⌫) cancels the recording.
- Without a model the keys don't record. A strip drops down from the notch instead,
  *Dictation needs a model* with a ⬇ button, and shows the download, the first-time
  preparation and *Ready*. ✕ puts it away (and cancels a download in progress).

## Claude Code

On for a new install when Claude Code is on the Mac; the tour's last step and
**Settings › General › Track Claude Code** turn it off. When it's off, Cape doesn't
read anything.

<p align="center">
  <img src="screenshots/claude.png" width="40%" alt="Claude Code sessions" />
</p>

- A pulsing **coral blob** right of the notch while a session is working: it's lit
  from your prompt until Claude stops, so it really means "thinking now". It turns
  **amber** when a session waits for you.
- **Clawd**: if a session finished while you were in another app, Claude Code's pixel
  critter sits in the island until you look. Click him to jump into that session, or
  just switch to its app. He waves, stomps and blinks every few seconds, looks toward
  the cursor, stretches on a Pomodoro break, dozes off (z z Z) if he waits long, and
  in the end walks home behind the camera. One Clawd however many sessions finish; he stays while any of them waits.
- **Hover the island** and your sessions drop down from the brow: what each one is
  doing (working · needs you · asks you · done), its title and your last prompt.
  Click one to jump into it: in the Claude app, straight into that conversation; a
  terminal comes to the front. A finished session leaves the list once you open it,
  or after 15 minutes. Slide left from the island along the brow to open the full panel.
- **Allow / Deny from the notch.** When Claude asks to run a tool, the request shows
  under its session (`Bash  npm run db:migrate`) with a countdown. Answer it there,
  or pick *Answer there*; unanswered, it goes back to the terminal or app after the
  timeout (1 minute by default). Questions and plan approvals aren't intercepted.
- **Limits**: once you start using your 5-hour window, the Timer tab shows when it
  resets ("Claude limits reset at HH:MM", or "Claude will be ready at HH:MM" when
  you've hit it), and "Claude is ready!" when it frees up.
- Optionally, a **sound when a session finishes**, each one, so with several
  running you hear the first too: any system sound, with switches to stay quiet
  during Focus / Do Not Disturb or while you're in that session's app.

It works wherever Claude Code runs: the terminal and the Claude app's Code tab.

**How it works.** Turning it on merges a few [hooks](https://code.claude.com/docs/en/hooks)
and a `statusLine` command into `~/.claude/settings.json` (backed up to
`settings.json.bak` first; your other settings are kept; Cape updates its entries if
the app moves).

- The hooks append session events to `~/.claude/cape/events.jsonl`, with the app a
  session runs in. That stream drives the island and the list.
- **Permission requests** go through a `PermissionRequest` hook that runs Cape itself
  (a hidden `permission` subcommand). It hands the request to the notch as a file in
  `~/.claude/cape/pending/` and waits for Allow / Deny. If Cape isn't running or the
  feature is off, it steps aside at once and Claude asks as usual.
- To open a session in the Claude app, Cape reads (never writes) the app's own
  session records to find its id and title, and opens its `claude://` link.
- The **reset time** comes from whichever Claude you use:
  - **Terminal**: Cape installs itself as your `statusLine` (a hidden `statusline`
    subcommand), the only place the CLI tells when a window resets. Your terminal
    footer becomes `Opus 4.8 · project · main · ctx 42% · 5h 63% · wk 21%`.
  - **Desktop app**: it never runs a statusLine, so Cape reads the reset time from
    the app's own local storage instead. That's undocumented and may change between
    Claude versions.

Everything stays local; nothing is sent anywhere.

## Terminal: `cape done`

Add `; cape done` to a long command and go do something else. When it ends, a strip
drops down from the notch with ✓ (green) or ✗ (red), the command and how long it
took, plus a sound (Glass / Basso, can be turned off). It leaves after a few seconds
(hovering keeps it), and **a click takes you back to the terminal** (Terminal,
iTerm2, Warp, VS Code…).

```bash
npm run build; cape done
swift test; cape done
```

`cape` is a zsh function, so it sees the exit status of the command before it. Use
`;`, not `&&`, or a failure never reaches it.

**Long commands**: the same strip after any command that ran longer than a threshold
(30 s by default), only while you're in another window, and not for editors, `ssh`,
`claude`, `less`, `top` and the like.

A new install with a `~/.zshrc` gets both turned on (turn them off in the tour's last
step); otherwise install it from **Settings › Terminal**. It adds one line to
`~/.zshrc` (backed up to `~/.zshrc.cape-backup`); open a new terminal tab afterwards.
The function reports by dropping a small file into Cape's data folder.

## Settings

The coral **gear** opens a window with a sidebar of pages, like System Settings. It
remembers its size and the last page. While it's open, Cape is in ⌘Tab and the Dock
with the icon you picked; ⌘W closes it.

- **General**: launch at login, Track Claude Code, language, app icon.
- **Tips**: how to use Cape on one page, and *Show the tour*.
- **Updates**: current version, check for updates, install & relaunch, automatic checks.
- **Notch**: the default tab, when to go back to it, the charging flash.
- **Tabs**: turn tabs on or off and reorder them. A tab that's off doesn't run: with
  Screen Time off nothing is counted; with the Timer off a running Pomodoro stops;
  with Media off Spotify and cmus aren't asked anything.
- **Media**: music in Cape on or off altogether (the same switch as its tab), the
  island (equalizer or cover, click to play / pause or open Media, open Media on
  hover), the name of a new track.
- **Timer**: break lengths, the end-of-session sound, and whether it plays during a Focus.
- **Tasks**: the reminder sound, how long ⏰ snoozes, hiding and bringing back an
  unanswered reminder.
- **Buffer**: folder location, how long to keep days or clear at the end of each day,
  QR codes in copied images.
- **Screen Time**: how long to keep history (1 year by default), how many apps to
  list, battery use on battery only.
- **Voice**: the model (downloaded once, with a delete button), spoken language,
  translate to English, the double-tap key, hold-to-talk keys, preloading at launch.
- **Tools**: one table — each tool On / off and In the notch (the mouse wheel and
  QR switches are in it too); a shortcut for each tool and for Secure Mode; Get my
  IP's address and ▶ Test.
- **Terminal**: install / remove `cape done`, its sound, and long commands with their threshold.
- **Claude**: Allow / Deny from the notch and its timeout; Clawd (on / off, how long
  he waits, when he falls asleep); a sound when a session finishes.

## Install

macOS 13 or newer.

### Download the app

The prebuilt release is **Apple Silicon only**. On an Intel Mac, build from source.

1. Download **`Cape.zip`** from the [latest release](https://github.com/timryadovouu/cape/releases/latest).
2. Unzip it and drag **`Cape.app`** to **Applications** (the updater needs it there).
3. Cape isn't notarized by Apple (see [Signing & security](#signing--security)), so
   the first launch is blocked. **Right-click the app → Open → Open**, or after a
   blocked double-click go to System Settings → Privacy & Security → Open Anyway.
   You only do this once.

### Build from source

Needs the Xcode Command Line Tools (`xcode-select --install`; full Xcode isn't required).

```bash
git clone https://github.com/timryadovouu/cape.git
cd cape
./build-app.sh
open Cape.app
```

`build-app.sh` compiles, makes the icon and packages **`Cape.app`** in the repo root.
A build you made yourself isn't quarantined, so there's no Gatekeeper prompt. Without
the project's signing certificate it's signed ad-hoc, so macOS asks for permissions
again after each rebuild. `swift run` starts it straight from source.

### After it's running

Hover the notch to open it. To start Cape after a reboot, turn on **Launch at login**
in Settings. To quit, hold the red **⏻** in the open panel until its ring closes.

## Updating

Cape updates itself (since 0.3.0). It checks GitHub Releases at launch and every few
hours, or on demand in Settings › Updates. When there's a new version, a coral dot
appears on the gear, and **Install & Relaunch** downloads it, checks the signature,
swaps it in and restarts. Permissions stay, and there's no Gatekeeper prompt.

Settings and data live in `~/Library/Application Support/Cape/`, not inside the
app, so updates keep them, and a downloaded dictation model too.

Coming from 0.2.0 or older (still called *mac-notch*)? Download `Cape.zip` by hand
once. Cape starts fresh and doesn't import mac-notch's data.

## Signing & security

Releases are signed with the project's own certificate (**"Cape Signing"**), not
Apple's paid Developer ID.

- **Apple doesn't vouch for the author**, hence the one-time right-click → Open.
- **The signature seals the app**: every file is hashed and sealed with the project's
  private key, so changing anything after signing breaks it. The certificate adds no
  code and grants no permissions; it only says who sealed the app.
- **Updates must carry the same signature.** The updater installs a download only if
  it's sealed by the same certificate as the running app.
- **Permissions survive updates**: macOS ties them to the certificate, not to one build.
- **Releases are built in the open**: GitHub Actions builds each one from the tagged
  source, and the logs are public. The private key lives only in my keychain and the
  repository's encrypted secrets.

To report a vulnerability, see [SECURITY.md](../SECURITY.md).

## Where data lives

Everything stays on your Mac:

- Clipboard buffer: `~/Library/Application Support/Cape/localBuffer/`
- Tasks, Screen Time, settings: `~/Library/Application Support/Cape/`
- Dictation models (only if you use Voice): `~/Documents/huggingface/`
- Claude Code tracking (only if on): `~/.claude/cape/`
- `cape done` (only if installed): `~/Library/Application Support/Cape/cape.zsh`
  and one line in `~/.zshrc`

With Claude tracking on, Cape also **reads** (never writes) the reset time from the
desktop app's local storage and its session records.

**Network**: only the update check and download (GitHub Releases), Spotify cover
images, the one-time dictation model download, and — if you turn it on and use it —
Get my IP's one request to 2ip.io.

## Permissions

- **Automation**, for Spotify (AppleScript). macOS asks the first time; without it
  the track and controls don't work. cmus needs `cmus-remote` where Homebrew puts it
  (`/opt/homebrew/bin` or `/usr/local/bin`) or in `/usr/bin`.
- **Microphone**, for dictation, asked on first use.
- **Accessibility** (System Settings → Privacy & Security), for the dictation keys,
  Clean keyboard and Reverse wheel.
- Pick color, Ports, QR in images, `cape done`, the Claude sessions list and the
  tool shortcuts need no permission.
