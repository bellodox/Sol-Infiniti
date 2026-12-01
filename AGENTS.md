# AGENTS.md

This file provides guidance to agents when working with code in this repository.

- Start with [README.md](README.md) for play/deployment and [OPERATIONS.md](OPERATIONS.md#architecture-and-development) for the source map, flows and commands.
- The browser is intentionally one offline-capable [index.html](index.html); do not introduce a bundler or split runtime assets merely to reorganize it.
- There is no root package manifest, build, lint, formatter or TypeScript configuration; upstream engine build commands are not project commands.
- Use Node 22/24. The launcher verifies pinned upstream bytes and refuses mismatched installations: [start-local.mjs](start-local.mjs:31).
- Game persistence lives under the launcher's local runtime; repository OSG memory is a different store. Never point the relay at agent memory: [osg-relay.mjs](osg-relay.mjs:101).
- Runtime modules and tests currently exist locally but are Git-ignored; CI references that missing-from-clone test tree. See [distribution limits](OPERATIONS.md#distribution-and-validation-limits); do not infer package completeness from local files.
- Current fixture regressions: `node tests/run-current.mjs`; focused examples and optional prerequisites are in [OPERATIONS.md](OPERATIONS.md#commands-and-test-boundaries).
- Client/relay shared event rules must agree byte-for-byte where tested: [renewal.test.mjs](tests/renewal.test.mjs:5) and [fold-equivalence.test.mjs](tests/fold-equivalence.test.mjs).
- Tests extract functions using exact source markers and sometimes one-line declarations; moving or reformatting runtime code can break extraction: [compatibility.test.mjs](tests/compatibility.test.mjs:9).
- Keep the frozen replay oracle and golden manifests as independent expectations, not convenient values to regenerate: [oracle-log.mjs](tests/oracle-log.mjs:1).
- Field retries retain one request ID, including across reload and history folding: [transact()](index.html:439), [fleetRequest()](osg-relay.mjs:255).
- Poses/polls are transient; durable writes are serialized and ambiguous failures fence the store: [writeSerial()](osg-relay.mjs:254).
- Terrain worker code is assembled from function source; dependency changes also affect its isolated scope: [makeTerrainWorker()](index.html:808).
- Presence heartbeat must remain independent of rendering/hidden tabs: [index.html](index.html:1002).
- Version/protocol changes span the client, relay and release docs: [version.test.mjs](tests/version.test.mjs:5). Matching major.minor at join is weaker than this exact-version regression. Startup recovery and loading deadlines are documented under [graphics startup](README.md#graphics-startup).
- Fixture checks are not real OSG, Windows bootstrap, remote HTTPS or hardware-GPU acceptance: [real-osg-smoke.mjs](tests/real-osg-smoke.mjs:1).
- Mode-specific guidance is local under the workspace-root SpeXcode rules directory; it is intentionally Git-ignored.
