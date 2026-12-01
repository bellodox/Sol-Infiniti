# Changelog

Release entries preserve implementation and validation reports, not a fresh acceptance run. The current committed baseline is 0.16.2 at revision `33c4ca1925a5230287ce4fd7891b57118dfba827` on branch 0.16. The working client and ignored local relay both identify as 0.16.3. Compared with the previous analysis at `7977988` (0.16.1), the hull/proximity changes are now committed; the graphics-startup and sky-shader changes below are uncommitted. Ignored runtime/test files have no exact tracked historical baseline, so current inspection does not establish their complete change history.

Fresh Node 24.14.1 checks parsed four runtime modules and three inline client scripts. Six focused regression scripts passed, including exact-version consistency; fold equivalence timed out after 45 seconds with no verdict. Browser/native/live-engine checks were not run here. In particular, the startup-recovery and hull-clearance tests now exist locally, but the playthrough, pixel comparison, simulated compile and historical platform/security results below are attributed release reports, not newly reproduced acceptance. No package builder, release ZIP or executable is present on this branch; the separate exe branch is unmerged. See [current boundaries](OPERATIONS.md#distribution-and-validation-limits).

## 0.16.3 — working tree

Source changes: [preset recovery](index.html:538), [shader call sites](index.html:626), [loading waits](index.html:668) and [startup completion](index.html:1038). The following release report describes the intended fixes and earlier test observations; it is not evidence that these browser checks ran during this analysis.

- **Every short session made the next start "unfinished" and lowered the graphics.** The startup flag that detects a crashed graphics start was set when Play was pressed and cleared only after 15 s of uninterrupted flight. Reloading, quitting or sitting in a dialog sooner left it set, so the next load said "Previous graphics startup did not finish", selected a lower preset (High to Medium, Medium to Low) and showed the compatibility button. Changing any other setting then saved the lowered preset for good. The flag is now cleared as soon as the first frame is confirmed on the GPU. After a real unfinished start the lower preset applies to that session only, and your chosen preset is what gets saved. New test `startup-recovery.py`; it fails on 0.16.2.
- **Slow shader compiles fell back to compatibility graphics (seen on Windows at "Preparing sky shaders").** On Windows, Chrome translates WebGL shaders to Direct3D, whose compiler inlines every function call and unrolls loops. The sky shader called `globe()` (the planet renderer, itself several noise functions deep) at four places, so after inlining `main` held about 3,900 noise-hash evaluations. A first compile on a graphics card can then take tens of seconds. If it took more than 24 s, startup counted it as a failure and switched to Canvas graphics. Because Chrome caches compiled shaders, the next start was often fast, so it happened only sometimes. Two changes:
  - `globe()` now has two call sites instead of four (own body, parent body), which halves what the compiler inlines. All 9 shader test views (orbit, Moon with Earth, Saturn rings, warp, surface descent with and without parent) render identical pixels before and after.
  - A slow compile is no longer a failure. Startup waits up to 3 minutes per shader (first frame: 2 minutes), and after 1.5 s says "the first start on this graphics card can take up to a minute (N s)". Cancel loading still works. In `startup-recovery.py` a simulated 26 s compile reaches WebGL2 now; on 0.16.2 the same run ends in Canvas graphics.
- **Loading looked frozen at 88 %.** At "Rendering first frame" the graphics driver compiles shaders on the first draw (about 2.5 s on the test renderer), and the bar stood still. The bar now keeps moving during that wait, and after 1 s the status shows the elapsed seconds.
- When the game falls back to compatibility (Canvas) graphics, the notice now names the reason, for example "Hardware-accelerated WebGL2 unavailable".

## 0.16.2

- **The ship still went into the planet.** Collisions kept only the ship's centre point 0.65 units above the surface, but the drawn ship reaches 3.12 units from its centre (mesh radius 2.08 at scale 1.5). Pushing sideways, backwards or down into the Earth sank most of the ship into it: in 0.16.1 a strafe put a ship vertex 1.75 units inside. Collisions now keep the whole model outside the planet (centre at 31.3 or more), every moon and the parent planet (`SHIP_R=3.3`). The 0.16.0 and 0.16.1 tests only checked the ship's centre point, so they passed. New test `ship-hull-clearance.py` places every vertex of the real ship mesh as drawn while flying in from nine directions at the Earth, the Moon and the Earth seen from the Moon; it fails on 0.16.1 and passes now. The relay accepts orbit positions from 27.9, so nothing changes there.
- **Descend and Scan only near the body.** The 0.16.0 limit (60 units from the centre) was larger than the arrival distance (about 55), so both were available right after arriving. They now work at 12 u altitude or less (40 from the centre); at the arrival point the buttons are disabled and L and F say to fly closer. Browser tests that descend from the arrival point fly in first (`tests/flyclose.py`).

## 0.16.1

Fixes found by playing the whole loop on WebGL and on the Canvas fallback (orbit, descent, scan, sample, excavate, lens, upgrades, instruments, lift-off, travel to Mars and Europa). Protocol and rules unchanged.

- **The ship could fly through a planet.** In orbit around a moon, the parent planet (for example the Earth seen from the Moon) is a solid-looking body inside the orbit zone, but nothing stopped the ship: in 0.16.0 a flight at the Earth from the Moon reached 2.1 units from its centre (radius 17). It is now solid (closest 18.2 in the test). The crosshair selection, G and the Canvas fallback now all use the place where the planet is drawn; 0.16.0 selected it at a different point and drew it three times too large on Canvas.
- **Escape did nothing in Instruments**; you had to click "Return to flight". Escape and I now return to flight. The Instruments header still said "Solar Infinite".
- Moons: messages say "moon" instead of "planet" ("Fly toward the moon to descend"), and the orbit task line says how close you have to be ("Fly within 60 units of the moon to scan or descend").
- Help (K): removed two duplicate rows (G and F/X were listed twice), added M (sound), K (this help) and Esc (menu, settings, quit); "N / I" now reads "Navigation / instruments".
- Fleet contacts in solo no longer show the multiplayer legend, a leftover "Presence update 2" and a Refresh button that does nothing.
- `start.sh`: a `relay.txt` saved on Windows (CRLF line ends) was rejected as an invalid address. The address now reaches the browser through a small local page (`.play.html`) that forwards to `index.html#relay=…`, because some systems drop the `#…` part of a file address. Addresses may only contain the characters an https address needs. Checked in a real browser: the page forwards and the connect dialog shows the address.
- Tests: `orbit-controls.py` flies into the parent planet from the Moon (fails on 0.16.0, passes now) and checks it is drawn where it is selected; `launcher.test.mjs` uses a CRLF `relay.txt` and an address with markup.
- Checked and left as is: the relay rejects malformed and oversized requests, has connection timeouts and accepts only ASCII callsigns; dynamic HTML in the client only inserts fixed text, body names or escaped names. The "GPU stall due to ReadPixels" warnings come from test screenshots, not from the game.
- Not verified: hardware GPU timing (the software renderer used here shows 200 to 750 ms long tasks during descent, which may be software rendering), Windows and macOS launchers on real machines.

## 0.16.0

Fixes to flight and the menus, and a launcher for Linux and macOS. Protocol and rules unchanged.

- **Terrain flicker on the Canvas fallback (F, region changes).** The Canvas path emptied the terrain whenever the survey region changed and drew nothing until the new terrain arrived (about ten frames, measured). The 0.8.1 fix covered WebGL only. Canvas now keeps the old terrain, shifted to the new anchor, until the new one is built. New test `canvas-terrain.py` (no GPU, the full scan, sample and excavate flow, zero empty frames across region changes).
- **N did not preselect the selected body.** The N key press was also typed into the destination list when it received focus, which jumped to "Neptune". N and the digit keys now cancel the key press. Test: `orbit-controls.py`.
- **Moons.** They were never drawn on the Canvas fallback (a condition that could not be true). They are now drawn there too, smaller (radius 1.4 to 3.2 units instead of 3 to 8) and never below about three pixels on screen. They are solid: the ship is pushed out of a moon instead of flying through it.
- **Planets from a moon (historical 0.16.0 description).** This release described moving the Canvas parent planet to the selection point as a distant backdrop. Superseded by 0.16.1: the parent planet is a solid orbital body, with rendering, selection, G guidance and collision using the same position.
- **Descend and Scan only near the planet** (within 60 units of its centre; the surface is at 28). Far away the buttons are disabled and L and F say so. Before, Descend from any distance in orbit started the entry.
- **G in orbit turns the ship toward the selected body** (a moon, or the parent planet when at a moon); with nothing selected, toward the planet.
- **Track shows its key.** The buttons read `Track · Y`, the help lists `Fire / track contacts  Z / Y`.
- **Quit.** The menu (Esc) has a Quit button: it leaves the relay, stops flight and shows a closing screen (a page the browser did not open by script cannot always close itself, so it says to close the tab). `Start.cmd`, `start.sh` and the `start-local.mjs` menu have `0  Quit`, and the address prompt accepts Q.
- **Linux and macOS.** `start.sh` (and `Start.command` for a double-click on macOS) does what `Start.cmd` does: no `.mjs` file means a player package that asks for the relay address; with the relay files a menu (relay and game, relay only, play on another relay, solo, quit); missing files are listed. The relay needs Node.js 22 or 24, which the script checks. The intended player layout contains both scripts; generated ZIP contents are unavailable for verification here.
- Not reproduced: flying through the main planet in orbit. It is solid in the tests (a ship placed inside is pushed out; flying at it descends from 34 units). The cases that could be flown through were the parent planet on Canvas and the moons, both fixed. If it still happens, say at which body and view.
- Not verified: `Start.cmd` on Windows, `start.sh` and `Start.command` on a real macOS (tested here with sh, bash and dash on Linux, with the browser opener disabled), the relay behind an HTTPS proxy, real OSG.

## 0.15.0

Naming, a launcher that looks at what is installed, and a separate player package. Protocol and rules unchanged.

- **The gateway is now called the relay** everywhere from this release on: `osg-gateway.mjs` is `osg-relay.mjs`, messages, documentation, tests and the client text say relay. Entries below this one keep the old word as history. Upgrading an existing world: rename `.solar-field-gateway.json` to `.solar-field-relay.json` in the world folder (the relay says so if it finds the old name).
- `Start.cmd` checks the folder. No `.mjs` file: it is a player package and only asks for the relay address (https, or plain http for localhost). Relay files and `index.html`: a menu with relay and game, relay only, play on another relay, solo. Relay files without `index.html`: relay only. Some but not all relay files: it lists the missing ones.
- The launcher (`start-local.mjs`, logic in the new `launcher-config.mjs`) asks for the gameplay settings: port, local or public access, pilots online, join burst and per-minute limits, base sites per body, automatic seasons and their wait. Saved in `.local-osg/settings.json`. `--mode`, `--set name=value`, `--yes`, `--relay`, `--add-key NAME`, `--help`. `--add-key` creates a per-tester key in `.local-osg/keys.json` (the launcher now always passes this file to the relay).
- Public mode (`listen=public`) accepts any Host and lets the downloaded page (file origin) call the relay; local mode stays loopback only. New relay setting `OSG_HOST` (IP address to listen on, default 127.0.0.1; loopback only in local test mode).
- Client: `index.html#relay=ADDRESS` pre-fills the connect dialog and Play opens it. The address must pass the same check as the Base URL field; the key is never read from the address.
- Historical packaging report: a shell builder produced full and player ZIPs of one version, with no server modules in the player layout. That builder and its output archives are absent here; this is not a reproducible current packaging command.
- Tests: `launcher.test.mjs` (detection, settings and limits against the relay's own, command line, Start.cmd structure, `--add-key`, `OSG_HOST`, file-origin rules) and `relay-prefill.py` (real browser). A mistyped `--set` name is an error in every mode.
- Not verified: `Start.cmd` and its PowerShell address check cannot run on this system (Linux). They are checked statically and by reading; run it once on Windows. The relay behind a real HTTPS proxy and the real OSG install with the new menu are also not run here.

## 0.14.1

Fixes found in a review of the 0.14.0 compaction. Protocol and rules unchanged.

- A retried field command whose event had already left the gateway's window (the pilot was away for more than about 1,000 events) was not recognised, so the retry could write a second event. The gateway now also keeps each pilot's newest command from the whole archive, which covers the one command a client can retry, and returns the event in the response (`request`). New test: `retry-after-fold.test.mjs`; it fails on 0.14.0.
- Client: the expected tip of a field command fell back to `ROOT` instead of the fold's tip when the window was empty; the connection panel showed the window size as "Persisted events" instead of the total; free-flight supply rewards could skip events at a rebase.
- OPERATIONS.md still described the old 8,192-event limit at the top.

## 0.14.0

Event-history compaction: the event count can no longer end a season. Game rules and protocol name are unchanged; the poll/join responses changed (`since`, `base`, `eventLimit`), so clients older than 0.14.0 do not work with this gateway.

- The gateway stores history as pages of 256 events plus one record per event, and keeps in memory a fold of everything older than a window of 1,024 to 1,279 events. Writes cost about 0.9 KB per event instead of rewriting the whole history (about 37 KB at 8,192 events). Old inline histories are migrated at startup.
- The client receives the fold and the window (a delta when it is current, a fresh fold when it fell behind) and computes the same results as before: deposits, refill timers, observations, ledgers.
- The fold is proven equal to full replay: `tests/fold-equivalence.test.mjs` compares gateway and client against a frozen copy of the 0.13.1 implementation (`tests/oracle-log.mjs`) on randomized logs. The tamper check, canonical material and slot rules still apply to folded events.
- `OSG_MAX_EVENTS` (default 10,000,000) replaces the fixed 8,192 limit as a safety valve; local browser-only mode keeps 8,192.
- New tests: `fold-equivalence`, `compaction` (gateway, including restart), `compaction-client.py` (browser, including a long absence). `paged-history`, `history-epoch` and `world-full-hud` were adapted.
- Known: request-id duplicate detection and non-game recovery time cover only the window; not verified against the real OSG store beyond the pinned smoke test.

## 0.13.1

- Event history: decided not to add snapshot compaction. Measured from the code, the log cannot be filled quickly: events exist only at the 18 deposit sites per solid body, one probe per pilot per site, 3 excavations per site per refill window, the ship must be on site, braked and with a live pose, and writes are at least 0.5 s apart. The 8,192-event limit is therefore one season of tens of pilot-hours, and since 0.12.1 a full log rolls the season over by itself. Reasoning is in OPERATIONS.md.
- Fixed a race in the flight status hook (`solarFlightStatus`) that could throw when a transfer finished between two reads of the route; found by a suite run.
- A full history now tells pilots that a new season follows (before: "contact host" / "archive the world").

## 0.13.0

Cleanup of leftovers. This is an experiment without real users, so nothing is kept for old data or old servers. Protocol and game rules are unchanged.

- Removed the old connection modes from the client (OSGSim v28 hub, v0.4 world service, "legacy potential-world gateway"), the protocol selector, the "OSG time" button and their documentation text. Joining always uses the shared fleet gateway.
- Removed `GET /api/potential-world` and `POST /api/potential-world/events` and `OSG_ALLOW_LEGACY_WRITES` from the gateway; the fleet protocol carries all state.
- New: per-tester access keys with instant revocation (`OSG_FIELD_KEYS_FILE`, `tools/keys.mjs`, `tests/keys.test.mjs`). The main `OSG_FIELD_TOKEN` is unchanged.
- Removed 12 test scripts that no longer matched the interface and failed (`browser-audit`, `browser-explorer`, `browser-flight`, `browser-free-flight`, `browser-multiplayer-audit`, `browser-presence`, `browser-sol-infiniti`, `cinematic-preview`, `continuum-visual`, `expedition-integration`, `expedition-renewal-touch`, `expedition-shared`) and a stale results file. `touch-layout.py` and `edge-hud.py` still pass and are now part of the browser run. `native-render.py` keeps only `--globe-smoke`.
- Removed unused variables and an unused function in the client, unused variables in tests, and a promise pattern the linter rejects.
- OPERATIONS.md: access keys, honest limits (history length is the season length; the single-file client is deliberate).
- Not done, on purpose: event-history compaction (seasons roll over automatically), pruning of stored pilots (growth is bounded by the join limit and keys), splitting `index.html` (offline double-click use).

## 0.12.1

Fixes after a review of 0.12.0. Protocol unchanged.

- A full field history (8,192 events) now ends the epoch as well, so the season rolls over after the grace period. Before, such a world stayed blocked until the operator archived it by hand. The banner names the reason.
- Season supervisor: the launcher's shutdown is forwarded to the gateway over IPC, so the graph is closed cleanly also on Windows (a signal there terminates the process at once). If the launcher disappears, the supervisor and the gateway stop instead of holding the port. A shutdown that arrives while a season is being archived no longer starts a new season.
- Client: a base left for more than 24.8 days showed 0 stored materials and could not be collected (32-bit overflow); it now shows the full store.
- Client: a wrong gateway access key no longer reloads the page with a "new season" message; only an unknown pilot does.
- Gateway performance: the shared base list is built once per change instead of once per nearby ship on every pose update, and the base index is reconciled only when a pilot is loaded, not on every request.
- START-HERE.txt: removed an outdated claim that the gateway is identical to an older release; added a note on seasons.
- Tests: `history-epoch.test.mjs` (full history, IPC shutdown, launcher loss); `harvest-ui.py` checks a 30-day-old base.

## 0.12.0

- Moons are drawn in the orbit view of their parent planet (Earth: Moon; Jupiter: Io, Europa, Ganymede, Callisto; Saturn: Titan, Enceladus; Neptune: Triton), in 3D and in the Canvas fallback. Each has a label with its distance and a ring on the radar. Positions are illustrative slots inside the 250-unit orbit zone; they are not the real orbits.
- Moons can be selected by holding the crosshair on them for 1.2 s (the selected moon is brighter and labelled "selected"). `N` then opens the transfer dialog with that moon preselected. The parent planet can still be selected the same way when you are at a moon.
- New season starts automatically. When the epoch ends, the gateway waits a grace period (default 3600 s, `OSG_SEASON_GRACE_SEC`), archives the world to `<data dir>-season-<date>` with a `REVEAL.txt`, and starts a new world with a new seed. Pilots of the old season rejoin as new pilots. The result board and a countdown show until then. This needs the gateway to run with `OSG_FIELD_DATA_DIR` set; `OSG_SEASON_AUTO=0` or `OSG_SEASON_GRACE_SEC=0` turns it off, and `node tools/new-season.mjs` still works by hand.
- Tests: `season-auto.test.mjs`; `dwell-select.py` covers moons.

## 0.11.0

- Bases stand on fixed sites. Each rocky body has 3 (`OSG_BASE_SPOTS`, 1 to 10). A base can only be built in a region that holds a free site, at its centre. Free sites show on the radar as grey squares.
- Every pilot sees every base in the surface view and on the radar, also while the owner is offline. The sites are stored in a shared index that is written in the same commit as the pilot record, so a base is never half-built. Bases built before the index existed are added when their owner next connects.
- Bases are collected only by landing: stored materials are credited when you are within 40 units of your own base. Uncollected materials cannot be spent, and upgrades no longer collect them.
- Base safe zone: within 45 units of any base nobody can be hit, and nobody there can fire.
- Filling every site of every body ends the epoch: builds stop, all pilots see the result board, and the operator runs `node tools/new-season.mjs`.
- Bases cost 30, 60 and 100 materials (were 12, 24, 40). Material sites refill more slowly: ore 600 s, regolith 360 s, volatiles 180 s (were 150, 90, 45).
- The orbit zone around a body is 250 units (was 180), so a flight out to a moon's orbit stays inside it. The gateway accepts orbit poses up to 250.
- Pointing at a body long enough selects it: resting the pointer on a body in the navigation atlas selects it after 0.7 s; holding the crosshair on the parent planet for 1.2 s while at a moon selects it, and N opens the transfer dialog on it.
- Surface combat is covered by a gateway test (two pilots see each other and fight on the surface, also across neighbouring regions; terrain blocks shots).
- Drones: there are no drones in multiplayer (the client creates them only in solo play). Not changed in this release.
- Tests: `harvest.test.mjs` (sites, index, collection by landing), `base-sites.test.mjs` (epoch end, orbit zone), `surface-combat.test.mjs` (safe zone), `dwell-select.py`, and an updated `harvest-ui.py`.

## 0.9.1

- Your harvester bases now appear in the 3D surface view of their body: a golden habitat with a drill tower, four pylons and a tall glowing marker mast that can be seen from several hundred metres. It stands at the edge of the survey cell where you built it. Drawn in both the WebGL and the Canvas fallback renderers.
- Gateway: a base now remembers the survey cell where it was built (`region`). Bases built with 0.9.0 have none; the client places those deterministically per pilot and body.
- Only you see your bases. Other pilots' screens do not show them yet.
- Tests: `harvest.test.mjs` checks the stored region and old records; `harvest-ui.py` lands on the body and checks the base is drawn.

## 0.9.0

New feature: harvester bases. Protocol unchanged (`sol-infiniti-v2`); clients and gateway must both be 0.9.x.

- Upgrades has a new "Harvester bases" section. Build a base on the rocky body you are at. The first costs 12 materials, the second 24, the third 40. One base per body, three per pilot.
- A base mines 1 material every 5 minutes for the pilot who built it, whether or not that pilot is online. Only the owner gets the income. Each base stores up to 36 while you are away; beyond that it stops until collected.
- Income is part of your spendable balance at once (HUD `MAT`, Upgrades, deposits). It is banked into your pilot record when you upgrade or build, and automatically when a base is half full, so nothing is lost during normal play.
- Gateway: new `/api/fleet/base` and `/api/fleet/collect`; `self.harvest` in fleet responses. Income is computed from stored timestamps, so it needs no background timer and survives restarts. Upgrades, deposits and bases share one balance calculation.
- Solo play has no bases (they need the fleet clock).
- Tests: `harvest.test.mjs` (server rules, cap, banking, corrupt records, restart) and `harvest-ui.py` (build in the panel, live balance, automatic collection, server ownership).

## 0.8.3

Audit release on top of 0.8.2. Protocol unchanged (`sol-infiniti-v2`).

- Reduce visual motion now starts OFF, so the wormhole transfer plays by default. It no longer follows the operating system's reduced-motion setting. A value you choose in Settings is saved and kept. A saved value you never chose yourself (written by an older version from the OS default) is ignored.
- The game's stylesheet no longer applies the OS reduced-motion setting on its own. Its seven reduced-motion rules now follow the in-game setting only, so turning the option off restores all motion.
- Fixed: the arrival fade after a planetary transfer never played. The function existed but nothing called it, in every release so far.
- Fixed: a transfer started while looking almost straight down over a planet's pole threw an error on every frame (a `const` value was reassigned in the transfer camera). Frames were skipped until the camera turned.
- Gateway: the page is served gzip-compressed (about 131 KB instead of 408 KB) with an ETag, so a reload with an unchanged page gets a 304 and no download.
- Gateway: the "already sampled" refusal now says to excavate instead of "recover".
- Removed five unused client functions (crater cells, exterior smoothing, resident region list, entry progress, expedition switch) and two unused variables.
- Tests: `reduce-default.py` (starts off under OS reduced motion, persists an explicit choice, ignores a legacy value), `html-delivery.test.mjs` (gzip, 304, headers). `motion-setting.py` now also checks that the arrival fade plays at full length. `browser-audit.py` updated for the new default.

## 0.8.2
Settings clarification only. Based on the untouched 0.8.1 release. Protocol unchanged (`sol-infiniti-v2`).

- Reduce visual motion now explicitly describes which transfer effects are disabled (star tunnel, planet zoom and arrival fade), and how to restore them.
- Navigation displays a warning before engaging a transfer when reduced motion is enabled.
- Existing motion preferences, defaults, shaders, rendering, travel mechanics, gameplay, persistence and launcher are unchanged. Gateway change is release metadata only.

## 0.8.1
Controls and display fixes. Protocol unchanged (`sol-infiniti-v2`).

- F scans and samples only. Excavating is X, labelled "Excavate · X" everywhere (it was also labelled "Recover" and F also did it). On touch screens an Excavate button appears next to Scan once a deposit is sampled. After a sample F says "Deposit sampled · press X to excavate".
- "Recover" is now "Excavate" in the messages, task label, help and history list ("Regolith excavated · fuel +30, hull +12, shield +20").
- The deposit line in the panel names the deposit and what excavating yields, for example "Ore · excavate: MAT +4 · fuel +15 · hull +30 · shield +15 · 3/3 available". Before sampling it says "Unidentified deposit · sample (F) to identify".
- Fixed: the landscape disappeared for about a second. Stopping over a new survey cell (as you do before pressing F) re-anchored the region and discarded the terrain until the worker rebuilt it. On the WebGL path the old terrain now stays, shifted into the new frame, until the new terrain arrives. The Canvas fallback is unchanged.
- Fixed: the first Scan next after finishing a deposit showed only a broad signal with the distance rounded to 50 m (a deposit 14 m away read "0 m"). If the next deposit is within scan range it now goes straight to the regional bearing with the exact distance.
- Tests: `excavate-flow.py` (F does not excavate, X does, panel text, Scan next gives meters, terrain never empty on the WebGL path; verified to fail without the terrain fix). `expedition-touch.py`, `first-loop-bot.py`, `sfx.test.mjs` updated.
- Not verified: the terrain shift on real GPU hardware (checked with software WebGL; screenshots across region changes differ by about 2 of 255 grey levels, no jump).

## 0.8.0
Sound and lasers. Protocol unchanged (`sol-infiniti-v2`); the gateway now also relays a shot counter so other pilots can draw your shots.

- Sound is on by default, and the first click or key starts the audio context. M mutes and the choice is saved. The engine hum was about 30 dB too quiet and mostly below laptop speaker range; it is now louder with mid-range harmonics that rise with speed.
- Synthesized effects (no audio files): your laser, a hit marker, damage taken, drone shots, other pilots' shots (quieter with distance), scan and bearing found, refused actions, warnings, recovery and ship disabled, upgrades and deposits, and ship lost.
- Lasers are drawn on a canvas as tapered bolts with a glow, from two guns on your ship (chase and cockpit views) converging on the target or the crosshair, with a muzzle flash and an impact flash. Defense drones fire red bolts at you. Remote pilots' shots appear as amber bolts.
- A slow frame no longer hides a bolt: each bolt is drawn at least once even at low frame rates.
- Gateway: `combat` in pose responses carries `shots` and `shotAgo` for each nearby pilot (about 25 bytes per pilot).
- `solarFlightStatus()` reports `audio` (on, context state, effects requested and played) and `fx` (bolts spawned, drawn, impacts).
- Not verified: how it sounds and looks on your hardware. Tests check that effects are requested and played, that bolts put pixels on the canvas, and that a second pilot sees the first pilot's shots. They cannot judge volume or taste. Tell me what to change (pitch, loudness, bolt thickness or colour).
- Tests: `sfx.test.mjs` (message to effect mapping), `fx-audio.py` (two pilots: audio running, bolt pixels, remote shots, mute).

## 0.7.1
Bug-fix release from the audit. Protocol unchanged (`sol-infiniti-v2`).

- Pilot credentials now survive closing the browser: they are stored per server and world (localStorage; sessionStorage if the browser blocks it), up to 8 pilots. A tab claims its pilot with a Web Lock, so a second tab opens a new pilot instead of controlling the same ship; "Resume my previous ship" takes the most recent free one.
- A wrong access key no longer erases stored pilots. Only a rejected pilot credential is dropped.
- Render cadence follows the display's refresh rate (measured from animation frames). 144 Hz renders every 2nd refresh (72 fps), not every 3rd. `solarFlightStatus().graphics.refreshMs` shows the measured interval.
- The HUD `MAT` shows spendable materials (earned minus spent and deposited), not the lifetime total.
- Solo upgrades reset when the solo world has fewer materials than were spent (world reset).
- The outpost version carries a per-start prefix, so a gateway restart cannot hide the outposts from a client that holds an old number.
- A deposit is one atomic write. Spending is the sum of upgrades and deposits.
- The beacon shield bonus applies only after the ship has arrived at the body.
- `new-season.mjs` refuses to run while a gateway is live (`.gateway.pid`).
- The upgrade notice appears once when something becomes affordable. The panel key is shown as "` / ^" (German keyboards).
- Known limits, unchanged: callsigns are unique among online pilots only; the event log still stops at 8,192 events (snapshot compaction is not built).
- Tests: `pilot-tabs.py`, `render-gap.test.mjs`, extended `outposts`, `new-season`, `upgrades-ui`, `world-full-hud`.

## 0.7.0
Performance: the dynamic resolution controller no longer overreacts to one hitch. Protocol unchanged (`sol-infiniti-v2`).

- Why: your hardware capture showed a locked 60 FPS (p50 16.7 ms, p95 16.8 ms) but a render size of only about 28% of the window's pixels. One long frame (up to 1 s) used to count fully in the 0.8 s average and lowered resolution, and recovery took about 32 s.
- Frames over 100 ms are no longer part of the average. If nearly every frame is that slow, the controller still scales down (20% per window).
- Recovery is twice as fast: +8% every two stable windows (about 11 s from 0.53 to 0.9).
- The game now starts at the quality setting's full resolution (0.9 on Medium, 1.0 on High) instead of capping at 0.65; a slow machine scales down within about a second.
- `?perf=1` capture: `solarPerf()` now returns `longLog` (when each long task happened, the view and body, whether the tab was hidden), `slowestFrame` (size and time), `visibility` changes, and `game.renderScale`. This shows whether a long task belongs to descent, entry, or a background tab. `solarFlightStatus().graphics.renderScale` has the current scale.
- Not done / not verified: the 1,046 ms long task in your capture is not explained yet (likely terrain generation or shader compilation at descent; the new capture will say). No hardware measurement of this release exists; the tests cover the controller logic, not the GPU. No draw-call or triangle budgets were set.
- Tests: `perf-scaler.test.mjs` (the controller as a pure function: hitch ignored, real slowness scales down, floor and cap, recovery time), `perf-capture.py` (capture fields; no overlay without `?perf=1`).
## 0.6.0
Fair play. Protocol unchanged (`sol-infiniti-v2`).

- Secret ore key: new ore outcomes (rich or poor) are rolled on the server with a secret per-world key in place of the public seed (the roll is `rnd(key/body/region/seq/parent)` compared with the public region probability; client and server model code stay identical). The terrain seed alone can no longer predict outcomes (a seed-based predictor is wrong for about half of regions in the test). The key is stored in `.material-key` in the world directory (mode 600). Its SHA-256 is published as `materialCommit` in `/api/version` and in every fleet response, so a tester can note it at season start. `tools/new-season.mjs` writes `REVEAL.txt` with the key into the archived season, so anyone can check that outcomes were not changed. Events recorded before 0.6.0 are untouched.
- Movement limits: a pose that jumps farther than 1.5 times the fastest ship speed allows (orbit 96 units/s, surface 218 m/s, plus 6 units of slack) is refused (409) and the last valid pose is kept. The check runs against the last accepted pose for up to 5 seconds, so pausing for a second does not reset it. A real-browser flight test (descent, boosted surface flight, ascent, orbit) must produce no refusals.
- Aim limits: a shot's aim is clamped into a cone around the ship's last reported heading (0.3 rad plus 2.5 rad per second of pose age). A fast flick shoots slightly short instead of being refused; a snap away from the heading cannot reach a target.
- `tools/new-season.mjs` now also reveals the season key.
- Tests: `fair-play.test.mjs` (key dependence, key file and commitment, teleport, speed, aim snap), `fleet-flight.py` (honest flight is never refused; checked to fail when the limits are made tiny), reveal in `new-season.test.mjs`.
- Not done: a client-side snap-back when a pose is refused (the cheater's own screen is unchanged; others and combat use the last valid pose); a verifier script that replays a season from `REVEAL.txt`; hiding the terrain seed (it stays public by design); limits are generous on purpose (a cheater could still move 1.5 times faster than honest ships, or jump after 5 idle seconds).
## 0.5.0
Shared outposts and a season board, on top of 0.4.0 upgrades. Protocol unchanged (`sol-infiniti-v2`).

- Outposts: pilots deposit materials at the rocky body where they are (Tools, Upgrades, or the backquote key). Deposits use the same material balance as upgrades. When a body's outpost reaches 30 materials, a beacon comes online for everyone at that body: shield regeneration is doubled and the hull repairs slowly (0.5 per second) once you have not been hit for 8 seconds.
- Season board: the top ten pilots by materials deposited, shown in the panel. It resets with a new season (`tools/new-season.mjs`).
- Stored per world in one outpost record in OSG, not as field events, so it does not use up the 8,192-event limit. The server sends it only when it changes.
- Callsigns: a callsign already online gets a suffix (Surveyor, Surveyor-2, ...). Resuming keeps the assigned name.
- The in-game controls list now includes the upgrades key.
- Not done: a visible beacon in the 3D scene or on the HUD (it appears only in the panel); the bonus applies to everyone at the body, not just nearby ships; the threshold of 30 and the bonus sizes are constants that need your two-pilot playtest; no limit on deposits per pilot.
- Tests: `outposts.test.mjs` (callsigns, deposit rules, beacon, board, restart, regeneration measured in real combat), and the fleet browser test now deposits through the panel.

## 0.4.0
A reason to play: ship upgrades bought with materials. Protocol unchanged (`sol-infiniti-v2`).

- Three upgrades, three levels each: **Scanner** (regional sweep range +30% per level), **Armor** (damage taken -15% per level), **Cannon** (fire rate +15% per level). Prices: scanner and armor 6 / 12 / 20 materials, cannon 8 / 14 / 22. The price table lives in `UPGRADE_COSTS` in the client and the gateway; a test checks that they match.
- Materials are the ones you already earn: each recovery gives 1, or 4 for a rich deposit. Spending is permanent and stored in the pilot record, not as field events, so upgrades do not use up the 8,192-event world limit.
- Open the panel with the backquote key or Tools, Upgrades. In orbit a message tells you when you can afford something.
- Fleet: `POST /api/fleet/upgrade {kind, expectLevel}`. The server computes your balance from your own recoveries in the event log, charges the price, and applies armor and cannon in combat. A repeated or stale request is refused (409). Solo: levels and spending are saved in the browser (localStorage) and are not tamper-proof; that is fine for solo.
- Not done: shared outposts and a season scoreboard (also part of the plan's reason-to-play release); a hull upgrade (replaced by armor, because hull is capped at 100 in many places); an in-game controls-list entry for the new key; balancing, which needs your two-pilot playtest (prices and effects are constants).
- Tests: `upgrades.test.mjs` (prices, limits, persistence across restart, armor and cannon in real combat), `upgrades-ui.py` (solo panel), `upgrades-fleet.py` (browser buys against the real gateway and the server holds the purchase).

## 0.3.0
Server minimum for a small group of testers. Protocol unchanged (`sol-infiniti-v2`).

- No false conflicts: game pilots' field events are no longer rejected with 409 "Field changed" when another pilot acted first. The server applies events in order; a stale tip is accepted. (Legacy, non-game clients keep the tip check.)
- New-pilot rate limit: `OSG_JOIN_BURST` (default 30) and `OSG_JOIN_PER_MIN` (default 30), server-wide; excess joins get HTTP 429. Pilots rejoining with a stored credential are exempt.
- Capacity: the gateway warns at 90% of the 8,192-event limit (at startup and when crossed); the HUD shows `WORLD nn% FULL` from 90%.
- Seasons: `node tools/new-season.mjs --confirm-stopped` archives the world (renamed, never deleted); the next start creates a new world. A client whose saved pilot credential is no longer valid joins again as a new pilot instead of dropping to solo. See OPERATIONS.md.
- Tests: `join-limit.test.mjs`, `new-season.test.mjs`, `world-full-hud.py`; the main test now proves a stale tip is accepted.
- Not done: snapshot compaction (the 8,192-event limit is still a hard ceiling per season), pilot-record pruning, per-tester revocable keys, per-address join limits.

## 0.2.0
The first ten minutes. Shared-world rules are unchanged.

- Solo: defense drones appear only after your first recovery, so the first loop (land, scan, sample, recover) has nothing shooting at you. Prompts say what to press next.
- Warnings: a message when drones come within 75 m, then "Under fire", "Shield down" and "CRITICAL" lines while being hit; the loss message names the cause. Recovery blocked by drones says how many and how to clear them.
- Guide pauses while you steer and resumes when you release the keys (Space still cancels it).
- Scan during atmospheric entry answers "available once entry completes" instead of doing nothing. Repeat descents and ascents are about 38% shorter once you have scanned something.
- The SOLO · LOCAL badge dot no longer covers the first letter.
- Tests: `tests/first-loop-bot.py` (a bot using only L, F and G completes loop 1 in about 45 s; the drone warning precedes any damage message). `expedition-touch.py` now expects no drones in loop 1 and dogfights in loop 2.
- Not done: a single function that derives the next-action prompt from state; hold-L fast-forward. The code split planned as 0.2.0 is postponed.

## 0.1.0
First numbered release. Behaviour is unchanged except where listed.

- Version `0.1.0` in the client (`VERSION`, menu footer, `solarFlightStatus().version`) and gateway (`GET /api/version`, startup log). `tests/version.test.mjs` fails if they disagree.
- Protocol bumped to `sol-infiniti-v2` (new asteroid events are unreadable by older clients). Game clients send `clientVersion` on join; the gateway answers HTTP 426 when the major.minor differs. Existing pilots upgrade automatically when they rejoin with a v2 client.
- `?perf=1` overlay and `solarPerf()`: frame p50/p95/max and long tasks. GPU timer queries are not included.
- Tests: `one-start-browser.py` honours `CHROMIUM_PATH`; `terrain-worker.py` no longer assumes the Canvas renderer. GitHub Actions workflow added (`.github/workflows/ci.yml`; not yet run on GitHub).
- Removed references to three documents that were not in the package.

Pinned OSG source confirmed: `bellodox/OmniSpatialGraph` branch `multi`, head `d4ba8db`.
