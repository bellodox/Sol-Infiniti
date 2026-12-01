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

`listen=local` accepts only this computer's own page. `listen=public` accepts any Host name and lets the downloaded player page connect; the relay still listens on 127.0.0.1 unless you set `OSG_HOST` (an IP address, for a proxy on another machine). Put an HTTPS reverse proxy in front: keys are sent as plain text over HTTP and the client refuses plain `http://` relays except on localhost. Every protected API request needs a key in both modes. The HTML and version endpoint are public; CORS is not authentication. See the [request boundary](osg-relay.mjs:356).

Giving players access: send them the player package and the relay's `https://` address, or put the address in a file `relay.txt` next to `Start.cmd` before you send the package. Create one key per player with `Start.cmd --add-key NAME` (or `node start-local.mjs --add-key NAME`). The key is shown once. The master key printed at startup stays with you.

## Upgrading an existing installation

Stop the server and back up the world before replacing an installation. Preserve the world, access keys and material key, and update the browser client and server together. Older pre-0.15 worlds require a world-marker rename; check the migration guidance for the installed version before starting the replacement relay. If a history has been promoted to the paged format, rollback requires a pre-promotion backup. See the [release history](CHANGELOG.md) for version-specific context.

For VPS deployments, use the pinned OmniSpatialGraph adapter and serve the page and relay through HTTPS. Public access mode does not provide TLS. Hosting requirements depend on player activity and world history; the configurable player limit is not a hardware sizing recommendation. See [relay startup and access](#starting-the-relay) and [distribution limits](#distribution-and-validation-limits).

## World capacity and seasons
The shared world archives every sample and recovery as one event. Compaction bounds the live history window (see Known limits); only the archive safety limit, not that window size, ends a season. `OSG_MAX_EVENTS` (default 10,000,000) is only a safety limit: the relay warns at 90%, the HUD shows `WORLD nn% FULL` from 90%, and at the limit sampling and recovery are refused and the epoch ends.

Seasons start automatically: when every base site is taken or the archive reaches `OSG_MAX_EVENTS`, the relay waits `OSG_SEASON_GRACE_SEC` (default 3600), moves the world to `<data dir>-season-<date>` (with `REVEAL.txt`) and starts a new one. Requires `OSG_FIELD_DATA_DIR`; disable with `OSG_SEASON_AUTO=0` (or grace `0`). The relay then runs as a supervisor plus one child process (exit code 75 = restart for a new season).

To start a new season by hand (nothing is deleted):

1. Stop the game (Ctrl+C in the console).
2. `node tools/new-season.mjs --confirm-stopped`
3. Start the game again. A new world and seed are created; the old world stays in `.local-osg/world-season-<date>`.

Pilots from the old season no longer exist. Clients that still hold an old pilot credential join again as new pilots automatically.

## Limits and settings
- `OSG_MAX_PLAYERS` (default 128): pilots online at once.
- `OSG_JOIN_BURST` (default 30) and `OSG_JOIN_PER_MIN` (default 30): new pilots allowed in a burst and per minute, for the whole server. Returning pilots rejoining with their credential are not limited.
- Every new pilot record (about 0.4 KB) is stored until the season ends and the world is archived. The join limit bounds growth to roughly 1 MB per hour at the default rate, but season duration is not bounded by the join limit. Revoke the key of a tester who floods joins (see Access keys).

## Access keys
`OSG_FIELD_TOKEN` is the master key: it always works and can only be changed by restarting the relay, so do not give it to testers. The launcher sets `OSG_FIELD_KEYS_FILE` to `.local-osg/keys.json` itself. For individual testers set `OSG_FIELD_KEYS_FILE` to a JSON file and manage it with `node tools/keys.mjs <file> add <name>` (prints the key once), `revoke <name>`, `remove <name>` and `list`. The relay re-reads the file within a second, so a revoked key stops working at once, without a restart or a new season. A pilot's own credential still needs a valid access key on every request. If the file becomes unreadable, the last valid list stays in force; a bad file at start stops the relay.

## Upgrades
Upgrade levels and total spent materials are stored per pilot in OSG (pilot record). They are lost with the pilot when you start a new season. Prices are the `UPGRADE_COSTS` constant in `osg-relay.mjs` and `index.html`; change both together (a test enforces it).

## Outposts
One outpost record per world holds deposits per body and per pilot. The beacon threshold (30) and the regeneration rates are constants in `osg-relay.mjs` (`OUTPOST_THRESHOLD`, and the shield and hull rates in `vitals`). A new season clears outposts and the board with the rest of the world.

## Season key
The relay creates `.material-key` in the world directory on first start and never overwrites it. Back it up with the world; losing it does not break the game (old outcomes are recorded in events) but new outcomes would use a new key and the published commitment (`materialCommit` in `/api/version`) would no longer match. Never share the file during a season. `node tools/new-season.mjs --confirm-stopped` reveals it in `REVEAL.txt` inside the archived season.

## Known limits
- Event history is compacted, so exhausting the live window does not end a season; reaching the archive safety limit does. The archive (pages of 256 events plus one record per event) stays in the graph. The relay keeps a fold (a snapshot of everything before the window, about 2 KB per 20,000 events) and the newest 1,024 to 1,279 events. Clients receive the fold and the window, and a pilot who was away longer than the window receives a fresh fold. The intended equivalence to full replay is covered by [fold-equivalence.test.mjs](tests/fold-equivalence.test.mjs); the current run was inconclusive as noted below. `OSG_MAX_EVENTS` (default 10,000,000, minimum 2,560) is only a safety limit; when reached, the epoch ends as before. Costs: about 0.9 KB of disk per event; a restart replays the archive once; a retried command is recognised through the window plus each pilot's newest command, which is enough because a client retries only its one pending command; the free-flight (non-game) expedition marker of a pilot's own last recovery looks at the window only; local (browser-only) mode keeps the old 8,192-event limit. Historical reports describe a passing pinned smoke test; it was not rerun here and does not establish real-store compaction acceptance (up to 32 events stay inline in the manifest). At the maximum possible rate (about 3.6 events/s) a 30-day season could exceed 10 million events, so raise `OSG_MAX_EVENTS` for long seasons.
- The join limit is server-wide, not per address. Per-tester keys are the tool for blocking a source.
- The client is one HTML file on purpose: it opens offline by double-click and ships as a single verifiable file. It is not split into modules.

## Architecture and development

### Documentation and source map

[README.md](README.md) covers the game, offline play and invited multiplayer testing; [CHANGELOG.md](CHANGELOG.md) preserves release reports, not current acceptance; [AGENTS.md](AGENTS.md) is the agent entrypoint. The browser remains one offline-capable [index.html](index.html), with embedded styling, JavaScript, shaders, procedural geometry and audio. There is no root package manifest, build, lint, formatter or TypeScript configuration. Upstream engine commands are not game-repository build commands.

| Area | Source and boundary |
|---|---|
| Platform entrypoints | [Start.cmd](Start.cmd), [Start-Local-OSG.ps1](Start-Local-OSG.ps1), [start.sh](start.sh) and [Start.command](Start.command) select player/full/server-only layouts. Windows can bootstrap portable Node; Unix/macOS relay startup requires installed Node 22/24 and npm. The macOS wrapper is tracked without an executable bit; double-click launch is not verified. |
| Configuration | [launcher-config.mjs](launcher-config.mjs:7) defines required server files, available modes, validated settings and address/argument parsing. [start-local.mjs](start-local.mjs:77) saves settings and runs the engine/relay. Public mode does not provide TLS or change the default loopback bind; see [bind validation](osg-relay.mjs:89). |
| Pinned upstream | [start-local.mjs](start-local.mjs:12) pins the engine, adapter and audit overlay; [verification](start-local.mjs:31) rejects platform/Node-major/pin or source-byte mismatches. [source-tree.sha1](source-tree.sha1) is an upstream-engine Git blob manifest, **not a game-file manifest**. [zip-reader.mjs](zip-reader.mjs:7) bounds and validates bootstrap archives. |
| Shared authority | [osg-relay.mjs](osg-relay.mjs:255) validates fleet commands and persists the shared world through the pinned adapter. It has no renderer or continuous flight simulation. |
| Operator tools | [keys.mjs](tools/keys.mjs) manages tester keys; [new-season.mjs](tools/new-season.mjs) archives the stopped local world, not arbitrary VPS directories. |
| Checks | [run-current.mjs](tests/run-current.mjs:6) selects fixture/browser/native checks; [CI](.github/workflows/ci.yml:10) references the ignored local test tree. See distribution limits below. |

Game state belongs to the launcher's dedicated local runtime, not repository OSG memory. The [world marker guard](osg-relay.mjs:101) refuses an unmarked nonempty directory. Before upgrading a pre-0.15 world, stop and back it up, then follow the version-specific world-marker migration guidance; see [upgrade precautions](#upgrading-an-existing-installation). This is unrelated to agent-memory initialization or migration.

### State and interaction flows

- **Play and join:** the menu precedes graphics allocation. [Graphics startup](index.html:1038) tries WebGL2 then Canvas compatibility, reporting the fallback reason. Successful preparation clears the unfinished-start flag; an unfinished start uses a lighter preset for that session without overwriting the chosen preset. [Shader polling](index.html:668) allows 180 seconds per program when parallel compilation is supported; [first-frame polling](index.html:707) allows 120 seconds and updates progress. These waits do not bound synchronous driver stalls. A validated remote-address fragment pre-fills the join dialog, not the key; Unix player startup uses a local forwarding page to preserve it. The separate [local-key fragment](index.html:1136) is accepted only on loopback HTTP. Automatic solo fallback belongs to combined startup, not server-only mode.
- **Travel and navigation:** [engage()](index.html:1062) submits the itinerary; clients animate the authoritative transfer while free-flight poses stay transient. Orbital parent drawing, selection, G guidance and collision use the same solid body. Scan/descent require distance at most 40 from the body centre (displayed altitude 12 u). [Collision clearance](index.html:840) reserves 3.3 units for the ship hull: main-body floor 31.3, moons their physical radius plus 3.3, parent radius 20.3. [Ascent](index.html:1245) completes at least 0.1 above the main-body floor. These are source-observed rules, not fresh visual acceptance.
- **Terrain and rendering:** Canvas retains installed geometry across region changes and shifts it to the new anchor while replacement geometry arrives. Moon draw size has a distance-dependent minimum; collision uses the physical radius, not that visual enlargement. The sky shader now has two planet-renderer call sites, shared between orbit and surface paths; historical pixel-equivalence claims are not a fresh GPU check. Terrain workers embed function dependencies through [makeTerrainWorker()](index.html:808), which must work in its isolated scope.
- **Survey and retries:** [transact()](index.html:439) retains one pending request ID across retries/reloads. [Field checks](osg-relay.mjs:228) enforce deposit, prior sample, proximity and speed rules. [Retry reconciliation](osg-relay.mjs:328) checks recent requests plus the pilot's last request, including after folding. [Write serialization](osg-relay.mjs:254) bounds pending durable writes at 32; ambiguous writes fence the store. A failed response is not proof that nothing committed.
- **History and presence:** [loadHistory()](osg-relay.mjs:124) validates/replays the archive and promotes longer inline histories. [persistEvent()](osg-relay.mjs:144) switches from inline at event 33; pages hold 256 events. Fold/recent-window/request identity are distinct from graph head and itinerary revision. Preserve the independent [replay oracle](tests/oracle-log.mjs). The [320 ms heartbeat](index.html:1002) is independent of animation and hidden-tab rendering. Poses and combat/supplies are session state; discoveries, itineraries, purchases and bases are durable. Client-reported movement is bounded input, not independently simulated anti-cheat.
- **API and access:** [request handling](osg-relay.mjs:355) bounds JSON bodies at 16 KiB. HTML and version are public; fleet requests require a master/tester bearer key, and existing-pilot operations also require the pilot credential (new joins create one). Tester keys are reloaded within a second; invalid refreshes retain the last valid list. Game protocol and matching major.minor are join checks, not exact release consistency. Public file-origin access does not provide TLS, account registration or public-game security acceptance.
- **Bases and seasons:** base/index writes and season archives remain server authority. Stop before manual archival; automatic seasons supervise a child process and restart on exit 75. Back up the world and material key together.

### Commands and test boundaries

Run from the repository root with Node 22/24. Commands below describe available local files, not proof they ran during this analysis.

| Purpose | Command | Evidence boundary |
|---|---|---|
| Default selection | `node tests/run-current.mjs` | Three syntax checks, 28 direct scripts, two Node-runner files; stops on failure. No browser/native/live-engine acceptance. |
| Shared model | `node tests/renewal.test.mjs` | Source equivalence and controlled-clock resource rules. |
| Fold/oracle | `node tests/fold-equivalence.test.mjs` | Client/relay against independent frozen replay expectations; can exceed a short command timeout. |
| Launcher/transport | `node --test tests/local-launch.test.mjs tests/launcher.test.mjs` | Fixture/static/platform-helper checks, not actual Windows/macOS launch. |
| Syntax | `node --check osg-relay.mjs` | Parsing only; likewise check launcher, configuration and ZIP reader individually. |
| Optional browser | `node tests/run-current.mjs --browser` | Default plus 26 Python scripts; requires Python, Playwright and usable Chromium. |
| Focused startup | `python.exe tests/startup-recovery.py` | Browser storage recovery and simulated 26-second shader completion; not actual Windows driver timing. |
| Focused hull | `python.exe tests/ship-hull-clearance.py` | Injected diagnostic poses and drawn mesh vertices with software rendering; not hardware acceptance. |
| Optional native | `node tests/run-current.mjs --native` | Default plus Linux Mesa EGL/GLES3 and Pillow globe readback, not native Windows acceptance. |
| Real engine verification | `node start-local.mjs --verify` | May download/install/build the pinned engine and write a disposable real graph; not a harmless docs check. |
| Relay without browser | `node start-local.mjs --mode server --yes` | Starts real relay, may provision prerequisites, uses saved/default settings. |
| Archive stopped local season | `node tools/new-season.mjs --confirm-stopped` | Preserves old world and reveals season key; requires stopping the relay first. |

The exact selection is in [run-current.mjs](tests/run-current.mjs:6); optional flags can be combined. Set `PYTHON=python.exe` in Windows CMD for browser selection and `CHROMIUM_PATH` to an actual Chromium executable. [CI](.github/workflows/ci.yml:17) installs Python Playwright/Chromium. Browser checks may use injected transport, software graphics, accelerated clocks or diagnostic poses; inspect their scope before interpreting results. [Native rendering](tests/native-render.py) is Linux-specific; [real OSG smoke](tests/real-osg-smoke.mjs) uses a disposable store and pinned adapter. None proves remote HTTPS, sustained capacity, actual platform bootstrap or hardware performance.

Read-only browser diagnostics: [solarFlightStatus()](index.html:1158) exposes flight/fleet/renderer state, and [solarPerf()](index.html:1323) exposes frame/long-task data when performance diagnostics are enabled. Software-rendered timings are not hardware benchmarks.

### Distribution and validation limits

The root ignore rules exclude all runtime modules and the entire local tests directory. There are four root runtime modules, two operator modules and 64 test/support files locally, but no tracked runtime modules or Python tests. CI nevertheless invokes that ignored test tree. A fresh clone is not a complete relay/test distribution; local presence does not verify release ZIP contents. No ignore/config/runtime changes are part of this documentation task.

No package builder, release ZIP or executable is present here. The player guide under tools is a template with a version placeholder, not a generated package. The separate exe branch at revision fb5f849 contains historical executable/distribution changes but is unmerged. Exact prior bytes of ignored runtime files are unavailable: source inspection establishes current contracts, not their complete historical diff.

The committed baseline is 0.16.2 at revision 33c4ca1925a5230287ce4fd7891b57118dfba827 on Git branch 0.16. The working client and ignored local relay both identify as 0.16.3, and the exact-version regression passes; the former 0.16.2/0.16.1 mismatch is historical. The hull-clearance and startup-recovery browser tests now exist and are selected by the browser runner, but were not executed here. Fresh Node 24.14.1 checks parsed four runtime modules and three inline scripts; six focused scripts passed (version, compatibility, renewal, flight tuning, performance scaler and render gap). Fold equivalence was terminated by a 45-second subprocess timeout without output and remains inconclusive, not passed or a demonstrated assertion failure. Full fixtures, browsers, native graphics and live engine were not run. Earlier release playthrough/security/platform results remain historical reports. Actual Windows/macOS launch, packaged contents, real OSG migration, HTTPS, capacity and hardware rendering remain unverified.
