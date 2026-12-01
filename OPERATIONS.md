# Operations

## Starting the relay
`Start.cmd` (Windows), `Start.command` (macOS, double-click) or `sh start.sh` (Linux and macOS; needs Node.js 22 or 24) shows what is installed and offers only that: relay and game, relay only, play on another relay, solo. A folder without any `.mjs` file is a player package and only asks for the relay address. Without a menu choice: `Start.cmd --mode server` (relay only), `--mode both`, `--yes` (no questions), `--set name=value`.

Gameplay settings (asked on the first relay start, saved in `.local-osg/settings.json`, shown on later starts):

| Name | Default | Range | Relay setting |
|---|---|---|---|
| `port` | 4378 | 1024 to 65535 | `PORT` |
| `listen` | local | local or public | see below |
| `players` | 128 | 2 to 256 | `OSG_MAX_PLAYERS` |
| `joinBurst` | 30 | 1 to 1000 | `OSG_JOIN_BURST` |
| `joinPerMin` | 30 | 1 to 1000 | `OSG_JOIN_PER_MIN` |
| `baseSpots` | 3 | 1 to 10 | `OSG_BASE_SPOTS` (set before the first start; changing it later changes which sites end the season) |
| `seasonAuto` | yes | yes or no | `OSG_SEASON_AUTO` |
| `seasonGraceMin` | 60 | 1 to 43200 | `OSG_SEASON_GRACE_SEC` (in seconds) |

`listen=local` accepts only this computer's own page. `listen=public` accepts any Host name and lets the downloaded player page connect; the relay still listens on 127.0.0.1 unless you set `OSG_HOST` (an IP address, for a proxy on another machine). Put an HTTPS reverse proxy in front: keys are sent as plain text over HTTP and the client refuses plain `http://` relays except on localhost. Every request needs a key in both modes.

Giving players access: send them the player package and the relay's `https://` address, or put the address in a file `relay.txt` next to `Start.cmd` before you send the package. Create one key per player with `Start.cmd --add-key NAME` (or `node start-local.mjs --add-key NAME`). The key is shown once. The master key printed at startup stays with you.

## World capacity and seasons
The shared world archives every sample and recovery as one event. History is compacted (see Known limits), so its length does not end a season. `OSG_MAX_EVENTS` (default 10,000,000) is only a safety limit: the relay warns at 90%, the HUD shows `WORLD nn% FULL` from 90%, and at the limit sampling and recovery are refused and the epoch ends.

Seasons start automatically: when every base site is taken or the archive reaches `OSG_MAX_EVENTS`, the relay waits `OSG_SEASON_GRACE_SEC` (default 3600), moves the world to `<data dir>-season-<date>` (with `REVEAL.txt`) and starts a new one. Requires `OSG_FIELD_DATA_DIR`; disable with `OSG_SEASON_AUTO=0` (or grace `0`). The relay then runs as a supervisor plus one child process (exit code 75 = restart for a new season).

To start a new season by hand (nothing is deleted):

1. Stop the game (Ctrl+C in the console).
2. `node tools/new-season.mjs --confirm-stopped`
3. Start the game again. A new world and seed are created; the old world stays in `.local-osg/world-season-<date>`.

Pilots from the old season no longer exist. Clients that still hold an old pilot credential join again as new pilots automatically.

## Limits and settings
- `OSG_MAX_PLAYERS` (default 128): pilots online at once.
- `OSG_JOIN_BURST` (default 30) and `OSG_JOIN_PER_MIN` (default 30): new pilots allowed in a burst and per minute, for the whole server. Returning pilots rejoining with their credential are not limited.
- Every new pilot record (about 0.4 KB) is stored until the season ends and the world is archived. The join limit bounds pilot-record growth to roughly 1 MB per hour at the default rate; actual season duration depends on play and settings. Revoke the key of a tester who floods joins (see Access keys).

## Access keys
`OSG_FIELD_TOKEN` is the master key: it always works and can only be changed by restarting the relay, so do not give it to testers. The launcher sets `OSG_FIELD_KEYS_FILE` to `.local-osg/keys.json` itself. For individual testers set `OSG_FIELD_KEYS_FILE` to a JSON file and manage it with `node tools/keys.mjs <file> add <name>` (prints the key once), `revoke <name>`, `remove <name>` and `list`. The relay re-reads the file within a second, so a revoked key stops working at once, without a restart or a new season. A pilot's own credential still needs a valid access key on every request. If the file becomes unreadable, the last valid list stays in force; a bad file at start stops the relay.

## Upgrades
Upgrade levels and total spent materials are stored per pilot in OSG (pilot record). They are lost with the pilot when you start a new season. Prices are the `UPGRADE_COSTS` constant in `osg-relay.mjs` and `index.html`; change both together (a test enforces it).

## Outposts
One outpost record per world holds deposits per body and per pilot. The beacon threshold (30) and the regeneration rates are constants in `osg-relay.mjs` (`OUTPOST_THRESHOLD`, and the shield and hull rates in `vitals`). A new season clears outposts and the board with the rest of the world.

## Season key
The relay creates `.material-key` in the world directory on first start and never overwrites it. Back it up with the world; losing it does not break the game (old outcomes are recorded in events) but new outcomes would use a new key and the published commitment (`materialCommit` in `/api/version`) would no longer match. Never share the file during a season. `node tools/new-season.mjs --confirm-stopped` reveals it in `REVEAL.txt` inside the archived season.

## Known limits
- Event history is compacted, so the event count does not end a season. The archive (pages of 256 events plus one record per event) stays in the graph. The relay keeps a fold (a snapshot of everything before the window, about 2 KB per 20,000 events) and the newest 1,024 to 1,279 events. Clients receive the fold and the window, and a pilot who was away longer than the window receives a fresh fold. Results are identical to replaying the whole log (`tests/fold-equivalence.test.mjs`). `OSG_MAX_EVENTS` (default 10,000,000, minimum 2,560) is only a safety limit; when reached, the epoch ends as before. Costs: about 0.9 KB of disk per event; a restart replays the archive once; a retried command is recognised through the window plus each pilot's newest command, which is enough because a client retries only its one pending command; the free-flight (non-game) expedition marker of a pilot's own last recovery looks at the window only; local (browser-only) mode keeps the old 8,192-event limit. Historical reports describe a passing pinned smoke test; it was not rerun for this analysis, and it does not establish real-store compaction acceptance (up to 32 events stay inline in the manifest). At the maximum possible rate (about 3.6 events/s) a 30-day season could exceed 10 million events, so raise `OSG_MAX_EVENTS` for long seasons.
- The join limit is server-wide, not per address. Per-tester keys are the tool for blocking a source.
- The client is one HTML file on purpose: it opens offline by double-click and ships as a single verifiable file. It is not split into modules.

## Architecture and development

### Documentation and source map

[README.md](README.md) covers play and deployment; [CHANGELOG.md](CHANGELOG.md) preserves release history rather than current acceptance; [AGENTS.md](AGENTS.md) is the agent entrypoint. The browser remains one offline-capable [index.html](index.html), with embedded styling, JavaScript, shaders, procedural geometry and audio. There is no root package manifest, build, lint, formatter or TypeScript configuration. Upstream engine installation/build steps are not game-repository build commands.

| Area | Source and boundary |
|---|---|
| Platform entrypoints | [Start.cmd](Start.cmd), [Start-Local-OSG.ps1](Start-Local-OSG.ps1), [start.sh](start.sh) and [Start.command](Start.command) select installed player/full/server-only layouts. Windows can bootstrap portable Node; Unix/macOS relay startup requires installed Node 22/24 and npm. |
| Launcher configuration | [launcher-config.mjs](launcher-config.mjs:7) defines required server files, available modes, validated settings, argument/address parsing and local/public environment mapping. [start-local.mjs](start-local.mjs:77) reads/writes persistent settings and runs the engine/relay. Public mode does not itself provide HTTPS or change the default loopback bind; see [bind validation](osg-relay.mjs:88). |
| Pinned upstream engine | [start-local.mjs](start-local.mjs:12) pins the source, adapter and audit overlay; [verification](start-local.mjs:31) rejects platform/Node-major/pin or byte mismatches. [source-tree.sha1](source-tree.sha1) is an upstream-engine Git blob manifest, **not a manifest of game files**. [zip-reader.mjs](zip-reader.mjs) validates the bounded bootstrap archives. |
| Shared authority | [osg-relay.mjs](osg-relay.mjs:88) serves the browser, validates fleet commands and persists the shared world through the pinned graph adapter. It has no renderer or continuous flight simulation. |
| Operator tools | [keys.mjs](tools/keys.mjs) manages tester keys; [new-season.mjs](tools/new-season.mjs) archives the stopped local world, not arbitrary VPS directories. |
| Checks | [run-current.mjs](tests/run-current.mjs:6) selects fixture/browser/native checks; [CI](.github/workflows/ci.yml:10) references that local test tree. See the distribution limitation below. |

Game state belongs to the launcher's dedicated local runtime, not repository OSG memory. The [directory marker guard](osg-relay.mjs:101) refuses an unmarked nonempty world directory. Before upgrading a pre-0.15 world, stop the relay and back it up, then rename the old world marker to the new relay marker as described in [upgrade instructions](README.md#upgrade-an-existing-installation). This is not a request to initialize or migrate agent memory.

### State and interaction flows

- **Play and join:** the menu precedes graphics allocation; [graphics startup](index.html:1032) distinguishes WebGL from Canvas compatibility. A validated remote-address fragment pre-fills the join dialog, not the access key. Unix player startup uses a local forwarding page to preserve that fragment. The separate [local-key fragment](index.html:1130) is accepted only on loopback HTTP. Automatic solo fallback belongs to combined relay-and-game startup, not server-only mode.
- **Travel and navigation:** [engage()](index.html:1056) submits the itinerary; clients animate the authoritative transfer while free-flight poses remain transient. Orbital parent-planet drawing, selection, guidance and collision use a consistent solid body. The working 0.16.2 client requires distance at most 40 from the current body centre (displayed altitude 12 u) to scan/descend. Orbital collision clearance reserves 3.3 units for the ship hull: the main-body floor is radius 31.3, moons use their radius plus 3.3, and the parent planet uses 20.3. Ascent completes outside that floor. G points toward the selected orbital target. See [flight bounds](index.html:545) and [collision handling](index.html:834).
- **Survey and retries:** [transact()](index.html:439) retains one pending request ID across retries/reloads. The [relay field checks](osg-relay.mjs:228) enforce deposit, prior sample, proximity and speed rules. [fleet request handling](osg-relay.mjs:255) reconciles retries; [write serialization](osg-relay.mjs:254) bounds queued durable writes. An ambiguous write is not evidence that nothing committed; a fenced store must be reconciled before resuming.
- **History:** [loadHistory()](osg-relay.mjs:124) validates/replays the archive and promotes longer inline histories. [persistEvent()](osg-relay.mjs:144) switches from inline at event 33; pages hold 256 events. Fold plus recent window and per-pilot retry identity are distinct from graph head and itinerary revision. Preserve the independent [replay oracle](tests/oracle-log.mjs).
- **Presence and rendering:** the [320 ms heartbeat](index.html:996) is independent of animation and hidden-tab rendering. Poses, combat and supplies have transient/session boundaries; discoveries, itineraries, purchases and bases are durable. Client-reported movement is bounded input, not independently simulated anti-cheat. Terrain workers embed function dependencies through [makeTerrainWorker()](index.html:802); dependency changes must work inside that isolated scope. Canvas retains the prior terrain basis across region changes while replacement geometry arrives.
- **Bases and seasons:** base/index writes and season archives remain server authority. Stop before manual archival; automatic seasons supervise a child process and restart on exit 75. Keep the world and material key backed up together.

### Commands and test boundaries

Run from the repository root with Node 22/24. These commands describe existing local files, not proof that they ran during this documentation task.

| Purpose | Command | Evidence boundary |
|---|---|---|
| Default selection | `node tests/run-current.mjs` | Three syntax checks, 28 direct scripts and two Node-runner files; stops on failure. No browser/native/live-engine acceptance. |
| Shared model | `node tests/renewal.test.mjs` | Source equivalence and controlled-clock resource rules. |
| Fold/oracle | `node tests/fold-equivalence.test.mjs` | Client/relay against independent frozen replay expectations. |
| Launcher/transport | `node --test tests/local-launch.test.mjs tests/launcher.test.mjs` | Fixture/static/platform-helper checks, not actual Windows/macOS launch. |
| Syntax only | `node --check osg-relay.mjs` | Parsing only; likewise check the local launcher, launcher configuration and ZIP reader individually. |
| Optional browser | `node tests/run-current.mjs --browser` | Default selection plus 24 Python scripts; requires Python, Playwright and usable Chromium. |
| Focused browser | `python.exe tests/terrain-worker.py` | Geometry streaming/diagnostic poses, not full gameplay or hardware acceptance. |
| Optional native | `node tests/run-current.mjs --native` | Default plus Linux Mesa EGL/GLES3 and Pillow globe readback; not native Windows acceptance. |
| Real engine verification | `node start-local.mjs --verify` | May download/install/build the pinned engine and write a disposable real OSG graph; not a harmless documentation check. |
| Start relay without browser | `node start-local.mjs --mode server --yes` | Starts the real game relay, may provision prerequisites, uses saved/default settings. |
| Archive stopped local season | `node tools/new-season.mjs --confirm-stopped` | Preserves old world and reveals its season key; requires stopping the relay first. |

The exact selection is in [run-current.mjs](tests/run-current.mjs:6); both optional flags can be combined. Set `PYTHON=python.exe` in Windows CMD for browser selection and set `CHROMIUM_PATH` to an actual Chromium executable. [CI](.github/workflows/ci.yml:17) installs Python Playwright/Chromium and locates that executable. Browser checks may use injected transports, software graphics, accelerated clocks or diagnostic poses; inspect their scope before interpreting results. [Native rendering](tests/native-render.py) is Linux-specific; [real OSG smoke](tests/real-osg-smoke.mjs) uses a disposable store and the pinned adapter. None proves remote HTTPS, sustained capacity, actual platform bootstrap or hardware performance.

Read-only browser diagnostics: [solarFlightStatus()](index.html:1152) exposes flight/fleet/renderer state, and [solarPerf()](index.html:1317) exposes frame/long-task data when performance diagnostics are enabled. Software-rendered timings are not hardware benchmarks.

### Distribution and validation limits

The current root ignore rules exclude all `.mjs` files and the entire local tests directory (including its Python files). Runtime modules and checks exist locally but `git ls-files` reports no tracked `.mjs` or `.py` files. CI nevertheless invokes that ignored test tree. Consequently this Git checkout does not distribute a complete runnable relay/test installation; local presence is not evidence that a fresh clone or release ZIP contains those files. No ignore/config/runtime change is part of this documentation correction.

No package builder, release ZIP or executable is available here. The player guide under tools is a template with a version placeholder, not a generated package. The separate exe branch is not merged into the current branch and is not evidence of shipped executable content. Exact historical bytes of ignored runtime files are unavailable: source inspection establishes current behavior, not a proven file-by-file runtime history.

The committed baseline is 0.16.1 at revision 79779883f052dc87514a087495d3e061ff1ebdd3 on Git branch 0.16. The working client and root player guide identify as 0.16.2, while the ignored local relay remains 0.16.1. Fresh Node 24.14.1 checks parsed four runtime modules and three inline client scripts; the exact-version regression failed on the client/relay mismatch. Matching major.minor still passes the join-version predicate, which is not the same as release consistency. The source comment mentions a ship-hull browser test that is absent from the current local test inventory; it is not acceptance evidence. The root player guide describes a player-only layout, not this checkout's complete contents. Full fixtures, browsers and live engine were not rerun. Earlier changelog playthrough/security/platform results remain historical reports. Actual Windows/macOS launch, packaged contents, real OSG migration, HTTPS and hardware rendering remain unverified.
