# SpaceXpanse: Sol Infiniti

### Multiplayer dogfights across the Solar System. One file under 500 KB.

[![Sol Infiniti title screen: cloud-covered Earth against a starfield, with the Play button and flight controls in the foreground](screenshot1.png)](screenshot1.png)

Chase another pilot over a planet's surface, climb back into orbit, or follow them to the next world. Fly from the cockpit or a chase camera, manage your shields and hull, and make a surface run for the materials to upgrade your ship.

Sol Infiniti is an experimental space-combat and exploration game. Its procedural planets, terrain, ships, effects and sound fit in a single [index.html](index.html) file under 500 KB. The browser game opens offline, with no installation or separate game assets to download. Multiplayer uses SpaceXpanse's [OmniSpatialGraph](https://github.com/bellodox/OmniSpatialGraph) as its shared-world engine and database.

[Start playing](#start-playing) · [Flight & combat controls](#controls-and-first-loop) · [Under the hood](#a-small-file-a-shared-solar-system) · [Origins](#a-garden-an-ocean-a-sky)

## Start playing

<a id="coming-soon-spacexpanses-hosted-game"></a>
**Version 0.16.3 · Experimental prototype**

- **Available now:** offline browser play—download the game and fly solo.
- **Coming soon:** SpaceXpanse's hosted game at [sol.games.spacexpanse.org](https://sol.games.spacexpanse.org). It is not publicly available yet.
- **After testing:** the server-side software will be published for self-hosting.

<a id="fly-offline-too"></a>
### Fly offline

1. Download [index.html](index.html) and save the file itself, rather than the repository's file-view page.
2. Open the saved file in your browser, choose a detail preset and select **Play**.
3. Try the flight controls, choose a rocky world and follow the [surface-run guide](#between-fights-recover-supplies) to find your first deposit.

No account or server is needed. Solo progress is stored in your browser, separately from your multiplayer pilot; keep the same browser and file location to return to it. If browser storage is unavailable, progress lasts only for the session. Hardware-accelerated WebGL2 is recommended, with a Canvas compatibility mode available.

<a id="invited-multiplayer-testing--bring-your-callsign"></a>
### Invited multiplayer testing

If you have a test invitation, use the game file or player package supplied by your host. Choose **Multiplayer**, then enter the host's **HTTPS server address**, your **access key** and a **callsign**. Invitations are for arranged tests, not general public access.

If your package includes launchers, Windows players can use [Start.cmd](Start.cmd); Linux and macOS players can use [start.sh](start.sh). These can prefill the server address. Leaving it empty in a player-only installation starts solo instead. Plain HTTP is accepted only for localhost.

<a id="win-the-exchange-keep-yourself-in-the-fight"></a>
## Explore, resupply, return to the fight

**Fight other pilots.** Fleet contacts show who is around, and tracking helps you turn toward a nearby opponent. Use thrust, boost and braking to line up a shot. Lose your ship and you respawn in another orbit with your discoveries retained.

**Survey procedural worlds.** Travel between planets and moons, descend over rocky terrain and follow survey signals to deposits. Solo defense drones guard resolved deposits, giving you something to fight while learning to fly offline.

**Repair and upgrade.** Deposits replenish fuel, shields and hull; recovered materials pay for scanner, armor and cannon upgrades. Exploration gives you supplies and equipment for the next engagement.

**Build a foothold.** Claim a limited harvester site, collect the materials it stores while you're away, or contribute to a shared outpost. Base safe zones prevent both incoming hits and weapon fire. Multiplayer seasons archive the old world and begin again with new pilots.

Distances are compressed and transfers accelerated. This is a space-combat playground, not a precision orbital simulator.

## Controls and first loop

### Your first dogfight

1. **Find a contact.** In multiplayer, open fleet contacts with **C**. Use **Y** to track a nearby opponent and turn toward it.
2. **Fly the engagement.** **WASD** and **Q/E** maneuver, **Shift** boosts and **Space** brakes. Keep the target in your crosshair; tracking does not aim or fire for you.
3. **Fire with Z.** Watch your shield and hull while trading shots. Base safe zones disable combat.
4. **Resupply when needed.** Make a surface run for repairs and upgrade materials before the next fight.

### Between fights: recover supplies

Choose a rocky body or moon with **N**. Fly closer until displayed altitude is **12 u or less**, aim at the body and press **F** to scan, then **L** to descend. After the approach finishes, follow the signal with **G** or fly it yourself. Use **F** for progressively closer sweeps and the final sample. Brake and hold low and slow over the deposit, then press **X** to excavate. Clear or draw away any solo defense drones first. **L** takes you back to orbit.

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

In **Menu → Settings**, **Reduce visual motion** suppresses the star tunnel, departure/approach zoom and arrival fade without preventing travel. The default is OFF, including on devices with a system reduced-motion preference; your explicit choice is saved.

## Graphics startup

Choose **Low**, **Medium** or **High** in the menu. Start with Low if your device struggles. If an earlier start was interrupted, the game tries a lighter preset for that session without overwriting your preference. A compatibility fallback reports why it was used.

Graphics preparation can take time on some devices. If it stalls, reload and try Low. See [graphics startup and recovery](OPERATIONS.md#state-and-interaction-flows) for technical details.

## A small file. A shared Solar System.

The single-file browser architecture is deliberate: procedural geometry, shaders and synthesized audio replace a library of downloaded assets, so the saved game can run offline. The screenshot above is not a runtime dependency. A small download does not imply low rendering cost; your browser still has to draw the world.

For multiplayer, **OmniSpatialGraph is both the shared-world engine and the database**. A lightweight game relay handles player commands and persistent discoveries, upgrades, bases and shared resources. Rendering stays on each player's machine; the relay has no renderer or continuous flight simulation. This is an architectural split, not a claim about tested player capacity or hardware requirements.

<a id="host-a-fleet"></a>
<a id="upgrade-an-existing-installation"></a>
<a id="vps"></a>
<a id="automatic-seasons"></a>
### Hosting and development

Technical instructions are collected in [OPERATIONS.md](OPERATIONS.md), rather than being prerequisites for offline play:

- [Relay startup, HTTPS deployment and player access](OPERATIONS.md#starting-the-relay)
- [Installation upgrades and backup precautions](OPERATIONS.md#upgrading-an-existing-installation)
- [World capacity and automatic seasons](OPERATIONS.md#world-capacity-and-seasons)
- [Architecture, source map and development checks](OPERATIONS.md#architecture-and-development)
- [Distribution and validation limits](OPERATIONS.md#distribution-and-validation-limits), including server and test files absent from a fresh clone

See the [changelog](CHANGELOG.md) for release history.

## A garden, an ocean, a sky

Sol Infiniti grew out of the **Abyssal Garden fork family**: small procedural worlds built from code and opened directly in a browser. Here that approach supports spacecraft combat, planetary flight and a persistent multiplayer world.

- **[Abyssal Garden](https://github.com/Noniv/abyssal-garden), by Maksymilian Dendura (Noniv):** the original underwater world of kelp, rays, rock and light.
- **[Abyssal Infinite](https://github.com/alexz006/abyssal-infinite), by alexz006:** the Garden fork that expanded the underwater scene into an endless multiplayer sea.
- **[Crater Garden](https://github.com/cbpeters/crater-garden), by cbpeters:** a separately written, space-themed relative, with crater fields and a ringed planet on the horizon.

Sol Infiniti takes that family of experiments toward multiplayer space combat, using WebGL2 with a Canvas fallback and SpaceXpanse's OmniSpatialGraph for the shared world.

### The real Solar System, loosely translated

Orbital references include [JPL approximate planet positions](https://ssd.jpl.nasa.gov/planets/approx_pos.html), [NASA Vesta](https://science.nasa.gov/solar-system/asteroids/4-vesta/) and the [JPL small-body database](https://ssd.jpl.nasa.gov/tools/sbdb_lookup.html). Planetary models and orbital phases are illustrative approximations, not navigation data.
