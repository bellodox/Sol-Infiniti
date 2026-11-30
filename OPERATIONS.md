# Operations

## World capacity and seasons
The shared world archives every sample and recovery as one event. History is compacted (see Known limits), so its length does not end a season. `OSG_MAX_EVENTS` (default 10,000,000) is only a safety limit: the gateway warns at 90%, the HUD shows `WORLD nn% FULL` from 90%, and at the limit sampling and recovery are refused and the epoch ends.

Seasons start automatically: when every base site is taken or the archive reaches `OSG_MAX_EVENTS`, the gateway waits `OSG_SEASON_GRACE_SEC` (default 3600), moves the world to `<data dir>-season-<date>` (with `REVEAL.txt`) and starts a new one. Requires `OSG_FIELD_DATA_DIR`; disable with `OSG_SEASON_AUTO=0` (or grace `0`). The gateway then runs as a supervisor plus one child process (exit code 75 = restart for a new season).

To start a new season by hand (nothing is deleted):

1. Stop the game (Ctrl+C in the console).
2. `node tools/new-season.mjs --confirm-stopped`
3. Start the game again. A new world and seed are created; the old world stays in `.local-osg/world-season-<date>`.

Pilots from the old season no longer exist. Clients that still hold an old pilot credential join again as new pilots automatically.

## Limits and settings
- `OSG_MAX_PLAYERS` (default 128): pilots online at once.
- `OSG_JOIN_BURST` (default 30) and `OSG_JOIN_PER_MIN` (default 30): new pilots allowed in a burst and per minute, for the whole server. Returning pilots rejoining with their credential are not limited.
- Every new pilot record (about 0.4 KB) is stored until the season ends and the world is archived. The join limit bounds growth to roughly 1 MB per hour at the default rate, and a season normally lasts less than that. Revoke the key of a tester who floods joins (see Access keys).

## Access keys
`OSG_FIELD_TOKEN` is the main key. For individual testers set `OSG_FIELD_KEYS_FILE` to a JSON file and manage it with `node tools/keys.mjs <file> add <name>` (prints the key once), `revoke <name>`, `remove <name>` and `list`. The gateway re-reads the file within a second, so a revoked key stops working at once, without a restart or a new season. A pilot's own credential still needs a valid access key on every request. If the file becomes unreadable, the last valid list stays in force; a bad file at start stops the gateway.

## Upgrades
Upgrade levels and total spent materials are stored per pilot in OSG (pilot record). They are lost with the pilot when you start a new season. Prices are the `UPGRADE_COSTS` constant in `osg-gateway.mjs` and `index.html`; change both together (a test enforces it).

## Outposts
One outpost record per world holds deposits per body and per pilot. The beacon threshold (30) and the regeneration rates are constants in `osg-gateway.mjs` (`OUTPOST_THRESHOLD`, and the shield and hull rates in `vitals`). A new season clears outposts and the board with the rest of the world.

## Season key
The gateway creates `.material-key` in the world directory on first start and never overwrites it. Back it up with the world; losing it does not break the game (old outcomes are recorded in events) but new outcomes would use a new key and the published commitment (`materialCommit` in `/api/version`) would no longer match. Never share the file during a season. `node tools/new-season.mjs --confirm-stopped` reveals it in `REVEAL.txt` inside the archived season.

## Known limits
- Event history is compacted, so the event count does not end a season. The archive (pages of 256 events plus one record per event) stays in the graph. The gateway keeps a fold (a snapshot of everything before the window, about 2 KB per 20,000 events) and the newest 1,024 to 1,279 events. Clients receive the fold and the window, and a pilot who was away longer than the window receives a fresh fold. Results are identical to replaying the whole log (`tests/fold-equivalence.test.mjs`). `OSG_MAX_EVENTS` (default 10,000,000, minimum 2,560) is only a safety limit; when reached, the epoch ends as before. Costs: about 0.9 KB of disk per event; a restart replays the archive once; a retried command is recognised through the window plus each pilot's newest command, which is enough because a client retries only its one pending command; the free-flight (non-game) expedition marker of a pilot's own last recovery looks at the window only; local (browser-only) mode keeps the old 8,192-event limit. Not verified against the real OmniSpatialGraph store beyond the pinned smoke test, which still passes (up to 32 events stay inline in the manifest for it). At the maximum possible rate (about 3.6 events/s) a 30-day season could exceed 10 million events, so raise `OSG_MAX_EVENTS` for long seasons.
- The join limit is server-wide, not per address. Per-tester keys are the tool for blocking a source.
- The client is one HTML file on purpose: it opens offline by double-click and ships as a single verifiable file. It is not split into modules.

## Architecture and development

### Documentation and source map

[README.md](README.md) covers playing and deployment; this document covers operations and development; [CHANGELOG.md](CHANGELOG.md) records release history, not current acceptance evidence. [AGENTS.md](AGENTS.md) is the short agent entrypoint. There is no separate docs tree.

| Area | Source and boundary |
|---|---|
| Offline browser | [index.html](index.html:305): embedded CSS, ordinary JavaScript, GLSL, procedural geometry and Web Audio; no Three.js, bundler or runtime asset download. Shared event model starts at [index.html](index.html:307), fleet validation at [applyFleet()](index.html:484), flight renderer at [index.html](index.html:529), gameplay at [index.html](index.html:1139). |
| Local start | [Start.cmd](Start.cmd:1) invokes [Start-Local-OSG.ps1](Start-Local-OSG.ps1:1), which finds Node 22/24 or downloads checksum-verified portable Node 22 on Windows x64. [start-local.sh](start-local.sh:1) requires installed Node/npm. Both reach [start-local.mjs](start-local.mjs:60). |
| Pinned game engine | [start-local.mjs](start-local.mjs:9) pins OSG Multi source, OSGSim adapter and audit overlay; [source-tree.sha1](source-tree.sha1) verifies original Git blobs. Preparation installs/builds upstream only, verifies it, and runs a disposable real-backend smoke test. Existing platform/Node-major/pin mismatches are refused. |
| Archive reader | [readZip()](zip-reader.mjs:7) handles the pinned archives without a bootstrap npm dependency: bounded expansion, CRC validation, duplicate/path/symlink rejection; it is not a general ZIP library. |
| Shared authority | [osg-gateway.mjs](osg-gateway.mjs:82) loads one dedicated graph through the pinned adapter. It serves the HTML, validates fleet commands, archives events and resolves lightweight hitscan combat. It has no renderer or continuous physics simulation. |
| Operator tools | [keys.mjs](tools/keys.mjs:1) manages per-tester keys. [new-season.mjs](tools/new-season.mjs:1) archives the stopped launcher's local world; it does not operate on arbitrary VPS data directories. |
| Verification | [run-current.mjs](tests/run-current.mjs:1) selects current fixture/browser/native checks; [ci.yml](.github/workflows/ci.yml:1) runs Node 22 fixture checks and a separate Python/Chromium job. |

```mermaid
flowchart LR
  Start[Platform launcher] --> Prepare[Verify pins and prepare local game engine]
  Prepare --> Supervisor[Season supervisor]
  Supervisor --> Gateway[Loopback HTTP gateway]
  Browser[Single-file browser] <-->|JSON commands and state| Gateway
  Browser -->|solo only| Local[Browser storage]
  Browser <-->|geometry buffers| Workers[Blob terrain and globe workers]
  Gateway --> Adapter[Pinned OSGSim graph adapter]
  Adapter --> Game[Dedicated game world]
  Agent[Agent public OSG CLI] --> Memory[Separate repository memory]
```

The launcher's game world is under its local runtime, while agent memory belongs to this repository's OSG runtime. They are not interchangeable: [the dedicated-directory guard](osg-gateway.mjs:98) rejects an unmarked nonempty directory. The gateway binds loopback even for VPS use; remote access needs an HTTPS reverse proxy, not a changed game architecture: [server setup](osg-gateway.mjs:364).

### State and interaction flows

- **Play:** the menu is visible before flight WebGL allocation. [ensureGraphics()](index.html:1027) stages graphics, attempts hardware WebGL2, then identifies Canvas compatibility explicitly. The launcher supplies a loopback-only URL fragment; [local join handling](index.html:1121) removes it from the address and attempts fleet join, otherwise allowing solo. The command shortcut's solo fallback does not replace a failed graph with a fixture store.
- **Navigation:** [engage()](index.html:1047) submits the expected itinerary revision; [travel handling](osg-gateway.mjs:316) validates the destination and commits departure/arrival timestamps. Clients animate that analytic itinerary. Free-flight poses do not rewrite it. Region IDs anchor a serpentine 10-by-10 survey grid, not the limits of visual terrain: [absoluteSurface()](osg-gateway.mjs:166).
- **Sample/excavate:** the browser establishes a checkpoint and fresh surface pose, then [transact()](index.html:437) journals one request ID. [gameFieldCheck()](osg-gateway.mjs:225) requires an eligible deposit, proximity, low speed and a prior sample before excavation. [event handling](osg-gateway.mjs:325) recognizes committed retries before current-location checks, persists the event, and only then grants transient supplies. A timeout is not proof that the write failed.
- **History:** [loadHistory()](osg-gateway.mjs:121) validates and replays the archive at startup. The current inline threshold is **32 events**, not the 1,000-event statement retained in the README's upgrade history; [persistEvent()](osg-gateway.mjs:141) switches to the paged manifest on event 33. Pages contain 256 events. The gateway keeps a fold plus 1,024–1,279 recent events; joins/long absences receive a pilot-scoped fold, current clients receive deltas: [fleetState()](osg-gateway.mjs:243). Graph head, event tip and itinerary revision are distinct frontiers.
- **Presence/combat:** the independent [heartbeat](index.html:986) sends transient poses even when rendering pauses. Server leases last 75 seconds, while nearby poses become last-known after 2.5 seconds: [presence classification](osg-gateway.mjs:267). Combat, fuel, shields and hull are session state; discoveries, itineraries, purchases and bases are durable. Movement is bounded client-reported data, not independently simulated anti-cheat.
- **Bases/seasons:** a base and its public site index commit together: [base handling](osg-gateway.mjs:308). Accrued units remain stored until a nearby landed owner collects them. Full sites or the archive safety cap end the epoch; after grace, the supervisor archives the world and restarts its child on exit 75: [supervisor](osg-gateway.mjs:10).

```mermaid
sequenceDiagram
  participant C as Browser
  participant G as Gateway
  participant D as Game graph
  C->>G: Checkpoint and fresh surface pose
  C->>G: Field command with stable request ID
  G->>G: Reconcile retry or validate new action
  G->>D: Atomic event and history-manifest write
  D-->>G: Commit acknowledged
  G->>G: Update fold/window and grant session supplies
  G-->>C: State delta plus requested event
  Note over C,G: Ambiguous storage failures fence writes; reconcile before restart
```

Rendering streams terrain through a single outstanding worker job, rejects stale scene bases and transfers typed-array buffers. Worker source embeds a fixed dependency list; changing a generator's outer-scope dependencies also requires updating [makeTerrainWorker()](index.html:793). Keep the independent archived survey geometry and deterministic collision calculations intact. Graphics scaling and hidden-tab behavior are tested separately from network correctness.

### Commands and test boundaries

Run from the repository root with Node 22/24. There is **no root package manifest, lockfile, build, lint, formatter, TypeScript configuration or configured style guide**. Do not treat upstream engine npm build/typecheck steps as this project's commands, or run an automatic formatter over extraction-sensitive source.

| Purpose | Command | Evidence boundary |
|---|---|---|
| Current default suite | `node tests/run-current.mjs` | Two syntax checks, 28 selected fixture/model scripts and the local-launch Node test file; stops on first failure. No browser/native/real-engine acceptance. |
| One focused model test | `node tests/renewal.test.mjs` | Shared source equivalence and controlled-clock resource rules. |
| Fold/oracle regression | `node tests/fold-equivalence.test.mjs` | Both implementations compared with the frozen replay oracle. |
| Launcher/transport regression | `node --test tests/local-launch.test.mjs` | ZIP reader plus fixture-backed Host/origin/auth/shutdown checks, not actual Windows bootstrap. |
| Syntax only | `node --check osg-gateway.mjs` and `node --check start-local.mjs` | Parsing only; no backend provision or server start. |
| Optional browser selection | `node tests/run-current.mjs --browser` | Default suite followed by 21 Python Playwright checks. Python, Playwright and a usable Chromium executable are prerequisites. |
| One browser test | `python.exe tests/terrain-worker.py` | Diagnostic geometry-streaming poses; not a complete gameplay or hardware test. |
| Optional native selection | `node tests/run-current.mjs --native` | Default suite plus Linux Mesa EGL/GLES3 and Pillow globe shader readback; not supported natively on Windows. |
| Real game-backend acceptance | `node start-local.mjs --verify` | May download/install/build pinned upstream engine and writes a disposable real OSG/LanceDB graph; does not start the playable world. |
| Start without browser | `node start-local.mjs --no-browser` | Starts the real local game, may provision prerequisites; not a harmless check. |
| Stop/archive local season | `node tools/new-season.mjs --confirm-stopped` | Stop the gateway first; preserves old world and reveals its season key. |

The selection and exact invocation forms come from [run-current.mjs](tests/run-current.mjs:6). Combining both optional flags runs both selections. Individual Node scripts normally run directly; the local-launch file explicitly uses the built-in Node test runner. Historical/support files are not an alternative all-tests glob.

On Windows CMD set `PYTHON=python.exe` before using the browser selection. Set `CHROMIUM_PATH` to the actual executable; many scripts otherwise assume the Linux Chromium path. CI installs Python Playwright and Chromium and discovers its path: [ci.yml](.github/workflows/ci.yml:20). Browser tests may use software graphics, injected transports, accelerated time or diagnostic poses; inspect each test's opening comment before interpreting it. The [native test](tests/native-render.py:1) is explicitly Linux-only. The [real backend test](tests/real-osg-smoke.mjs:1) enforces the pinned adapter hash and uses a fresh temporary store. None of these substitute for remote HTTPS, sustained capacity, actual Windows download/bootstrap, phone or hardware-GPU measurements.

For diagnosis, the browser's read-only [solarFlightStatus()](index.html:1138) reports renderer, fleet/history, geometry and session state. The opt-in performance overlay and [solarPerf()](index.html:1301) expose frame/long-task data when the page is opened with the performance query enabled. A passing software-rendered check is not a hardware benchmark.
