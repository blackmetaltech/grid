# ⚡ GRID — build a power grid, keep the lights on

**[Site](https://grid.blackmetal.tech)** · **[Wiki](https://grid.blackmetal.tech/wiki/)** · **[Releases](https://github.com/blackmetaltech/grid/releases)** · **[Changelog](CHANGELOG.md)** · **[Critique](docs/CRITIQUE-1.19.md)** · **[Issues](https://github.com/blackmetaltech/grid/issues)**

**Build a power grid one job at a time. Then run the day and watch it hold, or fail.** Demand climbs at dusk. A storm opens a line. Towns go dark street by street, because the windows are lit by your own power flow.

The game runs in **Godot 4.7**. Every rule runs in a **deterministic TypeScript engine**: an AC load flow, the swing equation, harmonics, relay curves. The same inputs always give the same day.

> **Alpha, 1.19.** The whole campaign, a prologue, 36 jobs in eight chapters and a finale, is playable. **Every job is now drawn in the 3D look.** The art is not finished: an art review of all 37 jobs gives 5.0 out of 10 on average, and the aim is 7 for every job.

![The island hamlet lit after the first cable, with the lighthouse on the point](docs/readme/new119/hero.jpg)

### What's new in 1.19: every job in 3D, night, idea cards

| WO-10: a street at dusk, the neutral glowing with its current | WO-17: a town and its substation by day |
|---|---|
| ![street](docs/readme/new119/street.jpg) | ![province by day](docs/readme/new119/province-day.jpg) |
| **WO-19: after a unit trips, the report goes to the plant** | **WO-23: the breaker that did not open** |
| ![steam report](docs/readme/new119/steam-report.jpg) | ![breaker report](docs/readme/new119/breaker-report.jpg) |
| **An idea card with a live demo** | **WO-06: the Town Line** |
| ![idea card](docs/readme/new119/primer.jpg) | ![town line](docs/readme/new119/townline.jpg) |

![The camera turns round the island hamlet at night](docs/readme/new119/orbit.gif)
![A cable card: the length slider moves and the lamp dims](docs/readme/new119/primer.gif)
![A failed run: the shift is over and the report opens on the plant](docs/readme/new119/report.gif)

- All 37 jobs are 3D places with CC0 models, PBR ground and HDRI skies. Night has its own palette.
- Failure reports go to what failed and show it.
- New places: the mill, the waterworks, a PV farm, dressed plant yards.
- 52 idea cards, basics first, most with a live demo. They are in the Codex.
- One camera rule: wheel zooms, left-drag moves, right-drag turns.
- The coach no longer gives answers away. `make run SAVE=fresh` plays from the beginning on a separate save.

### 1.17: the game opens on a dark bay, and chapter 1 is in 3D

| The title: the island at dusk, the lighthouse, a hamlet waiting for power | Chapter 1: the first cable, and the hamlet lights up at the voltage it gets |
|---|---|
| ![title](docs/readme/new117/title.jpg) | ![chapter 1](docs/readme/new117/l01.jpg) |
| **Chapter 3: the mill, with its sheds, chimneys and siding, lit at 18:30** | **The report: the lamps you earned and the next one to aim for** |
| ![the mill](docs/readme/new117/mill.jpg) | ![report](docs/readme/new117/report.jpg) |

- Chapter 1's island is drawn in 3D. Each home's windows glow by the voltage that reaches it.
- The mill in chapter 3 is a works: sheds, two chimneys with smoke, a yard and a rail siding.
- Towns follow their roads instead of sitting in circles. Clouds cast moving shadows; the sea reflects the sky.
- The finale's third lamp rewards keeping the lights on with the plan, not buying the most capacity.
- A loading card covers the finale's long load, and the pad no longer drops the first press on a new screen.

### 1.16: the finale makes you choose, and chapter 3 is in 3D

| The capital at dusk, with the two calls you can make during the run | Chapter 3: the mill town at 18:30, power factor 0.95 after the bank |
|---|---|
| ![capital at dusk](docs/readme/new116/run.jpg) | ![chapter 3](docs/readme/new116/c3.jpg) |
| **The report gives you the sum, not the answer** | **Lightning takes the island's only feeder, and the island goes dark** |
| ![incident](docs/readme/new116/report.jpg) | ![blackout](docs/readme/new115/blackout.gif) |

- The finale's budget is $53.5M. The safest set no longer fits.
- During the run the radio asks you to spin a gas unit, and at the lightning you can open the island's north feeder.
- The report gives the island's draw and the battery's window. You do the sum.
- Towns have spires and works chimneys. Day has fields of pasture, crop and plough.
- Wind and crickets in the 3D look. No human has listened to them yet.

Older releases: see the [CHANGELOG](CHANGELOG.md).

## What you actually do

| | |
|---|---|
| **Read the job** | A goal, the numbers to pass, three lamps to earn. |
| **Build** | Pick parts from the tray. Every part has a price. |
| **Operate** | Click what you built: breakers, tap changers, capacitor steps, unit commitment. |
| **Run the day** | Pull the lever. Voltages, loadings and frequency move as the clock runs. |
| **Read the report** | What happened, in your own numbers. A lost day names the first thing that failed. |
| **Prove it** | Exam levels ask for the number before the game shows it. |

**The campaign.** A prologue, 36 levels, eight chapters and a finale. It runs from Ohm's law on a beach to a 400 kV province.

**Career: The Utility.** Ten years as a district engineer, one quarter at a time. Nine districts, plus one weekly district that is the same for everyone.

**Modes.** Learner explains as it goes. Engineer uses per-unit values and stricter limits. Cute adds faces; the drawings still follow the physics.

**Honest by design.** Textbook equations, not tuned curves. A full AC load flow every 15 minutes.

## See it in action

![Lightning takes the island's only feeder and the island goes dark street by street](docs/readme/new115/blackout.gif)

*Recorded in the game.*

## Classic look (older screenshots)

The 2D look is still there (`make run CLASSIC=1`). These screenshots are from older builds.


| The work order | The river line (chapter 2) |
|---|---|
| ![work order](docs/readme/workorder.png) | ![river line](docs/readme/river.png) |
| **The bench in the classic look (chapter 1 before 1.17)** | **A plain capacitor bank: resonance at h = 8.6, near the 7th (chapter 3)** |
| ![bench](docs/readme/bench.png) | ![harmonics](docs/readme/harmonics.png) |

| Generator phasors (chapter 4) | The nose of the curve (chapter 5) |
|---|---|
| ![phasors](docs/readme/phasors.png) | ![nose curve](docs/readme/nose.png) |
| **The sun goes down: four peakers and the pumps at noon (chapter 6)** | **Relay coordination (chapter 7)** |
| ![duck curve](docs/readme/duck.png) | ![relays](docs/readme/relays.png) |
| **Recloser and fuses on a time-current chart (chapter 8)** | **Career: the district at year 1** |
| ![time-current chart](docs/readme/tcc.png) | ![career](docs/readme/career.png) |
| **The finale won, three lamps** | |
| ![shift report](docs/readme/report.png) | |

## Download

From [Releases](https://github.com/blackmetaltech/grid/releases). Each release is built and smoke-tested on Linux before upload, with a `SHA256SUMS.txt`. Node.js is bundled; nothing else to install.

| OS | File | Run |
|---|---|---|
| Linux (x86_64) | `GRID-<ver>-linux.tar.gz` | unzip, then `GRID/grid.sh` (needs a Vulkan-capable GPU/driver) |
| Windows (x64) | `GRID-<ver>-windows.zip` | unzip, then `GRID\GRID.exe` (unsigned: SmartScreen, *More info → Run anyway*). Not yet played on Windows. |
| macOS (untested) | `GRID-<ver>-macos.zip` | unzip, then right-click `GRID.app` and choose Open (not signed by Apple; on macOS 15 and later: System Settings → Privacy & Security → Open Anyway). Universal (Apple silicon and Intel). Smoke-run on a Mac build server, never opened by a person on a Mac. |

An Android debug APK can be built locally with `core/qa/buildapk.sh`.

## Run from source

Needs **Node.js 18+**, **pnpm** and **Godot 4.7**.

```sh
git clone --recursive <this repo>        # core/ is a private submodule (not public yet)
pnpm install
pnpm bridge                              # builds the engine sidecar → godot/sidecar/bridge.mjs
godot --headless --path godot --import   # once, and after adding class_name scripts
godot --path godot                       # play
```

| Task | Command |
|---|---|
| typecheck | `pnpm typecheck` |
| engine, level, oracle and golden tests | `./node_modules/.bin/vitest run` |
| regenerate goldens (deliberate rule change only) | `GOLDEN_UPDATE=1 pnpm test` |
| Godot flow and truth tests, then the UI smoke | `node scripts/test-godot.mjs` |
| no literal strings in GDScript | `node scripts/lint-strings.mjs` |
| regenerate the player wiki (site/wiki) | `pnpm wiki` |
| desktop play-test harness (Xvfb) | `core/qa/desk.sh` (see `core/qa/README.md`) |

## Architecture

```
src/                     the TypeScript engine (deterministic, no I/O)
  sim/loadflow/          Newton-Raphson, Gauss-Seidel, DC flow, continuation (the nose curve), sensitivities
  sim/bench/             modified nodal analysis for the DC and single-phase bench, harmonics, four-wire, the machine
  sim/dynamics/          the frequency window (swing equation, governors, batteries, UFLS) and the SMIB swing
  sim/protection/        relays, breakers, fault levels      sim/thermal/  overload and cascades
  sim/route/             terrain, line routes, sag and clearance, insulation     sim/ch4, ch7, ch8  chapter models
  sim/distrib/           radial sweep load flow, IEEE 1366 reliability, recloser/fuse curves, IEC 60076-7 hot-spot, PV hosting
  career/                Career mode: district, ageing, growth, events, money, regulator, replay (career-game.ts wires it in)
  level/levels/          P0 and L01-L36: allowed parts, pass conditions, naive / lesson / reference builds, coach steps
  regions/               region packs (global, in): catalogues, prices, grid codes, pinned data hashes
  oracles/               typed loader for the oracle values (tools/oracles/*.py computes them independently)
godot/                   Godot 4.7 front end (GDScript)
  world/world_view.gd    the isometric diorama: terrain, towns lit by the power flow, lines, devices, pegs
  ui/                    trays, work order, shift report, radio, dials, chapter panels (ch2-ch8, chf = the finale), career/ (Career screens)
  tests/                 flow and truth tests run by scripts/test-godot.mjs
  sidecar/bridge.mjs     the built engine (pnpm bridge)
core/                    private submodule: engine kit, Godot app shell, QA harness, CI and packaging
```

## Status

1.19. **1702 tests in 78 files** and **41 Godot steps** (flow and truth tests, the UI smoke and the text audit) pass locally before every tag. Wall-clock perf budgets are re-run alone when the machine is loaded. Every clock time and quantity a level's text quotes is checked against the engine by a test.

- Played on desktop Linux only. The gamepad pass used scripted pad events in the game window at 1280×800, not a physical pad; no one has played it on a phone; the phone layout was checked on a desktop window at 2424×1080. On the phone layout chapter 8's study screens pan (drag or wheel) to clear the coach card.
- The Windows build is produced but not played on Windows. The macOS build (from 1.18.0) passes a headless smoke run on a Mac build server but no one has opened it on a Mac.
- Sound: four synthesised tracks and a cue per interaction, measured (loudness, clipping, structure) but not yet listened to by a person.
- Building from source needs the private core submodule, which is not public yet.
- The weekly board needs a scores host. None is public yet, so it has only been tested against a local development server.
- Not yet in the game: substation bus schemes, earth faults, multi-machine stability, a week of unit commitment.

See [docs/CRITIQUE-1.19.md](docs/CRITIQUE-1.18.md) for the harsh version.

## Credits

Models, ground textures and skies are CC0: Kenney (City Kits, Blocky Characters, Car Kit), Quaternius (Stylized Nature), Poly Haven (textures, props, HDRI skies) and ambientCG (textures). Fonts are IBM Plex and Big Shoulders Display (SIL Open Font License, texts in `godot/ui/fonts/`). Every file with its source, author and licence is listed in [docs/ASSETS.md](docs/ASSETS.md).
