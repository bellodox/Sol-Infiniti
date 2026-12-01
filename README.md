# SpaceXpanse: Sol Infiniti

### Multiplayer dogfights across the Solar System. Under 500 KB.

[![Sol Infiniti title screen: cloud-covered Earth against a starfield, with the Play button and flight controls in the foreground](screenshot1.png)](screenshot1.png)

Chase another pilot over a planet's surface, climb back into orbit, or follow them to the next world. Fight from the cockpit or a chase camera, manage your shields and hull, and return with a better ship for the rematch.

**The whole browser game is one [index.html](index.html) file under 500 KB:** ships, planets, terrain, effects and sound. Download it once and fly offline, or connect to a server for player-versus-player combat. No game installation or separate asset downloads.

Multiplayer runs on **our [OmniSpatialGraph](https://github.com/bellodox/OmniSpatialGraph) multiplayer and database engine**, through a lightweight game relay. Your machine renders the action; the server handles shared play and stores world progress. That division keeps hosting resource requirements modest, without a server-side graphics workload.

[Get into the fight](#start-playing) · [Flight & combat controls](#controls-and-first-loop) · [The engine behind it](#a-small-file-a-shared-solar-system) · [Where it came from](#a-garden-an-ocean-a-sky)

## Start playing

### Coming soon: SpaceXpanse's hosted game

**SpaceXpanse's hosted game at [sol.games.spacexpanse.org](https://sol.games.spacexpanse.org) will be published soon.** It is not publicly available yet.

The server-side software will be published after testing, so you can host your own fleet later.

**Release 0.16.3 · Experimental prototype.** Fly offline now; public hosted multiplayer is coming soon.

### Invited multiplayer testing — bring your callsign

If you're invited to a multiplayer test, ask the host for the server's **HTTPS address** and your **access key**. Open the game, choose **Multiplayer**, and enter the address, key and callsign. Find another pilot, pick up a contact, and make the first pass count.

If you have the launchers, Windows players can double-click [Start.cmd](Start.cmd); Linux and macOS players can run `sh start.sh` using [start.sh](start.sh). They can fill in the server address for you. Empty address input in a player-only installation starts solo instead. Plain HTTP connections are accepted only for localhost.

### Fly offline, too

1. Download [index.html](index.html) and open the saved file in your browser.
2. Choose a detail preset and select **Play**.
3. Get a feel for the ship, explore a rocky world, and try the pulse cannon against defense drones near resolved deposits.

Solo works offline, without an account or server. Progress stays in your browser, separately from your multiplayer pilot. Keep the same browser and file location to return to your save. Hardware-accelerated WebGL2 is recommended; a Canvas compatibility mode is available too.

## Win the exchange. Keep yourself in the fight.

**Fight other pilots.** Fleet contacts show who is around; tracking helps turn you toward a nearby opponent. Thrust, boost and braking put the ship where you need it. Keep the target in your sights and fire. Lose your ship and you respawn in another orbit with your discoveries retained.

**Refuel, repair and upgrade.** Surface deposits replenish fuel, shields and hull; materials pay for ship upgrades. Descend, scan, sample and excavate, then return to combat better supplied. The quiet moments have a purpose: prepare for the next pilot who appears on your contacts panel.

**Build a foothold.** Claim a limited harvester site, collect the materials it stores while you're away, or contribute to a shared outpost. Bases provide safe zones: ships cannot be hit and weapons cannot be fired there. Seasons eventually archive the world and start the contest again.

Fly in orbit or above planetary terrain. Swap between cockpit and chase views. Choose another world when you want a change of battleground. Distances are compressed and transfers accelerated—this is a dogfight playground, not a precision orbital simulator.

## Controls and first loop

### Your first dogfight

1. **Find a contact.** In multiplayer, open fleet contacts with **C**. Use **Y** to track a nearby opponent and turn toward it.
2. **Fly the engagement.** **WASD** and **Q/E** maneuver, **Shift** boosts and **Space** brakes. Keep the target in your crosshair; tracking doesn't do the shooting for you.
3. **Fire with Z.** Watch shield and hull while trading shots. Base safe zones disable combat.
4. **Go again.** A lost ship respawns in a different orbit. Need supplies or upgrade materials? Make a surface run between fights.

### Between fights: recover supplies

Choose a rocky body or moon with **N**. Fly closer until displayed altitude is **12 u or less**, aim at the body and press **F** to scan, then **L** to descend. After the approach finishes, follow the signal with **G** or fly it yourself. Use **F** for progressively closer sweeps and the final sample. Brake, hold low and slow over the deposit, then **X** excavates. Clear or draw away any solo defense drones first. **L** takes you back to orbit.

| Action | Control |
|---|---|
| Look / steer | Click or drag the scene |
| Fly / down / up | WASD / Q / E |
| Boost / brake | Shift / Space |
| Fire / track / fleet contacts | Z / Y / C |
| Navigate / instruments | N / I; I or Esc returns from instruments |
| Scan, sweep or sample / excavate | F / X |
| Descend / return to orbit | L |
| Guide / align toward selected orbital body | G |
| Cockpit or chase camera / field lens | T / V |
| Sound / complete controls | M / K |
| Menu, settings and Quit | Esc |

Hold the crosshair on a moon or parent planet to select it; **G** turns toward that target and **N** preselects it for transfer. Touch controls are also available. Press **K** for the complete in-game controls.

**Want the cinematic transfer?** Leave **Reduce visual motion OFF** in Menu → Settings for the star tunnel, departure/approach zoom and arrival fade. Turn it ON to suppress those effects without preventing travel. Your explicit choice is saved; the default is OFF, including on devices with a system reduced-motion preference.

## A small file. A shared Solar System.

The browser game is **under 500 KB, in a single [index.html](index.html)**. Its scenery, ship geometry, shaders and audio are generated by code rather than fetched as a library of asset downloads. The screenshot on this page is just that—a screenshot, not a game dependency.

For multiplayer, **OmniSpatialGraph is both the shared-world engine and the database**. The lightweight game relay handles player commands and connects them to persistent storage. Rendering stays on each player's machine, so hosting has no graphics workload. That keeps the server side lean while discoveries, upgrades, bases and shared resources survive beyond a single fight.

The small download is not a promise that 3D rendering costs nothing: your browser still needs to draw the world. Start with a lower detail preset if your device struggles, then turn it up when you're comfortable.

## Graphics startup

Choose **Low**, **Medium** or **High** in the menu. If an earlier start was interrupted, the game tries a lighter preset for that session without overwriting your preference. A compatibility fallback tells you why it was used. Graphics preparation can take time on some devices; if it stalls, reload and try Low. For technical troubleshooting, see the [operator and development guide](OPERATIONS.md#state-and-interaction-flows).

## Host a fleet

**The server-side software will be published after testing.** Self-hosting is not yet a publicly available play route. SpaceXpanse's hosted game will be published soon; once available, you won't need to install a server to join. Technical administration and deployment notes are kept in the [operator guide](OPERATIONS.md#starting-the-relay).

## Upgrade an existing installation

Stop the server and **back up the world before updating**. Keep the world, access keys and material key; update client and server together. Older pre-0.15 installations need the world-marker rename, and promoted histories require a pre-promotion backup for rollback. See the [release notes](CHANGELOG.md) and [upgrade guidance](OPERATIONS.md#architecture-and-development) before replacing an existing installation.

## VPS

Run a dedicated game world with the pinned OmniSpatialGraph adapter and serve the page and server through HTTPS. Public access mode does not supply TLS by itself. For deployment details and access settings, use the [operator guide](OPERATIONS.md). Hosting resource use depends on player activity and world history; the configurable player limit is not a hardware sizing recommendation.

## Automatic seasons

When every base site is claimed—or the world's archive safety limit is reached—the season ends. The default is a one-hour pause, then the old world is archived and a new contest begins. Old pilots don't carry into the new season. Hosts can adjust or disable automatic seasons in the [season settings](OPERATIONS.md#world-capacity-and-seasons).

## A garden, an ocean, a sky

Sol Infiniti grew out of the **Abyssal Garden fork family**: small procedural worlds built from code and opened directly in a browser. Here that approach supports spacecraft combat, planetary flight and a persistent multiplayer world.

- **[Abyssal Garden](https://github.com/Noniv/abyssal-garden), by Maksymilian Dendura (Noniv):** the original underwater world of kelp, rays, rock and light.
- **[Abyssal Infinite](https://github.com/alexz006/abyssal-infinite), by alexz006:** the Garden fork that expanded the underwater scene into an endless multiplayer sea.
- **[Crater Garden](https://github.com/cbpeters/crater-garden), by cbpeters:** a separately written, space-themed relative, with crater fields and a ringed planet on the horizon.

Sol Infiniti takes that family of experiments toward multiplayer space combat, using WebGL2 with a Canvas fallback and SpaceXpanse's OmniSpatialGraph for the shared world.

### The real Solar System, loosely translated

Orbital references include [JPL approximate planet positions](https://ssd.jpl.nasa.gov/planets/approx_pos.html), [NASA Vesta](https://science.nasa.gov/solar-system/asteroids/4-vesta/) and the [JPL small-body database](https://ssd.jpl.nasa.gov/tools/sbdb_lookup.html). Planetary models and orbital phases are illustrative approximations—not navigation data for your actual spacecraft.

Building on the experiment? The [architecture, source map and developer checks](OPERATIONS.md#architecture-and-development) are kept separately so this page can stay about flying.
