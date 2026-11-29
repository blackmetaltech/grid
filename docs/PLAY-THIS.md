# Play this (branch look6, not released)

## Start: play from the beginning
```
make run SAVE=fresh
```
A new, empty save of its own (in build/fresh-data). Your own save is not touched.
Each `SAVE=fresh` starts over. To go on later from where you stopped: `make run SAVE=continue`.

The game opens on the RTX 4090 in its own 1920x1080 window. `WIN=2560x1440` picks another size; fullscreen works too.
Keep the window at 1280x800 or larger.
Title: **Take the night shift** starts the campaign at WO-01.

`make run SAVE=tour` is another separate save with every job open, if you want to jump around.

Other ways to start:
- `make run LEVEL=L10` goes straight into one job.
- `make run LOW=1` is the low tier on the integrated GPU.
- `make run CLASSIC=1` is the classic 2D look.

## New since you played (11-30, third pass: one colour per idea, demos that continue the drawing)
**The idea cards read as one set.**
- One colour per quantity on every card and demo: voltage yellow, current teal, power and heat orange, reactive power violet, frequency blue; red is a fault or a trip, green is fine, grey dashed is a limit. Where two of them meet, a small key under the picture names them.
- The live demo on a card's last step is the same drawing the steps built, at the same size, now moved by the control (the cable gets longer and thinner, the arrows of the phasor turn, the triangle shrinks with each capacitor step).
- The reactive power card starts with a full picture: supply, motor, its field coil and the pump it turns.
- Star and delta: line voltage and phase voltage are drawn first; motor starting is now its own card before WO-11.
- Words before their card: the WO-05 lesson no longer uses √3 or power factor, the WO-09 brief says "a fault" (three phases come at WO-10), "relay" is named on the first card, "feeder" on the junction card, and WO-12 and WO-30 no longer use words from later cards. A test now checks this for 37 terms, in the job texts and on the cards.
- Looked at again: the art director scored the cards 7/10 (6/10 before) and her notes are fixed; an educator read the changed cards and her notes are fixed.
- Keys on the cards: Right / Page Down / Enter for Next, Left / Page Up for Back, Up to reach the demo's slider or chips, Esc to skip. Pad: RB / LB step, D-pad and A work the demo, B skips (with the pad on).

Try in ten minutes: `make run SAVE=fresh`, take the night shift, step through the cards before WO-01 with the Right arrow, press Up on the cable card and move the slider with the arrows. `make run LEVEL=L07` shows the phasor and capacitor demos; `LEVEL=L11` the new star/delta and motor cards.

Known rough: six cards before WO-01 is still a lot of reading (Skip works and the Codex keeps them). Demo cards have a slightly lower picture than plain cards so they fit 1280x800.

## Earlier on 11-30 (second pass: the basics first, one picture per step)
**The idea cards now build the theory before the jobs.**
- Chapter 1 opens with the basics, each its own short card: current (charge going round a loop), voltage (the push, drawn as two water tanks, with where that picture stops working), resistance, and power = push × flow. Then the cable card and the live cable.
- Each later chapter gets its base idea first: AC before the alternator, per unit before WO-05, capacitors, phasors and reactance before chapter 3, three phases before chapter 4, a load-flow card before WO-18, supply-demand balance before inertia, what a fault is before series capacitors and fault level. 51 cards in all.
- A card goes one step at a time. Each step has its own picture: the new part glows, charge moves round the wire, bars grow, lamps dim. Every part is labelled. A symbol is named in words before it is used in a formula, and the formula comes last.
- Live demos in every chapter: alternator (shaft speed, poles), phasor angle and line current, capacitor steps cancelling reactive current, tap changer and street voltage, inertia and the frequency dip, source impedance and fault current, two relays and their margin, the merit-order stack. Every number comes from the engine.
- The coach no longer gives the answer on WO-03, WO-04, WO-06 and WO-29, or in the WO-05 brief. The hints after a failed run still walk you there.
- Camera: on a province town at a low angle the view could end up inside a building (a black screen). Fixed.

Try in ten minutes: `make run SAVE=fresh`, take the night shift, read the six cards before WO-01 with Next (Back works too), and drag the cable slider. Later, `make run LEVEL=L19` shows the inertia demo; `LEVEL=L24` shows the relay demo.

Known rough: six cards before WO-01 is a lot of reading (Skip works and the Codex keeps them). The card grows a little when a demo comes in on its last step. star_delta still mixes in the motor-starting idea, and "line voltage" is not defined there.

## Earlier on 11-30 (first pass: the camera and the idea cards)
**The camera does one thing per gesture, in every 3D place.**
- Wheel (or a pinch): zoom towards the pointer. The angle never changes.
- Left-drag on the ground: move the view. Right-drag or middle-drag: turn and tilt it. Shift + left-drag also turns it (one-button trackpads).
- The gesture is fixed when you press: pressing a second button or Shift mid-drag no longer switches it. A click that wobbles does not move the view; a drag that starts on a site peg does not either.
- What you saw: when a tree, house or hill came between the camera and the ground, the camera tilted itself up in steps (up to 30 degrees). Now it keeps your angle and comes in closer along its own line instead.
- Keys: arrows move, Q / E turn, Page Up / Down tilt, Home / End zoom, 0 resets. Pad: left stick moves, right stick turns and zooms. Listed in Settings, Controls; Tobi says it once on the radio.

**Idea cards before new ideas.** A job that introduces an idea now opens a short card first: a drawing and two to four plain steps, once per save. Skip it with Skip or Esc.
- Chapter 1: WO-01 "The cable takes its share" and "Long and thin resists more" (a live cable: slide length and thickness, the lamp dims; the numbers are the engine's). WO-02 "Currents add at a junction". WO-03 "Current squared makes heat" and "Same power, less current" (live: the same power at four voltages, current and heat from the engine). After the prologue's blackout: "One trip, then the next".
- Every chapter has its cards (39 in all, 31 jobs). Only the two chapter 1 demos are live; the other cards are drawings.
- See a card again: the work order's "The idea first" button, or Codex in the pause menu.

Try in ten minutes: `make run SAVE=fresh`, play into WO-01, read the two cards, drag the cable slider. Then orbit and zoom over the hamlet trees: the angle should hold.

(Second pass above: every card was shot on the GPU and looked at by an educator and the art director; sheets in docs/look2/primers/sheets/.)

## New today (11-29, third pass: industry, failure cameras, dial)
- WO-07/08: the mill is built: sheds, boiler house, silos, a motor yard and the capacitor-bank pad (racks appear per bank step).
- WO-11 has a waterworks (tanks, tower, delivery pipes). WO-22 gas plant sits on a fitted, dressed yard. WO-26 plants are buildings on yards.
- WO-20 has a solar farm and reports at dusk; WO-21 reports at noon from the town with the rooftop inverters tripping.
- The frequency dial shows only on jobs where frequency matters (P0, WO-19 to 22, WO-28).
- WO-12: lamp 3 now asks for a first swing under 60 degrees (lamp 2 stays at 70). WO-29: the insulator tile re-strings your line.
- Still weak (honest): most report pictures point at what failed, but what failed often still looks healthy. Art score mean 5.0 of 10.

## Earlier today (11-29, later: night and failure reports)
- Nights are moonlit, not navy: a lit place stands out, a dark one reads dark. Unpowered homes sit darker than the ground.
- A failed report now goes to what failed and shows it: smoke and fire where a fault struck, a red lamp on a breaker that opened, steam from a unit that tripped (WO-19), a dark wedge of shed homes, the burnt neutral span on WO-10.
- WO-24: the report looks up the feeder from the lit source yard: R1's red lamp, the dark homes, the fire at F2.
- Bench village and WO-10 street: house models instead of white boxes.
- WO-07 and WO-08 are no longer one picture: their reports stand at 17:00 and at midday, from opposite ends of the mill line.
- Still rough (sweep 7, result frames only): 2 of 37 jobs at 7 or more (WO-19, WO-23). See docs/look2/audit-1128c/sweep7/ and NOTES.

## New today (11-29, the look on every scene family)
- Trees: whole CC0 trees (trunk, branches, crowns) everywhere, close up and far. No leaves hanging in the air.
- Houses: the island hamlet, the chapter 8 villages and the WO-27 estate are now proper house models with lit windows. WO-26 has a city block skyline and real cooling towers.
- The island sea deepens from a lagoon to open water: no square edge when you zoom out.
- Reports: WO-28 frames the town that failed; on the island the report brings the camera back to the hamlet.
- WO-22: the three answer boxes are framed and easy to find. WO-27 and WO-36 have exam sheets like WO-18.
- A click on a peg's lamp now places the hut (it used to cancel).
- Jobs list: the finale is a plain row, "Play the finale: the storm".
- Still rough (art director, sweep 6: mean 4.5 of 10, one job at 7, WO-23): many scenes do not show the failure itself, night results are dark, some jobs reuse one place (WO-19 to WO-22; WO-31 to WO-33 and WO-36).

## 11-28 (second pass on the look)
- Roofs are whole again. Houses, barns, poles, chimneys and silos were drawn inside out ("slashed from the top"). Fixed in the shared builders, with a test.
- Night is night: a cold moon from the side, a blue fill, warm windows, street lamps and floodlit yards.
- When a night job fails, the report keeps the place at night, so the dark homes show against the lit ones. A noon failure keeps its sun. The clock hides while the night is held; the report gives the hour.
- A breaker that fails to clear burns, with sparks and smoke. On the map a line turns teal, amber, then red as it loads.
- Power stations: the halls no longer go black at night; cooling towers have steam in the throat.
- The camera tilts up instead of sitting inside a building.
- New trees in clumps, calmer farm colours, a river surface on the province.
- WO-18's exam sheet fits on one screen. At 1280x800 the gauges step aside for the report.
- Still rough (art director, round 2: mean 4.4 of 10, no job at 7): no people in the towns, houses untextured, noon grade too yellow, far towns sparse, Career and the Jobs list unchanged.

## New since 1.18.1
- Every job is now in the 3D look: the prologue and chapters 1 to 8.
- Chapter 4 is four places: a street, a works yard, a hydro valley and a generator hall.
- Chapters 5 and 6 play on the 3D map, with glass cards.
- Chapter 7 is five places: a substation, a feeder with four relays, a generator and its breaker, a dispatch room with its plants, and the exam substation.
- Chapter 8 is one country feeder with villages, poles, fuses, a recloser and a substation.
- The Career map is a night district in 3D: two substations, nine feeders, a street of homes per section. The map's lines lie over it.
- From 1.19 (also unreleased): the prologue and the chapter 2 benches in 3D, pad play on the benches, the prediction counts once.
- Streets by day were almost black. Fixed.

## Ten minutes
Open Jobs from the title. Left-drag moves the view, right-drag (or Shift-drag) turns it, the wheel zooms.
1. **WO-10 Balance the Phases** (2 min). Click houses to move them between phases. Watch the neutral glow fade. Run the night.
2. **WO-13 Generator Phasors** (1 min). Move the excitation slider. The field in the machine lights up.
3. **WO-16 Loop Flow** (1 min). The 3D map. Press Run and watch the line loading.
4. **WO-23 Fault Level** (2 min). Pick breakers, predict the fault current, run. Look for the fault flash and any breaker that smokes.
5. **WO-26 Merit Order** (1 min). The dispatch room in front, the plants behind. Run and watch which plants steam.
6. **WO-31 The Long Feeder** (2 min). Put a regulator at N3 and run. The far villages light up.
7. **WO-35 Sun on the Roofs** (1 min). Change the PV limit and count the panels.
8. **Career** from the title (1 min). New career. Drag the district, zoom in on a street, click a section.

## Known to be rough
- Charts still cover the top of the screen on several jobs (WO-12, WO-24, WO-26, chapter 8).
- WO-12's city is small on the horizon. WO-26's plants are plain boxes.
- WO-34: demand response dims only a few homes, hard to see.
- On a phone, chapters 4 to 8 keep the classic look.
- WO-25's swing chart shows only the verdict after the run: the engine does not record the swing trace.
- Opening the Career stalls about 2 seconds while the district is built.
- The Career's top strip and project drawer are still dense panels.
- Low tier at 1080p: WO-19 runs about 40 fps and WO-16 about 50 (WO-23 holds 60).
- At 1280x800 the radio panel is narrow and wraps after every word or two.
- Windows smaller than 1280x800 (for example 1080x608) overlap text on the 3D jobs.
- Low tier: lattice towers and thin lines shimmer on the closer province views.
- Sound: nobody has listened to it.

## Classic look
`make run CLASSIC=1` draws every job in the old 2D look.
