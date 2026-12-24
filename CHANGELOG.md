# Changelog

All notable changes to GRID. The release workflow publishes the section whose heading contains `[x.y.z]`.

## [Unreleased]
### Added
- **Mountain landscapes.** The valley jobs stand in a mountain valley: conifer forest up every slope to the treeline, a snowy range behind, white water round broken boulders, cobbled banks, meadows with seed heads and wildflowers, ferns under the trees, a rippled sky. The island has a turquoise lagoon, coral sand, coconut palms and jungle. A mountain skyline stands behind the province.
- **New models:** six mountain houses with shutters, balconies and wood piles, five kinds of tree and a palm, boulders, a fishing boat, the battery hut with its solar panels, and the lighthouse.
### Fixed
- The powerhouse's roof trusses stood over the river, far from the building. They are on it now.
- The weekly leaderboard's score rules accept 1.20 careers. Outcomes are the same as in 1.19, so earlier scores still count.
### Changed
- **A calmer interface (glass look).** One line per item, one filled key per screen, explanations behind a tap. The run lever is a pane with three plain speeds and one Run key. The radio shows the step to act on in plain type; the hour and the older lines are in the log. The incident report leads with what happened and what to try; Ada's numbers open on a tap. The shift report keeps the lamps, the three figures and Next job; what each lamp asks and the histogram open on a tap. The work order is the goal and the pass list. The jobs list and the pause menu are plain rows. The Career leads with cash and minutes off per customer; its board is a list, one line each, the biggest gain first. Trays are only as wide as their parts. The Career's bar shows the year's forecast against its limit, with the minutes so far as the quiet figure; its incident, quarter, review and ending sheets lead with one or two figures and fold the rest. The open charts of chapters 2, 3, 4, 7 and 8 are one deciding figure and one chart. An option that is on says so in words. The control panels of chapters 4, 7 and 8 are lists, one line a setting. On a phone those jobs now show their 3D place with one figure card and the same list, sized for a finger. The exam sheets of WO-18, WO-22, WO-27 and WO-36 open on their questions, and the finale's parts are one line each. Those chapters now open with their charts shown. The classic paper look is unchanged. Notes: `docs/LOOK2.md`, "Interface pass".

## [1.20.0] - "Pocket Grid"
GRID goes onto phones and tablets as a preview-quality port, and saves become portable. Mobile is debug-signed and has been tried by the owner on one phone only.
### Added
- **Saves that survive.** The BLACKMETAL kit is in: the launch screen with the studio banner and splash, the launcher's graphics options, and a new "Saves" entry in the pause menu to export all saves to one `.bmsave` file, import it on another computer, or go back to an automatic snapshot. The career and settings files are now written atomically with three rotating backups, and a damaged file is restored from its backup at the next start.
- **Phones and tablets (preview).** What the right mouse button does is reachable by a finger: hold a stage's stepper for the fine step, or switch on ALT under the menu button (fine steps, a tray knob one step down, the survey's last waypoint back). Buttons and text fields in menus and cards are 48 dp at least. Android's Back closes what is open or opens the pause menu, and never quits. In the background the night stops, the job is saved and the sound is off. A phone or tablet always gets the low 3D tier with a smaller 3D picture (70 % on a phone, 80 % on a tablet) and no more than 2x MSAA. Frame times on a phone are not measured.
- **Touch rework.** One gesture reader for all fingers: one finger moves the view like a map, two fingers pinch to zoom and turn, taps and holds are told apart, and the safe area (notch, bars) is respected.
- **First-run introduction** on a touch device that says what the game is and how to move around before the first job.
- **A new icon:** a steel transmission tower with amber lamps, with Android adaptive layers.
- **Android debug build** workflow (`android-preview`, run by hand) that builds a debug-signed APK.
### Changed
- The Android package version follows the game version (1.20.0).
### Known limits
- The Android build is signed with a throwaway debug key, is arm64 only, and is not a Play Store build. Performance and the bundled engine sidecar are tested on a single phone only.

## [1.19.0] - "Night Shift" (LOOK2 phase D; review in docs/CRITIQUE-1.19.md)
Every job is now played in a 3D place, from the prologue to the finale, and each new idea starts with a short card.
### Added
- **All 37 jobs in 3D.** The island, the Mainland, the benches, the substation sites, the province and the finale are places you can orbit. Models, ground and sky are CC0: houses, trees, props and industrial buildings, PBR ground textures, HDRI skies. Credits are in `docs/ASSETS.md`.
- **Night has its own palette:** a moon key, a slate ambient light, lit windows and street lamps that follow the voltage, floodlit yards. A place with power stands out. A place without it reads dark.
- **Failure reports show what failed.** The report camera goes to the fault and frames it: smoke and fire where a fault struck, a red lamp on a breaker that opened, steam from a tripped unit (WO-19), a dark wedge of shed homes, the burnt neutral on WO-10.
- **New places:** the mill (WO-07, WO-08), the waterworks (WO-11), a PV farm (WO-20, WO-21), dressed plant yards with step-up transformers and fences (WO-22, WO-26), the Mainland town with a church and water tower, the powerhouse at the waterfall (WO-04), the town line (WO-06). Coal and gas plants have halls, chimneys with red lights and cooling towers.
- **Chapters 4 to 8 are places too:** the street at dusk for the phases, the works yard, the valley with the long circuits, the generator hall, the 33 kV substation, the feeder with four relays, the dispatch room, the studies of chapter 8.
- **Concept primers:** 52 idea cards, once per save, foundations first. Chapter 1 starts with current, voltage, resistance and power before WO-01. Each card goes one step at a time with its own picture; the last step of most cards is a live demo driven by the engine (alternator, phasor, capacitor bank, tap changer, inertia, fault current, two relays, merit order). Colour is fixed per quantity. Skip with Skip or Esc; Next and Back work by arrow keys, Page keys and the pad.
- **Codex entry for every card.** Open it from the pause menu, or from "The idea first" on the work order.
- **A boot splash** with the name and blackmetal.tech.
- **`make run SAVE=fresh`** plays from the beginning on a separate save. `SAVE=continue` goes on with it, `SAVE=tour` opens every job. `make help` lists the rest.
### Changed
- **One camera rule in every 3D place.** The wheel zooms towards the pointer and never changes the angle. Left-drag moves the view. Right-drag or middle-drag turns and tilts it. The gesture is fixed when you press. A click that wobbles does not move the view.
- **The coach no longer gives answers away** on WO-03, WO-04, WO-06 and WO-29, or in the WO-05 brief. The hints after a failed run still walk you there.
- **A word waits for its card.** Briefs and lessons no longer use a term before the card that explains it; a test checks 37 terms.
- **The frequency dial shows only on jobs where frequency matters.**
- **WO-12's third lamp asks for a first swing under 60 degrees.** WO-20 reports at dusk, WO-21 at noon.
- **The prologue, WO-04 and WO-06** are 3D places. The benches work with a pad.
- Woods have natural edges, fields have grass margins, the mill stands on level ground.
### Fixed
- Roofs and houses drawn inside out (winding) on the industrial kit; a test now checks every imported model.
- Trees: whole crowns at the closest zoom, no floating leaf cards.
- Retry now replays the settings you had chosen.
- A half-second stall about 10 s after start (the music was rendered on the main thread). On the low tier WO-10 went from 21 to 50 fps.
- On a province town at a low angle the camera could end inside a building (a black screen).
- WO-20's lesson said "At dusk" when the steepest climb was at 10:00.
- A drag that starts on a site peg no longer moves the view; a click anywhere on a peg takes it.
- The exam sheets of WO-27 and WO-36 opened with no givens and no answer boxes.
- The report camera for WO-02, WO-03, WO-06, WO-12 and WO-24 no longer starts at map height.
- The radio stays at least 360 px wide beside a stage panel at 1280x800.
### Known gaps
- **The look is not finished.** The art director's sweep of all 37 jobs scores a mean of 5.04 of 10; the target is 7 for every job. One job (WO-23) is at 7.
- **Low tier:** WO-19 on the integrated GPU runs at about 46 fps.
- **Not played by hand:** the finale and the Career in the new look. The gamepad and touch were not re-checked on the cards or the new places; no physical pad was used.
- Several report frames still show a failure that looks healthy (BUGS D13). Windows and macOS builds are produced but not played by a person. Sound has not been listened to by a person.

## [1.18.1] - "Bay and Mainland" (patch)
### Fixed
- The game reported itself as 1.17.0. It now reports its own version. No gameplay change.
- A test now fails when the version differs between files.

## [1.18.0] - "Bay and Mainland" (LOOK2 phase C; review in docs/CRITIQUE-1.18.md)
### Added
- **The island has a shape.** Dunes, low hills, a rocky headland under the lighthouse, and a coast that wanders. Paths run from the hamlet to a jetty and to the lighthouse. Boats ride at the jetty and lie on the sand.
- **The water shows the world.** Homes, lamps and the lighthouse reflect in the sea. Surf runs in over the shallows.
- **Chapter 2's map jobs in 3D.** The River Line (L05) and Salt Wind (L29) are drawn on the Mainland in 3D, with the yards at both ends. L04 and L06 are benches and keep the Classic chip.
- **Key sounds.** A breaker closing, a town coming on (a warm chord, bigger for more homes), a trip, and a blackout (the hum and music drop, a thud, then silence before the radio). They are made in code. No human has listened to them.
- **The Career is glass**, like the rest of the game.
- **Homes on the island** have a porch, a picket fence, and some a washing line. The door glass and a porch lamp light up with the windows.
- **The Mainland has farms** and a bridge where the road meets the river.
- **The pad's Back button changes the run speed** (1x, 2x, 4x) from anywhere.
- **The frequency dial shows a trip.** When a unit trips, the needle holds at the lowest frequency, in red, for 3 s, and says so.
### Changed
- **The first job opens beside the hamlet.** The camera looks over the homes to the beach, so the homes are large and the hut sites run away behind them.
- **Towns grow along their roads.** A main street bends with the road, side streets leave it at uneven gaps, some carry a back lane, and a street follows the river. The Mainland towns use the same streets.
- **The finale starts in about 4 s** (was 14 to 22 s). The woods grow in a moment after the job is ready.
- **The end of a shift:** a banner says the report is coming, and the report opens after 2.5 s (was 3.5 s with nothing on screen). Press A or click to open it at once.
- **The finale opens on the harbour and Saltmarsh Island**, where the trouble comes. Its card is folded: while planning it shows only the parts shelf.
- **Daylight on the Mainland** has less haze and more colour. The mill's roofs show their saw-teeth and lit skylights; its yard has bales and coal.
- **Nights in the bay** are moonlit, so the island, the hut and the cable can be seen.
- **The voltage loss text** says how many blocks the bus spent out of the band in all.
- **Sound levels** are set from measurements: quiet cues are louder, the hum is lower, thumps play on small speakers, the wind is no longer a rumble.
### Fixed
- The pale halo round every town. It was the haze lit by global illumination, plus an amber disc under each town; both are gone.
- Street ends glowing like orange rods at dusk. Streets only glow far away now.
- Rivers and shores on the Mainland stepped tile by tile; woods ended on straight lines at the map's edge; a sheet of river water lay over the land at the river mouth.
- With a pad in chapter 1, moving to another cable reel and pressing A laid the reel picked before. A now picks the reel under the ring.
- Text overlapped in the meters, in chapter 2's parts tray and in chapter 1's prices at 1280 wide.
- A bright disc of haze round the town in view (the sun lit the fog only inside its shadow range).

## [1.17.0] - "First Light" (LOOK2 phase C; review in docs/CRITIQUE-1.17.md)
### Added
- **The game opens in 3D.** The title is a small island bay at dusk: the hamlet is dark and the lighthouse is lit.
- **Chapter 1 in 3D.** L01 to L03 are drawn in the bay. The homes' lamps follow the engine's voltage at the homes. With a thin cable they glow dim amber next to the white porch bulb at the hut.
- **The mill is a place.** In chapter 3 the mill town has a works: weaving sheds with slate saw-tooth roofs and lit windows, an engine house, two smoking chimneys, a yard and a rail siding on sleepers.
- **Cloud shadows** drift over the land by day. The sky shows in the water.
- **A loading card** shows while a job starts.
- **Bay homes have doors, chimneys and windows on every wall.** In the dark title bay they read as homes before the first lamp.
### Changed
- **The finale's lamps reward understanding.**
  - The third lamp no longer counts the shed you order, only unplanned shed.
  - The cost targets are now $40.1M and $30.0M.
  - The 2-hour battery, with U4 spun when the radio calls and the north feeder opened, earns three lamps at $29.9M.
  - The 4-hour battery earns one.
  - The shift report's first line shows your lamps and what the next lamp needs.
- **Towns are not circles.** Their edges wander, and they run out along the main street.
- **Field edges are hedges.**
- **Text:** the site, README and game no longer sell with "real" anything. A test checks it.
### Fixed
- **The "dropped A" on the pad.** Starting the finale took about 14 s with nothing on screen, so players pressed again, and those presses landed in the work order. The card now shows at once, and pad presses are held until the job is ready.
- The pad's A presses a focused button on the press.
- The 30 fps idle cap waits 2 min without input in the 3D look, where water and clouds keep moving, and 20 s elsewhere (was 3 s). A decision pause stays at 60 fps.
- Town labels move clear of the map scale note.
- On the shift report the parts shelf steps aside; it cut through the report. The report histogram's axis numbers are light on the glass.
- D-pad order on the parts tray follows the pegs left to right on screen.

## [1.16.0] - "Mill Town" (tag v1.16.0; LOOK2 phase C; review in docs/CRITIQUE-1.16.md)
### Added
- **Chapter 3 in the new look.** L07 to L09 (Mill Town) now draw in 3D. The phasor and spectrum card is glass.
- **Two calls during the finale's run.** The radio asks you to spin a gas unit, priced for the hours left. At the lightning you can open the island's north feeder; the school stays on.
- **Landmarks.** Each town has a tall spire. Big towns have a works chimney with a red beacon.
- **Wind and crickets.** The 3D look has an outdoor sound bed: wind by day, crickets at night. It is made in code. No human has listened to it yet.
### Changed
- **The finale makes you trade.** The budget is $53.5M. The safest set (the 4-hour battery and a gas unit spinning for three days) no longer fits. The 2-hour battery works if you open the north feeder in time.
- **The incident report no longer names the answer.** It gives the island's draw and the battery's usable window. You do the sum.
- **The work order and the jobs list are glass** in the new look.
- **Towns by day.** Windows no longer glow by day, far roofs read warmer, and gardens sit between the houses. Small maps get low hills, not peaks.
- **Site and README.** "How it plays" shows the new look. Classic shots sit under a labelled heading. The text is shorter.
### Fixed
- The finale closed an operator's shed again within a block, so a shed could not be held. It now holds until the crews repair the feeder.
- The release workflow went green: macOS is no longer exported (it was never played).
### Notes
- `scripts/gpu-play.sh` runs a hand play at full speed on the GPU, driven only by the virtual pad.

## [1.15.0] - "Into the Light" (tag v1.15.0; LOOK2 phase B; review in docs/CRITIQUE-1.15.md)
### Added
- **The finale in a new 3D look.** L28 "Keep the Lights On" now draws the province in 3D: hills, a river, a coast with cliffs and the island, fields and forests. Towns have streets, a square, a skyline and street lamps. Lattice towers carry the lines, and conductors glow in a voltage colour at night. Yards have busbars, breakers, a fence and red warning lights.
- **Lights follow your power flow, street by street.** When the engine sheds load or a bus goes dark, the houses go dark in a wave from the town centre. They come back the same way. A 21 % under-frequency shed darkens a 21 % wedge of streets.
- **The map says it is compressed.** Each 4 km grid square is drawn as 300 m so towns can be read. A note on screen says so, and every number is still the engine's.
- **"See the finale in the new look"** opens L28 from the jobs list in every mode. Jobs and the Career still in the classic 2D look carry a small "Classic" chip.
- **A low tier for integrated GPUs.** It is picked automatically. On an AMD Radeon iGPU at 1280x800 a frame takes 15 ms on the GPU (it took 118 ms on medium).
- **Towns at night from far away.** Main streets glow and a warm core shows over each lit town. Both follow the engine: a shed or a blackout dims them too.
### Changed
- **The finale makes you choose.** The build kit is now a shelf of priced parts under Voltage, Reserve and Saltmarsh Island, and it never names the answer. The budget drops from $70M to $60M, so you cannot buy every safe extra. A 2-hour battery fits the budget and runs dry on the second night.
- **The incident report in the 3D look** is dark glass, docked in the left third of the screen, and does not dim the world. You can see the dark district while you read why.
- **The finale card** is glass in the 3D look. It is open while you plan and folds to a strip (day, time, headline, island) while the day runs. "Parts shelf and ticker" opens it again.
- **Hills are drawn steeper** and the scale note says so. Roofs are mostly terracotta and no longer black on the shaded side. Stars come out after dusk.
### Fixed
- **Grainy terrain.** 3D textures were imported without mipmaps. They now have mipmaps and VRAM compression. Detail fades with distance, and anti-aliasing is temporal. A test fails if a 3D texture loses its mipmaps.
- **"Lowest voltage was 0.000 pu".** The finale's debrief counted a dark bus as a voltage reading and always labelled it Day 1. It now skips dark buses and names the day and time.
- Taking a part back no longer refunds a spun unit's fuel.
- The incident and shift reports no longer show map labels, the radio log or the parts tray through the glass. The finished-job pin is readable in the 3D look.
### Notes
- Wall-clock performance budgets now run locally (`pnpm perf`), not in CI.

## [1.14.0] - "Legible" (tag v1.14.0; driven by docs/CRITIQUE-1.13.md's gate and the coordinator's notes on the 1.12/1.13 shots; review in docs/CRITIQUE-1.14.md)
### Changed
- **Map labels no longer collide.**
  - Feeder, place and village labels go through one placement pass. Each label tries several spots near what it names. Feeder labels go first, then the story's places, then village names.
  - A spot that touches another label is refused. Among the rest, the label takes the one that covers the fewest houses, buildings, route lines and tie lines.
  - A village name goes only where it covers nothing at all, so a crowded map leaves some names out rather than printing them over the houses.
  - Every label sits on a paper chip. A feeder's chip carries a loading swatch, its name and load, and its badges.
- **Harbour City reads at a glance.** The streets are a light grey grid between dark blocks with lit roof edges. The harbour is a brighter blue, with a pale quay edge and ripples.
- **The board shows assets as cards.** Each worst asset is a card with:
  - a small picture: a pole and crossarm, a cable joint in its trench, a transformer with fins and bushings, or a switchboard;
  - its health as a ten-cell gauge;
  - the gain in plain words ("Replacing it saves each customer about 18.7 min of power cuts a year");
  - for plant, the failure risk and its cost at emergency rates;
  - the price and Start.

  Tapping a card picks the asset on the map. Picking an asset on the map outlines its card.
- **Standing costs on one labelled line.** It reads "Set costs a quarter: trees lv 1 $91,440 · standby lv 1 $76,200". The owners' share before a review has its own line.
### Engine and tests
- New `career_map_truth` Godot test. It covers all nine districts, at the desktop and the 1280 px map sizes, in both colour modes. It fails if:
  - two labels overlap, or a label leaves the map;
  - a feeder or story place has no label;
  - a village name covers a house or a line;
  - fewer than two thirds of the villages are named at desktop size.
- Rules bundle 1.14.0 accepts game 1.14.0. Outcomes are the same as 1.12, so the boards keep epoch 5.

## [1.13.0] - "Fresh eyes" (tag v1.13.0; driven by docs/CRITIQUE-1.12.md's gate; review in docs/CRITIQUE-1.13.md)
### Changed
- **The owners' dividend is announced before it is taken.** In the half-year before a review, the top bar shows what the owners would take at today's cash ("Owners ~$4,345,451 at review"). That leaves time to commit the money to work first. The review quarter's report now names the dividend (and any price-control clawback), so its cash line adds up.
- **The strike alarm says what it measures.** It used to read "Off target" in a quarter with 0 minutes lost. It now gives the network's fair-weather SAIDI against the target: "Even in fair weather this network runs 329 min against a target of 288: strike 1 of 3 at the review."
- **Plant rows show both prices.** The worst-assets rows for transformers give the cost to replace now beside the cost if it fails ("replace now $3,810,000; if it fails $5,080,000").
- **Harbour City's third guided quarter** explains cable faults and what ties and remote switches do. It used to point to a tree-cutting card that the district does not have.
- **Requests fit their card.** The deadline sits on its own line, so Accept, Decline and the map button no longer clip at 1920 px. The hint text on the drawer is in light ink; dark ink on the brown drawer was unreadable.
### Engine and tests
- **The scripted planner on Storm Coast** beats the late firefighter on all four test seeds, and is Chief Engineer on all four. Two changes did it:
  - its use of the credit line tapers over years 7-8;
  - in the last two years it starts only work that the cash in hand and the operating surplus still to come can pay for.

  Across nine districts × four seeds it is now Chief in 14 of 36 runs (9 in 1.12). `tension.test.ts` asserts the Storm Coast result seed by seed.
- Rules bundle 1.13.0 accepts game 1.13.0. Outcomes are the same as 1.12, so the boards keep epoch 5.

## [1.12.0] - "Tension" (tag v1.12.0; driven by docs/CRITIQUE-1.11.md's gate and the coordinator's review of the district shots; review in docs/CRITIQUE-1.12.md)
### Added
- **Money has somewhere to go.**
  - **Owners.** At each annual review the owners take 60 % of the cash above a reserve (a buffer plus a year of committed project instalments) as a dividend. The finance review says how much and why.
  - **Price-control close (NARM-style).** Every five years, if the network's average health ended below where it started and the replacement money in the allowance was not all spent, the regulator takes back the unspent part plus 2.5 %.
  - **Overload has a consequence.** Past its short-time emergency rating (125 % at the season's peak), a feeder cannot carry its load. The control room cuts customers in 3-hour rota blocks, for the hours a peaky load-duration curve stands above the rating, and those minutes count in SAIDI and SAIFI. The feeder card shows how many minutes a year.
  - Proven with the scripted players (`src/career/tension.test.ts`) across Home Counties, Harbour City, Storm Coast, Lean Years and High Moor, four seeds each:
    - the careful planner never fails, peaks under 10 in cash and ends under 5;
    - the purely reactive player loses the licence. On High Moor's light load it can last ten years on one seed in four, but it scores under half the planner;
    - the late firefighter is never Chief and scores under three quarters of the planner;
    - the gold-plater fails.
- **Each district has its own geography.**
  - Harbour City is a street grid down to the waterfront, with cable routes along the streets, dockside cranes and a tram on the high street. The spare ducts appear under it if you laid them.
  - High Moor has one primary in the market town by the villages and one far up the moor. Its feeders start with a long trunk (2.5× the first section) down their own valleys.
  - Home Counties stays as it was.
- **Lines are drawn as what they are.** Overhead sections are poles along the road with sagging spans. Cable sections are trenches under the street, with joint bays.
- **Real 11 kV cable in Harbour City.** 70, 95, 185 and 300 mm² Al XLPE (IEC 60502-2 typical R, X and ampacity) replace the overhead conductor names, and reconductoring upsizes a cable to a bigger cable. Auto-reclose, storm hardening, tree clearance and the tree budget are refused on cable, each with the reason. A cable feeder carries no vegetation, so storms no longer scale with trees that are not there.
- **Requests can be declined.** A declined request counts as missed at once, as a lapsed one does. The locator button reads "F3 on map".
- **Standing charges on the top bar.** Tree level and storm standby, and what each costs a quarter.
- **L20 and every grid level:**
  - The part in hand follows the pointer, labelled.
  - A click that misses keeps the part and names the glowing pegs it can go on (it used to cancel silently).
  - The Run lever has its own green-edged panel under a rule, apart from the speed keys.
  - A run of 20 hours or more says "Run the day" whatever hour it starts (L20 starts at 00:00).
- **Scores.** Rules bundle 1.11.0 makes the shipped 1.11.0 build scorable. 1.12.0 rules carry epoch 5 with regenerated samples. `release-local.sh` refuses a build whose version is not accepted by a vendored rules bundle, and `scores-release.test.ts` checks the same in CI.
### Changed
- When this year's SAIDI bar is red but the three-year average is on target, the quarter report says why ("the earlier years carry you this time").
- The wiki's Career page explains owners, the price-control close and overload, from the engine's constants.
### Known gaps
- Harbour City's starting network has the same number of feeders and ties as the others; only its layout, lengths and cable differ.
- The perf budgets were re-run alone (load 16-37 during the layer).

## [1.11.0] - "Presence" (tag v1.11.0; driven by docs/CRITIQUE-1.10.md's gate; review in docs/CRITIQUE-1.11.md)
### Added
- **A site at [grid.blackmetal.tech](https://grid.blackmetal.tech)**, deployed from `site/` by the pages workflow.
  - It uses the game's look: night shift, sodium light, paper cards, and the game's fonts.
  - The hero is as tall as its content, with a real finale screenshot. It was checked at 390, 1440, 2560 and 3840 px wide; big screens scale the page up rather than leave a narrow column.
  - "One shift, start to finish" in four real shots. A GIF recorded in the game shows the finale at 4×.
  - The chapters link into the wiki. The Career section shows the three district looks.
  - Download buttons resolve the files from the latest release and highlight the visitor's OS.
  - CNAME, a 404 page, robots.txt, sitemap and a social image.
- **A player wiki** (`site/wiki/`), generated by `scripts/wiki.ts` from the game's own text (`pnpm wiki`).
  - Each work order with its place, radio lines, steps and the why behind each step, chapter by chapter.
  - A Career guide: the districts, the projects, the endings, and SAIDI and SAIFI as the engine counts them (interruptions over 5 minutes, IEEE 1366).
  - `src/wiki.test.ts` fails when the committed pages are stale or hold an unrendered key, and checks that every image it references exists.
- A `reference` persona that builds the running level's reference design (`CB_AUTOPLAY=reference:1`), used to record the GIF.
### Changed
- README: a link row with the site and the wiki, an alpha callout for 1.11, nine districts, "See it in action", and status counts.
### Fixed
- Harbour City sections said "wire" and were drawn with poles. They now read "underground cable" and are drawn with joint-bay covers and a trench line down the street.
### Known gaps
- GRID has no Codex screen, so the wiki is built from the work orders and the Career text rather than from Codex entries.
- GitHub Discussions is not enabled on the repo, so the site links to Issues.

## [1.10.0] - "New districts" (tag v1.10.0; driven by docs/CRITIQUE-1.9.md and the coordinator's 1.9 shot review; review in docs/CRITIQUE-1.10.md)
### Added
- **Two new districts with their own ground, kit and lesson.**
  - **Harbour City.** Dense streets, all underground cable.
    - Faults are about a third as frequent as overhead, but each takes 16 hours to locate and joint. SAIFI is low and the minutes per interruption are high.
    - There are no trees, and storms barely touch it.
    - A recloser saves nothing on a cable (a cable fault is permanent); a tie or remote switching saves a lot.
    - The substations start near their firm capacity.
    - Its own places: Harbour General, Dockside, Old Town, Customs Quay.
  - **High Moor.** Long overhead lines (1.9× the section lengths) over open hills to 40 % of the customers.
    - Storms come with the winter (snow and ice: 2.2× in quarter 1).
    - Most faults are transient, so a recloser saves a much bigger share than at home.
    - Its own places: Moorside Cottage Hospital, Hawksworth, Black Tor.
  - Both are winnable by the reference planner (tested). A react-only firefighter loses in Harbour City every time, which is the lesson.
  - The weekly district keeps its old rotation, so past boards are unchanged.
- **The story reaches the districts.**
  - People and places carry the district's names (Cllr Amara Osei of Dockside in Harbour City).
  - New letters and calls:
    - Harbour City: lay spare ducts under the high street while the tram works have it open (and the dig they save later); soil-temperature sensors before a dry summer (without them, the cables fail 40 % more in quarter 3).
    - High Moor: a snowcat to reach a snowbound feeder; a farm's wind turbine on the villages feeder.
  - Answers from earlier letters now come back:
    - the trees you stopped cutting bring a feeder down;
    - the charging hub you made wait returns;
    - the owners ask for the incentive you kept;
    - Ms Okafor audits your improvement plan;
    - the hospital remembers your honest answer.
  - 27 beats in all.

### Changed
- **The Career map is a place.**
  - Ground by district: patchwork fields, city blocks and a harbour, or moor with contours, stone walls and snow in winter.
  - A named village on every feeder, with houses clustered along each section. Windows go dark while the section or the feeder is out.
  - The hospital, the villages, the charging hub and the turbine stand on their feeders with paper labels, so a letter about F1 points at something on the map.
- **The top of the Career is a paper wall planner.**
  - Ten year columns of four quarter boxes: spent quarters crossed through, the current one circled in red, reviews ticked or crossed.
  - Cash as a ledger line in large type.
  - The targets in plain words: "Minutes off per customer (SAIDI)" and "Power cuts per customer (SAIFI)".
- **The red warning line is a pinned note** that says the one thing to do: "Off target, strike 1 of 3 at the review. Start a fix on the worst feeder this quarter (4 left this year)." The full explanation is its tooltip.
- `text_flow` audits the Career in all three looks (Home Counties, Harbour City, High Moor) at both sizes.
- Scores: rules 1.10.0, weekly board epoch 4.

### Known gaps
- Still owed: a human listening pass, real-GPU frame rates, a physical pad.
- See CRITIQUE-1.10 for the fun-critic status.
- In Harbour City the section info still says "wire" for what is cable.

## [1.9.0] - "Storylines" (tag v1.9.0; driven by docs/CRITIQUE-1.8.md and the coordinator's 1.8 shot review; review in docs/CRITIQUE-1.9.md)
### Fixed
- **Text under 16 px.** The coordinator measured 9-10 px text in the Career, the finale's log and checklist, and the L20 coach and tray.
  - Every hand-drawn string (94 call sites) now goes through `GridText`, which floors it to 16 px on screen and slides it back inside its control.
  - Every Label, Button, LineEdit and RichTextLabel is floored to 16 px when it enters the tree.
  - Panels, tray cells, price tags, the ch3/ch6 panels and the L36 "why" rows were re-laid out for the bigger text.
- **The pad strip overlapped itself.** "Start menu" was drawn over chapter 4's line. The legend is shorter, breaks into two lines at the radio's width and sits on the bottom edge.
- **Small maps sat in an empty screen.** The headroom kept for stacks and smoke is now a share of the map, not a fixed 210 px. L20 fills the screen instead of sitting as a small island in the middle.
- **The Career screen looked like a dark dashboard.**
  - The board is a clipboard of paper cards with ink text.
  - The quarter's job is a pinned work order in 26/20 px type, the most readable thing on screen.
  - The map is the district at night: fields, a river, a road and poles under each feeder, and the houses each section serves (their windows go dark while it is out). The substations sit in fenced yards.

### Added
- **Storylines: the people of the district.** Seventeen beats from five people. Each brings two honest answers with real consequences, and each answer moves what that person thinks of you:
  - Tobi, the crew chief; Vance, finance; Ms Okafor, the regulator; Dr Ines Kovač of St Brigid's Hospital; and Cllr Tom Pryce of the villages.
  - **Letters on the desk** at the start of a quarter:
    - the hospital asks for a promise in writing, and it comes due two years later, kept or broken by what you built;
    - finance wants the tree-cutting stopped, a crew let go, or a dividend;
    - the villages want hardening or at least clearing;
    - apprentices; a charging hub; a new hospital wing (real load on the feeder);
    - publishing your records; Tobi's last winter.
  - **Calls during a storm:** keep the crews out all night or stand them down (and live with it next storm), and the hospital asking to go first.
  - **Effects are mechanical:** cash, the storm's customer-minutes, crews, the tree-cutting level, hardening and new load. Trust has one edge of its own: a crew chief who trusts you gets 5 % more out of the crews in a storm; one who does not gets 5 % less.
  - **A letter left unanswered lapses** at the end of the quarter, and the asker decides alone (trust only).
  - Answers ride in the career code (`y:<beat>:<a|b>`) and replay exactly.
- **Endings recap the run.** The ending sheet lists every answer as a line ("Year 3: put the hospital first in a storm, and the rest waited."), then where each person ends up, chosen by what they think of you.
- **An Opus story review** before release. Its fixes are in, among them:
  - "hospital first" now makes the storm's total minutes longer, as Tobi warns;
  - redundancy costs money up front;
  - Tobi's epilogues agree with his last winter;
  - the weather argument with Ms Okafor gets a reply that matches whether it was true.
- **QA.**
  - `tests/text_flow.gd` (`CB_TEXTAUDIT=1`, a test-godot step) walks the title, Jobs, every level's work order and opening view, the menus, a shift report and the Career board at 1920x1080 and 1280x800. It fails on any visible text under 16 px, any drawn string wider than its control, and a pad strip that leaves the window or overlaps other text.
  - `src/career/story.test.ts`.
  - The career flow answers a call and a letter.

### Changed
- Scores: rules 1.9.0, weekly board epoch 3 (answers change outcomes).

### Known gaps
- Still no fun-critic tester; load stayed above 12 for most of the session.
- Still owed: a listening pass, an idle-machine fps number on a real GPU, and a physical pad.
- The Career's top bar is still a dark strip of numbers. It is readable now, but not yet drawn as a place.

## [1.8.0] - "Pad and progress" (tag v1.8.0; driven by docs/CRITIQUE-1.7.md; review in docs/CRITIQUE-1.8.md)
### Fixed
- **The finale's frame rate.** On the software-GL QA desk the finale ran at 3-8 fps in 1.7. Four causes, four fixes:
  - **Draw calls.** The static and homes layers now gather their polygons, lines, circles and rects into one vertex-coloured mesh per run. L28 went from 22,398 to 2,111 draw calls a frame; the paused frame went from 156 to 56 ms (7 to 21 fps, load 19).
  - **The tick blocked a frame.** The tick and mission-claim requests now run on a worker thread (`ui/grid_ticker.gd`; core 54ef457 adds a mutex to the bridge). The main thread applies one snapshot and one refresh per tick, where 1.7 did two. `tests/ticker_flow.gd` counts main-thread tick requests (none) and frames drawn while a tick is in flight, so it does not depend on wall-clock speed.
  - **A rebuild on every tick.** A town's house count followed live demand once demand passed its peak, so the heatwave changed it on every tick, and every change rebuilt the whole map. It now follows the stable peak.
  - **Repaints for light and loading.** The wires have their own layer, so a line's loading band repaints only the wires. A change of light tints the cached island, which repaints only after the night has moved 0.15. Span bands repaint at most once a second instead of rebuilding.
- **L20 Sun Goes Down.**
  - The brief is 45 words and gives the order: build before 14:00, then run.
  - The coach starts with the build. A tester followed the old "press Run and watch" step, got an hour of flat night at 50 Hz and never built.
  - The control-room card no longer says "tap it, press Start".

### Added
- **A full gamepad pass at 1280x800.** Every screen was reached with the pad alone; shots are in the CRITIQUE.
  - **A number pad.** A on a focused number box opens an on-screen pad with digits, point, minus, delete and OK. The D-pad wraps inside it and B cancels. Before this, the chapter 2, 4, 5, 6 and 7 exam predictions could not be answered with a pad.
  - **GRID's own button strip.** In a level it reads A select, B back, X run/pause, Y next tag, LB/RB parts, D-pad move, Start menu. Over menus it shows only D-pad, A and B. The shell's "LB/RB drawers" pointed at drawers GRID does not have.
  - Tray tips say "D-pad and A" in pad mode, not "Click", and B puts a part down.
  - Paper buttons (jobs, work order, reports) focus with an amber ring; the old ink ring was lost against a row's border.
  - The Career map is walked with LB/RB (the primaries, then every feeder section), and focus stays on the same control after an action.
- **A guided first year in the Career.**
  - Quarter 1 shows one job: your weakest asset, already picked on the map, its Start row, then End quarter.
  - The storm-readiness card opens in quarter 2, tree cutting in quarter 3 and every project in quarter 4.
  - "Show every tool now" ends the guide.
- **QA.**
  - `CB_PADSEQ` scripts a pad tour inside one game window (debug builds only, no machine-wide virtual pad).
  - `CB_FPS` logs the ticker state.

### Changed
- `scripts/release-local.sh` uploads to the public repo; the upload still happens only after the headless smoke run.
- The release workflow publishes nothing when the tag already has a (locally smoke-tested) release.

### Known gaps
- Fps under load. At 4× the desk shows 6-9 fps at load 31-39 (another session's jobs) and 13-20 fps at load 17-22. Each 5 s still holds 0.3-0.7 s of UI refresh after ticks. An idle-machine number is still owed.
- No human has played with a physical pad: the pass used scripted pad events in the game window.
- The Career guide names the weakest feeder section, but the worst-assets card lists substation plant first, so its row is third.
- A human listening pass on the music is still owed.

## [1.7.0] - "Sound and speed" (tag v1.7.0; driven by docs/CRITIQUE-1.6.md; review in docs/CRITIQUE-1.7.md)
### Added
- **A music catalogue.** Four synthesised night-shift tracks, 156-195 s each, play in turn. 1.6 looped one 8-bar phrase of 27 s.
  - "Night Shift": D dorian, 70 BPM, warm pad, music box.
  - "Load Follow": F lydian, 84 BPM, glass pad, eighth-note bass, plucks.
  - "Low Frequency": A aeolian, 58 BPM, drone, ostinato bass, flute.
  - "Morning Ramp": G mixolydian, 100 BPM, reed pad, walking bass, bells.
  - Each has its own form. A section heard again is varied, with a re-seeded motif, a different answer in its last bar and an opened voicing.
  - The next track renders on a worker thread while the current one plays.
- **Six new sound cues:**
  - a detent click on the speed keys;
  - a protection trip (relay chatter, the breaker's open, a falling whine);
  - a blackout spin-down;
  - coins when the regulator pays;
  - a register when a project starts;
  - the ledger closing at the end of a quarter.

  Trips and blackouts were silent before.
- **The audio is measured, not just claimed.** `godot/audio/render_samples.gd` renders every cue and track, and `tools/audio/analyse_audio.py` measures them. Results are in `docs/audio/ANALYSIS.md`, with spectrograms in `docs/audio/spec/` and compressed copies in `docs/audio/ogg/`:
  - loudness (EBU R128), true peak and clipping;
  - each track's section map from bar-by-bar chroma;
  - a cross-track structure and harmony check;
  - a one-shot similarity check.

  **A human listening pass is still owed.**
- **A strike alarm on the Career HUD.** When the year, projected and averaged the way the regulator will average it, ends over the SAIDI target, the top strip says so. It also says whether that would be a licence strike (with the count) or only a fine.
- **Local private releases.** `scripts/release-local.sh` exports Linux and Windows, bundles the Node runtime and the engine sidecar, smoke-runs the Linux build headless, writes SHA256SUMS and creates a private GitHub release. v1.6.0 and v1.7.0 were released this way.
### Changed
- L13: the − / + buttons step the excitation by 0.01 pu (right-click or Shift: 0.001). The arrow keys step it while the pointer is over the slider. The status line no longer overlaps itself.
- Exams with nothing to build (L13) drop the cost line, the loss line and the build-cost histogram from the result card.
- L27's dispatch sum updates as you type.
- The event log names the elements it lost ("T27, the Capital 400 / Capital 220 transformer") rather than bare ids. The 10-bus trip-day golden was regenerated for this log text only, in its own commit.
- Storm readiness: the stand-down offer says that "settled" means storms are unlikely, not impossible, and its button goes once used.
- Incident cards: a feeder with no tie gets a note instead of a dead button, and "exceptional" is explained.
### Known gaps
- No human has listened to the new music or cues.
- The Career's first screen is still dense for a newcomer. L20's briefing is long, and its commit-then-start order is unclear (fun-critic tester).
- In L01, dragging a cable can also pan the camera.

## [1.6.0] - "Truth Pass" (tag v1.6.0; driven by docs/CRITIQUE-1.5.md; review in docs/CRITIQUE-1.6.md)
### Added
- **Text truth test.** Every clock time and every quantity that a level's brief, place line, story, coach line, "why?" or debrief template quotes is checked against the engine. The test runs on all levels in both packs and replays each level's lesson build.
  - Times must be ones the engine uses: the start and end, scripted events, `*Block` fields, and the blocks where the load steps.
  - Quantities must match state, levelInfo or the chapter data tables to the printed precision. The few numbers a sentence derives (a rated current, a capacitor size) are listed with the engine function that gives them.
  - A control case checks that invented numbers and times are caught.
- **Storm Coast, the passive player:**
  - When cash sits idle while SAIDI heads past its target, the quarter report names the free cash and what readiness or hardening would buy.
  - Readiness shows its running cost and what has been spent on it so far.
  - After a settled forecast, the quarter report offers a **Stand readiness down** button.
- **L27 breaker sizing from the givens.** The givens card now lists the grown board's Z1, Z2, Z0 and I_b, so the breaker rating can be worked out rather than guessed.
### Fixed
- Found by the text truth test:
  - L19's coach said to run to 22:30; the shift ends at 21:30.
  - L19's place line said 20:00 for a shift that starts at 16:00, which explains the "16:00" stamp on the coach card. The brief now says both times.
  - The finale's debrief printed the frequency band as 49.90-50.05 Hz in every pack. It now prints the band the count used (49.95 in `global`).
  - The finale's "about 760 MVAr" for the 400 kV ring is now computed from the line data.
- L07's debrief names the supply point's P (what the card shows) next to the loads' P, and the feeder losses between them.
- L23's fault result was drawn under the prediction box ("(1726 MVA)" peeking out). It now sits beside the unit label.
- **Retry keeps chapter 7's designs and the player's predictions.** After a Retry, L27 used to say "0 of 0 predictions" while the boxes still showed the old numbers, and it reset the dispatch and breaker without a word.
- L36's lamps read "Mean prediction error ≤ …" (was "Score ≤ …"). Its result card prints the error in % rather than as money ("$0").
- The finale's debrief says that the short dips after a trip are reported, not counted against the band (a tester read "dipped 4 times" against "0 blocks outside").
### Changed
- **The speed dial is now three full-width keys, 1× 2× 4×, each about 60 px square.** The old knob's notches were a 16 px target.
- The weekly board's verifier accepts game version 1.6.0 on the same rules (1.5.0, epoch 2): 1.6 changed no scoring rule.

## [1.5.0] - "Storm Plan" (tag v1.5.0; driven by docs/CRITIQUE-1.4.md; review in docs/CRITIQUE-1.5.md)
### Added
- **Storm levers: a storm year is now a decision, not a dice roll.**
  - Each quarter has a **forecast**: settled, unsettled or deep lows. It is honest but noisy, read from the quarter's own storm draw and blurred.
  - **Storm readiness** is set for the coming quarters and charged each quarter:
    - level 0: ordinary rosters;
    - level 1: pre-storm switching and crews on standby, storm customer-minutes −30 % and interruptions −15 %;
    - level 2: mutual aid booked from the neighbours, minutes −55 %.
  - **Storm hardening** is a new project on a feeder: covered conductor, wider clearance and stronger poles. It cuts storm faults on that feeder by 60 % and pays back in 3-4 years on a storm-prone district.
  - The planner persona books readiness from the forecast.
- Career codes gain the readiness token `r:<level>`.
### Changed
- **The board no longer shifts under the pointer.** After a Start, the cards keep their order, and the started card or row stays in place as a same-height "Started" placeholder until the quarter or the selection changes. Both 1.4 testers misclicked because of this.
- **Targets follow a fast-healing network.** Each year's tightening is 1.5 %. While the network's expected SAIDI × 1.3 is well under the target, it is more, up to 8 % a year, and the review says by how much. Old Iron's targets no longer wait for the five-year reset while a rebuilt network runs far under them.
- Over 50 Home Counties seeds the planner now reaches Chief Engineer on 18 (was 13) and beats the firefighter on 47.
- The weekly board's rules are now 1.5.0, epoch 2: a fresh board, because scoring changed.
- After the full-campaign regression playtest (a returning student who last played 1.0 sampled one level per chapter plus the finale's first day and three Storm Coast years: 7 of 9 levels passed first try, 0 script errors):
  - **Retry keeps chapter 5's settings.** L14's cap bank and automatic tap changers were dropped while the radio said the build still stood; a new `controlDesign` query rebuilds shunts, steps, tap positions and automatic modes.
  - L19's lesson compares the player's RoCoF (or nadir, settled frequency, shed) prediction with what happened.
  - The regulator names the licence strike ("strike 2 of 3"), or says plainly that a fine does not count toward the licence. Before, the same threat was printed every poor year.
  - A transformer out of service after a failure says when it will be back, so firm margin −100 % is explained.
  - An incident that interrupted nobody no longer asks for a decision.

## [1.4.0] - "Old Iron" (tag v1.4.0; driven by docs/CRITIQUE-1.3.md; review in docs/CRITIQUE-1.4.md)
### Added
- **The weekly district has a leaderboard.** It runs on the shared cobanana-scores service.
  - `src/scores.ts` is a pure verifier. The server replays a finished weekly career from its code and checks three things: the seed and charter are that week's district, every action is legal, and the career has ended. It then recomputes the score bit for bit.
  - There is one board per ISO week (`career.<YYYY>-W<ww>`, whole points), from 2026-W47 to 2027-W13. Golden samples are generated by the planner persona.
  - The bundle is vendored into cobanana-scores (rules 1.4.0).
  - The Career docket shows the first-run notice, the week's top three, an online on/off switch and "Delete my online data". The ending sheet submits the career and shows its rank.
  - **GRID ships no scores host.** The board appears only when `CB_SCORES_URL` points to a server. It was tested against a local development server; nothing is public.
- The tree-cutting card states what each level buys: the expected SAIDI after a year at that level, and its cost.
### Changed
- Chapter 8 on the phone layout opens at the bottom of its pan, where the charts clear the coach card and the panel. A tab says there is more above. The title card and clock stay faded while panned.
- The phone menu button sits on a dark disc, so it reads as a button over a stage's text card.
- A weekly career keeps its week when it is saved and continued. The weekly bests now survive saves (1.3 rewrote the save file and lost them).
- The ending sheet rounds the score the same way as the career bar.
- After the Old Iron playtest (an asset-management graduate played all ten years and reached Chief Engineer, scoring it 7/10):
  - The worst-assets card lists substation plant first: each transformer or switchboard with at least a 5 % chance of failing this year, that chance, and what an emergency replacement would cost. Before this the list showed only feeder sections, because expected SAIDI does not count plant failures.
  - The quarter report warns about any plant at 10 % or more.
  - The final year no longer announces a reset or next year's targets.
  - A storm that faults nothing raises no incident card.
  - The ending sheet lists the years the targets were missed.
  - The tree-cutting deltas are signed.
- After the Lean Years playtest (a finance analyst played all ten years and ended Steady with 7 of 10 years met, scoring it 6/10):
  - The ending sheet breaks the score into its parts. Missed connection requests cost 25 points each, which nobody had been told.
  - The quarter report projects the regulator's three-year average from this year so far plus the expected rest. A good year still dragged under by bad ones is flagged before the review, not after.
  - Lean Years now cuts 4 % of all allowed revenue on top of 5 % of the opex allowance. The tester ended with $12M and found it "not lean". In that charter the planner persona borrows only for urgent work, and it still beats the firefighter on 8 of 12 seeds.

## [1.3.0] - "Charters" (tag v1.3.0; driven by docs/CRITIQUE-1.2.md and CRITIQUE-1.0's long-term score; design in docs/DESIGN-1.3.md, review in docs/CRITIQUE-1.3.md)
### Added
- **District charters.** A Career can start in one of seven districts. Each charter pushes a different pressure far enough to change which strategy wins. Targets still come from each district's own expected performance, so all of them can be won.
  - Home Counties: the 1.2 game, bit for bit.
  - Storm Coast: storms 1.7× as often.
  - Boomtown: 1.6× the connection requests and faster growth.
  - Old Iron: every asset 8 years older.
  - Solar Valley: 3× rooftop PV, heatwaves, and voltage complaints that cost 6×.
  - Lean Years: 5 % less opex allowance and little cash.
  - Forest Line: trees closer and more storms.
  - Over 12 seeds of each charter, the planner persona beats the firefighter on 8 to 10.
- **The weekly district.** Each ISO week has one seed and one charter, the same for everyone. The Career docket offers it with this device's best score for the week, and the ending sheet records the score.
- Career codes `C2/<seed>/<charter>/<actions>`. `C1` codes still load, as Home Counties.
- The career bar shows the district's charter.
### Changed
- **Planner persona restored to 45 of 50.** When the network cannot meet its targets even in fair weather, the planner switches to a reliability emergency mode:
  - every feeder is a candidate for reliability projects;
  - up to four projects a quarter;
  - it may borrow and use the crews held back for capacity;
  - it trims more trees.
  - Over 50 seeds it now beats the firefighter on 46 (was 41), reaches Chief Engineer on 13 (was 11) and loses its licence on 2 (was 6). The test floors are back at 45 and 12.
- **Debt caps the ending.** Ending the ten years with any negative cash keeps a career below Chief Engineer. The finance director's review says so, and the ending sheet lists in words everything that kept the career from Chief.
- **No target cliff.** A five-year reset tightens a target by at most 25 % in one step, and the review and the year-ahead warning say so.
- **Phone layout.** On chapters 4, 7 and 8, the title card and the clock fade out while the stage is panned under them, so the chart's axis is never covered at full pan.
- After the playtest (a second-year EE student played 24 Career quarters and chapter 8):
  - A project card warns before the project would take cash below zero.
  - The cash readout shows what the builds still owe and the cash after them; negative cash reads BORROWING.
  - Each review states next year's targets at the top: the 1.5 % yearly step, or the five-year reset in amber.
  - Connection-request cards read the next winter peak, before and after (they promised 96 % in autumn; it was 115 % in winter).
  - The charter chooser is laid out in two columns, so it fits the phone layout.

## [1.2.0] - "Fair Weather" (tag v1.2.0; includes rc.1; driven by docs/CRITIQUE-1.1.md, review in docs/CRITIQUE-1.2.md)
### Changed
- **Career regulation, made fair and then tightened.**
  - The regulator judges the rolling average of the price-control period's last three years, not one year. A single year's SAIDI swings about ±45 % with the faults and storms of a 40,000-customer district; three years cut that to about ±27 %.
  - Each five-year period ends with the targets reset to 1.3× what the network is modelled to achieve, where that is tighter. A good career's year-10 SAIDI target falls from about 411 to about 283 minutes, so the incentive is no longer automatic in the second half.
  - A severe-fine year counts toward losing the licence only when the network itself cannot meet the targets (its luck-free expected SAIDI or SAIFI is over them), and three must come in a row. Weather alone no longer ends a career.
  - The review sheet shows the rolling average beside this year's figure and announces the reset.
- **Chief Engineer needs a clean load index.**
  - No feeder may be over its winter cyclic rating (110 % of its static rating), and no primary may be short of firm capacity.
  - Each annual review prints the load index.
  - A new feeder can now split a chosen feeder, not only the busiest one at a primary.
  - Each primary has room for 20 feeders (was 14), and builds in progress count.
- **Planner persona** (the reference career in the tests):
  - It reinforces from the section currents of the load flow, and splits the overloaded feeder itself.
  - When the bays are full it falls back to demand response, then a battery.
  - It borrows for capacity only while the network is on track, and accepts connections only with headroom.
  - Over 50 seeds it beats the firefighter on 41, reaches Chief Engineer on 11, and ends with no feeder over its cyclic rating on most seeds. The design asked for 45 of 50; see CRITIQUE-1.2.
- **L16:**
  - The shift report gives the time of the day's worst loading and of the worst N-1 moment.
  - The control-room card adds "worst so far today, at hh:mm" beside its "now" table.
- **Chapter 8 on the phone layout:**
  - The study screen pans its whole canvas until every card clears the coach card and the panel. Before this, the bottom 156 px could not be reached.
  - The mouse wheel pans too, and a tab says there is more below.
- **Career screens:**
  - An emergency replacement after a plant failure is explained in the quarter report.
  - Request cards say that a lapsed request counts as missed.
  - The crew chief's "poor" verdict no longer says "patching, not fixing" while health rises.
- After the playtest (an electrician retraining as a planning technician played a full career):
  - The finance director names the credit line.
  - The quarter report breaks down running costs and warns of the reset a year ahead.
  - The load index reads the winter peak, so it agrees with the board.
  - Incident buttons say their effect and cost.
  - A new feeder splits the feeder you pick.
  - The log's cash matches the report.
  - The shift report scrolls when it is taller than the screen (L16 at 1080 p).
### Added
- A test that every star condition of every level has a lamp sentence (L28's frequency/island lamp now has one).

## [1.1.0] - "Employable" (tag v1.1.0; includes rc.1-rc.3; design in docs/DESIGN-1.1.md, review in docs/CRITIQUE-1.1.md)
### Added
- Chapter 8 UI (rc.3): each level has its own stage and panel.
  - L31 and L35: a single-line feeder with voltages at peak and at light load against the band.
  - L32: a section tree with a heat strip of outages per section, and live SAIFI, SAIDI, CAIDI and ENS.
  - L33: a log-log time-current chart with the margins marked.
  - L34: a hot-spot thermometer through the outage day.
  - L36: a givens card with three prediction boxes and a "why" card.
  - Each level has been played to a win at 1920x1080. On the phone layout the stage pans.
- Career UI (rc.3): a Career line on the title and the job board.
  - A district map coloured by loading or health, a project board with the engine's "why this helps" line, and a worst-assets card.
  - Connection requests, incident cards, a 40-quarter timeline, and quarter, annual review and ending sheets in the paper style.
  - The career code is saved and continues from it.
  - A ten-year desk career ended as Chief Engineer with targets met in 10 of 10 years. A first attempt lost the licence in year 7.
- Chapter 8 "The Feeder", engine side (levels L31-L36):
  - **L31 The Long Feeder:** voltage drop, conductors, taps, a regulator.
  - **L32 Count the Outages:** SAIFI and SAIDI with fuses, sectionalisers and a tie.
  - **L33 Fuse Saving:** recloser-fuse coordination.
  - **L34 Firm Capacity:** N-1 at a primary substation, transformer hot-spot and loss of life. No single purchase passes.
  - **L35 Sun on the Roofs:** PV hosting with OLTC line-drop compensation and volt-var.
  - **L36 Exam Bridge: Feeder Numbers.**
  - Each level has a naive build that fails, lesson and reference builds that pass, and frozen bot-population targets in both region packs.
  - The finale moves to chapter 9 (data only).
- Career engine, "The Utility" (`src/career`): ten years of quarters on a 2-substation, 9-feeder district. It models Weibull asset ageing, load growth, expected and seeded realised outages, a regulator's allowed revenue with a SAIDI/SAIFI incentive, annual reviews and four endings. Careers are deterministic and replay from a code, with independent Python oracles.
  - Persona sweep over 50 seeds: the planner beats the firefighter on 48 and the firefighter beats idle on all 50; the gold-plater is bailed out or fined on all 50.
- Chapter 8 engine, "The Feeder" (`src/sim/distrib`): a backward-forward sweep radial load flow, cross-checked against Newton-Raphson; analytical reliability per IEEE 1366 (SAIFI, SAIDI, CAIDI, ENS) with fuses, sectionalisers and a normally-open tie; IEEE C37.112 recloser curves and fuse coordination margins; IEC 60076-7 transformer hot-spot and ageing; PV hosting capacity with volt-var and OLTC line-drop compensation. All are checked against independent Python oracles (`tools/oracles/ch8_oracles.py`).
- A second-lamp rule (`star2`): the spend lamp can also ask for a result. L12's $0 AVR set-point now earns only the pass lamp; the spend lamp also needs the first swing under 70°.
- The shift report says what the next lamp wants on L02, L03, L05, L08, L09, L11, L12, L16, L20 and L23.
- Career wiring: a career lives in the game state as a seed plus an action list, so the career code is the save. New actions `careerStart`, `careerLoad`, `careerProject`, `careerEndQuarter` and others, and queries `career`, `careerBoard` and `careerQuote` (the board card's "why this helps" line). Money is shown in the region's currency.
- Career after the smoke test:
  - Request cards show the feeder's loading once the load is connected.
  - Transformer and switchboard cards give the chance of failure in the next year, old against new.
  - The annual review prints a load index: feeders over their rating and primaries short of firm capacity.
  - The SAIDI and SAIFI bars say they are caps.
### Changed
- Chapter 8 after the smoke test:
  - Lamps name their conditions: losses, energy not supplied, fuse margin, transformer life lost, solar hosted, prediction error and the "why" card.
  - L36's score lamps read in percent.
  - The L32 brief takes its SAIDI and SAIFI limits from the level (it said 260 and 1.6 against 275 and 1.7).
  - The system frequency dial is hidden on chapter 8 (it drifted to 30.9 Hz on L34).
- Exam bridges: L06 and L18's second lamp asks for a prediction (it came free with the pass). L22's lamps say they count answers within 1 %. Lamps on levels with nothing to buy name their condition instead of reading "Done well" twice.
- A bus's name label picks the bus, and a line picks anywhere along its wires (L09's series capacitor needed the spot under the middle).
- A second click on an armed tray cell keeps the part in hand and says how to put it down.
- The speed notches (1×, 2×, 4×) pick directly; the knob no longer wraps from 4× to 1× on a repeated click.
- After a job ends, a locked tool says how to Retry, and Retry never replays the work order. Retry also keeps the coach at the step the last attempt reached.
- L15 says to set its banks and reactor to Automatic. L11's caption shows right-click for steps of 1.

## [1.0.0] - Keep the Lights On (tag v1.0.0; includes rc.4 and rc.5)
Every chapter has been played to a win through the UI: by the Opus iterator on desk (L17, L21, L28 three lamps, L28 also in the
phone layout at 2424×1080) and by two campaign smoke testers on one level per chapter (a first-year persona, then a std-9 student). A fresh std-9 tester then won L20 and L11 after the last fixes. The harsh review is in docs/CRITIQUE-1.0.md.
### Added
- L28 is winnable by clicks alone: a build kit in the finale card (taps hold 1.02 pu, auto capacitor, spun gas unit, second causeway line
  or a 4-hour battery). An option you do not need reads "not needed", and a hand-placed STATCOM turns the capacitor button into "STATCOM instead".
- Retry keeps the build in every chapter, including chapter 6 (placed units, holds, store clocks, pumps, ride-through) with unit ids remapped.
  Retry restores all eight L20 stores after a full day, and this is tested.
- Phone layouts for chapters 3-7 and the finale. Each card fits between the HUD and the budget tag, folds to its title row and scrolls by finger.
- Trays: a "more parts" tab shows how many parts are out of view (› +N) and pages right on the grid, route and kit trays.
- Generator tags show running / stopped as soon as Start or Stop is pressed, and the radio says from what time.
- Knobs mark where their value sits (one tick per value on a list knob, a mark along a range); the span knob shows its spans as dots and lists them in its tip.
- L20: every peaker you buy gets an "order it on from 14:00" button in the control-room card, and a ticked row once ordered.
  The gas unit's size starts at its rating (105 MW). L20 was won through the UI with three lamps.
- hud_flow and the smoke + paper flow run in the official Godot runner (`node scripts/test-godot.mjs`).
### Changed
- Work orders taller than the screen reopen in the scrolling layout (L08 lost its title and "Take the job" at 1080 p).
- The shift report centres in the room above the tray, the budget tag and the run lever.
- Price tags switch to $625.0M / $1.1B when the full figures would not fit.
- A knob click at the end of its range turns back instead of doing nothing.
- The L28 card reads THREE DAYS DONE after the end; devices at a bus are drawn on top of the town and side by side; STATCOM and SVC draw as a teal valve hall.
- Peg labels step around town names; the L24 legend says what its spare line measures.
- Remove leaves the level's own power stations alone (on L20 it took a coal unit without asking).
- Chapter 4 and 7 sliders jump only from the track itself (a press on + or on the caption sent the L11 cans from 0 to 140).
- The report's "Worst home" reads "Lowest voltage at a load" (a school is not a home).
- Commit messages read a clock time ("from 12:00 on"), not a block number.
### Fixed
- The tray sent the bus where the engine expects the part for gas units and condensers, so L20 could not be won from the tray.
- L08: a capacitor bank taken down again is refunded. A bus tag no longer offers anonymous "Remove" rows for the town's own loads,
  and every Remove row names its element.
- L20: a store on its clock keeps a ticked row. The row used to vanish, which read as a lost store after Retry.
- L05: a refusal chip clears once a build succeeds.
- L17: a STATCOM is one device sized by its rating; the step knob no longer doubled its price.
- Chapter 6 card: 0 px on desktop (an AUTO ScrollContainer has no minimum height).
- L28's "triangulation failed": sliver terrain walls are skipped. `CB_POLY_TRACE=1` prints any bad world polygon once, with its caller.
- Chapter 7 on the phone: the price tag, chip rows and answer boxes stay in the panel's scaled frame.
### Known gaps
- No pass on a real phone, a gamepad, Windows or macOS for this release. The phone layout was checked on a desktop window at 2424×1080.
- Picking: a bus's name label does not pick the bus (only its peg); a second click on a tray cell cancels it; the L09 series capacitor needs the spot under the line.
- L15 does not say to switch its capacitor bank; L12 can be won with one click; several third lamps ask for nothing new.
- No district play across jobs, no reliability indices, no substations: see docs/CRITIQUE-1.0.md for the gaps to "employable".

## [1.0.0-rc.3] - played through, chapters 5-7 (tag v1.0.0-rc.3, local)
### Added
- Every exam and prediction level shows its givens on screen: L18 (line impedances, slack, load, PV bus, flat start, the GS update),
  L23 (grid fault level, transformer and generator impedances on the 100 MVA base), and L27 (sequence impedances, cost curves and limits, swing data).
- L13: a P-δ chart at the current excitation (P_max = EV/X_s, the night P line, the δ < 60° limit).
- L22: the task and the live G1 share on the exam sheet; a real third lamp (all three answers within 1 %).
- L28: a Tap hold cell in the tray for the Eastgate transformers.
### Changed
- L16 is laid out on 10 km tiles (ring sides about 70 km, the chord about 32 km): a new parallel line is no longer 1.8 km long.
- L17: a margin under 5 % after the trip loses with its own message, and the card labels the live margin "now".
- L15: a reactor breaker rests 45 minutes after it switches (it hunted).
- Chapter 6: a battery nobody scheduled stands ready for frequency response; it does not trade.
- Work orders name each level's real pass conditions and third-lamp condition; the L24 gloss says how to tighten the grading.
- The run lever's tooltip lists its keys (Space, + / − for speed, . for one step); yards show their names before the first run.
### Fixed
- L21: the gauge read 52-64 Hz after a collapse (it showed a model with no machines left); a battery alone no longer holds a dead island;
  sun beyond demand is curtailed; the rooftop sentence follows the real RoCoF; the RoCoF field takes typed digits; the toggles show ON/OFF and price.
- A second device on the same bus can be selected (click again to walk to the next).
- Retry / Start over clears an armed tool; a sheet folding away no longer swallows the next click.
- No "$0 / $0" budget tag on levels with nothing to buy; degenerate world polygons are skipped.

## [1.0.0-rc.2] - "Keep the Lights On", played through (tag v1.0.0-rc.2, local)
### Added
- `in` pack, WO-28: the state is tied to the All-India grid (a 1000 MW 400 kV tie at the Capital; large inertia, droop, no reactive help).
  Losing the 660 MW unit now dips the frequency to about 49.96 Hz instead of 49.26 Hz, so the third lamp can be reached. The voltage is still the player's job.
### Changed
- L10: each house shows its kVA. The star targets were re-frozen from designs a player reaches by hand (the third lamp needs 8 moves or fewer).
- L11: the cans step by 5 (right-click by 1). L13: the excitation ± buttons step 0.001 pu, and the predictions read "—" until Run.
- Chapter 3: a placed capacitor bank starts switched in, and its tag shows IN n/N or OUT. The mill bus is labelled ("banks go here").
  A second bank on a bus is refused. The L08 reactor steps through presets.
### Fixed
- The L07 incident report printed a current that did not follow from its own S and V (1.71 MVA at 0.946 pu is 95 A, not 119 A).
  The "what to try" text now says when the bank stood on the wrong bus or was switched out.
- The world labels at L28's capital (400/220/132 kV and the datacentre) printed on top of each other.
- Saltmarsh Island (L28) and the quarry (L09) sat under the budget tag.
- Tray captions are shrunk before they are elided ("ICT 400/220", "Twinmoose").
- Exam bridges with nothing to buy no longer list "Spend ≤ $0".
- A chapter 3 commit had silently reverted the chapter 4 fixes; they are restored.

## [1.0.0-rc.1] - "Keep the Lights On" (tag v1.0.0-rc.1, local; the finale; every chapter playable; critique pass in docs/CRITIQUE-1.0-rc.md)

Chapters 3-7 and the finale were built in parallel and land together in this tag; the 0.4.0-0.9.0 sections below describe them chapter by chapter.
### Added
- **WO-28 Keep the Lights On**: the whole state for three days (26 buses at 400/220/132 kV, nine plants, a 300 MW datacentre).
  Day 1 a heatwave peak, Day 2 a storm that trips a 400 kV line, the largest unit and a transformer, then lightning on the island's
  causeway at 23:30, Day 3 a holiday full of sun and little demand. Saltmarsh Island must not go dark on the night before Nia's exam.
  A day card with the threat, the island lamp and an event ticker; the game-end card.
- Ruleset 6 for both region packs (pins and goldens regenerated).
### Changed
- Every chapter card went through two or three playtest and fix waves (Haiku panels, before and after): one-line glosses for the jargon
  (pu, X_s, THD, RoCoF, pickup, TMS, CT, lambda, zones), targets shown before Run, and panels kept clear of the clock and the budget tag.
- Chapter 7 levels that teach a calculation (L23, L25, L26, L27) need a written prediction to pass, so there is no two-action win.
- The work order and shift report leave out spend lines on levels with nothing to buy, and on score levels.
### Fixed
- Towns read "dark" before the grid had ever been solved; they now show their name only.
- The L28 report printed the Day 2 storm sentence after a Day 1 failure.
- The finale ticker opened with the free-play banner ("the grid is empty").
- dmath everywhere in src/ (chapters 3, 5 and 7 and the finale used Math.hypot, pow, cos and **).
- The Godot test runner read `CH2-FLOW OK` as a failure (a tag with a digit).
- L13's predict panel was blank until the slider moved; L22's exam sheet ran off the right edge; L24's readout sat under the budget tag;
  L27's answer boxes covered the formula lines; L17's B3 sat under the tray.
### Changed
- WO-28 in the `in` pack now has the All-India interconnection: a 1000 MW 400 kV tie at the Capital (an external equivalent with 100 GVA of inertia, droop, no reactive power), so losing the 660 MW unit leaves a nadir near 49.96 Hz and the third lamp is reachable (reference: taps, switched capacitors and a second causeway line, 398 M INR; the spun unit is the lesson's extra).
### Known gaps
- Day 2's lightning opens the causeway by protection; it is not a sequence-network fault.

## [0.9.0] - in 1.0.0-rc.1: "Protection and Markets" (chapter 7)
### Added
- **WO-23 Fault Level**: the short-circuit current at each feeder against its breaker rating (30.2 kA at F1 once the generators join);
  split the bus, add a reactor or high-impedance transformers to bring it under the breakers.
- **WO-24 Coordination**: grade the relays so the nearest one trips first (time-current curves, 0.3 s grading margin).
- **WO-25 Clear It in Time**: the critical clearing time of a generator after a fault (163.6 ms, 53.5°) against relay plus breaker time.
- **WO-26 Merit Order**: commit plants and pick a dispatch rule; the water value of the hydro; a congested corridor splits the price.
- **WO-27 Exam Bridge**: protection calculations (symmetrical and earth-fault currents, CCT) on paper, attempt first.
### Known gaps
- The study networks of WO-23 and WO-27 are the scenario's; the map is decoration. No bullet-time replay of the fault yet.

## [0.8.0] - in 1.0.0-rc.1: "Frequency and Renewables" (chapter 6)
### Added
- **WO-19 Fifty Hertz**: the largest unit trips at 20:00; keep a spare unit spinning so the nadir stays above the first shedding stage.
- **WO-20 Sun Goes Down**: the evening ramp after 3 GW of solar; commit peakers in time, move the pumps to noon. A net-load curve shows the ramp.
- **WO-21 Inertia Matters**: RoCoF without spinning mass; ride-through for rooftop inverters and grid-forming batteries.
- **WO-22 Exam Bridge: Droop and RoCoF**: three predictions with a formula card you can open after trying.

## [0.7.0] - in 1.0.0-rc.1: "Load Flow and Voltage" (chapter 5)
### Added
- **WO-14 Per Unit**: tap changers on a 132/33/11 kV chain; staggered automatic delays beat equal ones (about 28 tap moves instead of 140).
- **WO-15 Long Line**: a 300 km line at light load lifts its far end (Ferranti, 1.089 pu); reactors, capacitors or an SVC at the receiving end.
- **WO-16 Loop Flow**: power splits by impedance around a ring; reconductor with HTLS, add a line, open a ring line or run the plant at B4,
  and survive the loss of any one line (N-1).
- **WO-17 Nose**: the P-V curve and the loadability margin; capacitor steps, STATCOM, SVC or a peaker against voltage collapse.
- **WO-18 Exam Bridge**: a PV bus set-point and Gauss-Seidel against Newton, three predictions.
### Fixed
- Shunt-reactor catalogue rows were read as capacitors.


## [0.6.0] - in 1.0.0-rc.1: "Three-Phase and Machines" (chapter 4)
### Added
- **WO-10 Balance the Phases**: move each house's drop between phases a, b and c; the neutral carries the unbalance (160 A on one phase).
- **WO-11 Star or Delta**: size a capacitor bank (a star bank needs three times the microfarads of a delta one) and pick the pump's starter.
- **WO-12 Over the Hill**: a generator 300 km away; raise its excitation, add series capacitors or a third circuit so it stays in step
  after a line trips (P-δ curve, rotor-angle swing).
- **WO-13 Exam Bridge**: synchronous machine phasors (E, δ, P_max) on paper.

## [0.5.0] - in 1.0.0-rc.1: "Phasors and Power Factor" (chapter 3)
### Added
- **WO-07 The Lagging Mill** with a shift-report lesson in your numbers (S = P + jQ, the wattless current at lunch).
- **WO-08 Resonance at the Fifth**: the plain bank resonates with the mill's drives and blows its fuse; a detuned bank or a filter
  (harmonic study at h × 50 Hz, THD against the 5 % limit).
- **WO-09 The Hundred-Percent Trap**: series compensation lifts the far end, but at 100 % the fault current beats the old breaker.
- Chapter-end cards for chapters 3 to 7; the Jobs list is grouped by chapter.

## [0.4.0] - in 1.0.0-rc.1: "Salt Wind" (insulation: the sea air on the insulators)
### Added
- **WO-29 Salt Wind.** Year two on the Mainland: your River Line still stands, and the harbour (fish market and ice plant) on the
  south coast wants power all night. Extend 11 kV from Brightwater around the town to the beach.
- **Insulators.** Pin (320 mm of creepage), a two-disc string (590 mm, hangs the wire 0.30 m lower) or one anti-fog disc
  (430 mm, 0.15 m). The salt needs Um × mm/kV: 12 kV × 31 mm/kV = 372 mm on the beach, 300 mm a little inland. Choose an
  insulator for the line and another for the coast stretch.
- **The salt is visible**: the coast is whitened by how much salt the wind lays there, sea fog rolls in from 02:00 and is thickest
  at 04:00, and an insulator short of its creepage crackles violet in the fog before it flashes over.
- The harbour gets its own houses, dark until you bring the power.
- **WO-04 Spin the Alternator**: poles, turns, field and coil area on a machine bench; the scope shows the sine, the village needs
  50 Hz and 230 V (f = poles × rpm ÷ 120, e₀ = N·B·A·ω).
- **WO-06 Exam Bridge: The Town Line** (textbook mode): 800 kW over a 15 km line loses 75 % at 4 kV and 0.75 % at 40 kV; pick the
  cheapest pair of transformers that keeps losses under 2 %.
- **WO-30 Bring the Island Home** (chapter 2 finale). Saltmarsh Island lies 4 km off the harbour. Lay a submarine XLPE cable
  (70 / 120 / 185 mm²; it charges like a capacitor: Q = V²ωCℓ, about 46 kvar), put a transformer on the island, and size the
  island battery. At 21:00 a trawler drags its anchor across the cable: the island must stay lit until 23:00 on the battery alone
  (inverter kW against the peak, kWh against two hours of evening load). The island, the seabed cable, the trawler and the cut are drawn;
  the lighthouse turns while the island is live and the battery hut shows its charge.
- Prices before you buy (the engine prices a build on a copy of the night); taking down something you bought this job refunds it.
### Fixed
- The shift report no longer contradicts the clearance gauge: it names your longest span and your tightest one (the gauge's number);
  after a flashover it names the span that flashed, and "What to try" tells you how to lift it (or, at 0.42 kV, to go to 11 kV).
- Switching the line voltage moves your line to the same towns' yards (one line, one bill); a new survey between the same towns
  replaces the old line instead of building a second one.
- On a Steam Deck and in small windows the Mainland map keeps both towns above the tray; the market's houses fill its streets.
- Pixel 9a: the Mainland runs at 30 fps (was 18-20).

## [0.3.0] - "The Mainland Line" (tag v0.3.0, local; chapter 2 opens; critique pass in docs/CRITIQUE-0.3.md)
### Added
- **Chapter 2, WO-05 The River Line.** Bring a waterfall's power 4 km across a river, a mangrove swamp and a ridge to Brightwater
  market. You survey the line yourself: click a yard, click the ground to bend it, finish at the other yard.
- **What holds the copper up.** Three pole families (wood 9 m up to 70 m spans, concrete 11 m up to 100 m, steel tube 13 m up to 130 m),
  bank structures for the river (H-frame or steel tube), span spacing, three conductors (Weasel, Rabbit, Dog). Bends need stronger
  angle poles, swamp poles need piles, rock needs anchors, forest has to be cut.
- **Sag you can see and check.** Every span sags by D = wL²/8H at 75 °C; the clearance gauge shows your worst span against the rule
  (ground, road and high water) while you survey, and a span that comes too low is refused with the reason and the tile marked.
  At the 19:30 peak a span that is still too low flashes over.
- **The voltage choice.** A line-voltage cell in the tray: 0.42 kV straight from the powerhouse (it browns out), or 11 kV with a
  transformer at each end. The shift report explains why with your numbers (305 A at 0.42 kV against 12 A at 11 kV: 1/26 of the
  current, about 1/690 of the heat).
- The survey chip shows where the money goes (poles, footings, wire, forest cut); the shift report's lesson names your longest span
  with its sag worked out in your numbers.
- Brightwater's bulb mascot shows the market's live voltage; crocodiles sulk on the swamp piles; a lineman climbs the poles you plant.
### Fixed (from the 0.3 critique: two novice and teacher testers, a code review, the Pixel, a pad and a monkey tester)
- Each site had two yards drawn on top of each other: you could not tell which was 11 kV. Now one yard per site, picked by the
  line-voltage cell.
- Changing span, pole or wire on a built line charged a second line; now it costs the difference.
- An over-budget line that lit the market was stamped NOT LIT; it now says OVER BUDGET, and money in the verdict is formatted.
- The river refusal no longer tells you to use bank structures you already chose; it says how far yours reach and which would do.
- The mouse wheel no longer changes parts by accident; the tray's scroll marks work; tray names no longer run into each other.
- A pad could not get past the first work order (focus was stuck on the Learner chip). The pad survey now steps further when
  zoomed out, repeats when held, and Y jumps to the far yard; the legend strip shows the survey buttons.
- The radio log stays readable in small windows; Retry says when part of an old design would not rebuild.
### Known gaps
- On the Pixel 9a the Mainland map ran at about 20 fps (30 fps from 0.4.0).
- One cost-optimal design is still easy to find by trying every option; the harbour job (insulation, salt fog) adds the next layer.

## [0.2.0] - chapter 1 critique pass (tag v0.2.0, local; see docs/CRITIQUE-0.1.md)
### Fixed
- **Retry keeps your build.** After a failed night the hut, reels, junction and converters stay where you left them and the work order
  stays folded in its pin, so a retry is one swap and a breaker pull instead of six clicks and a rebuild. Tobi says so on the radio.
- **No dead air.** A five-hour night now runs in 16 seconds at 2× (6 s at 4×).
- **The lessons say the rule first.** L01's report reads "Thin, long copper pushes back on the current … V = I·R"; L03 no longer tells you
  to fit the 380 V converters before you have thought about it (Tobi asks how the same power could need less current).
- On a Steam Deck sized screen the island no longer shrinks into the left third after the layout changes; the shift report fits without
  its "more" cue covering Ada's note; the budget tag no longer sits on the 35 and 50 mm² reels; no stale what-if chip during the night.
- The lighthouse stays on its headland when you move the hut.
- Jobs start without a generic cyan confirmation box (your running job is autosaved first).
- The prologue's open line has a glowing breaker in the world: tap it to close Line 7 (it was only reachable from an old drawer).
### Changed
- Sandbox is off the title screen until it has its own tray and map (it opened an empty board).
- The comparison histogram is labelled "Every design the job allows (offline sample, not real players yet)".
### Known gaps
- Each chapter 1 job still has one obvious best answer; depth arrives with chapter 2 (design/grid/DEPTH.md).
- The prologue is still short on spectacle (no bullet time yet). Audio has not been heard by a human.

## [0.1.0] - chapter 1 first review build (tag v0.1.0, local)
### Added
- Chapter 1 "The Island": L01 First Light, L02 Two Hamlets, L03 The Price of Distance, prologue P0; GRID's own night-shift interface
  (instruments, radio, kit tray, breaker, paper work orders and reports), Cute mode, synthesised audio, Jobs, Settings.

## [0.0.1] - scaffold
### Added
- Project scaffolded from cobanana-core: engine, Godot front-end, CI, Android build.
