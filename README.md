# SpaceXpanse: Sol Infiniti

**Release 0.16.3 — working tree** (protocol `sol-infiniti-v2`); the committed baseline is 0.16.2 at revision `33c4ca1` on branch 0.16. The local client and relay both identify as 0.16.3, and the exact-version regression passes. See [CHANGELOG.md](CHANGELOG.md) for changes and evidence limits. Game joins require matching major.minor versions (currently 0.16.x); mismatches receive HTTP 426. Update the fleet together. See the [join check](osg-relay.mjs:300). No Three.js or OrbitForge dependency. Back up existing world data before updating.

**Cinematic transfers:** Menu → Settings → Reduce visual motion must be OFF to see the star tunnel, departure/approach zoom and arrival fade. ON suppresses these effects without preventing travel. A navigation warning now appears when ON. The setting starts OFF on every device, including ones with the system reduced-motion preference turned on; a value you choose is saved in the browser.

One shared Solar System. Explore, dogfight, scan deposits, recover supplies and return to orbit. Single-file browser client; small Node.js relay; existing OSG Multi persistence. This release extends the current Continuum/Smooth build, not the older standalone Expedition reconstruction.

## Start playing

The launchers support two installation layouts: a **full installation** with game and relay, and a **player installation** with the browser game and platform launchers but no server modules. Historical release notes describe full and player ZIPs, but no package builder, release ZIP or executable is present in this checkout. Local files do not establish downloadable package contents; a fresh Git clone is incomplete. See [distribution limits](OPERATIONS.md#distribution-and-validation-limits). [Start.cmd](Start.cmd) looks at what is in its folder:

- **No `.mjs` file in the folder (player package):** it asks only for the relay address (`https://...`), opens the game with that address filled in, and you enter your callsign and the key you were given. If a file `relay.txt` with the address on its first line is next to `Start.cmd`, Enter uses it. Empty input plays solo.
- **Relay files and `index.html` (full package):** a menu offers: 1 relay and game on this computer, 2 relay only (server side), 3 play on another relay, 4 solo.
- **Relay files but no `index.html`:** starts the relay only.
- **Some relay files but not all:** lists the missing files and offers play on another relay or solo.

Choices 1 and 2 install the pinned OSG engine into `.local-osg` on first use (internet needed once), run a short real-OSG test, and ask for the gameplay settings: port, who can connect (this computer only, or public through an HTTPS proxy), pilots online at once, new-pilot burst and per-minute limits, base sites per rocky body, automatic seasons and the wait before a new season. Press Enter to keep a value. They are saved in `.local-osg/settings.json`; later starts show them and ask whether to change them. `Start.cmd --yes` skips the questions and uses the saved settings (or the defaults); `--set name=value` changes one value. `Start.cmd --add-key NAME` creates a tester key. See [OPERATIONS.md](OPERATIONS.md).

**Linux and macOS: extract the entire ZIP, then run `sh start.sh` in the folder (macOS: double-click `Start.command`, the first time right-click and Open). It makes the same choices as `Start.cmd`, including `0  Quit`; the relay needs Node.js 22 or 24.** **Windows: extract the entire ZIP, double-click `Start.cmd`.** With choice 1 the launcher starts the relay, passes the local access key to the browser and Play joins the local fleet automatically. If relay startup fails, it opens the standalone HTML for solo play and leaves the error visible. Keep the console open while the relay runs.

**Offline solo:** open `index.html` directly (or run `Start.cmd --solo` / `sh start.sh --solo`). No installation or internet required. Solo saves use browser storage, separately from OSG. WebGL2 hardware acceleration is recommended.

**Linux/macOS:** `sh start.sh` shows the menu and settings in the terminal (`./start-local.sh` still starts the relay launcher directly; Node.js 22/24 and npm); options are in `node start-local.mjs --help`. Remote players use Multiplayer to enter the relay address, key and callsign; the client accepts `https://` addresses (plain `http://` only for localhost).

## Controls and first loop

Click or drag the scene to steer; WASD flies, Q/E moves down/up, Shift boosts and Space brakes. N opens navigation, I opens instruments (I or Esc returns to flight), T changes camera, V changes the field lens, M toggles sound and K opens the complete controls. Esc opens the menu, including settings and Quit. Quit disconnects and shows a closing screen if the browser cannot close the tab. See [in-game help](index.html:297).

In orbit, fly within **40 units of the current body's centre** (displayed altitude **12 u or less**) to scan (F) or descend (L). Arrival is outside this range, so fly closer first. Collision handling reserves 3.3 units for the ship hull. Hold the crosshair on a moon or parent planet to select it; G turns toward that target and N preselects it for transfer. On the surface, follow scan/sweep guidance, brake at the deposit, sample with F, then excavate with X. L returns to orbit. Z fires, Y tracks contacts and C opens fleet contacts. Drones are solo-only.

## Graphics startup

The menu appears before graphics allocation. The working client preserves the chosen detail preset when recovering from an unfinished start: the lighter preset applies only to that session unless you explicitly choose another. Successful graphics preparation clears the unfinished-start flag; runtime graphics errors can set it again. Compatibility fallback reports its reason. Shader completion polling allows up to three minutes per program when parallel compilation is supported, and the first-frame fence wait allows two minutes. These are polling deadlines, not a guarantee that a blocked graphics driver can be cancelled or that startup will finish within one minute. See [startup](index.html:1038) and [loading waits](index.html:668).

## Upgrade an existing installation

Stop the relay and back up the experimental `.local-osg` store or VPS graph. Extract this package over the existing installation after stopping the relay. Replace `Start.cmd`, `index.html`, `osg-relay.mjs`, `launcher-config.mjs` and `start-local.mjs` together. The relay was called the gateway before 0.15.0: the file `osg-gateway.mjs` is now `osg-relay.mjs` (delete the old file), and in an existing world folder rename `.solar-field-gateway.json` to `.solar-field-relay.json`. Older `Start-Local-OSG.cmd` and `Verify-Local-OSG.cmd` shortcuts are obsolete and may be removed. The existing launcher and graph dependency pins are retained. The relay also permits the client's embedded Blob terrain worker. Keep the existing `.local-osg` directory, access key, world ID, OSG pins and adapter. The new pilot `game` property is additive. Old clients cannot read events involving the two newly added asteroid names; use one current client version across the fleet. Existing seed, region addressing and material event identities are retained. The root history stays inline through 32 events and becomes paged from event 33; existing longer inline histories are promoted at startup. After promotion, rollback requires a pre-promotion backup. See [history loading](osg-relay.mjs:124), [event persistence](osg-relay.mjs:144) and [CHANGELOG.md](CHANGELOG.md).

## VPS

Use the existing pinned/compatible OSG Multi + OSGSim v28 graph adapter and a dedicated experiment store. `start-local.mjs` documents the exact pinned OSG source (`bellodox/OmniSpatialGraph`, branch `multi`, commit `d4ba8db`) and adapter; `OSG_MULTI_SOURCE_DIR` and `OSGSIM_GRAPH_ADAPTER` point the relay at an existing install. Serve the HTML and relay from the same HTTPS origin. Game mode is now the default (`OSG_REQUIRE_SOL_GAME=1`); the legacy fixture and real-OSG acceptance scripts explicitly opt out only inside isolated tests. The server still renders nothing. The 128-player cap is configurable, not a measured sustained capacity. A shared key is intended for invited testers, not public registration.

## Test scope

Current regression entrypoint: `node tests/run-current.mjs` (optional `--browser` and `--native`). Individual regression commands:

```sh
node --check osg-relay.mjs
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
node tests/renewal-relay.test.mjs
node tests/free-flight-relay.test.mjs
node tests/presence.test.mjs
node --test tests/local-launch.test.mjs
python tests/instruments-smooth.py
python tests/reset-browser.py
python tests/one-start-browser.py
python tests/expedition-touch.py
```

The first gameplay test uses the actual relay with its fixture persistence adapter and a test-only clock offset: spread spawn, deterministic site catalogue, canonical sample, shared depletion, resource grant, idempotency, weapon cooldown and damage, disable/respawn, preserved events and itinerary on restart. The browser tests use the software renderer and document-injection transport where required by the managed environment; these do not verify hardware WebGL2 or remote HTTPS. Historical release documentation and older test files are retained for provenance; tests referencing removed expedition/menu shortcuts or requiring all pilots to start on Earth describe earlier releases, not this game's acceptance criteria.

Fresh Node 24.14.1 checks parsed four runtime modules and three inline client scripts. Six focused regression scripts passed, including exact 0.16.3 version consistency; fold equivalence timed out after 45 seconds without a verdict. The full fixture suite, browser tests and live engine were not run for this documentation analysis. Earlier changelog browser/security/platform results remain historical reports. Actual Windows/macOS launch, packaged contents, real OSG migration, HTTPS, sustained capacity and hardware rendering remain unverified. No operational graph was modified.

Sources: [Abyssal Garden](https://github.com/Noniv/abyssal-garden), [Abyssal Infinite](https://github.com/alexz006/abyssal-infinite), [Crater Garden](https://github.com/cbpeters/crater-garden), [JPL approximate planet positions](https://ssd.jpl.nasa.gov/planets/approx_pos.html), [NASA Vesta](https://science.nasa.gov/solar-system/asteroids/4-vesta/) and [JPL small-body database](https://ssd.jpl.nasa.gov/tools/sbdb_lookup.html). The added asteroid elements and orbital phases are illustrative approximations, as are the existing dwarf-planet and moon models. Pinned upstream installation and MIT provenance are recorded in the historical documentation.


## Automatic seasons

After the epoch ends (all base sites taken), the relay starts a new season on its own after `OSG_SEASON_GRACE_SEC` seconds (default 3600). `OSG_SEASON_AUTO=0` disables it. See OPERATIONS.md.
