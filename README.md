# SpaceXpanse: Sol Infiniti

**Release 0.14.1** (protocol `sol-infiniti-v2`). See [CHANGELOG.md](CHANGELOG.md) for changes and what is verified. Clients older than 0.1 are refused by the gateway (HTTP 426): update every client with the server. No Three.js or OrbitForge dependency. Back up existing world data before updating.

**Cinematic transfers:** Menu → Settings → Reduce visual motion must be OFF to see the star tunnel, departure/approach zoom and arrival fade. ON suppresses these effects without preventing travel. A navigation warning now appears when ON. The setting starts OFF on every device, including ones with the system reduced-motion preference turned on; a value you choose is saved in the browser.

One shared Solar System. Explore, dogfight, scan deposits, recover supplies and return to orbit. Single-file browser client; small Node.js gateway; existing OSG Multi persistence. This release extends the current Continuum/Smooth build, not the older standalone Expedition reconstruction.

## Start playing

**Windows: extract the entire ZIP, double-click `Start.cmd`, then press Play.** The launcher starts the real local OSG gateway and passes the local access key to the browser. Play joins the local fleet automatically. If OSG setup or startup fails, the launcher opens the standalone HTML for solo play and leaves the error visible. First-time OSG setup may need internet access. Keep the console open while playing shared mode.

**Offline solo:** open `index.html` directly (or run `Start.cmd --solo`). No installation or internet required. Solo saves use browser storage, separately from OSG. WebGL2 hardware acceleration is recommended.

**Shared universe:** Linux/macOS users can run `./start-local.sh` with Node.js 22/24 and npm. Remote players use Multiplayer to enter the host URL, universe key and callsign. Local launch attempts to resume this tab's prior pilot; otherwise it creates a new pilot.

- WASD / thumbstick flies; mouse or scene drag aims; Q/E or climb/lower controls altitude; Shift boosts; Space brakes. N chooses a body. Approach the planet to descend continuously or use L. L ascends from the surface. F or the prominent touch Scan button detects a broad signal, narrows it and samples; X or the Excavate button then excavates the sampled deposit (the panel shows what it is and what it yields). G / Guide assists flight toward the next scan range. Z or hold Fire shoots; Track assists aiming at nearby players. I opens navigation/instruments; technical research controls are in disclosures.
- In shared play, nearby pilots are the opponents. There are no mandatory drone missions. When a ship is disabled, it returns with a fresh ship at a different starting body. Discoveries and committed material changes persist. Solo practice retains the earlier local drone encounters.
- Harvester bases: Tools, Upgrades has a Harvester bases section. Each rocky body has 3 fixed base sites (set `OSG_BASE_SPOTS` 1 to 10 to change this; the radar shows free sites as grey squares). Fly to a free site and build there (30, then 60, then 100 materials; one base per body, three per pilot). A base mines 1 material every 5 minutes for you alone, also while you are away, and stores up to 36. The stored materials are collected only when you land within 40 units of the base; only collected materials can be spent. Every pilot sees every base (yours in amber, the others in blue, also while the owner is offline). Within 45 units of any base nobody can be hit, and nobody there can fire. When every base site of every body is taken, the epoch ends: no more bases can be built, the result board is shown to all pilots, and the operator starts the next season with `node tools/new-season.mjs`.
- Sound is on by default (engine, lasers, hits, scans, warnings, upgrades). The first click or key starts audio; M mutes and the choice is remembered. Lasers are drawn as bolts from your guns to the target, and you see other pilots' shots.

## What changed

- The launch menu appears before WebGL allocation. Play starts staged initialization; a failed prior boot selects a lighter preset. A low-pixel asynchronous GPU fence replaces synchronous startup pixel readback. The app does not force the GPU software path; Canvas compatibility is identified explicitly.
- The archived interplanetary warp effect is retained, with a departure view of the actual source, cruise and approach to the destination before location changes at arrival.
- Existing shader work is reduced on occluded pixels; rendering has adaptive pixel and frame budgets, no busy-loop GPU wait, and an idle menu. The archived detailed CPU globe shader runs in a worker.

- Restored the existing raw WebGL2 renderer, broad deterministic exterior relief, smoother distant terrain and improved atmosphere-to-ground blending. Actual Abyssal Garden MIT noise and icosphere code is adapted for scenery. Mixed conifer and broadleaf trees, extended horizon, and improved exhaust are procedural. The terrain mesh worker streams bounded tiles without blocking the flight thread; GPU rendering and local generation remain in the client.
- Automatic descent acquires a broad signal; both solo and multiplayer players can scan the next available deposit without returning to orbit. Orbital acceleration is more responsive without raising the previous speed caps.

- The centered Abyssal Garden-inspired loading/menu has one primary Play action, graphics quality and compact utility controls. No separate Start Expedition or Fly Surface buttons.
- The prior continuous descent and ascent, opaque-globe checks, perspective smooth-shaded Canvas fallback, interpolated normals, distant terrain stitching, edge HUD, touch controls and simplified Instruments are retained from the latest baseline. This is compressed-scale flight, not a fully seamless physical planet simulation.
- New deterministic resource distribution: 18 distinct deposit regions on each of 16 solid bodies, including new Vesta and Pallas destinations. The map is generated from the existing world seed; the legacy first site is retained. A scan selects a nearby available field. At a depleted site, Scan selects another field. Known nearby deposits remain visible; sampled material changes their appearance. The interactive survey zones are still the archived 100 x 100 metre patches on each body, surrounded by much larger free-flight terrain. This is NOT planet-wide global geological coverage.
- Shared fields retain three individually renewing slots. Recovering a slot requires a fresh surface pose near the site and a previous sample. The gateway applies replenishment only after a committed extraction, so retries do not award duplicate supplies. Metal ore favors hull repair (+30 hull, +15 shield, +15 fuel; 600 s refill); volatiles favor fuel/shield (+8 hull, +30 shield, +40 fuel; 180 s); regolith gives balanced supplies (+12 hull, +20 shield, +30 fuel; 360 s). Existing canonical material inference, event IDs, renewal policy and time semantics remain in place. These are gameplay values, not scientific resource quantities.
- Shared pulse-cannon damage is resolved by the gateway from recent bounded poses and heading, with a 450 ms fire cooldown, local range check, planetary occlusion in orbit and temporary spawn protection. Shield absorbs damage before hull. The server validates identity, same body/view, current itinerary and pose freshness. There is no continuous server physics loop. This is lightweight hitscan gameplay, not production-grade anti-cheat; client-reported movement and heading are not independently simulated, and surface terrain occlusion is sampled only inside the survey patch. Fuel/health and combat counts are transient server-session state, retained briefly across reconnects but reset on a server restart. Ship destinations and resource events persist in OSG.

## Upgrade an existing installation

Stop the gateway and back up the experimental `.local-osg` store or VPS graph. Extract this package over the existing installation after stopping the gateway. Replace `Start.cmd`, `index.html`, `osg-gateway.mjs` and `start-local.mjs` together. Older `Start-Local-OSG.cmd` and `Verify-Local-OSG.cmd` shortcuts are obsolete and may be removed. The existing launcher and graph dependency pins are retained. The gateway also permits the client's embedded Blob terrain worker. Keep the existing `.local-osg` directory, access key, world ID, OSG pins and adapter. The new pilot `game` property is additive. Old clients cannot read events involving the two newly added asteroid names; use one current client version across the fleet. Existing seed, region addressing and material event identities are retained. The root history representation is automatically promoted to paged storage after 1,000 events; after that, rolling back requires a pre-promotion backup. See CHANGELOG.md.

## VPS

Use the existing pinned/compatible OSG Multi + OSGSim v28 graph adapter and a dedicated experiment store. `start-local.mjs` documents the exact pinned OSG source (`bellodox/OmniSpatialGraph`, branch `multi`, commit `d4ba8db`) and adapter; `OSG_MULTI_SOURCE_DIR` and `OSGSIM_GRAPH_ADAPTER` point the gateway at an existing install. Serve the HTML and gateway from the same HTTPS origin. Game mode is now the default (`OSG_REQUIRE_SOL_GAME=1`); the legacy fixture and real-OSG acceptance scripts explicitly opt out only inside isolated tests. The server still renders nothing. The 128-player cap is configurable, not a measured sustained capacity. A shared key is intended for invited testers, not public registration.

## Test scope

Current regression entrypoint: `node tests/run-current.mjs` (optional `--browser` and `--native`). Individual regression commands:

```sh
node --check osg-gateway.mjs
node tests/version.test.mjs
node tests/join-limit.test.mjs
node tests/new-season.test.mjs
node tests/upgrades.test.mjs
node tests/outposts.test.mjs
node tests/fair-play.test.mjs
node tests/perf-scaler.test.mjs
node tests/sol-infiniti.test.mjs
node tests/paged-history.test.mjs
node tests/smoke.mjs
node tests/renewal-gateway.test.mjs
node tests/free-flight-gateway.test.mjs
node tests/presence.test.mjs
node --test tests/local-launch.test.mjs
python tests/instruments-smooth.py
python tests/reset-browser.py
python tests/one-start-browser.py
python tests/expedition-touch.py
```

The first gameplay test uses the actual gateway with its fixture persistence adapter and a test-only clock offset: spread spawn, deterministic site catalogue, canonical sample, shared depletion, resource grant, idempotency, weapon cooldown and damage, disable/respawn, preserved events and itinerary on restart. The browser tests use the software renderer and document-injection transport where required by the managed environment; these do not verify hardware WebGL2 or remote HTTPS. Historical release documentation and older test files are retained for provenance; tests referencing removed expedition/menu shortcuts or requiring all pilots to start on Earth describe earlier releases, not this game's acceptance criteria.

Real OSG, actual VPS capacity, phone/GPU performance and adversarial public-game security remain deployment validation tasks. No operational graph was modified.

Sources: [Abyssal Garden](https://github.com/Noniv/abyssal-garden), [Abyssal Infinite](https://github.com/alexz006/abyssal-infinite), [Crater Garden](https://github.com/cbpeters/crater-garden), [JPL approximate planet positions](https://ssd.jpl.nasa.gov/planets/approx_pos.html), [NASA Vesta](https://science.nasa.gov/solar-system/asteroids/4-vesta/) and [JPL small-body database](https://ssd.jpl.nasa.gov/tools/sbdb_lookup.html). The added asteroid elements and orbital phases are illustrative approximations, as are the existing dwarf-planet and moon models. Pinned upstream installation and MIT provenance are recorded in the historical documentation.


## Automatic seasons

After the epoch ends (all base sites taken), the gateway starts a new season on its own after `OSG_SEASON_GRACE_SEC` seconds (default 3600). `OSG_SEASON_AUTO=0` disables it. See OPERATIONS.md.
